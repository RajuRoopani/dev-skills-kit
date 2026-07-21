#!/usr/bin/env bash
# bootstrap.sh — Run this the instant you clone the interview repo.
#
# It performs READ-ONLY recon by default: detects the stack, package manager,
# build/test/lint/run commands, entry points, and git state, then writes a
# repo-specific CLAUDE.md so Claude Code starts with real context.
#
# Usage:
#   ./bootstrap.sh [path]           # recon + write CLAUDE.md (default: cwd)
#   ./bootstrap.sh --install [path] # also install dependencies
#   ./bootstrap.sh --no-write [path]# recon only, don't write CLAUDE.md
#
# Safe to re-run. Never overwrites an existing CLAUDE.md without backing it up.
set -euo pipefail

INSTALL=0
WRITE=1
ROOT=""
for arg in "$@"; do
  case "$arg" in
    --install)  INSTALL=1 ;;
    --no-write) WRITE=0 ;;
    -h|--help)  grep '^#' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *)          ROOT="$arg" ;;
  esac
done
ROOT="${ROOT:-$(pwd)}"
cd "$ROOT"

bold() { printf '\033[1m%s\033[0m\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }
exists() { [ -e "$1" ]; }

LANGS=(); PM=""; BUILD=""; TEST=""; LINT=""; RUN=""; ENTRY=""; FRAMEWORK=""

# ---- Node / JS / TS ----
if exists package.json; then
  LANGS+=("JavaScript/TypeScript")
  exists tsconfig.json && LANGS+=("TypeScript")
  if   exists pnpm-lock.yaml; then PM="pnpm"
  elif exists yarn.lock;      then PM="yarn"
  elif exists bun.lockb;      then PM="bun"
  else PM="npm"; fi
  # pull scripts from package.json without needing jq
  scripts=$(node -e 'try{const s=require("./package.json").scripts||{};for(const k of Object.keys(s))console.log(k)}catch(e){}' 2>/dev/null || true)
  pick() { echo "$scripts" | grep -qx "$1" && echo "$PM run $1"; }
  BUILD=$(pick build || true)
  TEST=$(pick test || true)
  LINT=$(pick lint || true)
  RUN=$(pick dev || pick start || true)
  for f in package.json; do grep -q '"react"' "$f" 2>/dev/null && FRAMEWORK="React"; \
    grep -q '"next"' "$f" 2>/dev/null && FRAMEWORK="Next.js"; \
    grep -q '"express"' "$f" 2>/dev/null && FRAMEWORK="${FRAMEWORK:+$FRAMEWORK+}Express"; \
    grep -q '"vitest"' "$f" 2>/dev/null && TEST="${TEST:-$PM run test}"; done
fi

# ---- Python ----
if exists pyproject.toml || exists requirements.txt || exists setup.py; then
  LANGS+=("Python")
  PM="${PM:-pip}"
  exists pyproject.toml && grep -q "\[tool.poetry\]" pyproject.toml 2>/dev/null && PM="poetry"
  exists uv.lock && PM="uv"
  [ -z "$TEST" ] && { have pytest || grep -qi pytest pyproject.toml requirements.txt 2>/dev/null; } && TEST="pytest"
  grep -qi "ruff" pyproject.toml requirements.txt 2>/dev/null && LINT="${LINT:-ruff check .}"
  grep -qi "fastapi" pyproject.toml requirements.txt 2>/dev/null && FRAMEWORK="${FRAMEWORK:-FastAPI}"
  grep -qi "django" pyproject.toml requirements.txt 2>/dev/null && FRAMEWORK="${FRAMEWORK:-Django}"
  for c in main.py app.py src/main.py; do exists "$c" && ENTRY="$c" && break; done
fi

# ---- Go ----
if exists go.mod; then
  LANGS+=("Go")
  BUILD="${BUILD:-go build ./...}"; TEST="${TEST:-go test ./...}"; LINT="${LINT:-go vet ./...}"
  for c in main.go cmd/*/main.go; do exists "$c" && ENTRY="$c" && RUN="${RUN:-go run $c}" && break; done
fi

# ---- Rust ----
if exists Cargo.toml; then
  LANGS+=("Rust")
  BUILD="cargo build"; TEST="cargo test"; LINT="cargo clippy"; RUN="cargo run"
fi

# ---- JVM ----
if exists pom.xml; then LANGS+=("Java/Maven"); BUILD="mvn -q compile"; TEST="mvn -q test"; fi
if exists build.gradle || exists build.gradle.kts; then LANGS+=("JVM/Gradle"); BUILD="./gradlew build"; TEST="./gradlew test"; fi

# ---- .NET (incl. new .slnx/.slnf solution formats) ----
if ls ./*.sln ./*.slnx ./*.slnf ./*.csproj >/dev/null 2>&1 \
   || exists global.json || exists Directory.Build.props; then
  LANGS+=(".NET"); BUILD="dotnet build"; TEST="dotnet test"; RUN="dotnet run"
fi

# ---- Containers / CI ----
CONTAINER=""; exists Dockerfile && CONTAINER="Dockerfile"; exists docker-compose.yml && CONTAINER="${CONTAINER:+$CONTAINER, }docker-compose.yml"
CI=""; exists .github/workflows && CI=".github/workflows"; exists .gitlab-ci.yml && CI="${CI:+$CI, }.gitlab-ci.yml"
README=""; for r in README.md README.rst README.txt; do exists "$r" && README="$r" && break; done

# ---- Git ----
BRANCH=""; COMMIT=""
if have git && git rev-parse --git-dir >/dev/null 2>&1; then
  BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || true)
  COMMIT=$(git log -1 --oneline 2>/dev/null || true)
fi

LANGS_STR=$(printf '%s, ' "${LANGS[@]:-unknown}"); LANGS_STR="${LANGS_STR%, }"

# ---- Monorepo fallback: if top-level is empty, locate manifests in subdirs ----
SUBMODS=""
if [ "${#LANGS[@]}" -eq 0 ]; then
  SUBMODS=$(find . -maxdepth 3 \
    \( -name package.json -o -name "*.csproj" -o -name go.mod -o -name pyproject.toml \
       -o -name pom.xml -o -name build.gradle -o -name Cargo.toml \) \
    -not -path '*/node_modules/*' 2>/dev/null | sed 's#^\./##' | head -20 || true)
fi

# ---- Report ----
bold "== Repo recon: $ROOT =="
echo "Languages : ${LANGS_STR:-unknown}"
echo "Framework : ${FRAMEWORK:-n/a}"
echo "Pkg mgr   : ${PM:-n/a}"
echo "Build     : ${BUILD:-'? (inspect scripts / README)'}"
echo "Test      : ${TEST:-'? (inspect scripts / README)'}"
echo "Lint      : ${LINT:-'? '}"
echo "Run       : ${RUN:-'? '}"
echo "Entry     : ${ENTRY:-n/a}"
echo "Container : ${CONTAINER:-none}"
echo "CI        : ${CI:-none}"
echo "README    : ${README:-none}"
echo "Git       : ${BRANCH:-n/a} | ${COMMIT:-n/a}"
if [ -n "$SUBMODS" ]; then
  echo
  bold "No top-level project — looks like a monorepo. Manifests found in subdirs:"
  echo "$SUBMODS" | sed 's/^/  - /'
  echo "  -> cd into the relevant subproject and re-run bootstrap.sh there."
fi
echo

if [ "$INSTALL" -eq 1 ]; then
  bold "== Installing dependencies =="
  case "$PM" in
    npm)    npm install ;;
    pnpm)   pnpm install ;;
    yarn)   yarn ;;
    bun)    bun install ;;
    pip)    [ -f requirements.txt ] && pip install -r requirements.txt || pip install -e . ;;
    poetry) poetry install ;;
    uv)     uv sync ;;
  esac
  [ -f go.mod ] && go mod download || true
  [ -f Cargo.toml ] && cargo fetch || true
fi

if [ "$WRITE" -eq 1 ]; then
  [ -f CLAUDE.md ] && cp CLAUDE.md "CLAUDE.md.bak.$(date +%s)" && echo "Backed up existing CLAUDE.md"
  cat > CLAUDE.md <<EOF
# Project Context (auto-generated by bootstrap.sh — refine as I learn the codebase)

## Stack
- Languages: ${LANGS_STR:-unknown}
- Framework: ${FRAMEWORK:-n/a}
- Package manager: ${PM:-n/a}

## Commands (verify these actually work before relying on them)
- Build: ${BUILD:-TODO: find in $README / scripts}
- Test:  ${TEST:-TODO: find in $README / scripts}
- Lint:  ${LINT:-TODO}
- Run:   ${RUN:-TODO}
- Entry point: ${ENTRY:-TODO}

## Layout signals
- Container: ${CONTAINER:-none}
- CI: ${CI:-none}
- Docs: ${README:-none}

## Working agreement for this repo
- Recon before editing. Use the repo-wiki skill if the structure is unclear.
- MVP MODE (time-boxed): ship the happy path end-to-end first; harden later.
- Tests: 1-3 smoke/unit tests on core logic only. Skip integration/E2E unless required.
- A change is DONE only after the EXECUTABLE runs and does the thing (observed, not assumed).
- Keep changes small and focused; match existing conventions in this repo.
- Verify AI output against reality (run it) before trusting it.

## Open questions to resolve early
- [ ] Confirm the exact build/test/run commands (from $README or maintainers).
- [ ] Identify the core domain model and main entry flow.
- [ ] Note any external services / env vars required to run.
EOF
  bold "Wrote CLAUDE.md"
fi

echo
bold "Next: skim ${README:-the source}, run the test command to confirm a green baseline, then start the operating loop."
