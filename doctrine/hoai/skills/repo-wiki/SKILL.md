---
name: repo-wiki
description: Use when onboarding to an unfamiliar code repository and you want to produce a comprehensive, evidence-cited code wiki (architecture map, per-module breakdown, data/contracts, cross-cutting concerns, onboarding index, and a change-readiness report) under docs/wiki/. The wiki is purpose-built to enable confident new tech designs, bug fixes, and feature enhancements without re-reading the whole codebase. Trigger on requests like "understand this repo", "create a wiki of the codebase", "document this code for a tech design", or "map this repo before I add a feature".
---

# Repo Wiki — Reverse-Engineer a Codebase into a Living Wiki

## Overview

Produce a comprehensive **code wiki** under `docs/wiki/` that lets a new engineer (and
future-you) make confident tech-design decisions, bug fixes, and feature enhancements
WITHOUT re-reading the whole codebase each time.

Operate as a staff-level engineer onboarding to an unfamiliar codebase. Work in **phases**:
first *understand* the code, then *build the wiki*, then *set up* the human for design and changes.

## When to Use

- "Help me understand this new repo / codebase."
- "Create a wiki / full code breakdown of this project."
- "Document this code so I can design a new feature / module."
- "Map this repo before I fix bugs / add an enhancement."

## Ground Rules (non-negotiable)

- **Evidence over assumption.** Every claim cites `file:line`. Inferences are labeled
  `(inferred)` with reasoning. Never invent APIs, configs, or behavior — if not found,
  say "not found" and where you looked.
- **Read before you write.** Never summarize a module you haven't opened.
- **Breadth first, then depth.** Map the whole system before deep-diving any part.
- **Many small files > few giant ones.** One focused Markdown page per concern/module.
- **Checkpoint and let the human steer** after each phase.
- Use **parallel exploration agents** (Explore / general-purpose) for independent modules
  to go faster on large repos. Maintain a running TODO of modules covered vs remaining.
- Diagrams in **Mermaid**. All output as Markdown with relative links between pages.

## Inputs to confirm before starting

- **Repo**: path or URL.
- **Goal**: what the wiki enables next — new tech design, bug fixes, feature enhancements,
  or all three (default: all three, full depth). This tunes Phase 6.

## Workflow

### PHASE 0 — Recon (report before continuing)
1. Detect language(s), frameworks, build tooling, package manager, runtime versions.
2. Read: README, CONTRIBUTING, CLAUDE.md/AGENTS.md, package manifests (package.json /
   pyproject.toml / go.mod / Cargo.toml / pom.xml), Dockerfiles, CI configs, .env.example.
3. Repo "shape": top-level directories + one line each on purpose.
4. Identify entry point(s): how the app starts (main, server bootstrap, CLI, lambda).
5. **STOP and report** a 10-line executive summary + planned exploration order.

### PHASE 1 — Architecture Map → `docs/wiki/01-architecture.md`
- System context: what it is, who calls it, what it calls (deps, DBs, queues, 3rd-party APIs).
- Component diagram (Mermaid `graph TD`) of modules and relationships.
- Request/data flow (Mermaid `sequenceDiagram`) for the 2-3 most important flows.
- Architectural patterns in use (layered / hexagonal / event-driven / monorepo) with evidence.
- Tech stack table: layer | technology | version | where configured.

### PHASE 2 — Module Breakdown → `docs/wiki/modules/<name>.md` (one per module)
For each significant module/package/directory:
- **Purpose** (1-2 sentences)
- **Public surface**: exported functions/classes/endpoints — signature + behavior (cite file:line)
- **Key internal logic**: non-obvious algorithms/business rules in plain English
- **Dependencies**: imports (internal + external) and who depends on it
- **Data shapes**: important types/models/schemas it owns
- **Side effects**: DB writes, network calls, file/IO, global state, env vars read
- **Risks/smells**: tight coupling, missing tests, TODOs, dead code, security-sensitive spots

### PHASE 3 — Data & Contracts → `docs/wiki/02-data-and-contracts.md`
- Data model / ER diagram (Mermaid `erDiagram`) from schema/migrations/ORM models.
- All API endpoints (REST/GraphQL/RPC): method, path, auth, request/response shape, handler location.
- External integrations: each 3rd-party service, purpose, where keys/config live.
- Config & env vars: full table — var, default, where consumed, required?

### PHASE 4 — Cross-Cutting Concerns → `docs/wiki/03-cross-cutting.md`
- AuthN/AuthZ, error handling, logging/observability, caching, background jobs, feature flags,
  validation, transactions/concurrency, retries/timeouts.
- Testing: frameworks, how to run, coverage signal, well-tested vs not.
- Build & deploy: build, run locally, env setup, CI/CD pipeline, deploy targets.

### PHASE 5 — Onboarding & Index → `docs/wiki/README.md` (wiki home)
- Table of contents linking all pages.
- "Start here" 15-minute reading path for a new engineer.
- Glossary of domain terms used in the code.
- **"How do I…?" cookbook**: common change recipes (add an endpoint, add a DB field,
  add a config flag) — exact files to touch, in order.

### PHASE 6 — Change-Readiness Report → `docs/wiki/04-change-readiness.md`
Tuned to the stated goal (default: all three — design, fixes, enhancements):
- Relevant modules/files for the goal and why.
- Extension points: where new code hooks in, following existing patterns.
- Constraints & landmines: what breaks if touched carelessly.
- Open questions for the human before design starts.
- Candidate approaches enumerated with tradeoffs (enumerate, don't decide).

## Large-Repo Strategy

If the repo is large: cover ALL public surface, deep-dive the highest-traffic / most-complex
modules, and **explicitly flag what was skipped**. Dispatch independent module reads to
parallel sub-agents and aggregate their structured findings into the per-module pages.

## Completion

Report the wiki tree, what was covered vs skipped, and the top open questions from Phase 6
so the human can move straight into tech design or implementation.
