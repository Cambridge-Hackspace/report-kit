#!/usr/bin/env bash
# The kit's test: what `make check` runs, and what CI runs on every push.
#
#   - both Quarto extensions carry an exact copy of hackspace.typ;
#   - the colors, words and marks agree across Typst, SCSS, PowerPoint and Lua;
#   - the generated files (fonts.scss, marks.scss, reference.pptx) are what the
#     tools make from what is committed;
#   - every example renders, in every format it names, and each PDF embeds only
#     the kit's fonts: a fallback is silent in a PDF, so it is a failure here;
#   - page counts are derived from the sources, not typed in;
#   - a misspelled piece stops a Quarto render (the oracle for hackspace.lua's
#     refusals: if it ever renders, the refusal is gone).
#
# Needs: typst (TYPST), quarto (QUARTO), and a Python with pypdf, fonttools and
# brotli (PY, default "python3 -I"). Prints one line per check; exits 1 if any fail.
set -euo pipefail
cd "$(dirname "$0")/.."
TYPST="${TYPST:-typst}"
QUARTO="${QUARTO:-quarto}"
PY="${PY:-python3 -I}"
FLAGS=(--root . --ignore-system-fonts --font-path _extensions/hackspace/fonts)
KIT_FONTS='^(Archivo-(Regular|Italic|SemiBold|Bold|BoldItalic)|Archivo68-Black|JetBrainsMono-(Regular|Bold))$'
# Quarto's callouts draw their icons with Font Awesome, which Quarto supplies.
QUARTO_FONTS='^FontAwesome6(Free|Brands)-'
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0
ok() { echo "ok   $*"; }
bad() {
  echo "FAIL $*"
  fail=1
}

echo "     typst: $($TYPST --version)   quarto: $($QUARTO --version)"

# ---- the template copies
for d in hackspace hackspace-slides; do
  if cmp -s hackspace.typ "_extensions/$d/typst-template.typ"; then
    ok "_extensions/$d/typst-template.typ is hackspace.typ"
  else bad "_extensions/$d/typst-template.typ differs from hackspace.typ (run make sync)"; fi
done

# ---- one look, stated four ways
# shellcheck disable=SC2086
if $PY tests/agree.py; then :; else fail=1; fi

# ---- generated files match their generators
regen() { # label, command, files...
  local label=$1 cmd=$2
  shift 2
  local f
  for f in "$@"; do cp "$f" "$tmp/$(basename "$f").committed"; done
  if ! bash -c "$cmd" >"$tmp/regen.log" 2>&1; then
    bad "$label: generator failed"
    sed 's/^/     /' "$tmp/regen.log"
  else
    for f in "$@"; do
      if cmp -s "$f" "$tmp/$(basename "$f").committed"; then
        ok "$label: $f is what the generator makes"
      else bad "$label: $f is not what the generator makes (run make generate and commit)"; fi
    done
  fi
  for f in "$@"; do cp "$tmp/$(basename "$f").committed" "$f"; done
}
regen gen-scss "$PY tools/gen-scss.py" _extensions/hackspace/fonts.scss _extensions/hackspace/marks.scss
regen build-reference-pptx "QUARTO='$QUARTO' $PY tools/build-reference-pptx.py" _extensions/hackspace/reference.pptx

