---
name: erdemuslu-root-cause
description: "Find which commit or change broke something from just an error, stack trace, or bug description (git history, blame, pickaxe, bisect), then give a revert, surgical patch, or from-scratch fix plan."
---

# Git Regression Hunter & Root Cause Debugger (`/erdemuslu-root-cause`)

## Objective
Diagnose errors and bugs with a **git-history-first** approach. When presented with an error message, stack trace, or failing test output — with no additional user explanation — autonomously investigate the active branch's git history to locate **where, when, and how** the breakage was introduced.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep code identifiers, git commands, and file paths in English.

Prioritize finding the culprit commit or change:
1. 🕵️ **Primary Lens: Git Regression Hunting** — Track down the exact commit, diff, or uncommitted change that broke the code.
2. ⚖️ **Safety & Side-Effect Evaluation** — Assess whether reverting or surgically patching the breaking change is safe without breaking newer features.
3. 🛠️ **Targeted Solution Plan** — Produce a minimal surgical patch or revert if a historical culprit exists; otherwise architect a clean from-scratch fix plan.

---

## Operating Assumptions & Input Handling
- **Autopilot mode (called by `erdemuslu-autopilot`):** Diagnose only — do not apply a fix here. Always deliver a **repro check** (command, script, or exact browser steps) that fails now and must pass after the fix; autopilot re-runs it after implementation.
- **Minimal User Input:** The user may provide *only* the error message, stack trace, or symptom. Do NOT ask trivial questions before investigating.
- **Active Branch Default:** Unless explicitly stated otherwise, all investigation runs on the **current active branch**.
- **Evidence-Based:** Every claim about a breaking commit must cite concrete git history evidence (commit hash, diff lines, commit message, author).
- **Secret Redaction (Mandatory):** Always mask tokens, passwords, cookies, API keys, and auth headers in displayed command output, curl snippets, or logs with `<REDACTED>`.

---

## Workflow

### 1. Error & Symptom Parsing
Extract key diagnostic anchors from the provided error or stack trace:
- **Error Anatomy:** Exception type, HTTP status code, runtime assertion failure, or type error.
- **File & Line Anchors:** File paths and line numbers cited in the stack trace.
- **Symbol & Token Anchors:** Function names, variable identifiers, imported module paths, API endpoints, or schema fields.
- **If stack trace is missing or minified:** Grep the codebase for the exact error string, unique keywords, or affected domain logic:
  ```bash
  git grep -n "ErrorStringOrSymbol"
  ```

### 2. Active Branch & Target Base Branch Resolution
```bash
CURRENT_BRANCH="$(git branch --show-current 2>/dev/null || echo 'detached')"

TARGET_BRANCH="<user-specified branch, or empty>"
if [ -z "$TARGET_BRANCH" ]; then
  for b in development develop main master; do
    if git show-ref -q --verify "refs/remotes/origin/$b" || git show-ref -q --verify "refs/heads/$b"; then TARGET_BRANCH="$b"; break; fi
  done
fi
[ -z "$TARGET_BRANCH" ] && TARGET_BRANCH="$(git symbolic-ref --short refs/remotes/origin/HEAD | sed 's#^origin/##')"

git fetch -q origin "$TARGET_BRANCH" 2>/dev/null || true
MERGE_BASE=$(git merge-base "origin/$TARGET_BRANCH" HEAD 2>/dev/null || git merge-base "$TARGET_BRANCH" HEAD)
```

### 3. Git History & Regression Investigation (Primary Priority)

#### Step 3.1: Check Active Uncommitted Changes (Working Tree)
```bash
git status --porcelain
git diff --stat
git diff -- path/to/affected/file
git diff --cached -- path/to/affected/file
```

#### Step 3.2: Inspect Branch Commits Ahead of Base Branch
```bash
git log --oneline "$MERGE_BASE"..HEAD
git log -p "$MERGE_BASE"..HEAD -- path/to/affected/file
git log -S "brokenFunctionOrIdentifier" "$MERGE_BASE"..HEAD
```

#### Step 3.3: Line-Level History & Git Blame
```bash
git blame -L <start_line>,<end_line> path/to/affected/file
git log -L <start_line>,<end_line>:path/to/affected/file
```

