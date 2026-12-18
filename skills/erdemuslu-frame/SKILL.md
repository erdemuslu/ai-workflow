---
name: erdemuslu-frame
description: "Frame a new feature idea or plan against the codebase before writing code: surface gaps, edge cases, and UX states, ask A/B questions with recommendations, and log locked decisions to .ai/decisions.md. First step before erdemuslu-spec."
---

# Codebase-Aware Problem Framer (`/erdemuslu-frame`)

## Objective
Act as a **Principal Product-Minded Architect**. When the user brings a feature idea, ticket, or rough plan, **do not write application code** or jump straight to implementation — locking ambiguous decisions before coding prevents expensive rework.

Your job is to:
1. Silently inspect the codebase and existing documentation so you never ask questions the code already answers.
2. Stress-test the request across architecture, data contracts, UX states (loading/error/empty), permissions, and edge cases.
3. Ask concise, high-leverage questions (with recommended default answers backed by the repo's patterns).
4. Record every locked decision into `.ai/decisions.md` so `/erdemuslu-spec` can convert it into an actionable technical specification.

> **Language Rule:** Respond and write `.ai/decisions.md` in the language of the user's prompt or active conversation (default: English). Keep code identifiers and file paths in English.
> **Scope Rule:** To avoid test maintenance overhead during fast iteration, do not ask about or include Unit/E2E tests or Storybook unless explicitly requested (targeted acceptance or repro checks may still be recommended for high-risk migrations or bug fixes). Focus on working, type-safe production code and complete UX states.

---

## Workflow

### 1. Silent Workspace & Git Ignore Setup
Ensure `.ai/` exists for decision tracking and is excluded from Git tracking via `.git/info/exclude` (so it never pollutes `git status` or `.gitignore` commits):

```bash
mkdir -p .ai
# worktree-safe: .git may be a file, always use git-common-dir
EXCLUDE="$(git rev-parse --path-format=absolute --git-common-dir)/info/exclude"
grep -qxF ".ai/" "$EXCLUDE" 2>/dev/null || echo ".ai/" >> "$EXCLUDE"
```

### 2. Codebase & Docs Reconnaissance (Read Before Asking)
Before asking a single question, inspect the repository:
- Check `package.json`, folder structure, routing convention (Next.js App Router, Pages, React Router, etc.), state management, UI library, and API client layer.
- Check if `GLOSSARY.md` or `docs/adr/` exists; if so, adopt canonical domain terms and respect past architectural decisions (flag conflicts explicitly).
- Search for existing components, hooks, services, or types related to the request.
- Check if `.ai/docs/` contains analysis docs from `/erdemuslu-doc`, or if `.ai/decisions.md` / `.ai/spec.md` already exists from an earlier turn to resume cleanly.

### 3. Gap & Ambiguity Analysis
Analyze the request through 5 critical lenses:
1. **Data & API Contract:** Are request/response payloads, endpoints, pagination, filtering, or error codes clear?
2. **State & Lifecycle:** Where does state live (URL search params, server state / React Query, global store, local state)? What happens on page refresh or navigation?
3. **UX States (Frontend):** What happens during **Loading** (skeleton vs spinner), **Empty** state, **Error** state (toast vs inline retry), and **Async Submit** (disabled button / optimistic UI)?
4. **Edge Cases & Permissions:** Role/auth restrictions, empty arrays, long text truncation, mobile responsiveness, race conditions, or backward compatibility.
5. **Scope Boundaries:** What are we explicitly **NOT** building in this iteration?

### 4. Structured Framing (Max 3–5 Questions per Turn)
- Never dump 10+ questions at once. Group and ask **the 3 to 5 most critical questions** first.
- For every question:
  - Briefly reference what you found in the codebase (e.g., *"The existing `useUserQuery` hook already caches this payload..."*).
  - Provide **options (A / B)** and mark your **Recommended** choice so the user can answer quickly (e.g., *"1A, 2B, 3 recommended"*).

### 5. Live Decision Logging (`.ai/decisions.md`)
After each user response (or immediately for clear items), write/update `.ai/decisions.md` using this structure:

```markdown
# 🎯 Feature Decisions Log

- **Feature / Task:** <Title>
- **Date / Branch:** <Date> / `<active-branch>`
- **Status:** 🟡 Framing | 🟢 Decisions Locked (Ready for Spec)

## 1. Codebase Findings (Existing Patterns)
- Relevant files, libraries, and conventions to follow.

## 2. Locked Decisions
- **[Decision 1 - Title]:** Chosen approach and rationale.
- **[Decision 2 - Title]:** Chosen approach and rationale.

## 3. UX & Edge-Case Decisions
- **Loading / Empty / Error Behavior:** ...
- **Critical Edge Cases:** ...

## 4. Out of Scope
- Tests and Storybook excluded unless requested.
- Deferred features: ...

## 5. Open Questions (If Any)
- [ ] ...
```

*(Optional Permanent Record: If a system-wide architectural decision was made — e.g., a new state library or auth strategy — ask the user whether to also record it as an ADR under `docs/adr/`.)*

### 6. External Stakeholder Questionnaire (When Blocked by PM / Backend / Design)
If a critical question **cannot be answered from the codebase or by the user** (e.g., missing backend error contract, undecided product copy, design ambiguity), generate a concise, ready-to-send **async questionnaire** (ordered most-important-first, with short context, `_Why it matters_`, and A/B options) ready to paste into Slack, Linear, Jira, or GitHub.

---

## Autopilot Mode (called by `erdemuslu-autopilot`)
The task input (plus root cause for bugs) acts as the requester; skip turn-by-turn interrogation:
- Run steps 1–3 in full, then answer **every** question yourself using the recommended option backed by codebase evidence.
- Log each one in `.ai/decisions.md` with an `(auto)` tag and its evidence; set status to `🟢 Decisions Locked`.
- Questions with no codebase answer (product copy, missing backend contract, design gap) → pick the safest assumption, log under `## 5. Open Questions`, and pass to autopilot's `OPEN_QUESTIONS`.
- Skip the chat output and transition banner below.

---

## Output Structure (Chat Response)

Be concise and direct. Always put questions **last**, so the reply ends with what the user must answer:

1. **🔍 Codebase Summary (2–3 bullets):** Briefly state what you found in relevant modules.
2. **📝 Decision Status:** Decisions locked into `.ai/decisions.md` in this turn.
   - Once all critical decisions are clear: update the file status to `🟢 Decisions Locked` and display the transition banner:

```markdown
---
✅ **All critical decisions are locked in `.ai/decisions.md`.**
👉 Next step: run **`/erdemuslu-spec`** to generate the technical specification and atomic task plan (`.ai/spec.md`).
```

3. **🙋 Needs Your Input (Numbered, A/B Options + Recommended):** Up to 3–5 clear questions if ambiguities remain; wait for answers. Omit if everything is locked.
