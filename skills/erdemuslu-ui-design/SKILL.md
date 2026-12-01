---
name: erdemuslu-ui-design
description: "UI/UX design, art direction, and craft skill for React/Next.js + Tailwind web apps: design new screens, polish existing UI, run read-only design critiques, redesign visual worlds, or extract DESIGN.md tokens with anti-slop rules, surface modes, and UX copywriting."
---

# UI/UX Design & Craft Director (`/erdemuslu-ui-design`)

Design and craft system for **React / Next.js + Tailwind (shadcn/Radix)** web interfaces (adaptable to any web stack). Built with progressive disclosure: read this entry point first, detect project context, pick a workflow and surface mode, then load **only** the `references/*.md` files required for the current job.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Match the application's UI language when authoring UX copy.

---

## Scope & Boundaries (Zero Overlap)

- **This skill owns:** visual direction, hierarchy, typography, color/surface systems, layout rhythm, structural variety, micro-UX, motion restraint, UX copywriting, anti-slop discipline, and `DESIGN.md` extraction.
- **Delegate to sibling skills (do not duplicate):**
  - React/Next.js/Tailwind engineering & performance rules (`cn`, `cva`, CLS, RSC, re-renders) → `erdemuslu-react-best-practices`
  - Technical WCAG/a11y, SEO, bundle & diff audit → `erdemuslu-frontend-audit`
  - Runtime correctness, contracts & architecture review → `erdemuslu-review`
  - Fast throwaway A/B/C route or HTML sandbox → `erdemuslu-prototype`

---

## Step 1: Detect Project Context First (Brownfield vs Greenfield)

Before making any visual choice, silently scan the workspace:
1. Check for existing design truth: `DESIGN.md`, `.ai/design.md`, `tailwind.config.*`, `globals.css` / CSS variables (`:root`, `@theme`), `components/ui/` (shadcn/Radix primitives), font setup (`next/font`, `@fontsource`), and icon library (`lucide-react`, etc.).
2. Check `package.json` for stack (Next.js App Router vs Vite SPA, Tailwind v3 vs v4, `motion`/`framer-motion`, Radix/Base UI).
3. Classify the project:
   - **Brownfield (existing product / design system):** Honor incumbent tokens, CSS variables, font family, and UI primitives. Never invent rogue colors, fonts, or parallel button systems unless the user explicitly asks for a `redesign`. Create distinction through hierarchy, spacing rhythm, micro-UX, state craft, and copy.
   - **Greenfield (new page, landing, personal project, prototype):** Commit to a cohesive, subject-grounded visual direction via the 2-Pass Plan below.
4. **The brief always wins:** If the user specifies an aesthetic, palette, density, or reference, honor it even when it overlaps a default cliché.

---

## Step 2: Pick Surface Mode & 3 Calibration Dials

Choose the mode from the **requested surface**, not the company (a SaaS tool's pricing page is `Persuade`; a creative studio's settings screen is `Operate`):

| Surface Mode | Typical Surfaces | What "Great" Looks Like | Default Dials (`V / D / M`) |
| :--- | :--- | :--- | :--- |
| **`Operate`** | Dashboards, SaaS apps, chatbots, admin panels, forms, settings | Instant scanability, restraint, predictable affordances, brand in crisp details | `2 / 4 / 2` |
| **`Persuade`** | Landing pages, pricing, marketing, paywalls, onboarding | Distinct POV, strong hero opening, clear conversion flow, one memorable focal element | `4 / 2 / 3` |
| **`Read`** | Docs, guides, articles, changelogs, help centers | Effortless reading (`65–75ch`), clear typographic hierarchy, calm cadence | `2 / 2 / 1` |
| **`Experience`** | Portfolios, showcases, interactive demos, galleries | The artifact leads from the first viewport; interface chrome recedes | `5 / 2 / 4` |

**3 Calibration Dials (1–5):**
- **Variance (`V`):** `1` symmetric/structured ↔ `5` asymmetric/editorial
- **Density (`D`):** `1` airy/gallery ↔ `5` cockpit/data-dense
- **Motion (`M`):** `1` static/functional ↔ `5` choreographed/interactive

