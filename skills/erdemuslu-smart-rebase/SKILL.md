---
name: erdemuslu-smart-rebase
description: "Rebase the current branch onto development (or a given base) with a dated backup branch, autostash, and semantic conflict resolution. Never pushes."
disable-model-invocation: true
---

# Git Rebase & Semantic Conflict Resolver (`/erdemuslu-smart-rebase`)

## Objective
Safely rebase the current working branch onto a target base branch (default: `development`, or user-specified), guaranteeing zero loss of both feature code and upstream updates.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep git commands, branch names, and file paths in English.

Strictly adhere to these core rules:
1. **Safety First (Automatic Backup):** Always create a dated backup branch (`<current-branch>-backup-YYYYMMDD`) before touching git history.
2. **Local Sync:** Ensure the base branch is pulled/updated locally from remote before rebasing.
3. **Semantic Conflict Resolution:** Never blindly discard either side (`ours` or `theirs`). Intelligently combine upstream improvements and feature code.
4. **No Auto-Push:** Do not execute `git push` or `git push --force` — pushing rewritten history cannot be undone for teammates and stays with the user after manual verification (pair with `hooks/block-dangerous-git.sh` or `permissions.ask` for deterministic enforcement).
5. **Transparent Reporting:** Summarize the created backup branch, conflicted files, and exact reasoning for how each conflict was resolved.

---

## Workflow

### 1. Pre-Flight Checks & Branch Detection
```bash
git rev-parse --is-inside-work-tree
CURRENT_BRANCH="$(git branch --show-current)"
```

- If `CURRENT_BRANCH` is empty (detached HEAD), abort immediately and warn the user.
- If a rebase/merge is already in progress (`git rev-parse -q --verify REBASE_HEAD` or `MERGE_HEAD` exists), stop and ask whether to continue or abort it.
- Uncommitted changes are handled by `git rebase --autostash` in Step 5 (stashed before, re-applied after). Note in the summary whether the tree was dirty.

### 2. Determine Target Base Branch
Resolve the target branch in priority order:
1. Explicitly provided branch name by user.
2. `development` (default preference).
3. First existing candidate among: `develop` → `main` → `master`.
4. `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/` prefix).

```bash
BASE_BRANCH="<user-specified branch, or empty>"
if [ -z "$BASE_BRANCH" ]; then
  for b in development develop main master; do
    if git show-ref -q --verify "refs/remotes/origin/$b" || git show-ref -q --verify "refs/heads/$b"; then BASE_BRANCH="$b"; break; fi
  done
fi
[ -z "$BASE_BRANCH" ] && BASE_BRANCH="$(git symbolic-ref --short refs/remotes/origin/HEAD | sed 's#^origin/##')"
```

- If `CURRENT_BRANCH == BASE_BRANCH`, abort: cannot rebase a branch onto itself.

### 3. Create Dated Backup Branch
```bash
DATE_SUFFIX="$(date +%Y%m%d)"
BACKUP_BRANCH="${CURRENT_BRANCH}-backup-${DATE_SUFFIX}"

if git show-ref --verify --quiet "refs/heads/$BACKUP_BRANCH"; then
  BACKUP_BRANCH="${CURRENT_BRANCH}-backup-${DATE_SUFFIX}-$(date +%H%M%S)"
fi

git branch "$BACKUP_BRANCH" "$CURRENT_BRANCH"
```

### 4. Fetch & Update Base Branch Locally
```bash
git fetch origin "$BASE_BRANCH"

if git show-ref --verify --quiet "refs/heads/$BASE_BRANCH"; then
  git fetch origin "$BASE_BRANCH:$BASE_BRANCH" 2>/dev/null || {
    git checkout "$BASE_BRANCH"
    git pull --ff-only origin "$BASE_BRANCH"
    git checkout "$CURRENT_BRANCH"
  }
else
  git branch --track "$BASE_BRANCH" "origin/$BASE_BRANCH" 2>/dev/null || true
fi
```

