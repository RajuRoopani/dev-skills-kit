# HOAI — Interview Operating Doctrine

> Self-contained bundle to crack an AI-augmented coding interview.
> Drop this folder next to (or into) the interview repo. The interview judges
> **how you work with AI**: decomposition, architecture, direction, and critical
> evaluation of AI output. Working software is the floor, not the ceiling.

## Prime Directive
Deliver **working, verified software** while making your reasoning visible. The *how*
outscores the *what*. Direct AI precisely; treat its output as a draft under suspicion.

## ⏱️ 90-Minute MVP Mode (OVERRIDES the standing testing rules)
Time is the binding constraint. A **running, demoable executable** beats a well-tested
half-feature. This policy supersedes any 80%-coverage / full-TDD / integration+E2E rule
in `rules/common/testing.md` for the duration of this session.
- **Ship the happy path end-to-end first.** Get something you can run and demo, then harden.
- **Tests: minimal and high-value only.** 1–3 smoke/unit tests on the *core logic or
  trickiest function* — not every module. Skip integration and E2E entirely unless the task
  *is* an integration.
- **No TDD ceremony** unless a piece is genuinely test-first-friendly (pure logic, tricky
  algorithm). Otherwise write code, then a quick assertion that it works.
- **Verification replaces coverage:** prove it works by *running the executable*, not by
  chasing a coverage number.
- **Time budget:** ~10 recon · ~10 plan · ~55 build the working slice · ~10 harden/verify ·
  ~5 demo polish. Cut tests before you cut a working feature.

## The Loop (run this on every task)
1. **Frame** — Restate the goal in one sentence. Separate *what* (requirements) from
   *how* (implementation). List ambiguities; ask the interviewer about *design-changing*
   ones, state assumptions for the rest. → skill: `brainstorming`
2. **Recon** — Understand before editing. Run `interview-kit/bootstrap.sh`, skim the
   README, do a quick smoke-run to confirm the app starts. → skill: `repo-wiki`, `search-first`
3. **Plan** — Pick the smallest end-to-end slice that proves the design. Name the approach
   + top risks. → skill: `writing-plans`; agent: `planner`, `architect`
4. **Implement** — Build the happy path end-to-end fast; small, focused diffs matching repo
   conventions. Give AI contracts, not vibes. Reserve TDD for genuinely tricky pure logic.
   → agent: `tdd-guide` (only for tricky logic)
5. **Verify** — Run the **executable** and exercise real behavior after each meaningful
   change. Add 1–3 targeted smoke/unit tests on core logic only. DONE = it runs and does the
   thing, observed not assumed. → skill: `verification-before-completion`, `verification-loop`
6. **Review** — Quick self-review of the diff for correctness and obvious security issues.
   Reserve full `code-reviewer`/`security-reviewer` passes for if time remains.

## Critically Evaluating AI Output
Treat generated code as suspect until proven. Verify claims against reality — run it, read
the error, check the file. Hunt for: invented APIs/flags, swallowed errors, assertion-free
tests, happy-path-only logic, hardcoded values, "it should work" hand-waving. When stuck,
change approach; don't repeat a failing one. State uncertainty plainly.
→ skill: `systematic-debugging`

## Decompose Ambiguity
Nail *what* before *how*. Build the thinnest end-to-end slice first, then expand. Make
trade-offs explicit (simplicity vs. flexibility, reuse vs. build) and say why.

## Reuse First
`gh search code/repos`, package registries, prior art before net-new code. → skill: `search-first`

## Narrate Judgment
Think out loud: why this design, why you distrust that output, what you'd do with more time.
The interviewer is buying your judgment, not your typing speed.

---
## What's in this bundle
| Path | Purpose |
|------|---------|
| `PLAYBOOK.md` | First-15-minutes loop, quick-reference |
| `interview-kit/bootstrap.sh` | Recon a fresh repo + generate its CLAUDE.md |
| `interview-kit/mcp-external.json` | Lean MCP profile for external code |
| `agents/` | planner, architect, tdd-guide, code-reviewer, security-reviewer, build-error-resolver, refactor-cleaner, e2e-runner, + language reviewers |
| `skills/` | Process discipline (brainstorming, writing/executing-plans, TDD, systematic-debugging, verification) + engineering (search-first, api-design, coding-standards, security-review) + repo-wiki onboarding |
| `rules/common/` | Standing coding/testing/security/git rules |
| `install.sh` | Wire agents/skills/rules into `~/.claude` on an interview machine |

## Fast start (in the interview)
```bash
cd <interview-repo>
/path/to/HOAI/interview-kit/bootstrap.sh    # recon + repo CLAUDE.md
# then work the Loop above; read PLAYBOOK.md if you need the checklist
```
