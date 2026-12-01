# Surface Modes, Calibration Dials & Layout Craft

Load this file for `design`, `redesign`, or layout/typography/density decisions.

---

## 1. The 4 Surface Modes

Ambition is scaled to what the user is trying to accomplish on **this specific screen**:

### `Operate` (Dashboards, SaaS Apps, Chat/AI Tools, Admin Panels, Forms, Settings)
- **Primary job:** Complete a task fast with zero friction or ambiguity.
- **Craft signature:** Precision, alignment, scanability, keyboard flow, clear active states, restrained chrome.
- **Layout rules:**
  - Keep primary actions in predictable locations; avoid surprising navigation patterns.
  - Prefer crisp 1px dividers, subtle surface tiers, and compact row heights over heavy floating cards.
  - Use `tabular-nums`, right-aligned numeric columns, sticky table/list headers, and clear filter bars.
  - Reserve primary accent color strictly for the **single primary action** and active indicators; keep 90% of the viewport neutral.

### `Persuade` (Landing Pages, Pricing, Campaigns, Paywalls, Onboarding)
- **Primary job:** Earn attention, build trust quickly, and guide to a clear decision.
- **Craft signature:** Distinct visual identity, strong opening viewport, deliberate pacing, confident contrast.
- **Layout rules:**
  - Open with the most characteristic artifact of the product's world (a bold typographic thesis, a live interactive widget, a crisp real product shot, or a focused visual moment)—not a generic headline + 2 buttons + floating stats bar.
  - Vary section rhythms (e.g., asymmetric split → full-bleed proof band → tight 2-column detail → focused single-column CTA). Never repeat the same 3-column card grid twice on one page.
  - Show real product UI or concrete proof instead of abstract decorative blobs.

### `Read` (Documentation, Articles, Changelogs, Guides, Help Centers)
- **Primary job:** Understand information comfortably without eye fatigue.
- **Craft signature:** Typographic discipline, clear hierarchy, effortless scanning, quiet surroundings.
- **Layout rules:**
  - Constrain body column to `max-w-[65ch]`–`72ch`; left-align prose (never center long paragraphs).
  - Clear heading jumps (`h1` → `h2` → `h3`), scannable callouts (subtle tinted surface or thin border, no loud `border-l-4` bars), readable code blocks with copy buttons, and sticky TOC when long.

### `Experience` (Portfolios, Showcases, Interactive Demos, Galleries)
- **Primary job:** Immerse the visitor directly inside the work.
- **Craft signature:** Full-bleed framing, minimal chrome, tactile motion, editorial proportions.
- **Layout rules:**
  - Let the artifact lead from pixel 0; collapse navigation and metadata to quiet edges.
  - Use generous negative space (`py-20`+, dramatic scale contrast) and deliberate visual pacing.

---

## 2. The 3 Calibration Dials (1–5)

| Dial | `1` (Minimum) | `3` (Balanced) | `5` (Maximum) |
| :--- | :--- | :--- | :--- |
| **Variance (`V`)** | Strict symmetric grid, conventional patterns, zero visual surprises | Intentional focal asymmetry inside a disciplined grid | Editorial layouts, broken grids, strong scale contrast, bespoke composition |
| **Density (`D`)** | Gallery whitespace (`p-8`, `gap-8`, `py-24`), low element count | Comfortable product rhythm (`p-5`, `gap-4`, `py-12`) | Compact cockpit (`p-3`, `gap-2`, `text-sm`, high information density per viewport) |
| **Motion (`M`)** | Static + instant hover/focus color shifts (`duration-150`) | Purposeful state transitions + one subtle entrance/reveal | Choreographed scroll/state transitions, spring physics, tactile micro-interactions |

---

## 3. Structural Variety (Alternatives to "3 Equal Cards")

Before reaching for a `grid-cols-3` card row, evaluate whether one of these fits the content better:
- **Asymmetric Split (`grid-cols-1 lg:grid-cols-12`):** 5-col narrative/controls + 7-col live canvas or preview.
- **Editorial List with Hairline Dividers (`divide-y divide-border`):** Scannable rows with aligned columns—cleaner and less boxy than cards for features, changelogs, settings, or activity feeds.
- **Bento with One Dominant Focal Cell:** 1 large hero cell (2x2) anchoring 2–3 supporting detail cells—gives clear visual hierarchy instead of 4 equal competing boxes.
- **Sticky Rail + Scrolling Content:** Left sticky summary/filters/TOC (`lg:sticky lg:top-6`) paired with scrolling detail content.
- **Tabbed / Segmented Workspace:** Switch dense views cleanly instead of stacking 6 sections vertically.

---

## 4. Brownfield vs Greenfield Execution

### Brownfield (Existing React/Next.js + Tailwind Codebase)
1. **Reuse before creating:** Check `components/ui/` (Button, Input, Dialog, Sheet, Tabs, Badge, Table) and existing feature components first.
2. **Respect semantic tokens:** Use existing tokens (`bg-background`, `bg-card`, `text-muted-foreground`, `border-border`, `bg-primary`) so light/dark mode and brand themes stay intact.
3. **Never fight Tailwind specificity:** Compose styles with the repo's `cn()` helper and `cva` variants (see `erdemuslu-react-best-practices/references/tailwind-styling.md`).
4. **Upgrade within bounds:** Improve alignment, whitespace hierarchy, responsive breakpoints, truncation, empty/error states, and micro-copy without breaking visual consistency with sibling pages.

### Greenfield (2-Pass Design Plan — Before Writing Code)
Before writing JSX/CSS for a new page or full redesign, write a short plan (10–15 lines) and critique it once:

```text
1. Mode & Dials: <Mode> · V:<1-5> / D:<1-5> / M:<1-5>
2. Palette (4–6 colors): background, surface, foreground, muted, primary accent, border
3. Typography: Display / Heading role + Body role (+ Mono only for data/code)
4. Single Memorable Focal Point: What one element makes this screen unmistakable?
5. ASCII Wireframe + Alignment: (left-aligned / centered / split)
6. Self-Critique (Pass 2): "Would I produce this exact same plan for a different brief?"
   → Generic part: <...> → Revised decision: <...>
```

Only start writing code after Pass 2 confirms the plan belongs specifically to this brief.
