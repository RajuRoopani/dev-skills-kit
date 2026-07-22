---
name: system-design-diagrams
description: Use when asked to create a system-design, architecture, or "block diagram" — especially a polished Visio/PowerPoint-style diagram with filled pastel boxes, nested labeled containers, cylinder datastores, and labeled orthogonal arrows. Also use when a diagram must be embedded (light + dark) into an HTML slide deck, or when a prior "schematic" diagram was rejected as not looking like a real block diagram. Renders with D2 (no Chromium needed for SVGs).
---

# System-design block diagrams (pdi-style, via D2)

## Overview

Produces **polished, Visio/PowerPoint-quality system-design block diagrams** as
self-contained SVGs, then optionally inlines a light + dark pair into an HTML
slide deck. Uses [D2](https://d2lang.com) (Terrastruct) with the ELK layout
engine — pure Go, **no Chromium** required to emit SVGs, so it's cheap on CPU.

Target aesthetic (a "real block diagram", not a sparse schematic):

- **Two color groups** — e.g. BLUE = live request path, GREEN = capabilities /
  data pipeline. Pick two semantic groups for whatever system you're drawing.
- **Filled pastel boxes** with bold labels and rounded corners.
- **Nested, labeled containers** (a big group box holding sub-group boxes).
- **Datastores as cylinders.**
- **Labeled orthogonal arrows**; bidirectional where it reads naturally.
- Landscape aspect (~1.6–1.9:1) that fills a 16:9 slide.

## When to use

- "Make a system architecture / block diagram", "architecture design at the
  component/block level", "make it look like a real block diagram".
- A previous CSS/ASCII/schematic diagram was rejected as too sparse or ugly.
- Need the diagram embedded in an HTML deck with a **manual** light/dark toggle.

## Setup (third-party tools)

Run once per machine. Installs D2 (via brew or the official installer) and
checks for an optional Chrome/Chromium (only needed for PNG previews):

```bash
bash scripts/install-tools.sh
```

- **D2** is the only hard dependency. It renders `.d2` → self-contained SVG.
- **Chrome/Chromium** is optional — used solely to rasterize PNG previews for
  visual QA. SVG generation and deck inlining work without it.

## Workflow

### 1. Author the diagram from the template

Copy `templates/arch.tmpl.d2` and rewrite the nodes/labels for the real system.
Keep the palette **tokens** (`BLUE_FILL`, `GREEN_STROKE`, `BGROUP_FILL`, …) —
`render-diagram.sh` substitutes them per theme so one source yields both themes.

D2 building blocks (see the template for a full example):

```d2
classes: {
  blue:   { style: { fill: BLUE_FILL; stroke: BLUE_STROKE; font-color: BLUE_TEXT; stroke-width: 2; border-radius: 8; bold: true } }
  gstore: { shape: cylinder; style: { fill: GREEN_FILL; stroke: GREEN_STROKE } }   # datastore
  ggroup: { style: { fill: GGROUP_FILL; stroke: GREEN_STROKE; border-radius: 12 } } # container
}
group: Capabilities {          # nested container
  class: ggroup
  grid-columns: 2              # pack children into a fixed grid (squares up a band)
  svc: Service { class: green }
  store: Vector store { class: gstore }
  svc <-> store: embed / retrieve   # bidirectional, labeled
}
a.node -> b.node: label { style: { stroke-dash: 4 } }  # cross-container edge
```

### 2. Render both themes

```bash
bash scripts/render-diagram.sh my-arch.d2 out preview
# -> out/diagram-light.svg, out/diagram-dark.svg (+ out/light.png, dark.png if Chrome present)
```

View the PNG(s) and judge **aspect ratio + edge routing** (see rules below).
Iterate on the `.d2` until it fills a landscape frame cleanly.

### 3. Inline into an HTML deck (optional)

For decks with a manual `html[data-theme]` toggle, embed **both** SVGs:

```bash
python3 scripts/inline-into-deck.py deck.html out/diagram-light.svg out/diagram-dark.svg \
    --marker '<!-- ARCH DIAGRAM -->' --title 'System architecture · block diagram'
```

Add the diagram CSS **once** (the script's header lists it): `.diagram`,
`.dwrap`, `.dlight`/`.ddard` toggles, `svg { max-height: 62vh }`.

### 4. QA in the deck, both themes

```bash
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
for t in light dark; do
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --window-size=1440,900 \
    --virtual-time-budget=1400 --default-background-color=00000000 \
    --screenshot="/tmp/s-$t.png" "file://$PWD/deck.html?s=2&scoutTheme=$t"
done
```

View both PNGs; confirm the correct SVG shows per theme and labels are legible.

## Layout rules (aspect ratio is the hard part)

Auto-layout with long cross-edges produces wide or lopsided diagrams. Fixes:

- **`direction: right`** for a landscape flow into a slide.
- **Connect big blocks at CONTAINER borders** — one edge *into* a container, one
  *out* — instead of to deep interior nodes. This keeps connected blocks
  adjacent and avoids long diagonal edges.
- **Avoid cross-subgroup edges.** Treat each sub-group as an independent
  capability the core calls; only draw edges *within* a sub-group plus the few
  border edges. Fewer long edges = far cleaner.
- **`grid-columns: N`** on a wide container packs it into a fixed grid (ignores
  internal edges for positioning) to square up a too-wide band. Try 2 vs 4.
- Rough aspect targets: `direction:right` flat → too wide (5:1+);
  `grid-columns:2` → near-square; a compact left(client)→middle(core)→
  right(pipeline) 3-column flow → a good ~1.8:1 landscape.
- Keep at most ~2–3 border edges between the core and the pipeline (e.g.
  `act → pipe`, `pipe → observe`, plus one dashed `trace & gate`).

## Palette (already wired into render-diagram.sh)

| Role | Light | Dark |
|------|-------|------|
| Blue fill / stroke / text | `#dae8f6` / `#4472c4` / `#2e5e9e` | `#22384f` / `#5b9bd5` / `#a9cdf0` |
| Green fill / stroke / text | `#e2efda` / `#70ad47` / `#548235` | `#2c3d22` / `#8fbf6a` / `#c0e0a4` |
| Blue / green container fill | `#f3f8fd` / `#f6faf2` | `#1c2836` / `#212c18` |

## D2 / rendering notes

- `d2 -l elk --pad 20 in.d2 out.svg` — ELK gives cleaner orthogonal routing than
  the default dagre.
- D2 SVGs are self-contained (fonts embedded as base64), and styles are scoped
  under a per-render hash class, so two inlined SVGs (light + dark) don't
  collide. Strip the `<?xml …?>` prolog before inlining (the Python helper does).
- The outer `<svg>` has a `viewBox` and no fixed width/height, so it scales to
  its container. Constrain height in CSS (`max-height: 62vh`).

## Guardrails

- **Never commit or push any confidential reference image** used only for visual
  style (e.g. an internal/Confidential diagram). Reproduce the *style* with your
  own component names — never copy proprietary labels, systems, or the image
  itself.
- Prefer D2's Go SVG path over any Chromium-based export to keep CPU low; only
  spawn headless Chrome for optional PNG previews / slide screenshots.
