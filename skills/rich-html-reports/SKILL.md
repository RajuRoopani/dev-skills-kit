---
name: rich-html-reports
description: Use when asked to produce ADRs, RCAs, incident reports, architecture decision documents, or any technical analysis that needs rich visual rendering as a standalone HTML file — especially when source data comes from ICM incidents, API endpoints, or existing HTML reference documents.
---

# Rich HTML Technical Reports

## Overview

Produces self-contained, dark-themed HTML reports for Architecture Decision Records (ADRs), Root Cause Analyses (RCAs), incident DRI reports, and technical proposals. All styles are inline — no external dependencies.

## When to Use

- Asked to "produce option N in same HTML format" as a reference file
- Creating an ADR, RCA, or incident analysis document
- Rendering structured technical data (ICM reports, API data) as rich HTML
- User has existing HTML report files to match the style of

## Design System

### CSS Variables (copy verbatim)

```css
:root {
  --bg: #0d1117;       --surface: #161b22;    --surface2: #1c2128;
  --border: #30363d;   --accent: #388bfd;     --accent2: #3fb950;
  --accent3: #f78166;  --accent4: #d2a8ff;    --accent5: #ffa657;
  --text: #e6edf3;     --text-muted: #8b949e; --text-dim: #484f58;
  --radius: 8px;
  --font-mono: 'JetBrains Mono', 'Fira Code', monospace;
}
```

**Per-document signature color**: Each document variant gets a unique accent (e.g. `--accent6: #39d9d9` for teal). Used for section numbers, progress bar, sidebar header, hero badge, and section highlights.

### Layout

Fixed 260px sidebar + scrollable main (`margin-left: 260px`, `max-width: 960px`, `padding: 48px`). Progress bar fixed at top (`height: 3px`).

## Component Library

### Callouts (four types)
```html
<div class="callout callout-info">   <!-- blue  -->
<div class="callout callout-warn">   <!-- orange -->
<div class="callout callout-success"><!-- green  -->
<div class="callout callout-danger"> <!-- red    -->
```
Always include `<strong>LABEL</strong>` as first child — renders as uppercase label line.

### Diagrams
```html
<div class="diagram-container">
  <div class="diagram-title">Title text</div>
  <!-- box-row for horizontal layouts -->
  <div class="box-row">
    <div class="box box-blue">Label<small>sub</small></div>
    <div class="arrow">→</div>
    <div class="box box-orange" style="border-style:dashed;">New<small>sub</small></div>
  </div>
</div>
```
Box colors: `box-blue`, `box-green`, `box-orange`, `box-purple`, `box-red`, `box-gray`, `box-teal`.
Use `border-style:dashed` for NEW/proposed components.

### Timeline
```html
<div class="timeline">
  <div class="tl-item">
    <h4>Step title</h4>
    <p>Description</p>
  </div>
</div>
```

### Pro/Con Grid
```html
<div class="pro-con-grid">
  <div class="pro-card"><h3>✅ Pros</h3><ul>...</ul></div>
  <div class="con-card"><h3>❌ Cons</h3><ul>...</ul></div>
</div>
```

### Cost Summary Bar
```html
<div class="cost-total">
  <div class="cost-item">
    <div class="val">10wk</div>
    <div class="lbl">Total Effort</div>
  </div>
</div>
```

### Pills
```html
<div class="pill-list">
  <span class="pill pill-blue">Label</span>  <!-- also: green, red, purple, orange, teal -->
</div>
```

## Sidebar Navigation

```html
<aside id="sidebar">
  <div id="sidebar-header"><h1>ADR · Option N</h1><p>Subtitle</p></div>
  <nav>
    <div class="section-label">GROUP NAME</div>
    <a href="#section-id">Section Title</a>
  </nav>
</aside>
```

Active link JS (copy verbatim at bottom of body):
```js
const observer = new IntersectionObserver((entries) => {
  entries.forEach(e => {
    if (e.isIntersecting) {
      document.querySelectorAll('#sidebar nav a').forEach(l => l.classList.remove('active'));
      const a = document.querySelector(`#sidebar nav a[href="#${e.target.id}"]`);
      if (a) a.classList.add('active');
    }
  });
}, { threshold: 0.25 });
document.querySelectorAll('section[id]').forEach(s => observer.observe(s));
```

Progress bar JS:
```js
window.addEventListener('scroll', () => {
  const el = document.getElementById('progress-bar');
  const pct = (window.scrollY / (document.documentElement.scrollHeight - window.innerHeight)) * 100;
  el.style.width = Math.min(pct, 100) + '%';
});
```

## Section Structure

Each section:
```html
<section id="slug">
  <h2><span class="section-num">01</span> Title</h2>
  <!-- content -->
</section>
<div class="section-divider"></div>
```

`section-num` badge color should match the document's signature color.

## Hero Block

```html
<div class="hero">
  <div class="badge">📋 Architecture Decision Record</div>
  <div class="status-badge">⏳ Draft</div>
  <h1>Main <span>Highlighted</span> Title</h1>
  <p>Subtitle paragraph (color: var(--text-muted))</p>
  <div class="meta">
    <div class="meta-item"><div class="dot" style="background:#39d9d9"></div>Legend item</div>
  </div>
</div>
```

Hero gradient should match document signature color:
- Green (Option 1): `linear-gradient(135deg, #0f1e14 0%, #0d1a10 40%, #161b22 100%)`
- Red (Option 2): `linear-gradient(135deg, #1e1a2e 0%, #160f1c 40%, #161b22 100%)`
- Teal (Option 3): `linear-gradient(135deg, #0f1a1e 0%, #0d181c 40%, #161b22 100%)`
- Adjust first two stops to tint toward signature color.

## Differentiating Multiple Options

When producing multiple related docs (Option 1, 2, 3…):

| Property | Per-doc |
|---|---|
| Sidebar header color | Unique accent per option |
| Progress bar color | Unique accent |
| Section number badge | Unique accent |
| Hero gradient | Tinted toward accent |
| `h1 span` highlight | Unique accent |

## Validation Checklist Before Writing

For any infrastructure/architecture claims:
- [ ] Verify Azure/platform capabilities against public docs or `curl` to local API before stating them as facts
- [ ] Mark unvalidated COSMIC-internal claims as `❓ Needs [team] validation`
- [ ] Correct design errors explicitly (add callout showing original claim vs. corrected)
- [ ] NAT Gateway AZ constraint: one NAT GW cannot span AZs — affects count estimates

## Common Mistakes

| Mistake | Fix |
|---|---|
| Mapping K8s namespaces to subnets | AKS subnet assignment is node-pool level, not namespace level |
| One NAT GW per region | One NAT GW per AZ per workload — count × number of AZs |
| Stating COSMIC-internal capabilities as confirmed | Mark as `❓ needs COSMIC team validation` |
| Forgetting `border-style:dashed` on new/proposed boxes | New components always dashed in diagrams |
| Section numbers out of order after inserting sections | Re-number all `section-num` spans sequentially |
