#!/usr/bin/env bash
#
# Render a tokenized D2 template to light + dark SVGs (and optional PNG preview).
#
# Usage:
#   render-diagram.sh <template.d2> <out-dir> [preview]
#
# Produces:
#   <out-dir>/diagram-light.svg
#   <out-dir>/diagram-dark.svg
#   <out-dir>/light.png, dark.png   (only if `preview` given AND Chrome present)
#
# The template must use the palette TOKENS (BLUE_FILL, GREEN_STROKE, ...). This
# script substitutes them per theme. Palette matches a polished pastel
# blue+green block diagram; tweak the hex values below to taste.
set -euo pipefail

TMPL="${1:?usage: render-diagram.sh <template.d2> <out-dir> [preview]}"
OUT="${2:?usage: render-diagram.sh <template.d2> <out-dir> [preview]}"
PREVIEW="${3:-}"
mkdir -p "$OUT"

command -v d2 >/dev/null 2>&1 || { echo "d2 not installed. Run install-tools.sh first." >&2; exit 1; }

# --- LIGHT theme palette ---
render_light() {
  sed \
    -e 's/BLUE_FILL/"#dae8f6"/g'   -e 's/BLUE_STROKE/"#4472c4"/g'  -e 's/BLUE_TEXT/"#2e5e9e"/g' \
    -e 's/GREEN_FILL/"#e2efda"/g'  -e 's/GREEN_STROKE/"#70ad47"/g' -e 's/GREEN_TEXT/"#548235"/g' \
    -e 's/BGROUP_FILL/"#f3f8fd"/g' -e 's/GGROUP_FILL/"#f6faf2"/g' \
    "$TMPL"
}

# --- DARK theme palette ---
render_dark() {
  sed \
    -e 's/BLUE_FILL/"#22384f"/g'   -e 's/BLUE_STROKE/"#5b9bd5"/g'  -e 's/BLUE_TEXT/"#a9cdf0"/g' \
    -e 's/GREEN_FILL/"#2c3d22"/g'  -e 's/GREEN_STROKE/"#8fbf6a"/g' -e 's/GREEN_TEXT/"#c0e0a4"/g' \
    -e 's/BGROUP_FILL/"#1c2836"/g' -e 's/GGROUP_FILL/"#212c18"/g' \
    "$TMPL"
}

echo "[*] rendering light..."
render_light > "$OUT/_light.d2"
d2 -l elk --pad 20 "$OUT/_light.d2" "$OUT/diagram-light.svg"

echo "[*] rendering dark..."
render_dark > "$OUT/_dark.d2"
d2 -l elk --pad 20 "$OUT/_dark.d2" "$OUT/diagram-dark.svg"

rm -f "$OUT/_light.d2" "$OUT/_dark.d2"

vb=$(grep -o 'viewBox="[^"]*"' "$OUT/diagram-light.svg" | head -1)
echo "[✓] SVGs written to $OUT ($vb)"

# --- Optional PNG previews via headless Chrome ---
if [ "$PREVIEW" = "preview" ]; then
  CHROME=""
  for c in \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium" \
    "$(command -v google-chrome 2>/dev/null || true)" \
    "$(command -v chromium 2>/dev/null || true)"; do
    [ -n "$c" ] && [ -x "$c" ] && { CHROME="$c"; break; }
  done
  if [ -n "$CHROME" ]; then
    for t in light dark; do
      "$CHROME" --headless=new --disable-gpu --hide-scrollbars \
        --window-size=2000,1200 --default-background-color=00000000 \
        --screenshot="$OUT/$t.png" "file://$OUT/diagram-$t.svg" 2>/dev/null || true
    done
    echo "[✓] PNG previews: $OUT/light.png, $OUT/dark.png"
  else
    echo "[!] No Chrome found; skipping PNG previews."
  fi
fi
