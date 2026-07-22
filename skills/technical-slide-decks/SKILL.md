---
name: technical-slide-decks
description: Use when asked to build, generate, or edit an engineer-facing HTML slide deck / technical explainer / architecture deep-dive presentation as a single self-contained .html file (keyboard-navigable, no build step). Three ready themes — "signature" (GitHub-dark, signature-green, the default/preferred), "clawpilot" (warm light + dark toggle, crimson accent) and "green" (same warm toggle but green accent). Reuse the templates verbatim; do not re-derive the CSS or nav each time.
---

# Technical slide decks (single-file HTML)

## Overview

Generates **self-contained, keyboard-navigable HTML decks** — the kind used for
architecture deep-dives and technical explainers. One `.html` file, no build,
no dependencies: open in any browser. Two battle-tested themes ship as full
templates so you **never re-derive the CSS, navigation, or component styles**:

| Theme | File | Look | Default |
|-------|------|------|---------|
| **signature** | `templates/deck-signature.html` | **Green** GitHub-dark (`#0d1117`, signature-green `#3fb950`), JetBrains-Mono labels, multi-accent cards. Overview grid, Prev/Overview/Next buttons, touch swipe. | ✅ preferred |
| **clawpilot** | `templates/deck-clawpilot.html` | Warm off-white / dark charcoal with a **light↔dark toggle** and crimson accent. Same Prev/Overview/Next bar + overview grid, plus edge click-zones, `?scoutTheme=` + `?s=` params. | |
| **green** | `templates/deck-clawpilot-green.html` | Same warm **light↔dark toggle** layout as clawpilot, but with a **green accent** (GitHub green `#1a7f37` light / signature-green `#3fb950` dark). Use for a green look that still has a light mode. | |

