---
name: web-artifacts-builder
description: Suite of tools for creating elaborate, multi-component claude.ai HTML artifacts using modern frontend web technologies (React, Tailwind CSS, shadcn/ui). Use for complex artifacts requiring state management, routing, or shadcn/ui components - not for simple single-file HTML/JSX artifacts.
license: Complete terms in LICENSE.txt
---

# Web Artifacts Builder

To build powerful frontend claude.ai artifacts, follow these steps:
1. Initialize the frontend repo using `scripts/init-artifact.sh`
2. Develop your artifact by editing the generated code
3. Bundle all code into a single HTML file using `scripts/bundle-artifact.sh`
4. Display artifact to user
5. (Optional) Test the artifact

**Stack**: React 18 + TypeScript + Vite + Parcel (bundling) + Tailwind CSS + shadcn/ui

## Design & Style Guidelines

VERY IMPORTANT: To avoid what is often referred to as "AI slop", avoid using excessive centered layouts, purple gradients, uniform rounded corners, and Inter font.

## Slide-Deck Mode (DEFAULT for presentations / reports / narratives)

When the artifact tells a **linear story** — a pitch, a project write-up, an interview
deliverable, a report someone will *present* or *walk through* — **default to a slide
deck**, not a long scrolling page. A deck reads like something built to be presented and
lets the author drive the room one idea at a time.

**Use slide-deck mode when** the request sounds like: "deck", "slides", "presentation",
"walk through", "present to the team", "report on X", "pitch", "readout", or any
sequential narrative. **Keep a single scrolling/app layout** for tools, dashboards,
trackers, and data explorers — anything the user navigates non-linearly.

Start from the ready-made, self-contained scaffold:

```
templates/slide-deck.html
```

It is zero-dependency vanilla HTML/CSS/JS (no build step) and already includes:
- One full-screen `.slide` at a time with crossfade transitions
- Keyboard nav (`←/→`, Space, PageUp/Down, Home/End), Prev/Next buttons, clickable
  progress dots, an `n / N` counter, a top progress bar, and a current-slide label
- The **mandatory Clawpilot theme** (light + dark, `?scoutTheme=` override) and a toggle
- Reusable in-slide pieces: cards, stat callouts, a `callout` band, and a click-to-expand
  syntax-highlighted code panel — interactive widgets live *inside* a slide

**To author a deck:** copy the template, duplicate a `<section class="slide">` per slide,
put content in its `<div class="slide-inner">` (left-aligned, one idea per slide), and add
a matching label to the `titles` array in the deck-nav script. Keep the first slide as the
title/hero. Prefer a single self-contained `.html` file — do **not** run the React/Vite
init/bundle scripts for a deck.

**QA (required):** open the file with Playwright/Puppeteer, walk every slide in **both**
themes, and confirm no JS errors, no overflow/clipping, and that every interactive widget
works. Assume there are problems and hunt for them before declaring done.

## Quick Start

### Step 1: Initialize Project

Run the initialization script to create a new React project:
```bash
bash scripts/init-artifact.sh <project-name>
cd <project-name>
```

This creates a fully configured project with:
- ✅ React + TypeScript (via Vite)
- ✅ Tailwind CSS 3.4.1 with shadcn/ui theming system
- ✅ Path aliases (`@/`) configured
- ✅ 40+ shadcn/ui components pre-installed
- ✅ All Radix UI dependencies included
- ✅ Parcel configured for bundling (via .parcelrc)
- ✅ Node 18+ compatibility (auto-detects and pins Vite version)

### Step 2: Develop Your Artifact

To build the artifact, edit the generated files. See **Common Development Tasks** below for guidance.

### Step 3: Bundle to Single HTML File

To bundle the React app into a single HTML artifact:
```bash
bash scripts/bundle-artifact.sh
```

This creates `bundle.html` - a self-contained artifact with all JavaScript, CSS, and dependencies inlined. This file can be directly shared in Claude conversations as an artifact.

**Requirements**: Your project must have an `index.html` in the root directory.

**What the script does**:
- Installs bundling dependencies (parcel, @parcel/config-default, parcel-resolver-tspaths, html-inline)
- Creates `.parcelrc` config with path alias support
- Builds with Parcel (no source maps)
- Inlines all assets into single HTML using html-inline

### Step 4: Share Artifact with User

Finally, share the bundled HTML file in conversation with the user so they can view it as an artifact.

### Step 5: Testing/Visualizing the Artifact (Optional)

Note: This is a completely optional step. Only perform if necessary or requested.

To test/visualize the artifact, use available tools (including other Skills or built-in tools like Playwright or Puppeteer). In general, avoid testing the artifact upfront as it adds latency between the request and when the finished artifact can be seen. Test later, after presenting the artifact, if requested or if issues arise.

## Reference

- **shadcn/ui components**: https://ui.shadcn.com/docs/components