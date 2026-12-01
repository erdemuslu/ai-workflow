---
name: erdemuslu-diff-tasks
description: "Turn the active branch's changes into prospective issue tracker Tasks/Sub-Tasks (Jira, Linear, GitHub Issues) written as if before coding: product language, zero code references. Drafts only; writes to trackers only after confirmation."
---

# Reverse Code-to-Tasks Generator (`/erdemuslu-diff-tasks`)

## Objective
Read already-written code changes (branch commits + uncommitted working tree) **only to understand the feature/fix**, then write clean **Tasks or Sub-Tasks** (for Jira, Linear, or GitHub Issues) **as if the tickets were being created BEFORE any code was written**.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English).
> **Core Rules:**
> 1. **Zero Code References (Mandatory):** Never include file paths (`src/...`), component/hook/function names, variable names, CSS classes, or git commit references inside task titles, descriptions, or acceptance criteria.
> 2. **Prospective Tone (Pre-Coding Language):** Instead of past-tense changelog prose (*"Added Y to file X"*), write in forward-looking requirement language (*"Users should be able to..."*, *"The screen must display..."*).
> 3. **Safety Rule:** By default, output a structured **Markdown draft only**. Never create issues in Jira, Linear, or GitHub until the user explicitly confirms.

---

## Workflow

### 1. Resolve Target Base Branch & Extract Unified Diff
Auto-detect base branch (`development` → `develop` → `main` → `master` → `origin/HEAD`) unless explicitly specified, then capture both branch commits and uncommitted working-tree changes:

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

git log --oneline "$MERGE_BASE"..HEAD
git diff --stat "$MERGE_BASE"
git diff "$MERGE_BASE"
git ls-files --others --exclude-standard   # untracked: read contents as well
```

### 2. Determine Output Mode
- **Mode A — Standalone Tasks (no parent ticket provided):** Group changes into independent **Tasks** (or propose 1 Parent Task + Sub-Tasks if all changes belong to one cohesive feature).
- **Mode B — Sub-Tasks Under Existing Parent (e.g., `PROJ-123`, `#42`, issue URL, or parent title provided):**
  - If an issue tracker MCP/CLI (`gh issue view`, Atlassian/Linear MCP) is available, fetch the parent issue context so sub-tasks align with its scope.
  - Generate **only Sub-Tasks** mapped to that parent.

### 3. Logical Grouping & Product Translation Rules
- **Group by User / Functional Value, NOT by File:** Never produce file-level tasks. Combine related data, logic, and UI changes serving one product behavior into a single cohesive Task/Sub-Task.
- **Translate Code → Product Requirement:**
  - ❌ *Bad (Code-Referenced):* "Added `useSearchParams` to `FilterBar.tsx` and updated the `getOrders` hook."
  - ✅ *Good (Prospective / Product-Focused):* "Selected filters must stay synchronized with URL parameters so the active view is preserved on page refresh or link sharing."
- **Evidence-Based Acceptance Criteria:** Translate every implemented behavior, validation, loading/empty/error state, and edge-case guard into testable **product-level** acceptance criteria.

---

## Output Structure

Present the task breakdown in clean product & UX language with zero code/file references:

```markdown
# 📋 Task Breakdown Draft

- **Mode:** 🆕 Standalone Tasks / 🔗 Sub-Tasks under `<PROJ-123>`
- **Total:** `<N>` Task(s) / Sub-Task(s)

---

## 🔹 Task / Sub-Task 1: <Clear, Product-Oriented Title>
- **Goal & Context:** <Why this task exists and what user/business value it delivers (1-2 sentences, prospective tone)>
- **Scope (What Will Be Delivered):**
  - <User flow / behavior detail 1>
  - <User flow / behavior detail 2>
- **Acceptance Criteria:**
  - [ ] <Testable, user/product-facing criterion 1>
  - [ ] <Error / empty state / validation criterion 2>

## 🔹 Task / Sub-Task 2: <...>
...
```

*(End by asking whether the developer approves the breakdown and wants to create the tickets via an active issue-tracker integration if available.)*

---

**Closing rule:** Always end the response with a **🙋 Needs Your Input** section (translated to the active response language) consolidating every question or decision waiting on the user; if none, write "None".
