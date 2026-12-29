#!/usr/bin/env python3
"""pdfinfo.py FILE.pdf: print the page count, then every font the PDF embeds.

    pages 7
    font Archivo-Regular
    ...

Font names lose their subset prefix (ABCDEF+). Needs pypdf.
"""
import sys

import pypdf

r = pypdf.PdfReader(sys.argv[1])
fonts = set()


def collect(res):
    if res is None:
        return
    res = res.get_object()
    for f in (res.get("/Font") or {}).values():
        fonts.add(str(f.get_object()["/BaseFont"]).lstrip("/").split("+")[-1])
    for x in (res.get("/XObject") or {}).values():
        x = x.get_object()
        if x.get("/Subtype") == "/Form":
            collect(x.get("/Resources"))


for page in r.pages:
    collect(page.get("/Resources"))
print(f"pages {len(r.pages)}")
for f in sorted(fonts):
    print(f"font {f}")
