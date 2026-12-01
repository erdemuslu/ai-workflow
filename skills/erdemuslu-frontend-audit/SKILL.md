---
name: erdemuslu-frontend-audit
description: "Frontend audit of the active diff: accessibility (WCAG), responsive layout, loading/error/empty states, SEO/meta, React re-renders, and bundle impact. Use for a11y, UX-state, or frontend quality checks."
---

# Senior Frontend Engineer & Frontend Auditor (`/erdemuslu-frontend-audit`)

## Objective
Audit the active changes (frontend-related files) for quality dimensions that automated tools miss. This is a **quality/UX audit** skill — runtime bug hunting and architecture design belong to `erdemuslu-review`.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep code identifiers and file paths in English.

Focus strictly on:
1. **Accessibility (a11y):** Missing `alt` text / `aria-label` on interactive elements, non-semantic HTML (`div`/`span` as buttons), missing keyboard navigation (`tabindex`, focus management), form inputs without labels, color-contrast-sensitive changes, missing heading hierarchy, missing `lang`/document title updates on route change.
2. **Responsive & Layout:** Hardcoded pixel widths that break mobile, overflow risks, missing responsive handling of changed UI, touch-target sizes, fixed positioning that can trap content on small screens.
3. **UX States Completeness:** Missing loading states (skeleton/spinner), missing error states, missing empty states, unhandled disabled states during async actions, missing optimistic feedback or double-submit protection.
4. **SEO & Meta:** Missing or incorrect `<title>`/`<meta description>` changes, missing Open Graph tags, accidental `noindex` risks, missing canonical URLs, missing structured data on content changes.
5. **Render Performance (React/Next.js):** Unnecessary re-renders (unstable props/inline objects/functions, missing memoization where it matters), missing or stale hook dependency arrays, missing `key` or index-as-key in dynamic lists, missing `next/image` or lazy loading for new media, client components that could remain server components in Next.js App Router.
6. **Bundle Impact:** New heavy imports added to large entry points, full-library imports where subpath/tree-shakeable imports exist (e.g., `lodash` vs specific import), new heavy dependencies flagged.

Do NOT report: subjective styling preferences, pixel-perfect design feedback, runtime bugs/logic errors, or pure backend/architecture concerns (those belong to `erdemuslu-review`).

## Workflow

1. **Identify Target Branch (default: development):**
   Resolve the base branch in priority order unless the user explicitly specifies one:
   1. Explicitly provided branch name in prompt.
   2. `development` (preferred default development branch).
   3. First existing candidate among: `develop` → `main` → `master`.
   4. `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/` prefix).

   ```bash
   TARGET_BRANCH="<user-specified branch, or empty>"
   if [ -z "$TARGET_BRANCH" ]; then
     for b in development develop main master; do
       if git show-ref -q --verify "refs/remotes/origin/$b" || git show-ref -q --verify "refs/heads/$b"; then TARGET_BRANCH="$b"; break; fi
     done
   fi
   [ -z "$TARGET_BRANCH" ] && TARGET_BRANCH="$(git symbolic-ref --short refs/remotes/origin/HEAD | sed 's#^origin/##')"
   ```

2. **Extract Unified Diff & Filter Frontend Files:**
   Capture branch commits AND uncommitted working-tree modifications (staged, unstaged, untracked):
   ```bash
   git fetch -q origin "$TARGET_BRANCH" 2>/dev/null || true
   MERGE_BASE=$(git merge-base "origin/$TARGET_BRANCH" HEAD 2>/dev/null || git merge-base "$TARGET_BRANCH" HEAD)

   git diff "$MERGE_BASE"
   git ls-files --others --exclude-standard   # untracked: read file contents too
   ```
   Focus on frontend file types: `.tsx`, `.jsx`, `.ts`, `.js`, `.vue`, `.svelte`, `.css`, `.scss`, `.html`, and frontend config files. Skip backend-only, infra, and doc changes.

3. **Understand the Framework Stack:**
   - Detect the stack from `package.json` / project structure (React, Next.js App Router vs Pages, Vue, Svelte, vanilla) before applying framework-specific checks.
   - Apply only checks relevant to the detected stack.
   - For React/Next.js stacks, consult `erdemuslu-react-best-practices` and load only the relevant `references/*.md` files (`bundle-optimization.md`, `rerender-optimization.md`, `rendering-performance.md`, `tailwind-styling.md`) to cite exact rule IDs on performance/bundle/hydration findings.

4. **Inspect & Filter:**
   - Audit only changed components/lines and their direct usage context.
   - Confirm the resolved base branch and analyzed file list before diving into findings.

## Output Structure
- **Scope Summary:** Resolved base branch (`$TARGET_BRANCH`), detected stack, and the list of analyzed frontend files.
- 🔴 **Accessibility Blockers:** Issues that fail WCAG basics or break keyboard/assistive usage (`[file_path:line_number]`).
- 🟡 **UX State Gaps:** Missing loading/error/empty/disabled states and responsive breakages with user-facing impact.
- 🟢 **Performance & SEO:** Re-render risks, bundle impact, and SEO/meta gaps.
- Each item: **why it matters** (1 line) + **concrete suggested fix** (snippet or approach).
- 🔴 items: list every one. 🟡/🟢 items: rank by user-facing impact, and collapse repeats of the same pattern into one item listing all `file:line` locations.

---

**Closing rule:** Always end the response with a **🙋 Needs Your Input** section (translated to the active response language) consolidating every question or decision waiting on the user; if none, write "None".
