#!/usr/bin/env bash
#
# dev-skills-kit installer
# Wires all bundled Claude skills, agents, and rules into ~/.claude (and ~/.copilot)
# so a fresh machine gets the same skill set as the experiments folder.
#
# Usage:
#   ./install.sh                 # install into ~/.claude and ~/.copilot
#   TARGET=~/.claude ./install.sh  # override target root
#
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_DIR:-$HOME/.claude}"
COPILOT_DIR="${COPILOT_DIR:-$HOME/.copilot}"
STAMP="$(date +%Y%m%d-%H%M%S)"

info()  { printf '\033[0;36m[*]\033[0m %s\n' "$1"; }
ok()    { printf '\033[0;32m[✓]\033[0m %s\n' "$1"; }
warn()  { printf '\033[0;33m[!]\033[0m %s\n' "$1"; }

backup_dir() {
  local d="$1"
  if [ -d "$d" ] && [ -n "$(ls -A "$d" 2>/dev/null || true)" ]; then
    cp -R "$d" "${d}.bak.${STAMP}"
    warn "backed up existing $d -> ${d}.bak.${STAMP}"
  fi
}

# copy every immediate subdir of $1 into $2 (merge, don't clobber the whole dir)
merge_subdirs() {
  local src="$1" dst="$2"
  [ -d "$src" ] || return 0
  mkdir -p "$dst"
  find "$src" -mindepth 1 -maxdepth 1 -type d -print0 | while IFS= read -r -d '' item; do
    cp -R "$item" "$dst/"
  done
}

# copy loose files (e.g. *.md agents) into $2
merge_files() {
  local src="$1" dst="$2"
  [ -d "$src" ] || return 0
  mkdir -p "$dst"
  find "$src" -mindepth 1 -maxdepth 1 -type f -print0 | while IFS= read -r -d '' item; do
    cp "$item" "$dst/"
  done
}

install_skills_into() {
  local root="$1"
  local skills_dst="$root/skills"
  info "Installing skills into $skills_dst"
  backup_dir "$skills_dst"
  mkdir -p "$skills_dst"
  merge_subdirs "$REPO_DIR/skills"                                "$skills_dst"   # pptx, rich-html-reports
  merge_subdirs "$REPO_DIR/plugins/everything-claude-code/skills" "$skills_dst"
  merge_subdirs "$REPO_DIR/plugins/superpowers/skills"            "$skills_dst"
  merge_subdirs "$REPO_DIR/doctrine/hoai/skills"                  "$skills_dst"
  ok "skills installed ($(find "$skills_dst" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ') total)"
}

main() {
  info "dev-skills-kit -> $CLAUDE_DIR"
  mkdir -p "$CLAUDE_DIR"

  # Skills (Claude)
  install_skills_into "$CLAUDE_DIR"

  # Agents
  info "Installing agents"
  backup_dir "$CLAUDE_DIR/agents"
  merge_files "$REPO_DIR/plugins/everything-claude-code/agents" "$CLAUDE_DIR/agents"
  merge_files "$REPO_DIR/doctrine/hoai/agents"                  "$CLAUDE_DIR/agents"
  ok "agents installed"

  # Rules
  info "Installing rules"
  merge_subdirs "$REPO_DIR/plugins/everything-claude-code/rules" "$CLAUDE_DIR/rules"
  merge_subdirs "$REPO_DIR/doctrine/hoai/rules"                  "$CLAUDE_DIR/rules"
  merge_files   "$REPO_DIR/plugins/everything-claude-code/rules" "$CLAUDE_DIR/rules"
  ok "rules installed"

  # Commands (if present)
  merge_files "$REPO_DIR/plugins/everything-claude-code/commands" "$CLAUDE_DIR/commands" 2>/dev/null || true

  # Copilot CLI: also expose skills there if ~/.copilot exists
  if [ -d "$COPILOT_DIR" ]; then
    install_skills_into "$COPILOT_DIR"
  else
    warn "~/.copilot not found; skipping Copilot CLI skill install"
  fi

  # Doctrine CLAUDE.md — offer as reference, never clobber
  if [ -f "$REPO_DIR/doctrine/hoai/CLAUDE.md" ]; then
    cp "$REPO_DIR/doctrine/hoai/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.hoai-doctrine.md"
    ok "HOAI doctrine copied to $CLAUDE_DIR/CLAUDE.hoai-doctrine.md (review & merge into CLAUDE.md if desired)"
  fi

  echo
  ok "Done. Restart Claude Code / Copilot CLI to pick up the new skills."
  info "Plugin installers (optional, for hooks/MCP): "
  info "  plugins/everything-claude-code/install.sh"
  info "  plugins/superpowers/  (see its README)"
}

main "$@"
