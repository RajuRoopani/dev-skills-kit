# HOAI — Interview-Cracking Bundle

Self-contained, portable AI-augmented setup for a coding interview where a fresh repo
is handed over at session start. Everything needed to demonstrate strong AI collaboration
lives here — no dependence on globally-installed plugins.

## Contents
```
HOAI/
├── CLAUDE.md              # Interview operating doctrine (the core signal)
├── PLAYBOOK.md            # First-15-minutes loop, quick reference
├── install.sh            # Wire agents/skills/rules into ~/.claude on any machine
├── interview-kit/
│   ├── bootstrap.sh       # Recon a fresh repo + generate its CLAUDE.md
│   ├── PLAYBOOK.md        # (same playbook, kit-local copy)
│   ├── CLAUDE.template.md # Manual project-context template
│   ├── mcp-external.json  # Lean external-repo MCP profile
│   └── README.md
├── agents/                # 13 curated agents (planning, TDD, review, build-fix)
├── skills/                # 21 process + engineering skills
└── rules/common/          # Standing coding/testing/security/git rules
```

## Use it in the interview
```bash
# Option 1 — drop the doctrine straight into their repo
cp HOAI/CLAUDE.md <interview-repo>/CLAUDE.md
cd <interview-repo> && ../HOAI/interview-kit/bootstrap.sh --no-write .

# Option 2 — install the agents/skills globally, then work
HOAI/install.sh            # or: HOAI/install.sh --link
cd <interview-repo> && /path/to/HOAI/interview-kit/bootstrap.sh
claude
```

Then follow the Loop in `CLAUDE.md` / `PLAYBOOK.md`.

## Curated agents (`agents/`)
planner, architect, tdd-guide, code-reviewer, security-reviewer, build-error-resolver,
refactor-cleaner, doc-updater, e2e-runner, python-reviewer, go-reviewer, go-build-resolver,
database-reviewer.

## Curated skills (`skills/`)
- **Process (the interview signal):** brainstorming, writing-plans, executing-plans,
  test-driven-development, systematic-debugging, verification-before-completion,
  requesting-code-review, receiving-code-review, subagent-driven-development,
  dispatching-parallel-agents.
- **Engineering:** ai-first-engineering, agentic-engineering, search-first,
  verification-loop, tdd-workflow, api-design, coding-standards, backend-patterns,
  frontend-patterns, security-review.
- **Onboarding:** repo-wiki (map an unfamiliar repo fast).

## Notes
- These are **copies** — your global `~/.claude` setup is untouched and still works.
- `install.sh --link` symlinks instead, so edits made here propagate to `~/.claude`.
- On an external/public repo, run Claude with the lean MCP profile:
  `claude --strict-mcp-config --mcp-config HOAI/interview-kit/mcp-external.json`
