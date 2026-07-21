# interview-kit

Portable AI-augmented setup for a coding interview where a fresh repo is handed over at
session start. The interviewer is judging *how you work with AI* — decomposition,
architectural judgment, precise direction, and critical evaluation of AI output.

## The moment you get the repo
```bash
git clone <repo> && cd <repo>
~/interview-kit/bootstrap.sh              # recon + generate a repo CLAUDE.md
# optional: ~/interview-kit/bootstrap.sh --install   # also install deps
claude                                     # start; global CLAUDE.md doctrine auto-loads
```
Then follow `PLAYBOOK.md` (first 15 minutes).

## Optional: lean MCP for external code
Avoid loading internal Microsoft MCP servers on a public/interview repo:
```bash
claude --strict-mcp-config --mcp-config ~/interview-kit/mcp-external.json
```
Loads only playwright + context7 (library docs) + fetch. GitHub stays via the `gh` CLI.

## Files
| File | Purpose |
|------|---------|
| `bootstrap.sh` | Detect stack/build/test/lint/run + write repo CLAUDE.md (read-only by default) |
| `PLAYBOOK.md` | First-15-minutes operating loop for an unknown codebase |
| `CLAUDE.template.md` | Manual project-context template |
| `mcp-external.json` | Lean external-repo MCP profile |

## What powers this (already installed)
- Global doctrine: `~/.claude/CLAUDE.md` (imports `~/.claude/rules/common/*`).
- Agents (via everything-claude-code plugin): planner, architect, tdd-guide,
  code-reviewer, security-reviewer, build-error-resolver, e2e-runner, refactor-cleaner.
- Skills: repo-wiki (onboard unknown repos), rich-html-reports, ui-ux-pro-max, superpowers.

## Pre-interview checklist
- [ ] `claude --version` works; `gh auth status` is logged in.
- [ ] `~/.claude/CLAUDE.md` loads (run `claude` and confirm doctrine present via `/memory`).
- [ ] `bootstrap.sh` runs clean on a sample repo.
- [ ] Skim `PLAYBOOK.md` once so the loop is muscle memory.
