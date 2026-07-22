#!/usr/bin/env python3
"""
Inline light + dark D2 SVGs into a slide of an HTML deck that uses a MANUAL
theme toggle (html[data-theme="dark"]), not prefers-color-scheme.

Why two SVGs: D2's own --dark-theme relies on a prefers-color-scheme media
query and will NOT follow a manual toggle button. Embedding both and switching
with `.dlight` / `.ddark` CSS is the reliable approach.

Usage:
  inline-into-deck.py DECK.html LIGHT.svg DARK.svg \
      --marker '<!-- ARCH DIAGRAM -->' \
      [--title 'System architecture · block diagram'] \
      [--eyebrow 'System design']

The DECK must contain a slide section delimited like:
  <!-- ARCH DIAGRAM -->
  <section ...> ... </section>
The whole matched section is replaced. Re-running is idempotent.

Add this CSS to the deck ONCE (guard against double-injection):
  .diagram { display:flex; justify-content:center; }
  .diagram .dwrap { max-width: 66rem; width: 100%; }
  .diagram svg { max-height: 62vh; width: 100%; height: auto; }
  html[data-theme="dark"] .diagram .dlight { display: none; }
  html:not([data-theme="dark"]) .diagram .ddark { display: none; }
"""
import argparse
import re
from pathlib import Path


def svg_body(p: str) -> str:
    s = Path(p).read_text()
    return re.sub(r"^<\?xml[^>]*\?>\s*", "", s).strip()  # strip xml prolog


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("deck")
    ap.add_argument("light")
    ap.add_argument("dark")
    ap.add_argument("--marker", required=True)
    ap.add_argument("--title", default="System architecture · block diagram")
    ap.add_argument("--eyebrow", default="System design")
    a = ap.parse_args()

    deck = Path(a.deck)
    h = deck.read_text()
    light, dark = svg_body(a.light), svg_body(a.dark)

    marker = re.escape(a.marker)
    m = re.search(marker + r".*?</section>", h, re.S)
    if not m:
        raise SystemExit(f"marker/section not found: {a.marker}")

    new = (
        f"  {a.marker}\n"
        '  <section class="slide" data-slide>\n'
        f'    <div class="eyebrow">{a.eyebrow}</div>\n'
        f"    <h2>{a.title}</h2>\n"
        '    <div class="diagram">\n'
        f'      <div class="dwrap dlight">{light}</div>\n'
        f'      <div class="dwrap ddark">{dark}</div>\n'
        "    </div>\n"
        "  </section>"
    )
    h = h[: m.start()] + new + h[m.end():]
    deck.write_text(h)
    print(f"[✓] inlined diagram into {deck} (dlight blocks: {h.count('dwrap dlight')})")


if __name__ == "__main__":
    main()
