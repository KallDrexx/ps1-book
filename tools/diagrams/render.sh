#!/usr/bin/env bash
# Render an SVG to a PNG for a visual check: tools/diagrams/render.sh file.svg [out.png] [scale]
set -euo pipefail
svg=$(realpath "$1"); out=${2:-${svg%.svg}.png}; scale=${3:-1.5}
w=$(python3 - "$svg" <<'PY'
import re,sys
t=open(sys.argv[1]).read()
m=re.search(r'viewBox="\s*[-\d.]+[ ,]+[-\d.]+[ ,]+([\d.]+)[ ,]+([\d.]+)',t)
print(int(float(m.group(1))),int(float(m.group(2))))
PY
)
set -- $w
mkdir -p "$(dirname "$0")/../../build"; tmp=$(mktemp -d "$(dirname "$0")/../../build/render.XXXXXX"); tmp=$(realpath "$tmp")
printf '<html><body style="margin:0"><img src="file://%s" style="width:%spx"></body></html>' "$svg" "$1" > "$tmp/p.html"
chromium --headless=new --no-sandbox --disable-gpu --user-data-dir="$tmp/prof" --allow-file-access-from-files \
  --force-device-scale-factor="$scale" --window-size="$1,$(( $2 + 150 ))" --screenshot="$out" "file://$tmp/p.html" >/dev/null 2>&1 || true
rm -rf "$tmp"; echo "$out"