# ---- Quarto writes <name>.typ beside <name>.qmd and deletes it afterwards
clash=$(for q in examples/*.qmd; do
  t="${q%.qmd}.typ"
  [ -e "$t" ] && echo "$t"
done || true)
if [ -n "$clash" ]; then bad "names: Quarto would overwrite $clash"; else ok "no example .qmd shadows a .typ"; fi

# ---- PDFs: pages and fonts
pdf_check() { # label, pdf, expected pages, allowed-font regex
  local label=$1 pdf=$2 want=$3 allowed=$4 info pages fonts badf
  if [ ! -s "$pdf" ]; then
    bad "$label: no PDF"
    return
  fi
  # shellcheck disable=SC2086
  info=$($PY tests/pdfinfo.py "$pdf")
  pages=$(echo "$info" | awk '$1 == "pages" {print $2}')
  fonts=$(echo "$info" | awk '$1 == "font" {print $2}')
  badf=$(echo "$fonts" | grep -vE "$allowed" || true)
  if [ "$pages" != "$want" ]; then bad "$label: $pages pages, the source makes $want"; else ok "$label: $pages pages"; fi
  if [ -n "$badf" ]; then
    bad "$label: fonts outside the kit: $(echo "$badf" | tr '\n' ' ')"
  elif ! echo "$fonts" | grep -q '^Archivo68-Black$'; then
    bad "$label: the display face is not in the PDF"
  else ok "$label: only kit fonts ($(echo "$fonts" | grep -cE "$KIT_FONTS") faces)"; fi
}
# A slide deck has the title slide, then one page per = or == heading (Typst)
# or # and ## heading (Markdown).
typst_pages() { echo $((1 + $(grep -cE '^={1,2} ' "$1"))); }
qmd_pages() { echo $((1 + $(sed -n '/^---$/,/^---$/!p' "$1" | grep -cE '^#{1,2} '))); }

typst_compile() { # label, source, out
  if $TYPST compile "${FLAGS[@]}" "$2" "$3" >"$tmp/typst.log" 2>&1 && ! grep -qi 'warning' "$tmp/typst.log"; then
    ok "$1 compiles without warnings"
  else
    bad "$1"
    sed 's/^/     /' "$tmp/typst.log"
  fi
}
typst_compile report.typ examples/report.typ "$tmp/report.pdf"
pdf_check report.typ "$tmp/report.pdf" 2 "$KIT_FONTS"
typst_compile deck.typ examples/deck.typ "$tmp/deck.pdf"
pdf_check deck.typ "$tmp/deck.pdf" "$(typst_pages examples/deck.typ)" "$KIT_FONTS"
typst_compile fixtures/light-deck.typ tests/fixtures/light-deck.typ "$tmp/light.pdf"
pdf_check fixtures/light-deck.typ "$tmp/light.pdf" "$(typst_pages tests/fixtures/light-deck.typ)" "$KIT_FONTS"

# ---- Quarto, in a copy so the tree stays clean
q="$tmp/q"
mkdir -p "$q" && cp -R _extensions examples/*.qmd tests/fixtures/typo.qmd "$q/"
quarto_render() { # label, file, extra args...
  local label=$1 file=$2
  shift 2
  if (cd "$q" && $QUARTO render "$file" "$@") >"$tmp/quarto.log" 2>&1; then
    if grep -qiE 'warn|error' "$tmp/quarto.log"; then
      bad "$label renders with warnings"
      grep -iE 'warn|error' "$tmp/quarto.log" | sed 's/^/     /'
    else ok "$label renders"; fi
  else
    bad "$label"
    tail -20 "$tmp/quarto.log" | sed 's/^/     /'
  fi
}
quarto_render monthly-report.qmd monthly-report.qmd
pdf_check "monthly-report.qmd (hackspace-typst)" "$q/monthly-report.pdf" 1 "$KIT_FONTS|$QUARTO_FONTS"

quarto_render "members-meeting.qmd (three formats)" members-meeting.qmd
pdf_check "members-meeting.qmd (hackspace-slides-typst)" "$q/members-meeting.pdf" "$(qmd_pages examples/members-meeting.qmd)" "$KIT_FONTS|$QUARTO_FONTS"

# Browser deck: the theme landed, the fonts are inside it, and nothing is fetched.
html="$q/members-meeting.html"
css=""
for c in "$q"/members-meeting_files/libs/revealjs/dist/theme/quarto-*.css; do [ -s "$c" ] && css=$c && break; done
if [ -z "$css" ] || [ ! -s "$html" ]; then
  bad "hackspace-revealjs: no deck or no theme CSS"
else
  n=$({ grep -o 'data:font/woff2;base64' "$css" || true; } | wc -l | tr -d ' ')
  want=$(grep -c '^@font-face' _extensions/hackspace/fonts.scss)
  if [ "$n" = "$want" ]; then ok "hackspace-revealjs: $n faces embedded in the theme"; else bad "hackspace-revealjs: $n faces embedded, fonts.scss has $want"; fi
  if grep -q 'Archivo 68' "$css" && grep -qi '161B20' "$css"; then ok "hackspace-revealjs: the hackspace theme is applied"; else bad "hackspace-revealjs: theme not applied (no Archivo 68 or ground color in the CSS)"; fi
  if grep -qE 'fonts\.googleapis|fonts\.gstatic' "$html" "$css"; then bad "hackspace-revealjs: a font host is referenced"; else ok "hackspace-revealjs: no font host referenced"; fi
  for cls in stats stat panels panel key-dates status kind tape; do
    grep -q "class=\"[^\"]*\\b$cls\\b" "$html" || bad "hackspace-revealjs: no .$cls in the deck (hackspace.lua did not run?)"
  done
fi

# PowerPoint: the theme is the kit's, and the pieces arrive as text.
pptx="$q/members-meeting.pptx"
if [ ! -s "$pptx" ]; then
  bad "hackspace-pptx: no deck"
else
  # shellcheck disable=SC2086
  if $PY - "$pptx" <<'PY'; then ok "hackspace-pptx: kit theme, and statuses, panels, dates and stats arrive as text"; else bad "hackspace-pptx"; fi
import re, sys, zipfile
z = zipfile.ZipFile(sys.argv[1])
theme = z.read("ppt/theme/theme1.xml").decode()
text = " ".join(re.findall(r"<a:t>([^<]*)</a:t>", " ".join(z.read(n).decode() for n in z.namelist() if re.match(r"ppt/slides/slide\d+\.xml$", n))))
missing = [w for w in ("Done", "In progress", "Blocked", "Saturdays", "Craft corner", "Sat Jan 24", "212") if w not in text]
assert '<a:accent1><a:srgbClr val="C34E4B"/>' in theme, "theme accent1 is not the brand red"
assert 'typeface="Archivo 68"' in theme, "theme title font is not Archivo 68"
assert not missing, f"missing from the slides: {missing}"
PY
fi

# A misspelled status must stop the render, and leave no document behind.
if (cd "$q" && $QUARTO render typo.qmd) >"$tmp/typo.log" 2>&1; then
  bad "typo.qmd rendered: hackspace.lua no longer refuses unknown words"
elif ! grep -q 'hackspace: .*status' "$tmp/typo.log"; then
  bad "typo.qmd failed, but not with the kit's message"
  sed 's/^/     /' "$tmp/typo.log"
elif [ -e "$q/typo.pdf" ]; then
  bad "typo.qmd failed but left a PDF"
else ok "a misspelled status stops the render"; fi

exit $fail
