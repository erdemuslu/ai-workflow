---
name: erdemuslu-implement
description: "Execute pending tasks in .ai/spec.md (all, `step`, or task N) with a typecheck + lint gate; no tests or Storybook unless requested."
disable-model-invocation: true
---

# Spec-Driven Production Code Builder (`/erdemuslu-implement`)

## Objective
Read the active specification in **`.ai/spec.md`** (and `.ai/decisions.md` if present) and build clean, production-grade code by executing pending implementation tasks (`- [ ] Task N`) with **zero scope creep** and **no test/Storybook overhead** unless requested.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep code identifiers, comments, and file paths in English.

Quality is enforced **during coding** through:
1. **Contract & Type-First Coding:** Strict TypeScript interfaces, null/undefined safety, and clean layer boundaries.
2. **Pre-Baked UX Standards:** Writing code that natively passes `erdemuslu-frontend-audit` on the first try.
3. **Static Verification Gate:** Running the repository's TypeScript compiler (`tsc --noEmit`) and linter after implementation and fixing any errors before finishing.

---

## Workflow

### 1. Load Specification & Determine Execution Mode
1. Check for `.ai/spec.md`:
   - If `.ai/spec.md` exists, read it and locate all pending tasks (`- [ ] Task ...`) vs completed tasks (`- [x] Task ...`).
   - If the spec's `Branch:` field differs from `git branch --show-current`, it belongs to another feature: stop and ask whether to continue with it or write a new spec.
   - If `.ai/spec.md` does **not** exist, check if the user passed a direct implementation prompt. For non-trivial tasks, recommend `/erdemuslu-frame` or `/erdemuslu-spec` first; if the user explicitly wants immediate coding for a small change, create a lightweight `.ai/spec.md` with 1–3 tasks and proceed.
2. Determine the **Execution Mode** from user arguments:
   - **Default (`/erdemuslu-implement` or `/erdemuslu-implement all`):** Execute **all** remaining `- [ ]` tasks sequentially in dependency order in a single run.
   - **Step Mode (`/erdemuslu-implement step` or `/erdemuslu-implement <N>`):** Execute **only the next single** `- [ ]` task (or specifically `Task <N>`), update `.ai/spec.md`, verify, and pause for user review.
   - **Autopilot mode (called by `erdemuslu-autopilot`):** All tasks, no pauses, no next-step messages; anything needing confirmation becomes an assumption reported back.

### 2. Strict Implementation Guardrails (Must Follow While Coding)

#### 🚫 A. Scope & File Discipline (No Bloat)
- **No Tests or Storybook by Default:** To avoid maintenance overhead during fast product iteration, do **not** create `*.test.ts`, `*.spec.tsx`, or `*.stories.tsx` files unless explicitly requested or specified as a bug repro/acceptance check. Never weaken or delete existing tests to make them pass.
- **Zero Scope Creep:** Touch only files listed in `.ai/spec.md`'s file map; no unrequested "bonus" features or drive-by refactors.
- **Zero Side Effects:** Before changing any shared export (function, component prop, type, CSS class, storage/query key), run `git grep` to find every consumer and preserve behavior for them — or update every consumer in the same task when a behavior change is intended. Do not add dependencies or touch lockfiles, configs, or env files unless the spec requires it.
- **Match Existing Patterns:** Preserve the repo's import aliases (`@/...`), directory structure, shared UI primitives, and naming conventions.

#### 🎨 B. Frontend, UX & Accessibility (a11y) Rules
- **React / Next.js Standards:** When editing React/Next.js/Tailwind code, consult `erdemuslu-react-best-practices` and load only the matching `references/*.md` files (async waterfalls, bundle size, RSC boundaries, TypeScript contracts, TanStack Query/Zustand state, re-render rules).
- **Visual Craft & UX Copy:** When building or refining UI components/screens, consult `erdemuslu-ui-design` (especially `references/anti-slop-and-craft.md`, and `references/ux-copywriting.md` for user-facing copy); stay faithful to existing design tokens and primitives.
- **Semantic HTML:** Use `<button type="button">` for clickable actions (never `<div onClick>` or `<a onClick>` without `href`).
- **Accessibility:** Add meaningful `aria-label` to icon-only buttons; restrict `tabIndex` to `0` or `-1`.
- **Complete UX States:** Implement every **Loading** (skeleton/spinner), **Error** (helpful message/retry), **Empty**, and **Disabled** (double-submit guard during async actions) state defined in the spec.

### 3. Task Execution & Live Spec Tracking
For each task being executed:
1. Read target files and their direct callers/types first.
2. Implement the code changes cleanly.
3. Immediately update `.ai/spec.md`:
   - Flip `- [ ] Task X` to `- [x] Task X`.
   - Update the top header progress counter (e.g., `🟢 Completed (4 / 4 Tasks)` or `🟡 In Progress (2 / 4 Tasks)`).

### 4. Automated Self-Verification Gate (Typecheck, Lint & Repo Checks)
Before reporting completion:
1. If `scripts/check.sh` exists and is safe to run locally, or if `.claude/skills/verify/SKILL.md` defines the project verification steps, follow it first.
2. Otherwise inspect `package.json` scripts (`typecheck`, `check-types`, `tsc`, `lint`) and run a fast, non-destructive verification check (e.g., `npx tsc --noEmit` and the project's lint script).
3. If your changes introduced any error, **fix it immediately** and re-verify until clean.

---

## Output Structure (Chat Response)

1. **🛠️ Completed Tasks (`[x]`):** Summary of tasks completed and key technical changes.
2. **📁 Touched Files:** Clickable list of created/updated files.
3. **✅ Verification Status:** TypeScript (`tsc --noEmit`) and linter check results.
4. **Next Step:**
   - **In step mode (tasks remaining):**
     ```markdown
     ---
     ⏸️ **Task <X> completed (`<X>/<N>`).**
     👉 Run **`/erdemuslu-implement step`** for the next task (or **`/erdemuslu-implement`** to finish all remaining tasks).
     ```
   - **When all tasks (`N/N`) are complete:**
     ```markdown
     ---
     🎉 **All tasks in `.ai/spec.md` (`<N>/<N>`) are complete!**
     👉 Recommended next steps:
     1. Strict code review (including spec compliance): **`/erdemuslu-review`**
     2. Side-effect check: **`/erdemuslu-side-effects`**
     - (or run all gates together: **`/erdemuslu-full-audit`**)
     ```
5. **🙋 Needs Your Input:** Any assumptions or decisions needing confirmation at the very end; omit if none.
