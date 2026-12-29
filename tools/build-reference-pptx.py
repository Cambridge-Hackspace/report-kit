#!/usr/bin/env python3
"""Build _extensions/hackspace/reference.pptx, the PowerPoint styles for hackspace-pptx.

    python3 -I tools/build-reference-pptx.py        (needs quarto on PATH, or QUARTO set)

Starts from the reference deck Quarto's pandoc ships and changes only its
theme: the color scheme (the four brand colors as accents 1-4, ink and white as
text and background) and the font scheme (Archivo 68 for titles, Archivo for
text), and sets slide titles in capitals. Layouts stay pandoc's, so every
slide type Quarto writes still has a layout to land on.

The zip is written with fixed timestamps, so the same pandoc gives the same
bytes; `make check` rebuilds it and fails if the committed file differs.
"""

import os
import re
import subprocess
import sys
import zipfile
from io import BytesIO
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "_extensions" / "hackspace" / "reference.pptx"

# Same values as the `hs` table in hackspace.typ; tests/check.sh compares them.
COLORS = {
    "dk1": "14191E",  # ink
    "lt1": "FFFFFF",
    "dk2": "222A31",  # plate
    "lt2": "F1F3F4",  # wash
    "accent1": "C34E4B",  # red
    "accent2": "3D84AF",  # blue
    "accent3": "D8A300",  # gold
    "accent4": "89B108",  # green
    "accent5": "56636E",  # rivet
    "accent6": "3B4751",  # edge
    "hlink": "2F6A8E",  # blue-text
    "folHlink": "56636E",
}
MAJOR = "Archivo 68"
MINOR = "Archivo"


def default_reference():
    quarto = os.environ.get("QUARTO", "quarto")
    return subprocess.run(
        [quarto, "pandoc", "--print-default-data-file", "reference.pptx"],
        check=True, capture_output=True,
    ).stdout


def color_scheme():
    parts = []
    for slot, hexv in COLORS.items():
        parts.append(f'<a:{slot}><a:srgbClr val="{hexv}"/></a:{slot}>')
    return '<a:clrScheme name="Cambridge Hackspace">' + "".join(parts) + "</a:clrScheme>"


def theme(xml):
    xml, n = re.subn(r"<a:clrScheme\b.*?</a:clrScheme>", color_scheme(), xml, flags=re.S)
    if n != 1:
        sys.exit("theme: expected one color scheme")
    xml, n = re.subn(r'(<a:majorFont>\s*<a:latin typeface=")[^"]*', r"\g<1>" + MAJOR, xml)
    if n != 1:
        sys.exit("theme: expected one major font")
    xml, n = re.subn(r'(<a:minorFont>\s*<a:latin typeface=")[^"]*', r"\g<1>" + MINOR, xml)
    if n != 1:
        sys.exit("theme: expected one minor font")
    return re.sub(r'<a:fontScheme name="[^"]*"', '<a:fontScheme name="Cambridge Hackspace"', xml)


def master(xml):
    # Titles in capitals and set left, as in the PDF and browser decks.
    m = re.search(r"<p:titleStyle>.*?</p:titleStyle>", xml, re.S)
    if not m:
        sys.exit("slide master: no title style")
    style = m.group(0)
    new, n = re.subn(r"<a:defRPr\b(?![^>]*\bcap=)", '<a:defRPr cap="all"', style, count=1)
    if n != 1:
        sys.exit("slide master: title style has no run properties to set")
    new = re.sub(r'(<a:lvl1pPr\b[^>]*?)\balgn="ctr"', r'\1algn="l"', new, count=1)
    return xml.replace(style, new)


def main():
    src = zipfile.ZipFile(BytesIO(default_reference()))
    buf = BytesIO()
    with zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED) as out:
        for info in src.infolist():
            data = src.read(info.filename)
            if info.filename == "ppt/theme/theme1.xml":
                data = theme(data.decode("utf-8")).encode("utf-8")
            elif info.filename == "ppt/slideMasters/slideMaster1.xml":
                data = master(data.decode("utf-8")).encode("utf-8")
            fixed = zipfile.ZipInfo(info.filename, date_time=(1980, 1, 1, 0, 0, 0))
            fixed.compress_type = zipfile.ZIP_DEFLATED
            fixed.external_attr = 0o644 << 16
            out.writestr(fixed, data)
    OUT.write_bytes(buf.getvalue())
    print(f"{OUT.relative_to(ROOT)}: {OUT.stat().st_size} bytes")


if __name__ == "__main__":
    main()
