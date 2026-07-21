#!/usr/bin/env bash
# install.sh — Wire this HOAI bundle into ~/.claude on an interview machine.
#
# Copies (or symlinks with --link) the bundled agents, skills, and rules into
# ~/.claude so Claude Code picks them up as user-scoped assets. Idempotent.
#
# Usage:
#   ./install.sh          # copy agents/skills/rules into ~/.claude
#   ./install.sh --link   # symlink instead of copy (edits stay in the bundle)
#   ./install.sh --dry    # show what would happen
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="$HOME/.claude"
MODE="copy"; DRY=0
for a in "$@"; do case "$a" in
  --link) MODE="link" ;;
  --dry)  DRY=1 ;;
  -h|--help) grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
esac; done

place() { # $1=src $2=dst
  if [ "$DRY" -eq 1 ]; then echo "[dry] $MODE  $1 -> $2"; return; fi
  mkdir -p "$(dirname "$2")"
  if [ "$MODE" = "link" ]; then ln -sfn "$1" "$2"; else rm -rf "$2"; cp -R "$1" "$2"; fi
}

echo "Installing HOAI bundle into $DEST ($MODE)"

# agents (flat .md files)
mkdir -p "$DEST/agents"
for f in "$HERE"/agents/*.md; do [ -e "$f" ] && place "$f" "$DEST/agents/$(basename "$f")"; done

# skills (directories)
mkdir -p "$DEST/skills"
for d in "$HERE"/skills/*/; do [ -d "$d" ] && place "${d%/}" "$DEST/skills/$(basename "$d")"; done

# rules
place "$HERE/rules/common" "$DEST/rules/common"

echo
echo "Done. Note: agents/skills load automatically. To load the interview doctrine,"
echo "either append HOAI/CLAUDE.md into ~/.claude/CLAUDE.md, or drop HOAI/CLAUDE.md"
echo "into the interview repo root as its project CLAUDE.md."