When the user asks for *"bolder / calmer / denser / airier"*, adjust the corresponding dial explicitly rather than guessing vaguely.

---

## Step 3: Select Workflow Mode

Detect the workflow from the prompt (or default to `design` for new UI, `polish` when improving an existing component):

| Mode | Trigger Examples | Workflow |
| :--- | :--- | :--- |
| **`design`** *(default)* | "design", "build screen", "create landing/form" | 1) Scan context → 2) Set Mode & Dials → 3) **2-Pass Plan** (compact tokens/roles + ASCII wireframe + 1 focal point → **anti-slop self-critique** → revise before coding) → 4) Build production React/Tailwind code → 5) Visually self-verify if a browser/preview is available. |
| **`polish`** | "polish", "make it look sharper", "refine UI" | Preserve incumbent brand, behavior, and factual copy. Apply one batched refinement pass across hierarchy, spacing, contrast, browser surfaces, micro-UX, motion restraint, and UX copy. Apply the **Chanel rule**: remove at least one unnecessary border, badge, or wrapper. |
| **`critique`** | "critique design", "UI review", "what's weak here" | **Read-only** (edit no files). Audit target files/screens against the 6-dimension rubric and return prioritized `file:line` findings + concrete fixes. |
| **`redesign`** | "redesign from scratch", "refresh visual identity" | Preserve product truth, data contracts, and functionality; treat the incumbent look as anti-reference. Run a full 2-Pass Plan for a replacement visual world, update tokens (`DESIGN.md` if present), and rebuild cleanly — never half-polish the discarded look. |
| **`extract`** | "extract DESIGN.md", "document design system", screenshot/URL analysis | Inspect repo tokens/components (or user-provided screenshot/URL) and output a lean, actionable `DESIGN.md` (or `.ai/design.md` — ask where to save if unspecified). |

---

## Step 4: Progressive Reference Loading

Load **only** the 1–3 files relevant to the current task:

| Reference | When to Load |
| :--- | :--- |
| [`references/anti-slop-and-craft.md`](references/anti-slop-and-craft.md) | **Mandatory** before any UI edit (`design`, `polish`, `redesign`) and during `critique`. |
| [`references/modes-and-layout.md`](references/modes-and-layout.md) | Load for `design`, `redesign`, or layout/typography/density decisions. |
| [`references/interaction-and-motion.md`](references/interaction-and-motion.md) | Load when designing or polishing forms, tables, dialogs, navigation, states, or animations. |
| [`references/ux-copywriting.md`](references/ux-copywriting.md) | Load when authoring or refining CTAs, headings, errors, empty states, toasts, or confirmations. |
| [`references/critique-and-polish.md`](references/critique-and-polish.md) | Load for `critique`, `polish`, or `extract` workflows. |

When used as a **shared reference** from `erdemuslu-implement` or `erdemuslu-prototype`, load only `references/anti-slop-and-craft.md` (plus `references/ux-copywriting.md` if writing UI copy) and respect the caller's output format.

---

## Output Structure

For standalone runs, respond concisely:

1. **🎨 Design Direction:** Context (`Brownfield` / `Greenfield`), chosen **Surface Mode** (`Operate / Persuade / Read / Experience`), **Dials** (`Variance · Density · Motion`), and (for `design`/`redesign`) a brief 2-Pass self-critique summary (what was rejected and why this direction won).
2. **🛠️ Changes / Findings:**
   - `design` / `polish` / `redesign`: Touched files and concise summary of visual/UX improvements.
   - `critique`: Prioritized (`🔴 Critical`, `🟡 Polish`, `🟢 Minor`) `file:line` findings with concrete fixes.
   - `extract`: Extracted `DESIGN.md` summary and save location.
3. **🙋 Needs Your Input:** Decisions needed on visual direction, missing assets/copy, or save location (translated to the active response language); `"None"` if none.
