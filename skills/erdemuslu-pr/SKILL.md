---
name: erdemuslu-pr
description: "Draft a PR title and body for the active branch: visual summary, before/after evidence, and merge danger (door type + blast radius). Opens the PR only when explicitly asked."
---

# Smart Pull Request Body & Risk Analyzer (`/erdemuslu-pr`)

## Objective
Generate a high-signal, zero-fluff Pull Request description for the active branch so reviewers understand **what changed, why it works, and how risky it is to merge** in under 30 seconds.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Draft the PR title and body itself in the language matching the repository's PR history (default: English, unless requested otherwise).
> **Safety Rule:** By default, only draft the PR title + Markdown body. Never run `gh pr create` or `gh pr edit` unless the user explicitly asks to open or update the PR.

---

## Workflow

### 1. Resolve Target Base Branch & Extract Diff
Auto-detect base branch (`development` → `develop` → `main` → `master` → `origin/HEAD`) and extract the branch scope:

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

git log --oneline "$MERGE_BASE"..HEAD
git diff --stat "$MERGE_BASE"
git diff "$MERGE_BASE"
```

- Check if `.ai/spec.md` exists and its `Branch:` field matches the current branch; if so, pull the goal and acceptance context from it.
- Read the title convention from recent PRs (`gh pr list --state merged --limit 5 --json title`) and any ticket/issue ID from the branch name. Match the repo's convention, defaulting to Conventional Commits (`<type>(<scope>): <concise summary>`).
- Check if `GLOSSARY.md` exists; if so, use the project's canonical domain terms.

### 2. Analyze Merge Danger (Door & Blast Radius)
Evaluate the change along two risk dimensions:
- **Door Type:**
  - **Two-way door:** Easily reversible UI tweak, isolated component, feature-flagged flow, or internal refactor.
  - **One-way door:** Breaking API/DB contract, persistent storage migration, URL route change affecting SEO/bookmarks, or shared auth/billing core change.
- **Blast Radius:** One-word scope (`Isolated`, `Module`, `Cross-Cutting`, `App-Wide`) + 1-line explanation of what could break if something goes wrong.

### 3. Build the Smallest Visual Summary
Avoid long prose paragraphs. Pick the **smallest visual representation** that makes the change clear:
- **Call Tree / Component Flow:** For UI or hook orchestration changes.
- **Pseudocode / State Transition:** For logic, validation, or state machine changes.
- **Diff-Sketch / File Table:** For contract or multi-file structural updates.

---

## Output Structure

Provide a ready-to-copy **PR Title** and **PR Body**:

~~~markdown
### 📌 Suggested PR Title
`<repo convention — e.g. fix(PROJ-123): concise imperative summary>`

---

### 📝 PR Body (Copy-Paste Ready)

```markdown
## Summary

<Smallest visual: call tree, pseudocode, or compact Mermaid diagram>

## Evidence

- **Before:** <Previous behavior / missing state / failing check>
- **After:** <New behavior / UX states covered / typecheck, lint, or `scripts/check.sh` pass>
- **Decisions:** <Key choices or autopilot `(auto)` assumptions from `.ai/decisions.md` if applicable, otherwise omit>
- **Spec:** <.ai/spec.md task completion summary if applicable, otherwise omit>

## Merge Danger

**Door:** <One-way | Two-way>
**Blast Radius:** <Isolated | Module | Cross-Cutting | App-Wide>
**Rollback:** <Exact revert/rollback step, e.g. `git revert <sha>` or flag off>

<1-2 sentence explanation of potential merge risk>
```
~~~

*(Add a one-line closing offer: "If you'd like, I can open the PR directly via `gh pr create` with this title and body.")*

---

**Closing rule:** Always end the response with a **🙋 Needs Your Input** section (translated to the active response language) consolidating every question or decision waiting on the user; if none, write "None".