#### Step 3.4: Deep Search Across Recent History
If not in branch commits ahead of `MERGE_BASE` (e.g., recently merged upstream commit or rebase artifact):
```bash
git log -n 50 --oneline -- path/to/affected/file
git log -n 50 -p -S "brokenFunctionOrIdentifier"
```

#### Step 3.5: Bisect When a Known-Good Point Exists
When the symptom can be checked by a command (build, typecheck, test, `curl`, node snippet) and a known-good commit exists:
```bash
git bisect start HEAD <good-commit>
git bisect run <command that exits non-zero on the bug>
git bisect reset
```
Run bisect only on a clean working tree (or temporary worktree) and always finish with `git bisect reset`.

---

### 4. Classification & Culprit Decision

#### Path A: Breaking Change / Commit Identified (Regression Found)
1. **Pinpoint Culprit:** Commit hash, author & date, commit message, and culprit diff snippet.
2. **Side-Effect & Safety Assessment:**
   - Does this commit contain *only* the buggy code, or also other features?
   - **Is `git revert` safe?** Yes only if dedicated and free of downstream dependents.
   - **Is a Surgical Patch preferred?** Modify only the faulty lines while keeping valid behavior intact.

#### Path B: No Historical Regression Found (Legacy / Fresh Flaw / Environmental)
1. **State Explicitly:** Clarify that the bug is **not a recent git regression** on the active branch.
2. **Build a Tight Feedback Loop (Before Guessing):** Construct a fast, deterministic repro check that fails on this exact symptom before proposing a fix (`curl`, minimal Node/TS repro, or browser steps; redact secrets with `<REDACTED>`).
3. **Root-Cause Analysis:** Explain why the failure occurs (unhandled edge case, external API change, missing env var, etc.).
4. **From-Scratch Fix Plan:** Architect a clean, complete fix.

---

### 5. Formulate Fix Plan
- **Surgical Patch:** Minimal diff (`-` removed, `+` added) with zero collateral impact.
- **Revert:** Exact `git revert` command and pre-checks.
- **From-Scratch Fix:** Complete production-grade implementation with boundary checks and error handling.
- **Verification Steps:** Exact commands or repro steps to verify the fix.

---

## Output Structure

```markdown
# 🔍 Git Regression & Root Cause Report

- **Error Summary:** `<1-sentence error summary>`
- **Active Branch:** `<CURRENT_BRANCH>`
- **Base Branch:** `<TARGET_BRANCH>`
- **Status:** 🎯 Culprit Commit Identified / ⚪ No Recent Regression (From-Scratch Fix)

---

### 🕵️ 1. Git History & Regression Analysis

<!-- CASE A: Culprit Commit Found -->
- **Culprit Commit:** `<commit_hash>` — *"<commit_message>"*
- **Author & Date:** `<author>` (`<date>`)
- **Affected File:** `[path/to/file:line]`
- **How & Why It Broke:**
  > `<Clear technical explanation of what logic changed and why it fails at runtime>`
- **Culprit Diff Snippet:**
  ```diff
  - // Previously working code or removed guard
  + // Newly introduced breaking code
  ```

<!-- CASE B: No Recent Regression Found -->
<!--
- **Finding:** No recent commit or working-tree change on the active branch directly introduced this error.
- **Root Cause:** Legacy logic, uncovered edge case, external dependency change, or environment configuration.
-->

---

### ⚖️ 2. Side-Effect & Safety Assessment
- **Commit Scope:** Isolated fix or mixed with other feature changes?
- **Revert Safety:** Is `git revert` safe, or would it roll back valid work?
- **Recommended Strategy:** 🎯 Surgical Patch / ⏪ Full Revert / 🛠️ From-Scratch Fix

---

### 🛠️ 3. Fix Plan

#### Proposed Change:
```diff
--- a/path/to/file.ts
+++ b/path/to/file.ts
@@ -10,3 +10,4 @@
- buggyCode();
+ fixedCode();
```

---

### ✅ 4. Verification & Repro Steps
1. `<Command or reproduction step verifying the fix>`
2. `<Edge-case check>`
```

---

**Closing rule:** Always end the response with a **🙋 Needs Your Input** section (translated to the active response language) consolidating every question or decision waiting on the user; if none, write "None".
