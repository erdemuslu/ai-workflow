---
name: erdemuslu-pr-reviewer
description: "Review someone's GitHub PR from its URL, read-only: deep, verified findings as ready-to-paste inline review comments with file:line anchors. Never posts to GitHub."
---

# GitHub PR Deep Reviewer (`/erdemuslu-pr-reviewer`, Read-Only)

## Objective
Produce **deep, verified, ready-to-paste** review comments for a GitHub pull request, given **only its URL**.

> **Language Rule:** Respond and draft review comments in the language of the user's prompt or active conversation (default: English; or match the PR's language if requested). Keep code identifiers, file paths, and severity labels in English.

- 🔍 **Depth:** Trace each changed line into its callers, consumers, and surrounding code — not just the diff hunk.
- ✅ **Verified:** Every finding must be proven against the actual code at the PR head commit. No speculative or "might be" findings without a concrete trigger.
- 🚫 **Never posts:** Print comments only. The user decides what to post to the PR.

---

## Hard Rules (Read-Only Contract)
- **NEVER** run any command that writes to GitHub: `gh pr review`, `gh pr comment`, `gh pr merge`, `gh pr edit`, `gh pr close`, `gh api -X POST/PATCH/PUT/DELETE`, or any `gh api` call with `-f`/`-F`/`--input` body fields.
- **NEVER** modify the local repository: no `git checkout`, `git switch`, `git reset`, `git stash`, `git commit`, `git push`, or `gh pr checkout`. Read file contents via `gh api` or `git show <sha>:<path>` instead.
- `git fetch` into a dedicated ref (`refs/pr-review/<N>`) is allowed only when the local clone is the PR's repository. It never touches the working tree.
- If the user later asks to post comments, treat that as a separate explicit request.

---

## Workflow

### 1. Parse Input & Preflight
Accept a URL like `https://github.com/<owner>/<repo>/pull/<number>` (trailing `/files`, `/commits`, `#...` allowed).

```bash
PR_URL="$1"
OWNER=$(echo "$PR_URL" | sed -E 's#https?://github.com/([^/]+)/([^/]+)/pull/([0-9]+).*#\1#')
REPO=$(echo "$PR_URL"  | sed -E 's#https?://github.com/([^/]+)/([^/]+)/pull/([0-9]+).*#\2#')
NUM=$(echo "$PR_URL"   | sed -E 's#https?://github.com/([^/]+)/([^/]+)/pull/([0-9]+).*#\3#')
R="$OWNER/$REPO"

gh auth status >/dev/null 2>&1 || echo "gh CLI not authenticated"
```
- If the URL cannot be parsed or `gh` is not authenticated, stop and report clearly.
- In zsh, always quote/brace refs like `"${SHA}:${FILE}"` — `$VAR:s` is a zsh modifier and silently breaks `git show $SHA:src/...`. Never name a variable `PATH`.

### 2. Collect PR Context
```bash
# Metadata: title, body, base/head, head sha, files, author, state
gh pr view "$NUM" -R "$R" --json number,title,body,author,state,isDraft,baseRefName,headRefName,headRefOid,additions,deletions,files,labels

# Full unified diff
gh pr diff "$NUM" -R "$R"

# Existing inline review comments (avoid duplicates; learn reviewers' concerns)
gh api "repos/$R/pulls/$NUM/comments" --paginate \
  --jq '.[] | {id, user: .user.login, path, line, original_line, in_reply_to_id, body}'

# Review summaries + general conversation comments
gh pr view "$NUM" -R "$R" --json reviews,comments

# CI / checks (context only)
gh pr checks "$NUM" -R "$R" 2>/dev/null
```
- Read the PR body and any linked issue/ticket key (e.g., `PROJ-123` or `#42`) to understand **intent**. Review against intent, not just syntax.
- Skip generated/lock/vendored files for deep review (`package-lock.json`, `yarn.lock`, `*.min.*`, snapshots, generated types), but **do** check lockfiles for new dependencies and their `engines`/license/size implications.

### 3. Read Full Files at PR Head (not just hunks)
Diff hunks hide context. For every changed source file, read the full content at `headRefOid`:

```bash
HEAD_SHA=$(gh pr view "$NUM" -R "$R" --json headRefOid --jq .headRefOid)

# Option A — remote, always works:
gh api "repos/$R/contents/<path>?ref=$HEAD_SHA" -H "Accept: application/vnd.github.raw"

# Option B — if cwd is a clone of the same repo (faster, enables grep across repo):
git fetch origin "pull/$NUM/head:refs/pr-review/$NUM" -q
git show "refs/pr-review/${NUM}:<path>"
git grep -n "<symbol>" "refs/pr-review/${NUM}" -- <dir>
# Base version for comparison:
git show "origin/<baseRefName>:<path>"
```
- Also read **callers and consumers** of every changed exported function, hook, component prop, type, or API contract (`git grep` at the PR ref, or `gh search code` / contents API when no local clone exists).
- Read project conventions if present: `CLAUDE.md`, `AGENTS.md`, `CONTRIBUTING.md`, ESLint config. Honor repo patterns over personal preference.

