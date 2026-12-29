#!/usr/bin/env bash
# The mutants' old and new texts are literal SCSS and Lua, not shell:
# shellcheck disable=SC2016
# The test of the test: break each thing tests/check.sh guards, in a scratch
# copy of the kit, and confirm check.sh fails with the line that names it. A
# check never seen failing is a check whose value is unknown.
#
#   TYPST=... QUARTO=... PY=... tests/mutate.sh        (same variables as check.sh)
#
# Prints "killed" or "SURVIVED" per mutant; exits 1 if any survived.
set -euo pipefail
cd "$(dirname "$0")/.."
src=$(pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
survived=0

# mutant: name, file, python replace (old -> new), expected FAIL text
mutant() {
  local name=$1 file=$2 old=$3 new=$4 expect=$5
  rm -rf "$tmp/kit" && mkdir "$tmp/kit"
  (cd "$src" && tar cf - --exclude ./out --exclude ./.git .) | (cd "$tmp/kit" && tar xf -)
  OLD=$old NEW=$new python3 -I - "$tmp/kit/$file" <<'PY'
import os, sys
p = sys.argv[1]; s = open(p, encoding="utf-8").read()
old, new = os.environ["OLD"], os.environ["NEW"]
if old not in s:
    sys.exit(f"mutant does not apply: {old!r} not in {p}")
open(p, "w", encoding="utf-8").write(s.replace(old, new, 1))
PY
  if (cd "$tmp/kit" && tests/check.sh) >"$tmp/out" 2>&1; then
    echo "SURVIVED $name (check.sh passed)"
    survived=1
  elif grep -q "^FAIL.*$expect" "$tmp/out"; then
    echo "killed   $name"
  else
    echo "SURVIVED $name (check.sh failed, but not with: $expect)"
    tail -5 "$tmp/out" | sed 's/^/         /'
    survived=1
  fi
}

mutant "template copy drifts" _extensions/hackspace-slides/typst-template.typ '#let display-font = "Archivo 68"' '#let display-font = "Archivo"' "hackspace-slides/typst-template.typ differs"
mutant "scss gold drifts" _extensions/hackspace/hackspace.scss '$hs-gold: #D8A300' '$hs-gold: #D8A301' 'agreement'
mutant "scss ground drifts" _extensions/hackspace/hackspace.scss '$body-bg: #161B20' '$body-bg: #161B21' 'agreement'
mutant "pptx accent drifts" tools/build-reference-pptx.py '"accent3": "D8A300"' '"accent3": "D8A301"' 'agreement'
mutant "lua status word drifts" _extensions/hackspace/hackspace.lua 'active = "In progress"' 'active = "Working"' 'agreement'
mutant "logo circle drifts" hackspace.typ "wood: \"<circle cx='50' cy='50' r='50' fill='#C34E4B'" "wood: \"<circle cx='50' cy='50' r='50' fill='#C34E4C'" 'agreement'
mutant "marks.scss hand-edited" _extensions/hackspace/marks.scss "fill='%23C34E4B'" "fill='%23C34E4C'" 'marks.scss is not what the generator makes'
mutant "a glyph falls back" examples/report.typ '- Membership grew' '- ▪ Membership grew' 'report.typ: fonts outside the kit'
mutant "slides stop breaking" hackspace.typ '  show heading.where(level: 2): it => {
    pagebreak(weak: true)' '  show heading.where(level: 2): it => {' 'deck.typ: .* pages, the source makes'
mutant "deck loses embedded fonts" _extensions/hackspace/_extension.yml '        - fonts.scss
' '' 'faces embedded'
mutant "lua filter not wired" _extensions/hackspace/_extension.yml '      filters:
        - hackspace.lua
' '' 'hackspace-revealjs: no'
mutant "pptx loses status words" _extensions/hackspace/hackspace.lua '    if #el.content == 0 then el.content = pandoc.Inlines(STATUSES[kind]) end' '' 'hackspace-pptx'
# The filter accepting any word: Typst then refuses it with its own message,
# and a browser deck would print it unstyled. check.sh wants the kit's refusal.
mutant "unknown words accepted" _extensions/hackspace/hackspace.lua '    if vocab[c] then' '    if c ~= "status" and c ~= "tag" and c ~= "kind" then' 'typo.qmd'

exit $survived
