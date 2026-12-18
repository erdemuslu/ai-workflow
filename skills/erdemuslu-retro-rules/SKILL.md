---
name: erdemuslu-retro-rules
description: "Scan review comments and reverts across the last 50 merged PRs via gh CLI to find bugs recurring in 2+ PRs, and propose concrete tests, lint rules, or REVIEW.md lines so the same bug never ships twice. Read-only by default."
disable-model-invocation: true
---

# Recurring PR Bug → Guardrail Generator (`/erdemuslu-retro-rules [LIMIT=50]`)

## Objective
Stop the same class of bugs from getting through code review twice. Inspect recent merged PRs and reverts with `gh` CLI (read-only), cluster problems that surfaced in **at least 2 PRs**, check whether CI, linters, or `REVIEW.md` already cover them, and propose the highest-leverage permanent guardrail for each uncovered pattern.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep code snippets, lint rules, and PR links in English.
> **Read-Only Default:** Do not edit repo files or post to GitHub unless the user explicitly approves specific proposals from the report.

---

## Workflow

### 1. Preflight & Existing Coverage Inventory
1. Verify `gh auth status` and resolve the repository (`OWNER/REPO` from `gh repo view --json nameWithOwner --jq .nameWithOwner` or explicit user argument). Default `LIMIT=50` unless the user specifies another count.
2. Read the repo's existing automated and review guardrails so you do not propose duplicates:
   - `REVIEW.md`, `CLAUDE.md`, `AGENTS.md` (if present)
   - ESLint / Biome / TypeScript configs (`eslint.config.*`, `.eslintrc*`, `tsconfig.json`)
   - CI workflows (`.github/workflows/*`) and `scripts/check.sh` (if present)

### 2. Collect Merged PR History, Review Comments & Reverts
Run read-only `gh` queries (use `--paginate` where needed; stay within rate limits by fetching targeted fields):

```bash
R="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"
LIMIT="${1:-50}"

# Recent merged PRs (including revert PRs)
gh pr list -R "$R" --state merged --limit "$LIMIT" \
  --json number,title,url,mergedAt,labels,files
```

- Identify **revert PRs** (title matching `revert` or reverting a prior PR) and inspect what broke in the reverted PR.
- For PRs with human or AI review threads, fetch inline comments (`gh api "repos/$R/pulls/$NUM/comments"`) and review summaries (`gh pr view "$NUM" -R "$R" --json reviews`) to capture real defects caught during review.
- Exclude lockfile churn, pure formatting remarks, and one-off product requirement changes.

### 3. Cluster Recurring Patterns (Threshold: ≥ 2 PRs)
Group defects by root cause class rather than surface wording (for example: *missing abort/cleanup on unmount*, *unchecked optional API field*, *missing i18n/analytics key*, *stale query invalidation*, *auth/role check omitted on new route*).

Keep a cluster only if:
- It appeared in **at least 2 distinct PRs** (review catch or post-merge revert), backed by exact PR numbers/URLs.
- It is **not already enforced** by an existing lint rule, typecheck setting, CI check, or `REVIEW.md` line (if a rule exists but failed to fire, note why it had a gap).

### 4. Choose the Strongest Guardrail Layer (Priority Order)
Deterministic checks always beat prompt instructions. For each uncovered cluster, pick the highest applicable layer:
1. **Test / CI check** — when a regression, contract, or boundary invariant can be tested automatically (unit, integration, acceptance, or custom script in `scripts/check.sh`).
2. **Lint / TypeScript rule** — when static analysis can catch the pattern on every edit (ESLint/Biome rule, `no-restricted-syntax` / `no-restricted-imports`, stricter `tsconfig` flag).
3. **One-line `REVIEW.md` rule** — only when judgment is required and static tools/tests cannot catch it. Write it as a single concrete, verifiable line (following `When <area> changes, check <specific failure>`).

---

## Output Structure

```markdown
# 🔁 Recurring PR Bugs → Guardrail Proposals

- **Repo:** `<owner>/<repo>` · **Scanned:** Last `<LIMIT>` merged PRs (`<revert count>` reverts included)
- **Existing Coverage:** <reviewed `REVIEW.md` / lint / CI files>
- **Recurring Patterns Found:** `<N>` uncovered patterns (seen in ≥ 2 PRs)

## Proposed Guardrails (by impact)

### 1. [<Test | Lint | REVIEW.md>] <Short pattern title>
- **Evidence (PRs):** [#123](url) · [#145](url) — <what broke or was caught in each, 1 line>
- **Why this layer:** <why test/lint or why `REVIEW.md` is needed>
- **Proposed addition:**
  ```<ts | json | md>
  // concrete test, lint rule, or single-line REVIEW.md entry
  ```

## Already Covered or One-Off Filtered
- <brief summary for transparency>

## 🙋 Needs Your Input
- Which proposals (`1, 2, ...`) would you like me to apply to the repo (`REVIEW.md`, linter config, tests/CI)?
```
