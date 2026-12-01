# Anti-Slop Calibration & Craft Floor

Load this file immediately before any UI code edit (`design`, `polish`, `redesign`) and during `critique`. Apply the craft floor silently without announcing a checklist.

---

## 1. Current AI Slop Calibration (Unchosen Defaults to Reject)

These patterns are not universally illegal—**the brief always wins** if the user asks for one. Reaching for them when the axis is free means you defaulted instead of designing:

### Page & Layout Clichés
- **Cookie-cutter SaaS scaffold:** Centered hero → 3 identical rounded cards (icon + heading + 2-line text) → CTA banner → 4-column footer.
- **Nested cards:** Cards inside cards (`bg-card` inside `bg-card`) or wrapping every small content block in a bordered box when whitespace and alignment alone create cleaner grouping.
- **Hero-metric template:** Big KPI number + tiny uppercase label + sparkline/badge + gradient accent used as a reflex.
- **Unjustified section numbers (`01 / 02 / 03`):** Use numbers only when the content is genuinely a sequence (steps, timeline, ranked list).
- **Eyebrow/kicker spam:** A tracked-out `ALL-CAPS` mini-label above every single heading. Let the heading carry its own weight; delete decorative eyebrows.
- **Gratuitous modals:** Opening a modal for edits or confirmations that work better inline, in a popover, or in a side drawer.

### Visual & Typographic Tells
- **Overused LLM palettes:**
  - Generic purple-indigo-blue gradients on dark slate (`bg-slate-950` + `from-indigo-500 to-purple-500`).
  - Warm cream (`#F4F1EA`) + high-contrast serif + terracotta/clay accent (`#D97757`) on unrelated briefs.
  - Pure dark (`#0A0A0A`) + single neon acid-green/vermilion accent without subject justification.
- **Template micro-chrome:**
  - Accenting a single word in a headline with italic or a different color (`Build *faster* today`).
  - Meta strings glued with middle dots everywhere (`A · B · C`).
  - Appending `→` to every link and button label.
  - Colored `border-l-4` accent stripes on cards/list items/alerts.
  - Gradient text (`bg-clip-text text-transparent`) as default emphasis instead of weight/size.
  - Decorative glassmorphism (`backdrop-blur` + translucent border) where clean opaque surfaces read sharper.
  - Hard offset shadows (`shadow-[4px_4px_0_#000]`) outside a genuinely neobrutalist brief.
  - Monospace font used as a "tech costume" on headings/labels rather than real code, IDs, or measurements.
  - Emoji or raw Unicode symbols standing in for a proper icon system (`lucide-react` / SVG icons with uniform stroke width).

### Spend Boldness in One Place
Pick **one** element on the surface to carry visual character (e.g., an editorial hero composition, a signature interactive control, or a distinctive typographic rhythm). Keep everything around it calm and disciplined.

---

## 2. Non-Negotiable Craft Floor

Verify every built or edited surface against these mechanics:

### Contrast & Color
- Body and placeholder text: **≥ 4.5:1** contrast; large headings and interactive boundaries: **≥ 3:1**.
- Never place low-contrast muted gray (`text-gray-400`) on colored or tinted surfaces—derive secondary text from the surface hue or foreground opacity (`text-foreground/70`).
- **Dark mode elevation:** Use subtle surface lightness steps (`bg-background` → `bg-card` → `bg-popover`) and crisp hairline borders (`border-border/60` or `ring-1 ring-white/10`) rather than heavy black drop shadows.
- Pick light vs dark from the **use scene** (ambient light, reading duration, existing product theme), not category habit.

### Typography
- Use **1 font family**, or **2 clearly distinct** families (e.g., geometric/humanist sans + editorial serif, or sans + mono strictly for data/code). Never pair two near-identical sans-serifs.
- Reading measure: `max-w-[65ch]` to `max-w-[75ch]` (never wide 120ch prose lines).
- Headings: apply `text-balance` (`text-wrap: balance`) so multi-line titles don't leave lonely orphan words; tighten tracking slightly (`tracking-tight`, floor `-0.04em`) only on large display sizes (`>= 24px`).
- Numbers in tables, prices, KPIs, timers, and badges: always use **`tabular-nums`** (`font-variant-numeric: tabular-nums`) so digits align cleanly and never jitter during updates.
- Body text: `text-pretty` where helpful; serif body needs slightly more line-height (`leading-relaxed`) than sans-serif (`leading-normal`).

### Spacing & Grouping (Law of Proximity)
- Tight inside a group, generous between groups.
- **More space above a heading than below it** (e.g. `mt-8 mb-3`, never equal `my-5` where headings float detached from their content).
- Stick to the Tailwind spacing scale (`gap-2`, `gap-4`, `p-4`, `p-6`, `py-12`); avoid arbitrary pixel values (`gap-[13px]`) unless matching a strict existing spec.

### Depth & Borders
- Shadows need vertical offset and soft blur (`shadow-sm` / layered soft shadows). Avoid zero-offset glowing halos (`shadow-[0_0_20px_rgba(...)]`) unless intentionally signaling focus or a deliberate glowing motif.
- Prefer **either** a subtle 1px border **or** a soft surface contrast shift—stacking heavy border + heavy shadow + background tint makes UI noisy.

### Browser Surfaces (High-Craft Details Models Skip)
Style the native browser surfaces using the project's palette so the page feels crafted rather than assembled:
- **Text selection:** `selection:bg-primary/20 selection:text-foreground`
- **Focus rings:** Visible, keyboard-only `focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2` (never bare `outline-none` without a replacement).
- **Links:** `underline-offset-4 decoration-border hover:decoration-foreground` instead of raw cramped browser underlines.
- **Inputs & scrollbars:** Match `caret-primary` / `accent-primary` and keep scrollbars clean without hiding scrollability.

### Real Content & Visual Completeness
- Use domain-authentic content (real Turkish/English labels, realistic numbers, realistic dates)—never `Lorem ipsum`, `Card Title 1`, or `Item 1`.
- Ensure every interactive surface accounts for: **default, hover, focus-visible, active, disabled, loading, empty, and error** states.
- Reserve explicit dimensions (`aspect-video`, `size-9`, fixed skeleton heights) to prevent layout shift (CLS).
