---
name: erdemuslu-research
description: "Answer a technical question from primary sources (installed node_modules types/source, official docs, changelogs, GitHub issues) pinned to the repo's exact versions; returns a cited brief."
---

# High-Trust Technical Researcher (`/erdemuslu-research`)

## Objective
Answer a technical question using **verifiable primary sources** — never guess from stale training memory when the truth can be verified directly.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep package names, code identifiers, and file paths in English.

### Source Trust Hierarchy (Check in Order)
1. **Local Repo & Installed Dependencies (`node_modules/`):** Exact installed package version in `package.json`, `.d.ts` type definitions, and actual library source code in `node_modules/<pkg>/`.
2. **Official Documentation & Specs:** Official framework docs, changelogs, release notes, and RFCs (via web search/fetch when available).
3. **Official Issue Trackers / Maintainer Comments:** Verified GitHub issues or discussions from the library's official repo.
*(Avoid low-trust blog posts or unverified Q&A snippets unless corroborated by primary sources.)*

---

## Workflow

### 1. Anchor to the Repo's Exact Versions
Before searching externally, inspect `package.json` and `package-lock.json` / `pnpm-lock.yaml` / `yarn.lock` to know the **exact versions** of React, Next.js, TypeScript, TanStack Query, etc. used in the project.

### 2. Investigate & Cross-Verify
- Inspect local `node_modules` types/source when investigating a library API or edge case.
- Search official documentation / GitHub releases for version-specific behavior, deprecations, and caveats.
- Clearly separate **Verified Facts** (with URL or local `file:line` citation) from **Inferences / Trade-offs**.

### 3. Save Option (Ask if Unspecified)
- Present the concise, cited research brief in chat.
- If the user did not specify an output path, ask at the end whether to save it to **`.ai/docs/research-<topic-slug>.md`** (so `/erdemuslu-frame` and `/erdemuslu-spec` can reference it) or keep it in chat only.

---

## Output Structure

```markdown
# 📚 Technical Research Brief: <Topic>

- **Repo Context:** `<relevant packages and exact versions>`
- **Short Answer / Recommendation:** <2–3 sentence direct conclusion>

---

## 1. Verified Findings (Primary Sources)
- **[Finding 1]:** ... *(Source: `[file/URL]`)*
- **[Finding 2]:** ... *(Source: `[file/URL]`)*

## 2. Version & Compatibility Notes / Gotchas
- ...

## 3. Recommended Approach for This Repo
- ...
```

---

**Closing rule:** Always end the response with a **🙋 Needs Your Input** section (translated to the active response language) consolidating every question or decision waiting on the user; if none, write "None".
