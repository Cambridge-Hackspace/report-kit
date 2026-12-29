#!/usr/bin/env python3
"""Fetch the kit's fonts from pinned upstream files and cut the display face.

    uv run --no-project --with fonttools python -I tools/cut-fonts.py

Writes _extensions/hackspace/fonts/. Every download is checked against the
SHA-256 below, so a moved or altered upstream file stops the script instead of
changing the kit. The output is byte-for-byte reproducible: the display cut keeps
the source's timestamps.

Why a cut: the hackspace look sets display type in Archivo Black at 68% width
(the CS:S reference design: font-weight 900, font-stretch 68%). No static Archivo
file has that width, and Typst draws a variable font at its default instance, so
the kit instances the variable font at wdth=68, wght=900 and names the result
"Archivo 68". Archivo's OFL declares no Reserved Font Name, so a renamed modified
version is allowed (OFL 1.1, condition 3).
"""

import hashlib
import io
import sys
import urllib.request
import zipfile
from pathlib import Path

from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "_extensions" / "hackspace" / "fonts"

ARCHIVO = "https://raw.githubusercontent.com/Omnibus-Type/Archivo/211127690e8ff106c36c935f7e5e697114cff103/"
JBM_ZIP = "https://github.com/JetBrains/JetBrainsMono/releases/download/v2.304/JetBrainsMono-2.304.zip"

# file name in the kit: (url, sha256)
ARCHIVO_FILES = {
    "Archivo-Regular.ttf": (ARCHIVO + "fonts/ttf/Archivo-Regular.ttf", "59fbfd8a9bb41301bfe950e7b097fd42d52af224a07761e2c1b2c959a4c9cf9a"),
    "Archivo-Italic.ttf": (ARCHIVO + "fonts/ttf/Archivo-Italic.ttf", "344ac62b73990a6e7f18d28af41c9e952098faf58dbe46048b02aca7128c0974"),
    "Archivo-SemiBold.ttf": (ARCHIVO + "fonts/ttf/Archivo-SemiBold.ttf", "6598b6ed816158767a7633bdfb01d78daf54cab4cd4d9d3cc0cfd995f4723083"),
    "Archivo-Bold.ttf": (ARCHIVO + "fonts/ttf/Archivo-Bold.ttf", "951a0ebab63b1bb0d90a26c27625bda803d570dace3851fa2f1eea65852d8983"),
    "Archivo-BoldItalic.ttf": (ARCHIVO + "fonts/ttf/Archivo-BoldItalic.ttf", "2a6a93a878804257237ce188ab31245fa4b8a0fb1c29a4b34588e8e1ed642b1d"),
}
ARCHIVO_VARIABLE = (ARCHIVO + "fonts/variable/Archivo%5Bwdth%2Cwght%5D.ttf", "664bbeb10522dac35c174a3860aaecad7b1ad3a0fc8b0d26888e26c824ec556d")
ARCHIVO_OFL = (ARCHIVO + "OFL.txt", None)  # license text: checked by content below
JBM = (JBM_ZIP, "6f6376c6ed2960ea8a963cd7387ec9d76e3f629125bc33d1fdcd7eb7012f7bbf")
JBM_MEMBERS = {
    "JetBrainsMono-Regular.ttf": "fonts/ttf/JetBrainsMono-Regular.ttf",
    "JetBrainsMono-Bold.ttf": "fonts/ttf/JetBrainsMono-Bold.ttf",
    "OFL-JetBrainsMono.txt": "OFL.txt",
}

DISPLAY = "Archivo68-Black.ttf"
DISPLAY_FAMILY = "Archivo 68"
DISPLAY_STYLE = "Black"


def fetch(url, sha256):
    with urllib.request.urlopen(url, timeout=120) as r:
        data = r.read()
    got = hashlib.sha256(data).hexdigest()
    if sha256 is not None and got != sha256:
        sys.exit(f"checksum mismatch for {url}\n  want {sha256}\n  got  {got}")
    return data


def cut_display(variable_bytes):
    font = TTFont(io.BytesIO(variable_bytes), recalcTimestamp=False)
    inst = instancer.instantiateVariableFont(font, {"wdth": 68, "wght": 900})
    name = inst["name"]
    for rec in list(name.names):
        if rec.nameID in (1, 2, 3, 4, 6, 16, 17, 21, 22, 25) or rec.nameID >= 256:
            name.removeNames(nameID=rec.nameID)
    full = f"{DISPLAY_FAMILY} {DISPLAY_STYLE}"
    for nid, value in (
        (1, full), (2, "Regular"), (3, "2.001;OMNI;Archivo68-Black"), (4, full), (6, "Archivo68-Black"),
        (16, DISPLAY_FAMILY), (17, DISPLAY_STYLE),
    ):
        name.setName(value, nid, 3, 1, 0x409)
        name.setName(value, nid, 1, 0, 0)
    inst["OS/2"].usWeightClass = 900
    for t in ("STAT", "fvar", "gvar", "avar", "HVAR", "MVAR"):
        if t in inst:
            del inst[t]
    buf = io.BytesIO()
    inst.save(buf)
    return buf.getvalue()


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for fname, (url, sha) in ARCHIVO_FILES.items():
        (OUT / fname).write_bytes(fetch(url, sha))
    ofl = fetch(*ARCHIVO_OFL)
    if b"SIL Open Font License, Version 1.1" not in ofl:
        sys.exit("Archivo OFL.txt is not the OFL")
    (OUT / "OFL-Archivo.txt").write_bytes(ofl)
    (OUT / DISPLAY).write_bytes(cut_display(fetch(*ARCHIVO_VARIABLE)))
    with zipfile.ZipFile(io.BytesIO(fetch(*JBM))) as z:
        for fname, member in JBM_MEMBERS.items():
            (OUT / fname).write_bytes(z.read(member))
    for p in sorted(OUT.iterdir()):
        print(f"{hashlib.sha256(p.read_bytes()).hexdigest()[:16]}  {p.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
