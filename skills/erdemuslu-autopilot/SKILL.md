---
name: erdemuslu-autopilot
description: "Issue, ticket, or task prompt → isolated git worktree (reuses an existing worktree when already in one) → frame → spec → implement → strict review → side-effect guard → live test URL → one summary with every open question → commit, push, and PR only after explicit approval."
disable-model-invocation: true
---

# Isolated Task Autopilot (`/erdemuslu-autopilot <ISSUE | TICKET | PROMPT>`)

## Objective
Run when the developer wants a bug or feature delivered in isolation **without being interrupted mid-flight**. Execute the full pipeline autonomously and stop exactly **once**, at the end, with a live test URL and a single summary holding every decision made and every open question. Commit, push, and PR creation happen only after explicit approval.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep code identifiers, file paths, and conventional git/PR conventions in English.

```text
Input (Issue / Ticket / Prompt) ─► classify (bug / feature) ─► workspace (reuse or create worktree)
   ─► [bug] root cause + failing repro
   ─► frame (auto) ─► spec ─► implement
   ─► review loop ─► side-effect guard ─► conditional audits
   ─► dev server ─► 🛑 summary + test guide ─► (approval) commit · push · PR
```

---

## Guardrails

### 🧯 Zero Side Effects (on the project and the developer's machine)
- Never edit the main checkout (`$MAIN_ROOT`); perform all work inside `$WORKTREE_DIR`.
- Edit only files in the spec's file map. Add dependencies or change lockfiles, configs, env files, or migrations only when required by the task — and list them in the final summary.
- No global installs, no edits outside the repo, no unrelated formatting.
- Track background processes (dev server) and offer to stop them at wrap-up.
- `erdemuslu-side-effects` (Phase 6) must report no 🔴 before the final summary.

### 🙋 Questions Go to the End
Never stop mid-pipeline to ask. When a phase encounters ambiguity, pick the **recommended / safest** option backed by codebase evidence, continue, and append it to `OPEN_QUESTIONS` (question · chosen assumption · what changes if the answer differs). The only mid-run stop: there is **no reasonable assumption at all** (e.g., empty/unreadable ticket, inaccessible repo) — then stop and report immediately.

---

## Loading the Pipeline Skills
Read each sibling skill's `SKILL.md` directly from this skill's parent directory (`<this-skill-dir>/../erdemuslu-<name>/SKILL.md`) — some are user-invoked only and unreachable through the Skill tool. Follow each one in **autopilot mode**: keep its files and checks, skip its interactive stops and "next step" prompts, and route its questions into `OPEN_QUESTIONS`.

Pipeline: `erdemuslu-root-cause` (bug) · `erdemuslu-frame` · `erdemuslu-spec` · `erdemuslu-implement` · `erdemuslu-review` · `erdemuslu-side-effects` · conditional `erdemuslu-frontend-audit` / `erdemuslu-security-audit` · `erdemuslu-qa-flow` · `erdemuslu-commit` · `erdemuslu-pr`.

---

## Workflow

### Phase 0: Input Resolution & Classification
1. Resolve the task input (set `$TASK_ID` to the issue key/number or a short slug if plain text):
   - **GitHub Issue (`#123` or URL):** fetch via `gh issue view <num> --json title,body,labels,comments`.
   - **Jira / Linear ticket (key like `PROJ-123` or URL):** fetch via an active MCP/CLI integration if available. If unavailable, stop and ask the developer to paste the ticket details.
   - **Plain-text prompt / local brief:** use directly as the requirement source.
2. **Classify** `TASK_TYPE`:
   - **bug** — issue label/type is Bug/Defect, or it describes broken existing behavior (error, wrong result, regression).
   - **feature** — new or changed behavior (Story/Task/Enhancement).
   Record the evidence for the choice; an ambiguous case goes to `OPEN_QUESTIONS`.
3. Note design links, affected routes, roles, and environments mentioned in the input.

### Phase 1: Workspace — Reuse or Create
1. **Base branch:**
   ```bash
   TARGET_BRANCH="<user- or ticket-specified branch, or empty>"
   if [ -z "$TARGET_BRANCH" ]; then
     for b in development develop main master; do
       if git show-ref -q --verify "refs/remotes/origin/$b" || git show-ref -q --verify "refs/heads/$b"; then TARGET_BRANCH="$b"; break; fi
     done
   fi
   [ -z "$TARGET_BRANCH" ] && TARGET_BRANCH="$(git symbolic-ref --short refs/remotes/origin/HEAD | sed 's#^origin/##')"
   git fetch -q origin "$TARGET_BRANCH"
   ```
