#!/usr/bin/env python3
"""The kit states its colors, words and marks in four places; check they agree.

    python3 -I tests/agree.py

hackspace.typ is the source. hackspace.scss (browser decks),
tools/build-reference-pptx.py (PowerPoint) and hackspace.lua (the Markdown
pieces) each carry their own copy, read here from each file's own text, so a
change made in one place and not the others fails instead of shipping two looks.
Prints one line per agreement checked; exits 1 on the first list of mismatches.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TYP = (ROOT / "hackspace.typ").read_text(encoding="utf-8")
SCSS = (ROOT / "_extensions/hackspace/hackspace.scss").read_text(encoding="utf-8")
PPTX = (ROOT / "tools/build-reference-pptx.py").read_text(encoding="utf-8")
LUA = (ROOT / "_extensions/hackspace/hackspace.lua").read_text(encoding="utf-8")

problems = []


def block(src, start, what):
    m = re.search(re.escape(start) + r"(.*?)^\)", src, re.S | re.M)
    if not m:
        sys.exit(f"cannot find {what}")
    return m.group(1)


def norm(h):
    return h.upper().lstrip("#")


# hackspace.typ: #let hs = ( name: rgb("#RRGGBB"), ... )
hs = {k: norm(v) for k, v in re.findall(r'^\s+([\w-]+): rgb\("(#[0-9A-Fa-f]{6})"\)', block(TYP, "#let hs = (", "hs in hackspace.typ"), re.M)}
dark = dict(re.findall(r'(\w[\w-]*): rgb\("(#[0-9A-Fa-f]{6})"\)', block(TYP, "  dark: (", "schemes.dark in hackspace.typ")))
dark = {k: norm(v) for k, v in dark.items()}
if len(hs) < 20:
    sys.exit(f"read only {len(hs)} colors from hs in hackspace.typ")


def expect(where, name, got, want):
    if got != want:
        problems.append(f"{where}: {name} is {got}, hackspace.typ says {want}")


# hackspace.scss: $hs-<name> must equal hs.<name>, and the reveal variables
# that set the look must equal the dark scheme.
scss = {k: norm(v) for k, v in re.findall(r"^\$([\w-]+):\s*(#[0-9A-Fa-f]{6})", SCSS, re.M)}
n = 0
for k, v in scss.items():
    if k.startswith("hs-"):
        name = k[3:]
        if name in hs:
            expect("hackspace.scss", "$" + k, v, hs[name]); n += 1
        elif name in ("text", "soft"):
            expect("hackspace.scss", "$" + k, v, dark[name]); n += 1
        else:
            problems.append(f"hackspace.scss: ${k} has no counterpart in hackspace.typ")
for var, want in (("body-bg", hs["ground"]), ("body-color", dark["text"]), ("text-muted", dark["soft"]),
                  ("link-color", hs["blue-light"]), ("code-block-bg", hs["plate"]), ("table-border-color", hs["edge"])):
    expect("hackspace.scss", "$" + var, scss.get(var), want); n += 1
print(f"ok   hackspace.scss: {n} colors match hackspace.typ")

# build-reference-pptx.py: the theme slots.
pptx = {k: v.upper() for k, v in re.findall(r'^\s+"(\w+)": "([0-9A-Fa-f]{6})"', PPTX, re.M)}
slots = {"dk1": "ink", "dk2": "plate", "lt2": "wash", "accent1": "red", "accent2": "blue", "accent3": "gold",
         "accent4": "green", "accent5": "rivet", "accent6": "edge", "hlink": "blue-text"}
for slot, name in slots.items():
    expect("build-reference-pptx.py", slot, pptx.get(slot), hs[name])
expect("build-reference-pptx.py", "lt1", pptx.get("lt1"), "FFFFFF")
print(f"ok   build-reference-pptx.py: {len(slots) + 1} theme slots match hackspace.typ")

# The marks: each kind's circle is that kind's brand color.
art = dict(re.findall(r"^\s+(\w+): \"<circle cx='50' cy='50' r='50' fill='(#[0-9A-Fa-f]{6})'", block(TYP, "#let _art = (", "_art"), re.M))
kind_color = {"wood": "red", "code": "blue", "elec": "gold", "craft": "green"}
for kind, name in kind_color.items():
    expect("hackspace.typ _art", kind, norm(art.get(kind, "")), hs[name])
typ_kinds = {k: (c, nm) for k, c, nm in re.findall(
    r'^\s+(\w+): \(color: hs\.(\w+), name: "([^"]+)"\)', block(TYP, "#let kinds = (", "kinds"), re.M)}
for kind, name in kind_color.items():
    if typ_kinds.get(kind, (None,))[0] != name:
        problems.append(f"hackspace.typ kinds: {kind} is not colored hs.{name}")
print("ok   the four marks and kinds use the four brand colors in the logo's order")

# hackspace.lua against hackspace.typ: status words, kinds and their names, tag colors.
typ_status = dict(re.findall(r'^\s+(\w+): \("([^"]+)", "\w+"\),', block(TYP, "#let statuses = (", "statuses"), re.M))
lua_status = dict(re.findall(r'(\w+) = "([^"]+)"', re.search(r"local STATUSES = \{(.*?)\}", LUA).group(1)))
if typ_status != lua_status:
    problems.append(f"hackspace.lua STATUSES {lua_status} != hackspace.typ statuses {typ_status}")
lua_names = dict(re.findall(r'(\w+) = "([^"]+)"', re.search(r"local KIND_NAMES = \{(.*?)\}", LUA).group(1)))
if lua_names != {k: v[1] for k, v in typ_kinds.items()}:
    problems.append(f"hackspace.lua KIND_NAMES {lua_names} != hackspace.typ kinds")
lua_colors = set(re.findall(r"(\w+) = true", re.search(r"local COLORS = \{(.*?)\}", LUA).group(1)))
typ_colors = set(re.findall(r'"(\w+)"', re.search(r"assert\(color in \(([^)]*)\)", TYP).group(1)))
if lua_colors != typ_colors:
    problems.append(f"hackspace.lua COLORS {sorted(lua_colors)} != tag colors in hackspace.typ {sorted(typ_colors)}")
print(f"ok   hackspace.lua: {len(lua_status)} statuses, {len(lua_names)} kinds, {len(lua_colors)} tag colors match hackspace.typ")

if problems:
    print("FAIL agreement:")
    for p in problems:
        print("     " + p)
    sys.exit(1)
