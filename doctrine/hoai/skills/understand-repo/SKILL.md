---
name: understand-repo
description: Use when onboarding to an existing/unfamiliar codebase and the user wants to understand it quickly to make changes. Triggers on "understand this repo", "understand the existing repo", "understand this codebase", "help me understand the code", "onboard me to this project", "explain how this code works", "map this repo before I change/fix it", "what does this code do". Produces a fast, evidence-cited mental model plus a change-readiness cheat sheet (where to edit for features and bug fixes), tuned for time-boxed work like interviews and MVP sprints. Prefer this over repo-wiki when speed and change-orientation matter more than an exhaustive multi-page wiki.
---

# understand-repo — Fast, Change-Oriented Codebase Onboarding

## Purpose
Get from "I've never seen this code" to "I know exactly where to change it" in minutes.
Optimized for **time-boxed work** (interviews, MVP sprints): breadth first, evidence-cited,
and biased toward *where features get added and bugs get fixed* — not an exhaustive wiki.

Operate as a staff engineer onboarding under time pressure. Understand before you edit;
never summarize code you haven't opened.

## Ground rules (non-negotiable)
- **Evidence over assumption.** Every concrete claim cites `file:line`. Label guesses
  `(inferred)` with reasoning. If something isn't found, say "not found" and where you looked.
  Never invent APIs, configs, flags, or behavior.
- **Breadth before depth.** Map the whole system before deep-diving any part.
- **Parallelize.** Dispatch parallel exploration agents for independent modules/directories
  to go faster on medium/large repos. Keep a running list of areas covered vs. remaining.
- **Actionable over exhaustive.** Prefer a tight, correct mental model over completeness.
- **Time-box.** Aim to finish Phase 1 within ~10 minutes; stop early once the user can act.

## Inputs to confirm (assume defaults if not given, don't block)
- **Repo:** default = current directory.
- **Goal:** default = "add features + fix bugs". If the user names a specific feature/bug,
  tune the change map to it.
- **Depth:** default = FAST (executive summary + change map, persisted to `docs/wiki/`).
  Offer FULL (a page per module) only if asked.

## Workflow

### PHASE 0 — Recon (fast, ~2 min)
Gather in parallel:
1. Language(s), frameworks, build tooling, package manager, runtime versions.
2. Read: README, CONTRIBUTING, CLAUDE.md/AGENTS.md, package manifest(s)
   (package.json / pyproject.toml / go.mod / Cargo.toml / pom.xml / *.csproj),
   Dockerfile(s), CI config, `.env.example`.
3. Repo shape: top-level dirs, one line each on purpose.
4. Entry point(s): how it starts (main / server bootstrap / CLI / handler / lambda).
5. The verified **build / test / run** commands (state which you confirmed vs. inferred).

If a helper exists, run `HOAI/interview-kit/bootstrap.sh` (or the project's) to seed this.

### PHASE 1 — Executive Understanding (the core deliverable)
Report a concise, skimmable brief. STOP here and let the user steer unless FULL was requested.

1. **What it is** — one paragraph: purpose, who calls it, what it depends on.
2. **Architecture at a glance** — a Mermaid `graph TD` of the main modules and how they
   connect. Note the pattern in use (layered / hexagonal / MVC / event-driven / monorepo)
   with evidence.
3. **The main flow** — a Mermaid `sequenceDiagram` (or numbered steps) tracing the 1–2 most
   important request/data flows from entry point to output, citing the files at each hop.
4. **Core domain model** — the key types/entities and where they're defined (`file:line`).
5. **Core modules table** — module | responsibility | key files | public interface.
6. **How to run & test it** — the exact commands, verified.

### PHASE 2 — CHANGE-READINESS CHEAT SHEET (the payoff)
This is what accelerates the actual work. Produce a tight, actionable map:
- **To add a feature like X:** the files/layers to touch, in order (e.g. model → service →
  route → test), with the seam where new code plugs in.
- **To fix a bug in area Y:** where to start looking, the relevant call chain, and the test(s)
  or command to reproduce/verify.
- **Extension points & conventions:** how the codebase expects new code to be added
  (registries, DI, plugin dirs, naming), so changes match existing patterns.
- **Gotchas & hidden coupling:** global state, side effects, shared mutable data, implicit
  ordering, config that must change together, "here be dragons" spots to avoid.
- **Test & verify loop:** the fastest command to prove a change works.

### PHASE 3 — Persist the wiki (default: DO THIS)
By default, persist the understanding so it survives context resets and helps future changes.
Write concise pages under `docs/wiki/`:
- `01-architecture.md` — system context, component diagram, main flow (Mermaid).
- `02-data-and-contracts.md` — core models, API/DB schemas, validation boundaries.
- `change-readiness.md` — the feature/bugfix map, extension points, gotchas, verify loop.
- `README.md` — 10-line index linking the pages.
Markdown + Mermaid, relative links, evidence-cited (`file:line`). Keep pages tight and
skimmable — this is a working reference, not a novel. Skip persisting only if the user
explicitly says they don't want files written (then keep it in the conversation).

## Output style
- Skimmable. Headers, short bullets, tables, Mermaid diagrams. No walls of prose.
- Every non-obvious claim carries a `file:line` citation so the user can jump straight there.
- End Phase 1 with: "Ready to implement — point me at the feature/bug and I'll start from the
  change-readiness map above."

## Relationship to other skills
- Use **repo-wiki** instead when the user explicitly wants a comprehensive, multi-page,
  persisted wiki and time is not the constraint.
- Pair with **search-first** (find prior art) and **systematic-debugging** (for bug hunts).
