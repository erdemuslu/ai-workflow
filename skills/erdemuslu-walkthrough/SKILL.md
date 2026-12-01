---
name: erdemuslu-walkthrough
description: "Walk the developer through what was built on the active branch: logical build order, key functions, why each choice was made, and gotchas to verify before commit/PR."
---

# Post-Implementation Developer Walkthrough (`/erdemuslu-walkthrough`)

## Objective
Eliminate "agent code blindness" after a feature or fix is built. Instead of forcing the developer to read a raw `git diff` file by file, walk them through **what was built, in logical execution order, why specific architectural or coding decisions were made, and what subtle assumptions deserve a second look**.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep code identifiers and file paths in English.
> **Scope Rule:** Read-only handoff/debrief skill; never modifies code. Every claim must cite real `[file:line]` anchors.

---

## Workflow

### 1. Resolve Target Base Branch & Extract Unified Diff
Auto-detect base branch (`development` → `develop` → `main` → `master` → `origin/HEAD`) and gather both committed branch changes and uncommitted working-tree changes (staged, unstaged, untracked):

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

git diff --stat "$MERGE_BASE"
git diff "$MERGE_BASE"
git ls-files --others --exclude-standard   # untracked: read file contents too
```

- Check if `.ai/decisions.md` or `.ai/spec.md` exists; if so — and its `Branch:` field matches the current branch — read them to surface the original intent and explain any deviations made during implementation.
- **Source every "why":** Tag each rationale as `(recorded)` when sourced from decisions/spec, a commit message, a code comment, or this conversation, and as `(inferred)` when inferred from code. Put inferred rationales in Section 3 for confirmation.

### 2. Reconstruct the Logical Story (Not Alphabetical Order)
Group changes into a **natural reading order** (typically: Data/Types → Service/API → State/Hook → UI/Page → Wiring/Config) and inspect:
1. **Key Functions & Building Blocks:** What each new/modified function or hook does and how it connects to existing repo utilities.
2. **Architectural & Coding Decisions ("Why?"):** Where a non-obvious choice was made (e.g., URL state vs Zustand, `useMemo` vs derived variable, reusing an existing helper vs writing a new one, error handling strategy).
3. **Subtle Assumptions & Watchpoints:** Anything easily missed at a glance (shared component side effects, API payload assumptions, fallback values, missing edge cases, or spec deviations).

---

## Output Structure

Present the debrief clearly and conversationally like a senior teammate handing off their work:

```markdown
# 🧭 Implementation Walkthrough

- **Branch:** `<active-branch>` (Base: `<TARGET_BRANCH>`)
- **Summary:** <1–2 sentence big-picture overview of what was built>

---

## 1. What Was Built (In Reading Order)

### Step 1: <Layer / Topic — e.g. Type Contracts & Data Model>
- **File:** `[path/to/file.ts:10-42]`
- **What Changed:** ...
- **Key Function / Building Block:** `functionName` — what it does and how it is invoked.

### Step 2: <Layer / Topic — e.g. State & Business Logic>
- **File:** `[path/to/hook.ts:15-80]`
- **What Changed:** ...
- **Architectural / Coding Choice:** Chose Y over X because ... `(recorded | inferred)`

### Step 3: <Layer / Topic — e.g. UI & User Experience>
- **File:** `[path/to/Component.tsx:25-110]`
- **What Changed:** ...

---

## 2. Key Decisions & Rationale
- **[Decision 1 — Title]:** `[file:line]` — Why this approach was chosen and what the alternative was `(recorded | inferred)`.
- **[Decision 2 — Title]:** `[file:line]` — Which existing helper/pattern was reused.

---

## 3. 👀 Watchpoints & Assumptions (Check Before Commit)
- ⚠️ **[file:line] <Watchpoint 1>:** <e.g. Kept this prop optional because the component is reused on another page / assumed API returns an empty array.>
- 💡 **<.ai/spec.md Deviation (if any)>:** Implemented B instead of planned A (reason).
```

*(End with a quick prompt: "Would you like me to zoom in on any of these steps or adjust anything?")*

---

**Closing rule:** Always end the response with a **🙋 Needs Your Input** section (translated to the active response language) consolidating every question or decision waiting on the user; if none, write "None".