Both templates share the **same navigation model**: a visible bottom
**Prev / Overview / Next** button bar (with disabled edge states), an
**overview grid** (`O` key or button — thumbnails with per-slide titles
auto-derived from each slide's heading, current slide highlighted), a top-right
theme/label control, a progress bar and an `n / total` counter.

The **green look** comes in two flavors: the GitHub-dark, green-accent
`signature` template (dark only), and the `green` template — the warm clawpilot
layout with a **light↔dark toggle** but green accents. Pick `signature` for a
pure dark developer aesthetic; pick `green` when a green accent *and* a light
mode / toggle are both wanted.

Prefer **signature** unless the user asks for the light/toggle look — it's the
one the owner likes best. Offer **clawpilot** (crimson) or **green** (green
accent) when a light theme or an in-deck theme toggle is wanted.

## How to build a deck (do NOT re-instruct yourself)

1. **Copy the template** — don't hand-write the shell:
   ```bash
   bash scripts/new-deck.sh path/to/my-deck.html signature   # or: clawpilot | green
   ```
   (or copy the template file directly).
2. **Edit only three things:** the `<title>`, and the **slide blocks**; leave
   the `<style>` and the `<script>` at the bottom untouched — that's the
   navigation, theming, progress bar, counter and (signature) overview grid.
3. **Add/replace slides** using the component vocabulary below. Each slide is
   one `<div class="slide" data-title="...">` (signature) or
   `<section class="slide">` (clawpilot). The **first** slide keeps the
   `active` class and is the title slide.
4. **Open the file** in a browser to verify. For automated QA screenshots use
   headless Chrome (see below).

Keep to the templates' structure so decks stay consistent and you don't rebuild
the plumbing every time.

## Slide count & the overview grid (both templates)

Both decks auto-build an **Overview** panel (press `O`) and derive each
thumbnail's title automatically: signature reads each slide's `data-title`;
clawpilot reads each slide's `<h1>/<h2>` (falling back to `.kicker`). Give
signature slides a short `data-title`; for clawpilot just write a clear
heading. The counter and progress bar are driven by `slides.length` — no
manual totals, so adding/removing a slide needs no other edits.

## Component vocabulary

### signature (GitHub-dark)
- **Title slide:** `<div class="slide slide-title active" data-title="…">` with
  `.eyebrow`, `<h1>…<span>accent</span></h1>`, `.subtitle`, `.meta-row`.
- **Standard slide:** `.slide-label` (mono kicker) + `<h2>…<span>accent</span></h2>`.
- **Layout:** `.two-col`, `.three-col`.
- **Cards:** `.card` + accent left-border `ab-g|ab-o|ab-r|ab-p|ab-t|ab-b` (green/
  orange/red/purple/teal/blue). Header `<h3><span class="icon">🔗</span> …</h3>`.
- **Stats:** `.stat-row > .stat > .val + .lbl`.
- **Pills:** `.pill pill-g|pill-o|pill-r|pill-p|pill-t|pill-b`.
- **Flow:** `.flow > .flow-box .g|.o|.r|.t` separated by `.flow-arrow`.
- **Callouts:** `.callout` (+ `.co .cr .ct .cp` variants); first child `<strong>` is the label.
- **Table:** plain `<table>` — first column renders mono/green automatically.
- **Layer stack:** `.layer-stack > .layer` (numbered steps; inline bg/border per accent).
- **Turn rows / cost bars:** `.turn-row`, `.cost-bar-*` for sequence & bar-chart visuals.
- **Code:** `<pre>` with spans `.kw .fn .str .cm .num .prop .type` for syntax color.

### clawpilot (warm, toggleable)
- **Title slide:** `.title-slide` with `.kicker`, `<h1>…<span>accent</span></h1>`, `.lead`, `.pill-row > .pill`.
- **Standard slide:** `.kicker` + `<h2>`.
- **Layout:** `.grid.two`, `.grid.three`, `.split` (prose + code).
- **Cards:** `.card > h3` (optional `.badge` number) + `p`.
- **Tags:** `.tag.read` / `.tag.write`. **Lists:** `ul.clean`.
- **Flow:** `.flow > .step (.n/.t/.d)` with `.arrow`.
- **Code:** `<pre>` with spans `.c` (comment), `.k` (keyword/accent), `.s` (string).
- **File refs:** `<span class="file">path/x.ts</span>`. **Muted text:** `.muted`.
- **Embedded diagrams:** `.diagram > .dwrap.dlight / .dwrap.ddark` — drop in a
  light+dark SVG pair (pairs with the `system-design-diagrams` skill).

## Navigation model (already wired in both templates)

Both templates ship the **same visible navigation** — you don't build it:
- **Bottom button bar:** `◀ Prev` · `☰ Overview` · `Next ▶`. Prev/Next auto-
  disable at the deck ends (`btnPrev`/`btnNext` in `show()`).
- **Overview grid:** press `O` (or the Overview button) for a thumbnail grid;
  each thumb's title is auto-derived from the slide's `<h1>/<h2>` (falls back to
  `.kicker`), the current slide is highlighted, click a thumb to jump. `Escape`
  or `O` closes it.
- **Keyboard:** `←/→`, `Space`, `PageUp/PageDown`, `Home`, `End`.
- **Progress bar** + `n / total` **counter**, driven by `slides.length`.
- **signature** also supports touch swipe.
- **clawpilot** also has invisible left/right **edge click-zones**, a
  `◐ Theme` **light/dark toggle**, and URL params: deep-link a slide with
  `?s=N`, force a theme with `?scoutTheme=light|dark`.

## QA with headless Chrome (optional)

```bash
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
"$CHROME" --headless=new --disable-gpu --hide-scrollbars --window-size=1440,900 \
  --virtual-time-budget=1200 --screenshot="/tmp/s.png" \
  "file://$PWD/my-deck.html"                       # signature: opens on slide 1
# clawpilot: append ?s=3&scoutTheme=dark to jump to slide 3 in dark mode
```
View the PNG; check both themes for the clawpilot deck.

## Content guidance

- One idea per slide; skimmable, not prose. Titles ≤ ~8 words with one accent `<span>`.
- Card body 2–3 lines; end on the consequence/trade-off, not just the mechanism.
- Tables ≤ ~6 rows; prefer flow/layer/stat visuals over paragraphs.
- Reference real files (`src/x.ts`) to signal depth; keep code snippets short and
  syntax-colored via the provided spans.
- Close with a single "bottom line" sentence you want repeated back.

## Guardrails

- Keep everything in **one self-contained file** — no external CSS/JS/CDNs, so
  the deck works offline and travels as a single artifact.
- Don't rewrite the `<style>`/`<script>` blocks; only swap slide content and the
  title. This keeps navigation, theming and the overview grid working.
- To embed architecture diagrams, generate them with the
  `system-design-diagrams` skill and inline the light+dark SVG pair
  (clawpilot's `.diagram` block is set up for exactly this).
