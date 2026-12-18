---
name: erdemuslu-harness-setup
description: "Audit a repo for safe long-running AI agent sessions (CLAUDE.md, permissions.deny, sandbox, scripts/check.sh, Stop hook, verify skill, REVIEW.md, CODEOWNERS, CI) and set up approved gaps on a new branch."
disable-model-invocation: true
---

# Agent Harness & Repo Setup Auditor (`/erdemuslu-harness-setup`)

## Objective
Audit the current repository against modern long-running agent best practices (moving safety and verification from prompt instructions into deterministic harness, environment, and CI layers), report the riskiest gaps, and — only after explicit approval — configure the agreed repo files cleanly on a new branch.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep file paths, JSON keys, and shell commands in English.

---

## Safety & Transcript Rules
- Leave `~/.claude.json` and all `.env*` files closed so secrets never enter the transcript.
- For `~/.claude/settings.json` and `.claude/settings.local.json`, inspect structure only with `jq` (keys and rule counts) — never dump secret values or full env blocks.
- Do not edit `~/.claude/settings.json`, push branches, or modify GitHub settings directly; provide ready-to-apply snippets/steps for those instead.
- If a change is blocked by existing deny rules or hooks, report what is needed instead of working around it.

---

## Workflow

### 1. Read-Only Reconnaissance (10-Point Audit)
Inspect the repo and local setup against these 10 areas (check `claude --version` if installed, `CLAUDE.md`, `.claude/`, `scripts/`, CI workflows, `.github/CODEOWNERS`, `REVIEW.md`, ignored secret files via `git ls-files --others --ignored --exclude-standard --directory`, and default branch protection via read-only `gh api`):

1. **Instructions (`CLAUDE.md` & repo skills):** Only what cannot be inferred from code plus test/verify commands. Flag folder tours, all-caps shouting, rules missing *why*, and hard rules (`never`/`always`/`must`) that belong in deny rules, hooks, or CI instead of prompts.
2. **Auto mode (user-level):** Check via `jq` if old allow rules in `.claude/settings.local.json` bypass the classifier, and whether `autoMode` in `~/.claude/settings.json` keeps `"$defaults"`.
3. **Deny rules (`.claude/settings.json`):** `Read` rules for ignored secret files; `Bash` rules for irreversible actions (`reset --hard`, `checkout -- *`, `stash drop/clear`, `clean`, `restore`, `--no-verify`, `gh pr merge`, publish/deploy); home key `Read` rules (`~/.ssh/**`, `~/.aws/**`) for user settings.
4. **Local Sandbox (user-level):** `sandbox.enabled`, `failIfUnavailable: true`, `allowUnsandboxedCommands: false`, `autoAllowBashIfSandboxed: false`, and `credentials.envVars` deny entries for shell tokens (skip on native Windows).
5. **Cloud environment:** Limited network access, setup script under 5 minutes, fake test values in env vars, real keys only as network secrets with minimal scope.
6. **Checks & `verify` skill:** Fast `scripts/check.sh` (~2 min cap, works from a fresh clone) and `.claude/skills/verify/SKILL.md` documenting how to install, start, seed test data, exercise a changed flow + failure case, and capture output/screenshots.
7. **Stop hook (`.claude/hooks/on-stop.sh`):** Wired in `.claude/settings.json` `Stop` hook, guarded with `CLAUDE_CODE_REMOTE=true` (hooks run outside the local sandbox), 3-try cap, stderr tail + `echo "Checks failed"` + `exit 2`, and protected with `Edit` deny rules for `.claude/hooks/**`, `.claude/settings*.json`, and `scripts/check.sh`.
8. **CI & `CODEOWNERS`:** CI runs `scripts/check.sh` plus slow checks unconditionally on every PR; `.github/CODEOWNERS` protects `.github/`, `.claude/`, `scripts/check.sh`, acceptance tests, `package.json`, `tsconfig.json`, and risky paths; default branch requires PR, named CI job, code owner review, resolved conversations, up-to-date branch (for admins too); deploy keys isolated to a default-branch GitHub Environment.
9. **Review (`REVIEW.md`):** Short `REVIEW.md` defining repo failure modes, `file:line` evidence requirement, pattern sweep, CI-checked skip list, and max 5 `[nit]` cap; listed in `CODEOWNERS`.
10. **Projects / Cloud threads:** Since cloud threads do not load repo `.claude/settings.json` (deny rules/hooks), note what belongs in Project instructions and what CI must catch.

Present a compact status table (`Area | Present | Missing | N/A`) and call out the **3 riskiest gaps** with one-sentence reasoning each.

### 2. Clarify Missing Context (Ask Once)
Ask only what could not be inferred from the repo, with your recommended default for each:
- Which commands or paths are irreversible or high-risk here (deploy, publish, migrations, auth/billing)?
- Who owns `CODEOWNERS` review (team handle or solo repo)?
- Can a PR merge or PR comment trigger a deploy?
- Which gaps from the table should be applied now? (A small setup the user understands beats an over-engineered one.)

Stop here until the user confirms which items to apply.

### 3. Apply Approved Changes (on a New Branch)
Only after explicit confirmation and verifying a clean working tree (`git status --porcelain`):
1. Create a dedicated branch (e.g., `chore/agent-harness-setup`).
2. Apply approved repo files in risk order, showing a short *"What it protects"* note (2 sentences) for each:
   - `scripts/check.sh` (fast pre-PR verification; note any slow checks left for CI).
   - `.claude/hooks/on-stop.sh` (from `<this-skill-dir>/../../hooks/on-stop.sh` template).
   - `.claude/skills/verify/SKILL.md` (real run/verify steps using test data only).
   - `REVIEW.md` (from `<this-skill-dir>/../../templates/REVIEW.md`, tailored to the repo's actual failure modes).
   - `.github/CODEOWNERS` and CI workflow updates (if approved).
   - `.claude/settings.json` **last, in one edit** (because `Edit` deny rules take effect immediately and would block further edits to `.claude/` or `scripts/check.sh`).
3. Leave pushing and remote settings to the user.

### 4. Verify Before Finishing
- Validate every JSON file with `jq .` and every shell script with `bash -n`.
- Test `.claude/hooks/on-stop.sh` in a **fresh temporary clone** (`git clone` into a temp folder with no ignored `.env*` files):
  - Run with `CLAUDE_CODE_REMOTE=true CLAUDE_PROJECT_DIR=<temp-clone>` as-is → confirm exit `0`.
  - Break a check in the temp clone and re-run → confirm exit `2` and failure output on stderr.
  - Clean up `/tmp/check.tries`, `/tmp/check.log`, and the temp clone directory afterward.
- If the local OS differs from CI/cloud Ubuntu and a check cannot run locally, state that explicitly as unverified and provide a ready-to-run cloud verification prompt.

---

## Output Structure

1. **📊 10-Point Harness Audit** (status table + top 3 riskiest gaps).
2. **🛠️ Applied Changes & Verification** (during apply phase: file list, exit `0` / `2` evidence).
3. **📋 Manual Next Steps for You** (copy-paste commands: `/doctor prompt-audit`, `/permissions`, `/auto-mode-setup`, `~/.claude/settings.json` snippet, GitHub branch ruleset / environment steps).
4. **🙋 Needs Your Input** (translated to the active response language; write "None" if none).
