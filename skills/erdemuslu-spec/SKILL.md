---
name: erdemuslu-spec
description: "Turn locked decisions (.ai/decisions.md or the prompt) into .ai/spec.md: file map, TypeScript contracts, UX/edge-case contract, and ordered atomic tasks for erdemuslu-implement."
---

# Technical Spec & Atomic Task Architect (`/erdemuslu-spec`)

## Objective
Transform product decisions and codebase reality into a single, execution-ready blueprint at **`.ai/spec.md`** that combines:
1. **The Technical Specification (`/to-spec`):** Exact architecture, target files, TypeScript contracts/interfaces, state flow, and UX/edge-case requirements.
2. **The Atomic Implementation Tasks (`/to-tickets`):** Small, sequential, dependency-ordered coding tasks (`[ ] Task 1` ... `[ ] Task N`) that an AI agent can execute cleanly in `/erdemuslu-implement` without context overload or hallucination.

> **Language Rule:** Respond and write `.ai/spec.md` in the language of the user's prompt or active conversation (default: English). Keep code identifiers and file paths in English.
> **Scope Rule:** To avoid maintenance overhead during fast iteration, do **not** add Unit/E2E Test or Storybook (`*.stories.tsx`) tasks unless explicitly requested (or needed for a bug repro / high-risk migration acceptance check). Use TypeScript type safety (`tsc --noEmit`), linter compliance, repo `scripts/check.sh` / `.claude/skills/verify/SKILL.md` (when present), and UX state completeness as done criteria.

---

## Workflow

### 1. Initialize `.ai/` & Read Inputs
Ensure `.ai/` exists and is ignored in local Git metadata:

```bash
mkdir -p .ai
# worktree-safe: .git may be a file, always use git-common-dir
EXCLUDE="$(git rev-parse --path-format=absolute --git-common-dir)/info/exclude"
grep -qxF ".ai/" "$EXCLUDE" 2>/dev/null || echo ".ai/" >> "$EXCLUDE"
```

- **Check `.ai/decisions.md` and `.ai/docs/`:** If present, read all locked decisions from `/erdemuslu-frame` and any relevant analysis docs in `.ai/docs/` from `/erdemuslu-doc`.
- **If `.ai/decisions.md` does not exist:** Extract requirements directly from the current conversation / user prompt. If there is a showstopper ambiguity, ask at most 1–2 quick clarifying questions before generating the spec.
- **Autopilot mode (called by `erdemuslu-autopilot`):** Ask nothing; resolve ambiguities with the safest assumption, list them under `## 6. Assumptions & Open Questions` at the end of the spec, and skip the chat next-step guide.

### 2. Deep Codebase Mapping
Inspect the exact files that will be created or modified:
- Verify import paths, existing utility helpers, shared UI components, API client patterns, and TypeScript types so the spec references **real file paths and symbols** (zero invented abstractions).
- Check how similar features are structured in the repository to preserve 100% architectural consistency.

### 3. Generate `.ai/spec.md` (Spec + Atomic Tasks)
Write the complete specification to `.ai/spec.md` using the following structure:

```markdown
# 📐 Technical Specification & Build Plan (Spec & Tasks)

- **Feature:** <Feature Title>
- **Branch:** `<active-branch>`
- **Status:** 🟡 Ready to Build (`0 / N` Tasks Completed)

---

## 1. Goal & Scope Summary
- **Problem / Need:** (1–2 sentences)
- **Solution Summary:** (1–2 sentences)
- **Out of Scope:**
  - Unit/E2E tests and Storybook excluded unless requested.
  - <Other areas explicitly untouched in this iteration>

---

## 2. Affected File Map
- `[NEW]` `src/.../file.ts` — <Brief responsibility>
- `[UPDATE]` `src/.../existingFile.tsx` — <What changes>

---

## 3. Data Models, Type Contracts & State Flow
```typescript
// Core TypeScript interfaces / types to add or update
```
- **API / Data Source:** Endpoint, service function, or query key.
- **State Management:** Local state / URL state / Global store / Server state choice and rationale.

---

## 4. UX, Accessibility (a11y) & Edge-Case Contract
- **Loading State:** ...
- **Error State:** ...
- **Empty State:** ...
- **Validation & Edge Cases:** (Null/empty data, double-submit protection, mobile layout, keyboard/a11y)

---

## 5. Atomic Implementation Tasks
> `/erdemuslu-implement` executes these tasks top to bottom and checks each completed item as `[x]`.

### - [ ] Task 1: <Title — e.g. Type Definitions & Service/API Layer>
- **Files:** `path/to/file.ts`
- **Changes:**
  - ...
- **Done Criteria:** Types compile cleanly with zero breaking contract changes.

### - [ ] Task 2: <Title — e.g. Hook / Business Logic & State>
- **Files:** `path/to/useFeature.ts`
- **Changes:**
  - ...
- **Done Criteria:** Edge cases and error paths are handled cleanly.

### - [ ] Task 3: <Title — e.g. UI Components & UX States>
- **Files:** `path/to/Component.tsx`
- **Changes:**
  - ...
- **Done Criteria:** Loading/Empty/Error states, semantic HTML (`<button type="button">`, `aria-label`), and responsive layout are complete.

### - [ ] Task 4: <Title — e.g. Page/Route Integration & Final Gate>
- **Files:** `path/to/page.tsx`
- **Changes:**
  - ...
- **Done Criteria:** End-to-end flow wired up; typecheck and lint pass with zero errors.
```

*(Keep task count between **2 and 6** depending on size. Do not artificially split tiny changes; for larger features, keep each task single-responsibility.)*

---

## Output Structure (Chat Response)

After writing `.ai/spec.md`, present a concise executive summary in chat:
1. **📄 `.ai/spec.md` Created:** File count and concise list of generated task titles.
2. **Next Step Guide** (block below).
3. **🙋 Needs Your Input:** Any assumptions or items requiring confirmation at the very end; omit if none.

**Next Step Guide:**

```markdown
---
✅ **Specification and task plan saved to `.ai/spec.md`.**

💡 **Tip:** All state is safely persisted in `.ai/spec.md`, so you can continue directly — or optionally run **`/clear`** if the planning thread ran very long.

👉 **To start building:**
- Build all tasks sequentially: **`/erdemuslu-implement`**
- Build step by step (pause after each task): **`/erdemuslu-implement step`**
```
