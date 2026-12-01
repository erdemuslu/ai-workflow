# Critique, Polish & Design System Extraction

Load this file for `critique`, `polish`, or `extract` workflows.

---

## 1. `critique` Mode (Read-Only Design Review)

Inspect target files (and rendered preview/screenshots if available) without modifying code. Evaluate across **6 dimensions**:

1. **Hierarchy & Scanability:** Is the primary action / primary message clear within 3 seconds? Do heading scales, weights, and contrast guide the eye cleanly?
2. **Anti-Slop & Visual Identity:** Are there unchosen AI defaults (eyebrow spam, nested cards, generic 3-card grids, gradient/emoji noise, `→` on every button, mismatched shadows)?
3. **Spacing & Typography Rhythm:** Tight inside groups, generous between groups? More margin above headings than below? Line lengths ≤ `75ch`? `tabular-nums` on numbers?
4. **Interaction & State Craft:** Overflow protection (`min-w-0`), form ergonomics, loading skeletons, actionable empty/error states, destructive guards, keyboard focus rings, `motion-reduce`?
5. **UX Copywriting:** Specific verb CTAs, consistent vocabulary, non-apologetic actionable errors, consistent tone of address?
6. **Brownfield Consistency:** Does it reuse repo primitives (`components/ui/`) and semantic tokens (`bg-card`, `text-muted-foreground`) instead of rogue arbitrary values?

### Critique Output Format
```markdown
# 🎨 Design Critique — `<Target>`

- **Surface Mode:** `<Operate / Persuade / Read / Experience>` · **Context:** `<Brownfield / Greenfield>`
- **Overall Impression:** <2 crisp sentences: strongest aspect + biggest gap>

## 🔴 Critical Visual / UX Issues
- **`path/file.tsx:42` — <Title>:** <Why it hurts UX> → **Fix:** <Concrete recommendation>

## 🟡 Polish Opportunities (High Impact / Low Effort)
- **`path/file.tsx:88` — <Title>:** ...

## 🟢 Minor Refinements
- ...

## 🙋 Needs Your Input
- <Direction questions if any; otherwise "None">
```

---

## 2. `polish` Mode (Batched Refinement Pass)

When upgrading an existing working screen without changing its identity or business logic:
1. **Read the whole component + its design tokens** before editing.
2. **Run one cohesive pass** covering:
   - Hierarchy & heading scale (`text-balance`, tighter tracking on display, clearer primary vs secondary contrast).
   - Spacing rhythm (fix equal top/bottom heading margins, remove nested card bloat, align grid gaps).
   - Data & overflow hardening (`tabular-nums`, `min-w-0`, `truncate`, responsive mobile sanity).
   - Browser surfaces (`focus-visible:ring-2`, `selection:`, `underline-offset-4`).
   - Micro-UX & states (loading skeleton geometry, helpful empty/error copy, disabled/pending stability, `motion-reduce`).
   - Copy sharpening (replace vague `Submit`/`OK`/`An error occurred` strings only when safe; ask before changing factual marketing/legal copy).
3. **Apply the Chanel Rule:** Before finishing, inspect the result and **remove at least one unnecessary element** (a redundant border, an eyebrow label, a decorative badge, or a wrapper box) to let the layout breathe.
4. **Verify once** after batching edits (typecheck/lint and visual check if a dev server/browser is running).

---

## 3. `extract` Mode (`DESIGN.md` / `.ai/design.md` Generator)

When extracting a reusable design system contract from an existing codebase or a user-provided screenshot/URL:

### From Codebase
Read `tailwind.config.*`, `globals.css` / theme CSS variables, `next/font` setup, `components.json` (shadcn), and 3–5 core UI primitives in `components/ui/`.

### From Screenshot / Reference URL
Derive concrete tokens and structural rules from the visual evidence (note explicitly where exact hex/font values are estimated from a screenshot).

### Output Template (`DESIGN.md`)
Keep it concise (under ~120 lines) so any coding agent can read it cheaply:
```markdown
# Design System — <Project Name>

## Visual Direction
- **Primary Surface Mode:** <Operate / Persuade / Read / Experience>
- **Default Dials:** Variance <1-5> · Density <1-5> · Motion <1-5>
- **Core Character:** <2-3 sentences describing visual tone and what to avoid>

## Color Tokens
| Role | Token / Class | Light | Dark | Usage |
| :--- | :--- | :--- | :--- | :--- |
| Background | `bg-background` | `#...` | `#...` | Page canvas |
| Surface / Card | `bg-card` | `#...` | `#...` | Elevated containers |
| Foreground | `text-foreground` | `#...` | `#...` | Primary text |
| Muted | `text-muted-foreground` | `#...` | `#...` | Secondary text |
| Primary Accent | `bg-primary` | `#...` | `#...` | Single primary CTA & active state |
| Border | `border-border` | `#...` | `#...` | Hairline dividers & outlines |
| Destructive | `bg-destructive` | `#...` | `#...` | Irreversible actions & errors |

## Typography
- **Display / Headings:** `<Font>`, weights, tracking, scale (`text-2xl`, `text-lg`, …)
- **Body:** `<Font>`, default size & line-height, max measure (`65–75ch`)
- **Numeric / Code:** `tabular-nums`, `<Mono font>` (data/code only)

## Layout, Radius & Elevation
- **Container & Grid:** max-width, page padding, standard gaps
- **Border Radius:** base radius (`rounded-md` / `rounded-lg`) + hierarchy rules
- **Elevation:** border-first vs soft shadow rules (light & dark)

## Core Components & Interaction
- **Primitives source:** `<path, e.g. src/components/ui/>`
- **Button hierarchy:** primary / secondary / ghost / destructive
- **Motion & Focus:** duration defaults, `focus-visible` ring, `motion-reduce`

## UX Copy Tone
- **Language & Tone:** `<EN/TR/etc.>`, consistent formality, sentence case, active verb CTAs
```

If the user did not specify where to save, ask whether to save to `DESIGN.md` (repo root, tracked), `.ai/design.md` (local agent context), or keep in chat only.
