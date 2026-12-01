---
name: erdemuslu-side-effects
description: "Side-effect and blast-radius check of the active changes: finds every consumer of each changed shared symbol, component, style, data key, route, config, or dependency and verifies previously working flows still behave the same. Use after implement/review, before PR or QA."
---

# Side-Effect & Blast-Radius Guard (`/erdemuslu-side-effects`)

## Objective
Prove the change alters **only what it intends to**. Done when every changed **surface** (step 2) has **every consumer** in the repo listed and each one marked with evidence:
- ✅ **Unaffected** — behavior for this consumer is unchanged
- ⚠️ **Intentionally changed** — behavior changes on purpose (per spec/ticket) → QA must know
- 🔴 **Broken** — previously working behavior breaks

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep code identifiers and file paths in English.

Read-only by default: report and propose fixes; apply them only when the user (or `erdemuslu-autopilot`) asks.

---

## Workflow

### 1. Scope
```bash
TARGET_BRANCH="<user-specified branch, or empty>"
if [ -z "$TARGET_BRANCH" ]; then
  for b in development develop main master; do
    if git show-ref -q --verify "refs/remotes/origin/$b" || git show-ref -q --verify "refs/heads/$b"; then TARGET_BRANCH="$b"; break; fi
  done
fi
[ -z "$TARGET_BRANCH" ] && TARGET_BRANCH="$(git symbolic-ref --short refs/remotes/origin/HEAD | sed 's#^origin/##')"

git fetch -q origin "$TARGET_BRANCH" 2>/dev/null || true
MERGE_BASE=$(git merge-base "origin/$TARGET_BRANCH" HEAD 2>/dev/null || git merge-base "$TARGET_BRANCH" HEAD)
git diff --name-status "$MERGE_BASE"
git diff "$MERGE_BASE"
git ls-files --others --exclude-standard    # untracked: read these files too
```

### 2. Extract Changed Surfaces
Walk the diff and list every surface that code *outside the changed lines* can depend on:
- **Code exports:** functions, hooks, components, types, constants — signature, defaults, return shape, thrown errors, sync ↔ async, timing (debounce, effect order).
- **Shared UI:** props and their defaults, DOM structure, `className`/`data-*`/`id` hooks used by styles, tests, analytics, or `querySelector`.
- **Styles:** global CSS, CSS variables, Tailwind config/tokens, reused class names, z-index/stacking.
- **Data & state:** API request/response shapes, query keys and invalidation, store slices/selectors, `localStorage`/`sessionStorage`/cookie keys, URL search params.
- **Routing:** routes, redirects, middleware/auth guards, layouts, metadata.
- **Config & env:** `next.config`, `tsconfig`, ESLint, env var names/defaults, feature flags.
- **Dependencies:** `package.json` / lockfile changes — a version bump touches every importer.
- **Side channels:** analytics events, i18n keys, logging, global listeners, module-level singletons.

### 3. Find Every Consumer
For each surface, search the **entire repo**, not just the diff: `git grep -n "<symbol|key|class>"`. Include re-exports and barrel files (`index.ts`), string-keyed/dynamic usage, and sibling apps/packages in a monorepo.

### 4. Verify Each Consumer
Open each usage and compare base vs head behavior **for that consumer's actual inputs** (`git show "$MERGE_BASE:<path>"` for the old version). Check branches that consumer hits: SSR vs CSR (hydration), mobile vs desktop, roles, feature flags, empty/error data.

### 5. Run Repo-Wide Gates (existing scripts only)
From `package.json`: run existing typecheck, lint, and test scripts (this skill writes no new tests). Run the build too when the change touches config, dependencies, routing, or global styles. A failure in an **untouched** file is a side effect.

### 6. Workspace Hygiene
`git status --porcelain` must contain only intended files:
- no unrelated formatting churn, lockfile or config edits, or new dependencies not called for by the spec/task;
- no leftover debug logs, prototype routes, temp files, or `.env*` edits.

---

## Output Structure

```markdown
# 🧯 Side-Effect Analysis

- **Scope:** `<branch>` → `<TARGET_BRANCH>` · <n> changed surfaces · <n> consumers verified
- **Result:** 🟢 No side effects / 🟡 Intentional behavior changes / 🔴 Broken flows detected

| Changed Surface | Consumer (`file:line`) | Status | Evidence |
| :--- | :--- | :---: | :--- |
| `formatPrice()` return type | `src/cart/Summary.tsx:31` | ✅ | Only consumed via `.toString()` |

## 🔴 Broken Flows
- **[file:line] <title>:** Before/after behavior difference + concrete fix.

## ⚠️ Intentional Behavior Changes (Notify QA)
- <which flow changed and how>

## ✅ Repo-Wide Gates
- Typecheck / Lint / Test / Build: <results>
- Workspace hygiene: <only intended files?>

## 🙋 Needs Your Input
- <items requiring a decision; "None" if none>
```