2. **Already inside a git worktree?** Always check first:
   ```bash
   GIT_DIR_ABS="$(git rev-parse --path-format=absolute --git-dir)"
   COMMON_DIR="$(git rev-parse --path-format=absolute --git-common-dir)"
   MAIN_ROOT="$(dirname "$COMMON_DIR")"
   if [ "$GIT_DIR_ABS" != "$COMMON_DIR" ]; then WS_MODE=reuse; else WS_MODE=create; fi
   ```
3. **`WS_MODE=reuse`:** `WORKTREE_DIR="$(git rev-parse --show-toplevel)"`. It is a clean start when `git status --porcelain` is empty and `git rev-list --count "origin/$TARGET_BRANCH"..HEAD` is `0`; then `git merge --ff-only "origin/$TARGET_BRANCH"`. If it already holds other work, leave it untouched and switch to `WS_MODE=create` (noted in the summary).
4. **`WS_MODE=create`** — sibling directory outside the repo so the main checkout's typecheck/lint/test runners never scan it:
   ```bash
   WORKTREE_DIR="$(dirname "$MAIN_ROOT")/$(basename "$MAIN_ROOT").worktrees/$TASK_ID"
   [ -d "$WORKTREE_DIR" ] || git worktree add --detach "$WORKTREE_DIR" "origin/$TARGET_BRANCH"
   ```
5. **Hydrate:** copy missing `.env*` from `$MAIN_ROOT` (`cp -n`); install dependencies with the lockfile's package manager when `node_modules` is missing using a frozen/CI install (e.g., `npm ci`, `pnpm install --frozen-lockfile`) so the lockfile never changes.
6. **Dev command & port:** use the prompt's values if given, then repo `CLAUDE.md` / `.claude/skills/verify/SKILL.md`; otherwise pick the most specific `dev*` script in `package.json` and a free port (`lsof -i :3000-3010`). Record both in the summary.

From here on, every command runs inside `$WORKTREE_DIR`.

### Phase 2 (bug only): Root Cause & Failing Repro
Follow `erdemuslu-root-cause` with the symptom. Required outputs:
- the root cause with `file:line` (and culprit commit if it is a regression);
- a **repro check** — a command, script, or exact browser steps that **fail now** and must pass after the fix.
These feed frame and spec as the problem statement.

### Phase 3: Frame (autopilot mode)
Follow `erdemuslu-frame` with the task (+ root cause) as the requester. Its autopilot-mode section applies: answer every question with the recommended option and log it to `.ai/decisions.md` tagged `(auto)`.
- **bug:** scope = minimal fix for the root cause + guard against the same failure class; everything else is out of scope.
- **feature:** full lens set — data/API contract, state location, loading/empty/error/async-submit states, permissions, edge cases, explicit out-of-scope.

### Phase 4: Spec
Follow `erdemuslu-spec` (autopilot mode) → `.ai/spec.md` inside `$WORKTREE_DIR`. For a bug, include a task verifying the repro check passes; for a feature, map every UX/edge-case contract to a task's done criterion.

### Phase 5: Implement
Follow `erdemuslu-implement` in `all` mode: every task `[x]`, typecheck + lint clean.

### Phase 6: Quality Loop
1. **Fresh-context review (separated from implementation):** when sub-agents are available (Claude Code / Antigravity), dispatch `erdemuslu-review` in a **fresh sub-agent** (the implementing session should not judge its own work; pass `TARGET_BRANCH`, `MERGE_BASE`, and the spec path). Verify reported findings against the actual code before editing; the main session acts as the **fixer**. Fix every verified `[blocker]`, `[major]`, and valid `[minor]` (do not chase `[nit]` items across rounds), then re-run review on the **delta only**. Repeat until the verdict is ✅ or ⚠️ (max 3 rounds; anything remaining goes to `OPEN_QUESTIONS` with the reason). Route `[question]` items to `OPEN_QUESTIONS`.
2. **Side effects:** run `erdemuslu-side-effects` (prefer a fresh sub-agent when available). Fix every 🔴 and re-run until none remain; put ⚠️ items into the test guide as regression checks.
3. **Conditional audits & repo verification harness** — run when applicable and fix 🔴 findings:
   - UI files (`.tsx/.jsx/.css/...`) → `erdemuslu-frontend-audit`
   - auth, API handlers, user input, storage, tokens/PII → `erdemuslu-security-audit`
   - **Repo checks:** if `scripts/check.sh` or `.claude/skills/verify/SKILL.md` exists in the repo, run it and include its actual output in Phase 8.
   - **Test/repro integrity:** if Phase 2 created a repro check or the task has acceptance tests, verify with `git diff` that Phase 5 did not weaken or bypass those checks, and re-run the bug repro check — it must pass now.

