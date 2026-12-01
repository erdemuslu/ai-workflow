---
name: erdemuslu-qa-flow
description: "Turn the active branch's changes into step-by-step QA user flows: affected routes, prerequisites, steps, expected results, and edge cases. Use for QA handoff or test scenarios."
---

# QA User-Flow & Test Plan Specialist (`/erdemuslu-qa-flow`)

## Objective
Analyze the architectural and UI changes on the active branch against the base branch (default: `development`), and generate an end-to-end, step-by-step **QA User Flow & Test Plan**.

The output is written for QA engineers and testers so they can immediately walk through the exact user journey (*Login → Navigate → Trigger action → Verify expected outcome*), understand what changed under the hood, and validate both happy paths and edge cases.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep routes, field names, and file paths in English.

---

## Core Rules & Execution Scope
1. **Branch Diffing:** Unless explicitly instructed otherwise, compare the **current active branch** against `development` (with automatic fallback to `develop` → `main` → `master` → `origin/HEAD`).
2. **Unified Scope:** Capture both branch commits ahead of `MERGE_BASE` AND uncommitted working-tree changes (`staged`, `unstaged`, `untracked`).
3. **Architectural Mapping:** Trace changed files (pages/routes, layouts, components, forms, Server Actions, API routes, middleware) to determine:
   - Which URLs / screens are affected?
   - What user roles or authentication states are required?
   - Which UI actions trigger which state or network mutations?
4. **QA-Friendly Clarity:** Keep technical summaries concise and functional; prioritize concrete testing steps, sample test data, and clear expected outcomes.

---

## Workflow

### 1. Identify Target Base Branch & Scope
```bash
TARGET_BRANCH="<user-specified branch, or empty>"
if [ -z "$TARGET_BRANCH" ]; then
  for b in development develop main master; do
    if git show-ref -q --verify "refs/remotes/origin/$b" || git show-ref -q --verify "refs/heads/$b"; then TARGET_BRANCH="$b"; break; fi
  done
fi
[ -z "$TARGET_BRANCH" ] && TARGET_BRANCH="$(git symbolic-ref --short refs/remotes/origin/HEAD | sed 's#^origin/##')"
```

### 2. Extract Unified Diff (Branch Commits + Working Tree Changes)
```bash
git fetch -q origin "$TARGET_BRANCH" 2>/dev/null || true
MERGE_BASE=$(git merge-base "origin/$TARGET_BRANCH" HEAD 2>/dev/null || git merge-base "$TARGET_BRANCH" HEAD)

CURRENT_BRANCH="$(git branch --show-current 2>/dev/null || echo 'detached')"
UNCOMMITTED_COUNT=$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')
BRANCH_COMMITS_COUNT=$(git rev-list --count "$MERGE_BASE"..HEAD 2>/dev/null || echo 0)

git diff --name-status "$MERGE_BASE"
git diff "$MERGE_BASE"
git ls-files --others --exclude-standard   # untracked: read file contents too
```

- If `CURRENT_BRANCH == TARGET_BRANCH` and the working tree is clean, inform the user that there are no active changes to analyze.

### 3. Architectural & User Journey Analysis
Inspect the diff to map out the user-facing surface:
1. **Routing & Pages:** Added/modified/removed routes, layouts, navigation menus, headers, sidebars.
2. **User Interactions & Forms:** Buttons, modals, drawers, inputs, selects, uploaders, drag-and-drop, and validation rules.
3. **Authentication & Authorization:** Required roles, session state, middleware redirects, subscription/plan gates.
4. **Backend Actions & State Mutations:** Server Actions, API endpoints, mutations, loading states, disabled states, toasts, redirects.
5. **Edge Cases & Failure Modes:** Invalid input, network/500 errors, unauthorized access, empty states, double submit, responsive boundaries.

---

## Output Structure

```markdown
# 📋 QA Test Plan & User Flow Report

- **Active Branch:** `<CURRENT_BRANCH>`
- **Base Branch:** `<TARGET_BRANCH>`
- **Change Scope:** `<X>` commits + `<Y>` uncommitted file changes
- **Affected Routes / Modules:** `<e.g. /dashboard/settings, /auth/login>`

---

### 🗺️ Test Summary & Flow Map

| Flow # | Flow Name | Affected Page / URL | Required Role | Priority |
| :---: | :--- | :--- | :--- | :---: |
| 1 | Update User Profile | `/settings/profile` | Authenticated User | 🔴 High |
| 2 | Add New Address Form | `/checkout/address` | Guest / Customer | 🟡 Medium |

---

### 🧪 Detailed User Flows & Test Scenarios

<!-- Repeat for each affected feature/flow: -->

#### 🔹 Flow 1: <Flow / Feature Title>

##### 1. Change Summary (Architectural & Functional)
- **Summary:** `<Which component, page, or endpoint changed and what it does in 2–3 crisp sentences>`
- **Affected Files:** `[path/to/Component.tsx]`, `[path/to/page.tsx]`

##### 2. What Are We Testing? (Test Scope & Objective)
- `<Core business logic and success criteria QA should verify>`

##### 3. Prerequisites & Test Data
- **User State:** `<e.g. Logged in as standard user / Admin role required>`
- **Setup:** `<e.g. Cart has at least 1 item / Profile has no saved phone number>`
- **Sample Test Data:**
  - Valid Data: `<e.g. Name: 'Alex', Email: 'test@example.com'>`
  - Invalid Data: `<e.g. Invalid email: 'test@invalid', string > 50 chars>`

##### 4. Step-by-Step QA User Flow
1. **Step 1 (Entry):** Open `/<login>` and sign in with `<role>` credentials.
2. **Step 2 (Navigation):** Click `<Target Menu>` in navigation to open `/<target-url>`.
3. **Step 3 (Interaction):** Locate `<Component/Form>` and enter `<specified values>`.
4. **Step 4 (Submit):** Click `"<Save/Submit>"`.
5. **Step 5 (Expected Result):**
   - A `"<Success>"` toast/banner appears.
   - Refreshing the page preserves the updated value.
   - In DevTools Network tab, `<POST /api/...>` returns `200 OK`.

##### 5. Edge Cases & Regression Risks
- ⚠️ **Form Validation:** Inline error messages display for empty or malformed inputs.
- ⚠️ **Double Submit:** Rapid clicks disable the submit button and prevent duplicate requests.
- ⚠️ **Mobile & Responsive:** No horizontal overflow or clipped buttons at `375px` width.
- ⚠️ **Unauthorized Access:** Visiting the URL while logged out redirects to `/login`.

---

### 🛡️ QA Sign-Off Checklist
- [ ] Happy path completed end to end.
- [ ] Validation and error messages display accurate copy.
- [ ] Network failure / 500 error shows an error state without locking the UI.
- [ ] Zero new red console errors (`Uncaught Error`, `Hydration Mismatch`).
```

---

**Closing rule:** Always end the response with a **🙋 Needs Your Input** section (translated to the active response language) consolidating every question or decision waiting on the user; if none, write "None".
