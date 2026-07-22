# dev-skills-kit

My portable Claude Code / Copilot CLI **skill, agent, and rule bundle**. Clone this on
any new machine, run `./install.sh`, and you get the same skill set I use in my
`experiments` folder — agentic engineering, TDD/debugging discipline, RAG/eval patterns,
frontend/backend patterns, and presentation generation.

> **Private repo.** Contains only open-source skill collections + my own generic doctrine.
> Employer-confidential/internal skills are intentionally **excluded**.

---

## Quick start on a new machine

```bash
git clone git@github.com:RajuRoopani/dev-skills-kit.git
cd dev-skills-kit
./install.sh
```

Then restart Claude Code / Copilot CLI. That's it — skills, agents, and rules are now in
`~/.claude` (and `~/.copilot` if present).

To install somewhere else:

```bash
CLAUDE_DIR=~/somewhere/.claude ./install.sh
```

---

## What's inside

| Path | Source | Contents |
|------|--------|----------|
| `plugins/everything-claude-code/` | [affaan-m/everything-claude-code](https://github.com/affaan-m/everything-claude-code) | ~65 skills, 16 agents, rules, commands, hooks, MCP configs |
| `plugins/superpowers/` | [obra/superpowers](https://github.com/obra/superpowers) | 14 core skills: TDD, systematic-debugging, brainstorming, verification, git worktrees |
| `skills/pptx/` | [anthropics/skills](https://github.com/anthropics/skills) | **Presentation skill** — build/edit real PowerPoint `.pptx` decks |
| `skills/rich-html-reports/` | mine | Rich standalone HTML reports (ADRs, RCAs, dashboards) |
| `skills/system-design-diagrams/` | mine | Polished Visio/PowerPoint-style **block diagrams** via D2 (pastel blue/green groups, cylinder stores, light+dark, deck-inlining) |
| `skills/technical-slide-decks/` | mine | Single-file **HTML slide decks** (keyboard-nav, no build) in three themes: `signature` (GitHub-dark/green), `clawpilot` (warm light↔dark toggle, crimson) and `green` (warm light↔dark toggle, green accent) |
| `doctrine/hoai/` | mine | Interview/build doctrine: 22 skills, 13 agents, rules, `interview-kit/`, `PLAYBOOK.md` |

Heavy/generated content (`.git`, `node_modules`, `assets`, `docs`, `tests`) was stripped
from the vendored plugins to keep this repo ~5 MB.

---

## What `install.sh` does

- Copies every skill directory into `~/.claude/skills/` (and `~/.copilot/skills/`).
- Copies agents into `~/.claude/agents/`, rules into `~/.claude/rules/`, commands into `~/.claude/commands/`.
- **Backs up** any existing `skills/` / `agents/` dir to `*.bak.<timestamp>` before merging.
- Never clobbers your `CLAUDE.md`; drops the HOAI doctrine as `CLAUDE.hoai-doctrine.md` for you to review/merge.

Optional extras (hooks, MCP servers) live in each plugin's own installer:
`plugins/everything-claude-code/install.sh` and the superpowers README.

---

## Presentation skill (added per request)

`skills/pptx/` is Anthropic's official open-source presentation skill. Once installed,
ask Claude/Copilot to *"create a slide deck"* / *"edit this .pptx"* and it will drive the
bundled Python `python-pptx` scripts to produce real, editable PowerPoint files.

For HTML/pitch-style decks, `everything-claude-code`'s `frontend-slides` and
`investor-materials` skills are also included.

---

## Updating a vendored plugin

```bash
# example: refresh everything-claude-code from upstream
tmp=$(mktemp -d)
git clone --depth 1 https://github.com/affaan-m/everything-claude-code "$tmp/ecc"
rsync -a --delete \
  --exclude '.git' --exclude 'node_modules' --exclude 'assets' \
  --exclude 'docs' --exclude 'tests' --exclude 'examples' \
  "$tmp/ecc/" plugins/everything-claude-code/
rm -rf "$tmp"
git add -A && git commit -m "chore: refresh everything-claude-code"
```

## Credits & licenses

Vendored collections retain their upstream `LICENSE` files. See `NOTICE.md`.
Thanks to Affaan M (everything-claude-code), Jesse Vincent / obra (superpowers),
and Anthropic (skills).
