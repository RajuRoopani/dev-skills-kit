#!/usr/bin/env bash
#
# Install the third-party tools this skill needs:
#   - D2 (Terrastruct)  -> renders .d2 source to self-contained SVG. Pure Go,
#                          no Chromium, cheap on CPU.
#   - ELK layout engine -> bundled with recent D2 (`-l elk`). No separate install.
#
# Optional (for rasterized PNG previews / slide QA only):
#   - A Chromium/Chrome binary for headless screenshots. Not required to produce
#     the SVGs that get inlined into a deck.
#
# Safe to re-run; skips anything already present.
set -euo pipefail

info() { printf '\033[0;36m[*]\033[0m %s\n' "$1"; }
ok()   { printf '\033[0;32m[✓]\033[0m %s\n' "$1"; }
warn() { printf '\033[0;33m[!]\033[0m %s\n' "$1"; }

# --- D2 ---------------------------------------------------------------------
if command -v d2 >/dev/null 2>&1; then
  ok "d2 already installed ($(d2 --version 2>/dev/null | head -1))"
else
  info "Installing D2..."
  if command -v brew >/dev/null 2>&1; then
    brew install d2
  else
    # Official install script (Linux/macOS). Installs to /usr/local/bin or ~/.local.
    curl -fsSL https://d2lang.com/install.sh | sh -s --
  fi
  if command -v d2 >/dev/null 2>&1; then
    ok "d2 installed ($(d2 --version 2>/dev/null | head -1))"
  else
    warn "d2 not on PATH yet — you may need to open a new shell or add its bin dir."
  fi
fi

# --- Chrome/Chromium (optional, for PNG previews) ---------------------------
find_chrome() {
  for c in \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium" \
    "$(command -v google-chrome 2>/dev/null || true)" \
    "$(command -v chromium 2>/dev/null || true)" \
    "$(command -v chromium-browser 2>/dev/null || true)"; do
    [ -n "$c" ] && [ -x "$c" ] && { echo "$c"; return 0; }
  done
  return 1
}

if CHROME="$(find_chrome)"; then
  ok "Found Chrome/Chromium for PNG previews: $CHROME"
else
  warn "No Chrome/Chromium found. SVG rendering still works; PNG previews will be skipped."
  warn "Install Google Chrome or Chromium if you want rasterized slide QA screenshots."
fi

echo
ok "Tool check complete."
