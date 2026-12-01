---
name: erdemuslu-review
description: "Strict review of the active changes (branch commits + uncommitted) against the base branch and .ai/spec.md: spec gaps, runtime bugs, contract breaks, type escapes, and architecture. Every finding is proven with a concrete trigger; ends with Approve / Request changes."
---

# Strict Code Reviewer (`/erdemuslu-review`)

## Stance
This review is the **last gate before merge**. Treat every changed hunk as broken until the code proves otherwise. The review is complete only when **every lens below has been applied to every changed hunk**, and every reported finding is either **proven** (a concrete trigger you can write down) or explicitly marked `[question]`. There is no cap on findings: report every verified one.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep code identifiers, file paths, and severity labels (`[blocker]`, `[major]`, `[minor]`, `[nit]`, `[question]`) in English.

Repo conventions (`CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`, ESLint/TS config) outrank personal preference. Formatting, whitespace, and import order belong to the linter and stay out of the review.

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
CURRENT_BRANCH="$(git branch --show-current 2>/dev/null || echo 'detached')"
UNCOMMITTED_COUNT=$(git status --porcelain | wc -l | tr -d ' ')
BRANCH_COMMITS_COUNT=$(git rev-list --count "$MERGE_BASE"..HEAD)

git diff "$MERGE_BASE"                      # branch commits + staged + unstaged
git ls-files --others --exclude-standard    # untracked: read these files in full too
```
If `CURRENT_BRANCH == TARGET_BRANCH` and the working tree is clean, report that there is nothing to review.

### 2. Read Before Judging
- Read **every changed file in full** at its current state, not only the diff hunks; read untracked files (excluding `.ai/`).
- For every changed or added exported function, hook, component prop, type, constant, and API call, open its **callers and consumers** (`git grep -n`). The question here is "does this change break what callers expect?"; the exhaustive blast-radius sweep lives in `erdemuslu-side-effects`.
- Read `.ai/spec.md` / `.ai/decisions.md` if present **and** their `Branch:` matches `CURRENT_BRANCH`; a mismatched spec belongs to another feature → skip Lens 0 and note why.

### 3. Lenses (apply each one to every hunk)

0. 📋 **Spec compliance** *(when spec is present)* — each `[x]` task is actually implemented; every UX/edge-case contract exists in code; files changed outside the spec's file map are justified or flagged as scope creep.
1. 🔴 **Runtime correctness** — null/undefined, falsy `0`/`''`/`NaN`, empty arrays/objects, off-by-one, boundary values; async: unhandled rejections, out-of-order responses overwriting newer state, missing abort/cleanup on unmount, stale closures, wrong/missing effect deps, render loops; double submit; the **error path** of every async call (what does the user see when it fails?).
2. 🔴 **Contract & regression** — changed signature/props/return/response shape → every caller updated; removed code paths still referenced; default values changed; behavior on base vs head (`git show "$MERGE_BASE:<path>"`).
3. 🟠 **Type safety** — every `any`, `as` cast, non-null `!`, `@ts-ignore` / `@ts-expect-error`, widened type, and unvalidated JSON/API/URL data requires visible justification; otherwise it is a finding.
4. 🟠 **Security quick pass** — `dangerouslySetInnerHTML`/`innerHTML`, user input reaching URLs/queries/redirects, secrets or PII in client code/logs. Deep audit → `erdemuslu-security-audit`.
5. 🟡 **Architecture & maintainability** — layering violations (UI calling API/storage directly), logic duplicating an existing helper (grep before accepting new code), speculative abstraction, data clumps / primitive obsession, repeated switches, misleading names, magic values, dead code, commented-out code, leftover `console.log` / `debugger` / `TODO`.
6. 🟡 **Performance** — new re-render triggers (unstable props/context values), O(n²) over lists, work per keystroke/stream chunk, heavy imports in shared bundles. For React/Next.js diffs, consult `erdemuslu-react-best-practices` (load only matching `references/*.md`) and cite rule IDs when applicable.

### 4. Verification Gate (mandatory)
Keep a candidate finding only if all hold; otherwise drop it (or downgrade to `[question]` when plausible but unprovable):
- **Claim matches code** — you opened the exact line (deps array, flags, import) and it says what you claim.
- **Introduced by this change** — not present on `MERGE_BASE`; pre-existing issues go to `[nit]` "out of scope" at most.
- **Concrete trigger** — the input/state/step sequence that produces the failure is written down.
- **Fix is correct** — compiles in this codebase, follows its patterns, introduces nothing new.

### 5. Severity & Verdict
| Label | Meaning |
|---|---|
| `[blocker]` | Guaranteed breakage, data loss, or security vulnerability if merged |
| `[major]` | User-visible bug or regression in a realistic scenario; missing spec behavior |
| `[minor]` | Limited-impact bug, edge case, unjustified type escape, fragile contract |
| `[nit]` | Optional improvement |
| `[question]` | Unclear intent; question for the author |

- Any `[blocker]` or `[major]` → ❌ **Request changes**
- Only `[minor]` / `[nit]` / `[question]` → ⚠️ **Approve with comments**
- Nothing → ✅ **Approve**

---

## Output Structure

```markdown
# 🔎 Code Review Report

- **Verdict:** ❌ Request changes / ⚠️ Approve with comments / ✅ Approve — <one-sentence rationale>
- **Findings:** <n> blocker · <n> major · <n> minor · <n> nit · <n> question
- **Scope:** `<CURRENT_BRANCH>` → `<TARGET_BRANCH>` · <X> commits + <Y> uncommitted files
- **Spec:** <X/N tasks, compliance summary> / none / belongs to another branch (skipped)
- **Reviewed Files:** ...

## Findings (by severity)

### [major] `path/to/file.tsx:42` — Short title
- **Trigger:** Concrete input/state/step sequence that reproduces the bug.
- **Impact:** User- or system-facing consequence.
- **Fix:**
  ```tsx
  // concrete code
  ```

## Filtered Candidates
- <candidate> — <why dropped (e.g., "pre-existing on base", "already in deps array")>

## 🙋 Needs Your Input
- <[question] items and decisions requiring user confirmation; "None" if none>
```
