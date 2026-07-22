#!/usr/bin/env bash
#
# Scaffold a new technical slide deck from one of the bundled templates.
#
# Usage:
#   new-deck.sh <output.html> [signature|clawpilot]
#
# Default theme is `signature` (GitHub-dark, signature-green — the preferred one).
# Both templates are self-contained single HTML files: open in any browser,
# no build step, no dependencies.
set -euo pipefail

OUT="${1:?usage: new-deck.sh <output.html> [signature|clawpilot]}"
THEME="${2:-signature}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

case "$THEME" in
  signature|sig|dark)      SRC="$HERE/templates/deck-signature.html" ;;
  clawpilot|claw|light)    SRC="$HERE/templates/deck-clawpilot.html" ;;
  green|clawpilot-green)   SRC="$HERE/templates/deck-clawpilot-green.html" ;;
  *) echo "Unknown theme '$THEME' (use: signature | clawpilot | green)" >&2; exit 1 ;;
esac

[ -f "$SRC" ] || { echo "template not found: $SRC" >&2; exit 1; }
[ -e "$OUT" ] && { echo "refusing to overwrite existing $OUT" >&2; exit 1; }

mkdir -p "$(dirname "$OUT")"
cp "$SRC" "$OUT"
echo "[✓] created $OUT  (theme: $THEME)"
echo "    Edit the <title>, the slide <section>/<div class=slide> blocks, then open in a browser."
