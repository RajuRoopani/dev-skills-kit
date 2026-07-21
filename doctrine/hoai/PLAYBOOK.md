# First 15 Minutes on an Unknown Codebase (Interview Playbook)

The interview judges *how you direct AI*, decompose ambiguity, make architectural calls,
and critically evaluate output. Working software is the floor, not the ceiling.

## 0. Before touching code — frame the problem (2 min)
- Restate the task in one sentence. Write it down.
- List what's ambiguous. Decide: which ambiguities are *design-changing* (ask the
  interviewer) vs. *safe defaults* (state your assumption and proceed)?
- Ask sharp scoping questions out loud — this itself is a strong signal:
  - What does "done" look like? Is there a definition of success / acceptance?
  - Any constraints (perf, scale, backwards-compat, no new deps)?
  - Is there existing test infra I should extend?

## 1. Recon (5 min) — understand before editing
```bash
~/interview-kit/bootstrap.sh          # stack, build/test/lint, entry points, CLAUDE.md
git log --oneline -20                  # recent direction
git ls-files | sed 's#/.*##' | sort -u # top-level structure
```
- Direct Claude: **"Use the repo-wiki skill to map this repo"** or ask for a 10-line
  architecture summary + the main entry flow. Verify its summary against real files.
- Smoke-run it: confirm the app builds/starts. (Skip a full test-suite baseline unless quick.)

## 2. Plan (2 min) — architecture before typing
- Identify the **smallest end-to-end slice** that proves the design works. Build that first.
- Name the approach and the top 1–2 risks. Use the `architect`/`planner` agent only if the
  design is genuinely non-trivial — don't ceremony-plan a small task.
- Make trade-offs explicit: simplicity vs. flexibility, reuse vs. build, where to put the seam.

## 3. Implement (bulk) — direct AI precisely
- Give the AI *contracts*, not vibes: input/output types, edge cases, the file to touch.
- ⏱️ MVP mode: ship the happy path end-to-end FIRST. Reserve TDD for tricky pure logic only.
- Keep diffs small and reviewable. Match the repo's existing conventions.
- Reuse first: `gh search code`, package registries, prior art — don't hand-roll solved problems.

## 4. Verify (continuous) — never trust, always check
- Run the EXECUTABLE and exercise real behavior after each change. Add 1-3 smoke tests on
  core logic only; skip integration/E2E unless the task is an integration.
- Treat generated code as a draft under suspicion. Hunt for:
  invented APIs, swallowed errors, assertion-free tests, happy-path-only logic, hardcoded values.
- Use `code-reviewer`, then `security-reviewer` before any commit.
- Say what you verified and how — not just what you changed.

## 5. Narrate your reasoning
Throughout, think out loud: why this design, why you distrust that AI output, what you'd do
with more time. The interviewer is buying your judgment, not your typing speed.

## Anti-patterns to avoid (they read as weak signal)
- Editing files before reading them.
- Accepting AI output without running it.
- Big-bang changes with no incremental verification.
- Gold-plating before the core slice works.
- Silent assumptions on design-changing ambiguity.

## Quick agent map (already installed)
| Need | Agent / skill |
|------|---------------|
| Map an unfamiliar repo | `repo-wiki` skill |
| Design a complex feature | `architect`, `planner` |
| New feature / bug fix | `tdd-guide` |
| Review my diff | `code-reviewer` |
| Pre-commit safety | `security-reviewer` |
| Build broke | `build-error-resolver` |
| Dead code / cleanup | `refactor-cleaner` |
