---
name: erdemuslu-full-audit
description: "Pre-PR 360° gate: runs erdemuslu-review, erdemuslu-side-effects, erdemuslu-frontend-audit, and erdemuslu-security-audit on the active changes and merges them into one executive scorecard with a Ready / Needs Attention / Blocked verdict."
disable-model-invocation: true
---

# Master Quality & Security Gate Orchestrator (`/erdemuslu-full-audit`)

## Objective
Run four specialized audits on the same changeset and deliver one consolidated **Executive Readiness Report**. Each audit's criteria live in its own skill — this orchestrator only scopes, dispatches, and merges:

1. 🔵 **`erdemuslu-review`** — spec compliance, runtime bugs, architecture
2. 🟣 **`erdemuslu-frontend-audit`** — a11y, responsive, UX states, render performance, SEO
3. 🟠 **`erdemuslu-security-audit`** — secrets, injection, auth, data exposure
4. 🧯 **`erdemuslu-side-effects`** — every consumer of changed shared surfaces, repo-wide gates, workspace hygiene

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep code identifiers, file paths, and verdict badges (`BLOCKED`, `NEEDS ATTENTION`, `READY FOR PR`) clear and consistent.

---

## Workflow

### 1. Scope
Resolve the base branch and changeset once so all four audits evaluate the exact same scope:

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
```

If `CURRENT_BRANCH == TARGET_BRANCH` and the working tree is clean, report that there is nothing to audit.

### 2. Dispatch
- **Sub-agents available (Claude Code / Antigravity):** Spawn 4 sub-agents in parallel. Pass each one `TARGET_BRANCH`, `MERGE_BASE`, and instructions to load and follow its skill's `SKILL.md` end to end. Fresh contexts prevent one audit's checklist from crowding out another's.
- **No sub-agents:** Load each skill's `SKILL.md` and run them sequentially on the same scope.
- No frontend files in the changeset → mark the frontend audit `⚪ Skipped`.

### 3. Merge
Every finding from every audit appears in the report. Deduplicate findings reported by multiple audits at the same `file:line` (keeping the higher severity) and rank them on the shared 3-tier scale below.

---

## Output Structure

```markdown
# 🛡️ 360° Full Audit Report

- **Base Branch:** `<TARGET_BRANCH>`
- **Active Branch:** `<CURRENT_BRANCH>`
- **Scope:** `<X>` branch commits + `<Y>` uncommitted file changes

---

### 🚦 PR & Release Verdict
<!-- Pick one based on findings: -->
<!-- 🔴 [BLOCKED] Critical runtime bug, security vulnerability, or broken side effect found. Cannot merge until fixed. -->
<!-- 🟡 [NEEDS ATTENTION] No critical blockers, but UX, architecture, or a11y improvements are needed. -->
<!-- 🟢 [READY FOR PR] Code is secure, solid, and clean; ready to open a PR. -->

---

### 📊 Audit Scorecard

| Audit Area | Status | Summary |
| :--- | :---: | :--- |
| 🛡️ **Security** | 🟢 Clean / 🔴 X Issues | ... |
| 🐞 **Correctness & Bugs** | 🟢 Clean / 🔴 X Issues | ... |
| 🏗️ **Architecture & Quality** | 🟢 Clean / 🟡 X Issues | ... |
| 🎨 **Frontend & UX (UI/a11y)** | 🟢 Clean / 🟡 X Issues / ⚪ Skipped | ... |
| 🧯 **Side Effects** | 🟢 None / 🟡 Intentional / 🔴 X Broken | ... |

---

### 🔍 Prioritized Findings

#### 🔴 Tier 1: Critical Bugs, Security & Broken Flows
- **[file:line] Title:** Why it is critical (1 sentence) + concrete fix/code snippet.

#### 🟡 Tier 2: Architecture, UX, a11y & Performance
- **[file:line] Title:** Impact (1 sentence) + recommended approach.

#### 🟢 Tier 3: Clean Code & Polish
- **[file:line] Title:** Short suggestion.
```

End the reply with **🙋 Needs Your Input** (translated to the active response language): every `[question]` and decision surfaced across the audits ("None" if none).
