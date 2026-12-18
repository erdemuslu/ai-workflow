---
name: erdemuslu-commit
description: "Create a branch when on base and commit active changes as clean, atomic Conventional Commits (single or split) after showing the plan for approval. Never stages .ai/.env files and never pushes."
disable-model-invocation: true
---

# Branch & Atomic Commit Specialist (`/erdemuslu-commit`)

## Objective
Turn uncommitted working-tree changes into clean, reviewable **branch + atomic commit(s)** following the repository's conventions — with strict file hygiene, explicit user confirmation before committing, and **zero auto-push**.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep branch names and commit messages in English following Conventional Commits (unless the repository's `git log` clearly uses another convention).

---

## Core Rules
1. **No Auto-Push:** Do not run `git push` — pushing to a remote affects teammates and stays an explicit user step (or runs after approval in `erdemuslu-autopilot`; pair with `hooks/block-dangerous-git.sh` or `permissions.ask` for deterministic enforcement).
2. **Never Stage Sensitive or Agent Artifacts:** Never stage `.env*`, `.ai/`, private keys/certificates (`*.pem`, `*.key`), `*.bak`, OS junk (`.DS_Store`), or temporary prototype files. Always stage **explicit file paths** — never blind `git add -A` or `git add .`.
3. **Preview Before Committing:** Always show the proposed branch name (if creating one), commit grouping, file list per commit, and exact commit message(s), and wait for approval before running `git commit`.
4. **Atomic Grouping:** Keep a single cohesive change as one commit; split genuinely independent concerns (e.g., refactor vs feature vs docs) into clean, logical commits. Never split artificially by file type when changes belong to one behavior.

---

## Workflow

### 1. Inspect Repository State & Conventions
```bash
CURRENT_BRANCH="$(git branch --show-current 2>/dev/null || echo 'detached')"
git status --porcelain
git diff --stat
git diff --cached --stat
git log --oneline -n 10
```
- If `CURRENT_BRANCH` is `detached`, stop and warn the user.
- If `git status --porcelain` is empty, report that there is nothing to commit.
- Inspect recent commits (`git log --oneline -n 10`) and recent branches (`git branch -r --sort=-committerdate | head -n 10`) to match the repository's naming convention (defaulting to Conventional Commits: `<type>(<optional-scope>): <imperative summary>`).
- Read `.ai/spec.md` if present and matching the current work, to align commit intent with the planned goal.

### 2. Hygiene & Secret Pre-Check
Inspect all modified and untracked files before proposing a commit plan:
- Exclude any `.ai/`, `.env*`, `.DS_Store`, `*.pem`, `*.key`, `*.bak`, or temporary prototype files — list any excluded files explicitly so the user knows why they were left unstaged.
- Scan added diff lines for accidental `debugger`, leftover debug `console.log`, or hardcoded secrets; flag them clearly before committing.

### 3. Branch Guard (If Currently on a Base Branch)
Check if `CURRENT_BRANCH` is a base branch (`main`, `master`, `development`, `develop`):
- If **yes** (and the user did not explicitly ask to commit directly to the base branch): propose a clean branch name matching the repo's convention, defaulting to:
  - `feat/<short-slug>` (or `feat/<TASK-ID>-<short-slug>`)
  - `fix/<short-slug>` (or `fix/<TASK-ID>-<short-slug>`)
  - `refactor/<short-slug>` · `chore/<short-slug>` · `docs/<short-slug>`
- If already on a feature/fix branch, keep it as-is.

### 4. Build the Commit Plan
Read the full diff (`git diff` + `git diff --cached` + untracked file contents) and group changes by **logical unit of work**:
- **Conventional Commit types:** `feat`, `fix`, `refactor`, `perf`, `style`, `docs`, `test`, `build`, `ci`, `chore`.
- **Subject line:** imperative mood, lowercase, no trailing period, ideally ≤ 72 characters (e.g., `feat(auth): persist redirect target after login`).
- **Optional body:** add 1–3 concise bullet lines **only** when the *why* or breaking trade-off is not obvious from the subject.

### 5. Present Plan & Wait for Approval — HARD STOP
Show the plan clearly and wait for explicit confirmation:

```markdown
# 📦 Commit Plan

- **Branch:** `<CURRENT_BRANCH>` *(or: create & switch to `<NEW_BRANCH>` from `<CURRENT_BRANCH>`)*
- **Commits:** `<N>` atomic commit(s)
- **Excluded (Hygiene):** `<list of skipped files or "None">`

---

### Commit 1: `<type>(<scope>): <imperative summary>`
- **Files:**
  - `path/to/file-a.ts`
  - `path/to/file-b.tsx`
- **Body (if needed):** <brief why>

### Commit 2: `<type>(<scope>): <imperative summary>` *(only if splitting)*
- **Files:**
  - `path/to/file-c.md`
```

*(Ask: "Approve this branch/commit plan, or tell me what to adjust?")*

### 6. Execute on Explicit Approval
Only after the user approves:
1. If creating a branch: `git switch -c "$NEW_BRANCH"`.
2. For each commit in order:
   - If unrelated files were already staged, unstage selectively (`git reset HEAD -- <path>`) so each commit contains only its assigned files.
   - Stage exact paths: `git add -- <file1> <file2> ...`
   - Commit cleanly: `git commit -m "<subject>"` (with `-m "<body>"` if a body was approved).
3. Verify the result with `git log --oneline -n <N>` and `git status --short`.
4. Never push. Output the created commit hash(es), remaining working-tree status, and next-step options (`git push -u origin <branch>` and `/erdemuslu-pr`).

---

## Autopilot Mode (called by `erdemuslu-autopilot`)
When invoked inside `erdemuslu-autopilot`:
- In **Phase 7**, apply Step 3 to pick the branch name and create it cleanly.
- In **Phase 9** (after the user has already approved at Phase 8), apply Steps 2, 4, and 6 directly without adding an extra pause, staging intended files by path only.

---

**Closing rule:** Always end the response with a **🙋 Needs Your Input** section (translated to the active response language) consolidating every question or decision waiting on the user; if none, write "None".