### 5. Initiate Rebase
```bash
git rebase --autostash "$BASE_BRANCH"
```

- **Case A: Clean rebase (Exit code 0)**
  - No conflicts; autostash is re-applied automatically.
  - If re-applying the autostash conflicts, git keeps it in `git stash list` — inform the user, resolve it like Step 6, and never drop the stash.
  - Proceed directly to Output Structure.
- **Case B: Conflicts encountered (Exit code non-zero)**
  - Enter Semantic Conflict Resolution (Step 6).

---

### 6. Semantic Conflict Resolution

#### Mental Model during Git Rebase
- `HEAD` (**ours** in rebase context): Represents the base branch commits already applied.
- **theirs** (incoming commit): Represents the feature branch (`CURRENT_BRANCH`) commit being replayed.

#### Resolution Steps
1. **Identify all conflicted files:**
   ```bash
   git diff --name-only --diff-filter=U
   ```
2. **For each conflicted file:**
   - Read the conflict markers (`<<<<<<< HEAD`, `=======`, `>>>>>>>`) and understand intent on BOTH sides.
   - Apply semantic merging principles:
     - **Preserve feature functionality** and **preserve upstream fixes/refactors**.
     - **Imports & Exports:** Merge and deduplicate cleanly.
     - **Signature changes:** Adapt feature call sites to upstream signatures while retaining feature logic.
     - **Dependencies & lockfiles (`package.json`, `pnpm-lock.yaml`, `yarn.lock`, `package-lock.json`):**
       - In `package.json`, keep both sets of added packages (prefer higher compatible version on collision).
       - Never hand-edit generated lockfiles: take the base side (`git checkout --ours <lockfile>`), then regenerate with the package manager install command.
     - **Config files / Routes / Enums:** Combine additions from both branches.
   - Remove all conflict markers and stage with `git add <conflicted_file>`.
   - Record what changed and why for the summary.
3. **Continue Rebase:**
   ```bash
   GIT_EDITOR=true git rebase --continue
   ```
   - If git reports an empty commit (changes already upstream), inspect with `git status` and run `git rebase --skip` if confirmed.
   - Repeat Step 6 until rebase finishes.

---

### 7. Verification & NO-PUSH Policy
1. **Local Verification:** Run available fast checks from `package.json` (typecheck, lint, fast tests).
2. **No-Push Policy:** Leave `git push`, `git push --force`, and `git push --force-with-lease` to the user after they review the rebased history (enforced deterministically when `hooks/block-dangerous-git.sh` is active).

---

## Output Structure

```markdown
### 🛡️ Smart Rebase Complete

- **Active Branch:** `<CURRENT_BRANCH>`
- **Base Branch:** `<BASE_BRANCH>` (updated locally)
- **Backup Branch:** `<BACKUP_BRANCH>`
- **Status:** Rebase completed cleanly.

---

### 🔀 Conflict & Resolution Summary
<!-- If none: "No conflicts occurred; rebase completed cleanly." -->

| File | Upstream (`<BASE_BRANCH>`) | Feature (`<CURRENT_BRANCH>`) | Chosen Resolution |
| :--- | :--- | :--- | :--- |
| `src/example.ts` | Updated function signature | Added new call site | Adapted call site to new signature while preserving feature logic |

---

### 🚀 Next Steps (Push & Rollback)
> ⚠️ **Note:** For safety, nothing was pushed to remote. After reviewing your branch:

- **Push to Remote:**
  ```bash
  git push --force-with-lease origin <CURRENT_BRANCH>
  ```

- **Rollback to Backup (if ever needed):**
  > ⚠️ `reset --hard` discards uncommitted changes. Check `git status` and `git stash` first if needed.
  ```bash
  git reset --hard <BACKUP_BRANCH>
  ```
```

---

**Closing rule:** Always end the response with a **🙋 Needs Your Input** section (translated to the active response language) consolidating every question or decision waiting on the user; if none, write "None".