### Phase 7: Branch & Dev Server
1. Follow `erdemuslu-commit` (autopilot mode, Step 3) to pick `$BRANCH_NAME` matching the repository's convention (defaulting to `fix/<task-id>-<short-slug>` or `feat/<task-id>-<short-slug>`). Run `git switch -c "$BRANCH_NAME"` and update the `Branch:` field in `.ai/spec.md` and `.ai/decisions.md`.
2. Start the dev script in the background on `$DEV_PORT` (pass the port the way the script expects — `PORT=…` and/or `-- -p …`), and confirm from logs that it compiles and listens.

### Phase 8: 🛑 Final Summary & Test Guide — HARD STOP
Build the verification guide using `erdemuslu-qa-flow` principles (prerequisites → steps → expected result → edge cases), append ⚠️ side-effect regression checks, and deliver:

```markdown
# 🚀 Autopilot Report — `<TASK_ID>` (<🐞 Bug / ✨ Feature>)

- **Task:** `<TASK_ID>` — <title> · **Classification:** <bug/feature + evidence>
- **Workspace:** `<WORKTREE_DIR>` (<reused existing worktree / newly created>)
- **Branch:** `<BRANCH_NAME>` (Base: `<TARGET_BRANCH>`)
- **Live Test:** http://localhost:<DEV_PORT> (`<DEV_COMMAND>`)

## 1. What Was Built
- **Root Cause (bug) / Scope (feature):** <with file:line references>
- **Changes:** <task list and modified files>
- **Auto-Locked Decisions:** <summary of `(auto)` decisions in `.ai/decisions.md`>

## 2. Quality Gates
| Gate | Result |
| :--- | :--- |
| Review | ✅ / ⚠️ (<remaining minor/nit>) |
| Side Effects | 🟢 / 🟡 (<intentional changes>) |
| Frontend / Security | <result or ⚪ not applicable> |
| Repro (bug) | ✅ passing now |
| Typecheck / Lint / Test | <results> |
| External Changes | <new deps / config / lockfile: none or list> |

## 3. 🧪 How to Test
#### Prerequisites
- <environment, role, test data>
#### Steps
1. <...>
2. <...>
3. **Expected Result:** <before / after>
#### Edge-Case & Regression Checks
- [ ] <scenario>
- [ ] <⚠️ checks from side-effect analysis>

## 4. 🙋 Needs Your Input
1. **<Question>** — Assumption: <chosen>. If different: <what changes>.
2. **Approval:** After testing, reply **"Approved"** (or **"Open PR"**) and I will commit, push, and open the PR. Ask for revisions and I will update the same worktree.
```

> **🛑 HARD STOP:** Commit, push, and `gh pr create` wait for explicit user approval. Revision requests are applied inside `$WORKTREE_DIR`, re-run through Phase 6, and handed back with an updated summary.

### Phase 9: Post-Approval — Commit, Push, PR
Only after explicit approval (*"Approved"*, *"Open PR"*, *"LGTM"*, …):
1. **Commit:** Follow `erdemuslu-commit` in autopilot mode (hygiene check, Conventional Commits matching recent `git log`, stage intended files by path — never `.env*`, `.ai/`, debug, or temp files).
2. **Push:** `git push -u origin "$BRANCH_NAME"`. If a safety hook blocks it (e.g., `block-dangerous-git.sh`), give the developer the exact command and continue after they confirm.
3. **PR:** Build title and body via `erdemuslu-pr` with explicit `base: $TARGET_BRANCH`, create with `gh pr create --base "$TARGET_BRANCH" --title "..." --body-file <file>`, and capture the PR URL.
4. **Wrap-up:** Share PR URL, branch, and commit hash. Offer to stop the dev server. Offer `git worktree remove "$WORKTREE_DIR"` **only in `WS_MODE=create`** — leave a reused worktree intact for its host tool.
