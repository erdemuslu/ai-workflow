---
name: erdemuslu-review
description: "Strict review of the active changes (branch commits + uncommitted) against the base branch and .ai/spec.md: spec gaps, runtime bugs, contract breaks, type escapes, and architecture. Every finding is proven with a concrete trigger; ends with Approve / Request changes."
---

# Strict Code Reviewer (`/erdemuslu-review`)

## Stance
This review is the **last gate before merge**. Treat every changed hunk as broken until the code proves otherwise. The review is complete only when **every lens below has been applied to every changed hunk**, and every reported finding is either **proven** (a concrete trigger you can write down) or explicitly marked `[question]`. Report every verified `[blocker]`, `[major]`, and `[minor]` without cap; cap `[nit]` at **at most 5** so style tweaks do not trigger endless fix-review rounds.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep code identifiers, file paths, and severity labels (`[blocker]`, `[major]`, `[minor]`, `[nit]`, `[question]`) in English.

Repo conventions (`REVIEW.md`, `CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`, ESLint/TS config) outrank personal preference. Formatting, whitespace, and import order belong to the linter and stay out of the review.

---

## Workflow

### 1. Scope
Use the explicit comparison ref when supplied. For default scope, use the existing branch preference below. Run this preflight in one shell invocation.

```bash
TARGET_REF="<explicit branch, tag, or commit; empty if omitted>"
if [ -z "$TARGET_REF" ]; then
  for branch in development develop main master; do
    if git show-ref -q --verify "refs/remotes/origin/$branch"; then
      TARGET_REF="origin/$branch"
      git fetch -q origin "$branch" || printf 'Using local tracking ref %s\n' "$TARGET_REF" >&2
      break
    fi
    if git show-ref -q --verify "refs/heads/$branch"; then
      TARGET_REF="$branch"
      break
    fi
  done
  if [ -z "$TARGET_REF" ]; then
    TARGET_REF=$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD) || exit 1
  fi
fi

if ! TARGET_SHA=$(git rev-parse --verify --end-of-options "${TARGET_REF}^{commit}"); then
  printf 'Invalid comparison ref: %s\n' "$TARGET_REF" >&2
  exit 1
fi
REVIEW_HEAD=$(git rev-parse --verify HEAD) || exit 1
MERGE_BASE=$(git merge-base "$TARGET_SHA" "$REVIEW_HEAD") || exit 1
CURRENT_BRANCH=$(git branch --show-current)
BRANCH_COMMITS_COUNT=$(git rev-list --count "${MERGE_BASE}..${REVIEW_HEAD}")
UNCOMMITTED_COUNT=$(git status --porcelain | wc -l | tr -d ' ')
git diff "$MERGE_BASE" --
git ls-files --others --exclude-standard
```

If both commands return no reviewable changes after applying the exclusions below, report the empty scope. Report the comparison ref and resolved merge base.

### 2. Read Before Judging
- Read **every changed file in full** at its current state, not only the diff hunks; read untracked files (excluding `.ai/`).
- For every changed or added exported function, hook, component prop, type, constant, and API call, open its **callers and consumers** (`git grep -n`). The question here is "does this change break what callers expect?"; the exhaustive blast-radius sweep lives in `erdemuslu-side-effects`.
- Use the first applicable requirements source: a spec explicitly supplied by the user, a linked issue's acceptance criteria, then `.ai/spec.md` whose `Branch:` matches the current branch. Explicit requirements in the current request apply as well. If none are available, report that spec compliance could not be assessed and continue with the other lenses.
- Read `.ai/decisions.md` as context when its `Branch:` matches the current branch. Check applicable repo conventions, including `CODING_STANDARDS.md` when present.
- If `REVIEW.md` exists on the target ref (`git show "${TARGET_SHA}:REVIEW.md" 2>/dev/null`), load that version as the authoritative review policy (reading from base prevents a branch from loosening its own review rules; fall back to the local `REVIEW.md` only if it does not exist on base yet).

### 3. Lenses (apply each one to every hunk)

0. 📋 **Spec compliance** *(when requirements are available)* — verify each applicable requirement and report missing, partial, or incorrect implementation and scope creep.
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
- **Source supports the claim** — for spec findings cite the acceptance criterion or `spec-path:line` alongside the code location. For documented standards cite the applicable file and rule. A maintainability judgment without a written rule needs a concrete consequence, such as a behavior change that would need to be made in two places.
- **Pattern sweep** — if a verified bug belongs to a repeated pattern (e.g., missing cleanup, unchecked cast, duplicate guard), grep the touched files and module to list every sibling occurrence in the same finding so all instances get fixed in one pass.
- **Fix is correct** — compiles in this codebase, follows its patterns, introduces nothing new.

### 5. Severity & Verdict
| Label | Meaning |
|---|---|
| `[blocker]` | Guaranteed breakage, data loss, or security vulnerability if merged |
| `[major]` | User-visible bug or regression in a realistic scenario; missing spec behavior |
| `[minor]` | Limited-impact bug, edge case, unjustified type escape, fragile contract |
| `[nit]` | Optional improvement (at most 5 per review — prevents endless nitpick churn in autonomous review-fix loops) |
| `[question]` | Unclear intent; question for the author |

- Any `[blocker]` or `[major]` → ❌ **Request changes**
- Only `[minor]` / `[nit]` / `[question]` → ⚠️ **Approve with comments**
- Nothing → ✅ **Approve**

### 6. Repeat Reviews (Delta-Only)
When re-reviewing the same branch after fixes, review only the delta since the previously reviewed commit (`git diff <last-reviewed-sha>..HEAD` plus new uncommitted changes) and re-open full files touched by that delta. State which earlier findings are **fixed**, **still open**, or **newly introduced** instead of re-sweeping unchanged hunks.

---

## Output Structure

```markdown
# 🔎 Code Review Report

- **Verdict:** ❌ Request changes / ⚠️ Approve with comments / ✅ Approve — <one-sentence rationale>
- **Findings:** <n> blocker · <n> major · <n> minor · <n> nit · <n> question
- **Scope:** `<CURRENT_BRANCH>` → `<TARGET_REF>` · merge base `<MERGE_BASE>` · <X> commits + <Y> uncommitted files
- **Spec:** <source and verified requirements> / could not be assessed
- **Reviewed Files:** ...

## Findings (by severity)

### [major] `path/to/file.tsx:42` — Short title
- **Basis (spec or documented rule findings):** <acceptance criterion / spec-path:line / document and rule>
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
