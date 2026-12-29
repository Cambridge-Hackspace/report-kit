#!/bin/sh
# install.sh <project dir>: put (or refresh) both extensions in a Quarto project
# as _extensions/hackspace and _extensions/hackspace-slides, and record which kit
# commit they came from. Re-run to pick up a newer kit; the project's own git diff
# then shows exactly what changed. (`quarto add` can't fetch a private repo.)
set -eu
T=${1:?target project directory}
HERE=$(cd "$(dirname "$0")/.." && pwd)
[ -d "$T" ] || {
  echo "no such directory: $T" >&2
  exit 2
}
mkdir -p "$T/_extensions"
for ext in hackspace hackspace-slides; do
  rm -rf "${T:?}/_extensions/$ext"
  cp -R "$HERE/_extensions/$ext" "$T/_extensions/$ext"
done
ver=$(cd "$HERE" && git rev-parse --short HEAD 2>/dev/null || echo unknown)
printf 'report-kit %s %s\n' "$ver" "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >"$T/_extensions/hackspace/KIT-VERSION"
echo "installed report-kit $ver into $T/_extensions"
