#!/usr/bin/env bash
set -euo pipefail

usage() {
  echo "usage: $0 <role> <font.otf|font.ttf>" >&2
  echo "example: $0 display ./fonts/my-display.otf" >&2
  exit 2
}

[[ $# -eq 2 ]] || usage
role=$1
source=$2
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

[[ $role =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] || {
  echo "role must use lowercase letters, numbers, and single hyphens" >&2
  exit 2
}
[[ -f $source ]] || { echo "font not found: $source" >&2; exit 1; }
[[ ${source,,} == *.otf || ${source,,} == *.ttf ]] || {
  echo "source must be an .otf or .ttf file" >&2
  exit 2
}

python=${PYTHON:-python3}
if ! "$python" -c 'import fontTools, brotli' >/dev/null 2>&1; then
  if [[ ! -x "$root/.venv/bin/python" ]]; then
    "$python" -m venv "$root/.venv"
  fi
  "$root/.venv/bin/python" -m pip install --disable-pip-version-check fonttools brotli
  python="$root/.venv/bin/python"
fi

mkdir -p "$root/fonts"
output="$root/fonts/$role.woff2"
"$python" - "$source" "$output" <<'PY'
import sys
from fontTools.ttLib import TTFont

source, output = sys.argv[1:]
font = TTFont(source)
font.flavor = "woff2"
font.save(output)
print(output)
PY