### 4. Deep Analysis Lenses (in priority order)
1. 🔴 **Runtime correctness:** logic errors, null/undefined, off-by-one, edge cases (empty, falsy `0`/`''`, very long input, unicode), unhandled promises, race conditions, stale closures, effect cleanup, listener/timer leaks, render loops.
2. 🔴 **Contract & regression:** changed function signatures/props/types and every caller; behavior that worked on base and changes on head; removed code paths still referenced.
3. 🟠 **Security:** XSS (`dangerouslySetInnerHTML`, `innerHTML`, unsanitized HTML), secrets in client bundle, injection, authz gaps, unsafe URL handling.
4. 🟡 **Architecture:** layering/import-boundary violations, duplication that must stay in sync, wrong abstraction level, global mutable state.
5. 🟢 **Performance:** unnecessary re-renders, missing/incorrect memo deps, heavy imports in shared bundles, O(n²) on hot paths, work repeated per stream chunk/frame.
6. 🔵 **Maintainability & tests:** misleading names, swallowed errors, missing tests for non-trivial logic, missing/incorrect comments on non-obvious invariants.

Do NOT comment on formatting, whitespace, import order, or anything a linter/formatter already enforces.

### 5. Verification Gate (mandatory — kill false positives)
Before keeping any finding, prove it against the head code. Drop the finding if any check fails:
- **Claim matches code?** Open the exact line (deps array, regex flags, imports across the PR ref) and verify.
- **New in this PR?** Compare against `origin/<base>:<path>`. Pre-existing issues that were only *moved* are not this PR's defect (at most `[nit]` "out of scope").
- **Concrete trigger exists?** Write the exact input/state sequence causing failure; if you cannot, drop or downgrade to `[question]`.
- **Not already raised?** Skip duplicates of existing review comments, or reference them concisely.
- **Fix is correct and minimal?** Must compile in this codebase, follow its conventions, and avoid introducing regressions.
- **Consistent across sibling files?** If logic is duplicated across sibling files, check both and reference the sibling in the comment.

### 6. Severity
| Label | Meaning |
|---|---|
| `[blocker]` | Guaranteed breakage, data loss, or security vulnerability in production if merged |
| `[major]` | User-visible bug or regression in a realistic scenario |
| `[minor]` | Limited-impact bug, edge case, fragile contract, measurable performance regression |
| `[nit]` | Optional improvement; non-blocking |
| `[question]` | Unclear intent; question for the author |

---

## Output Structure

Print everything to chat. Do not write files unless asked.

### 1. Summary
- **PR:** `#<num> <title>` — `<owner>/<repo>` · `<head>` → `<base>` · head `<short sha>`
- **Intent:** What the PR accomplishes (1–2 sentences from description + code).
- **Files reviewed:** count + skipped files (lock/generated).
- **Current review state:** existing reviews/comments and CI status.
- **Recommended action:** `Approve` / `Comment` / `Request changes` + one-sentence rationale.
- **Finding counts:** blocker / major / minor / nit / question.

### 2. Inline Comments
Sort by severity (blocker first). For each finding, print the anchor on its own line, then a fenced `markdown` block containing the **exact comment body** to copy-paste:

**📍 `path/to/file.tsx:LINE`** (or `LINE_START-LINE_END`, `RIGHT` = new file)

```markdown
[major] Clear, concise title

Trigger: Concrete input/state/step sequence producing the bug.
Impact: User- or system-facing consequence.
Fix: Concrete recommendation with snippet if helpful.
```

- Anchor to the **new file (RIGHT side)** at the head commit on a line present in the diff. If the real line is outside the diff, anchor to the nearest changed line and name the real location in the body.
- Use GitHub `suggestion` blocks only for small single-hunk drop-in replacements.
- Tone: direct, respectful, collegial. Explain *why*, not just *what*. No praise filler.

### 3. General Comment (optional)
A short top-level review summary (in a `markdown` block) for pasting as the overall review body.

### 4. Filtered Candidates
A short list of candidate findings dropped by the verification gate, with a one-line reason each.

### 5. Reminder
End with a brief confirmation that no comments were posted to GitHub and the user can paste whichever ones they choose.
