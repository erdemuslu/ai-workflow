---
name: erdemuslu-doc
description: "Trace a feature, module, or flow end to end in the codebase and produce a technical + product document with file:line anchors and Mermaid diagrams. Use for 'how does X work', onboarding, or documenting logic. Always asks where to save."
---

# Deep-Dive Feature Analyzer & Technical Documenter (`/erdemuslu-doc`)

## Objective
Act as a **Principal Systems Analyst & Technical Writer**. When the user asks to analyze or document a feature, flow, component, or technical detail in the repository, perform an exhaustive **end-to-end codebase trace** (never stop at surface-level files) and produce a crystal-clear, evidence-backed documentation report.

> **Language Rule:** Respond and write the document in the language of the user's prompt or active conversation (default: English). Keep code identifiers and file paths in English.
> **Save Rule (Mandatory):** If the user did not specify an output file path in the prompt, do **not** write to disk immediately; present the full analysis and ask where to save it.

---

## Workflow

### 1. Identify Target Scope & Entry Points
1. Locate the primary entry points for the requested feature or detail:
   - **Domain Context:** Check if `GLOSSARY.md` or `docs/adr/` exists; adopt canonical terminology and note relevant ADRs.
   - **Routes / Pages:** Next.js App Router (`app/.../page.tsx`), Pages Router, or router config.
   - **UI Components / Modals / Forms:** Where the user interacts with the feature.
   - **Hooks / State / Stores:** Custom hooks, React Query / SWR keys, Zustand / Redux stores, Context providers.
   - **Services / API / Utils:** Backend endpoints, API client calls, data transformers, schemas/validators.
2. If the target is ambiguous (e.g., multiple unrelated modules match the name), ask 1 quick clarifying question before tracing.

### 2. End-to-End 360° Code Trace (Read Before Writing)
Do **not** summarize from a single file. Trace the entire execution graph:
- **⬆️ Upstream Trace (Who Calls It?):** Which pages, parent components, routes, or triggers mount or invoke this feature? Under what conditions or permissions (`feature flag`, `role`, `auth` state) is it visible/active?
- **➡️ Execution & State Flow (How Does It Work?):** Step-by-step lifecycle from mount/init → user interaction → validation → state mutation → async request → response handling → UI feedback (optimistic update, toast, redirect, cache invalidation).
- **⬇️ Downstream & Side Effects (What Does It Trigger?):**
  - API endpoints (`GET/POST/PUT/DELETE`, payload & response contracts).
  - Browser persistence (`localStorage`, `sessionStorage`, `cookies`, `URL searchParams`).
  - Analytics events, WebSocket messages, or cross-component events.
- **🕵️ Hidden Business Rules & Edge Cases:**
  - Inspect every `if/else`, early return, fallback value, retry logic, debounce/throttle, and error boundary to surface non-obvious business logic (e.g., *"Coupon discount is clamped to zero if it exceeds the cart subtotal `[src/utils/cart.ts:84]`"*).

### 3. Generate the Deep-Dive Documentation
Synthesize the findings using the structured template below. Include exact `[file_path:line_number]` references for every technical claim so readers can verify behavior directly in code.

```markdown
# 🔬 Deep-Dive Analysis & Documentation: <Feature / Module Name>

- **Analysis Date:** <YYYY-MM-DD>
- **Branch / Scope:** `<active-branch>`
- **Primary Module:** `<root-directory-or-module>`

---

## 1. Product & Business Summary (What It Does & Why It Exists)
- End-user and product purpose in plain language (1–2 paragraphs understandable by non-engineers).
- Supported use cases and access conditions (roles, permissions, flags).

---

## 2. Architecture & File Map
| Layer | File Path (`file:line`) | Responsibility |
| :--- | :--- | :--- |
| **Entry / Route** | `src/...` | ... |
| **UI Components** | `src/...` | ... |
| **Hooks / State** | `src/...` | ... |
| **Services / API / Utils** | `src/...` | ... |

---

## 3. End-to-End Execution Flow (Step-by-Step + Diagram)

### 📊 Flow Diagram
```mermaid
sequenceDiagram
    autonumber
    actor User
    participant UI as Component (UI)
    participant Hook as State / Hook
    participant API as Service / API
    User->>UI: Interaction / Page Load
    UI->>Hook: Trigger & Validation
    Hook->>API: Request (Payload)
    API-->>Hook: Response / Error
    Hook-->>UI: State Update & Side Effects
```
*(Choose `sequenceDiagram` or `flowchart TD` based on the flow. Quote labels containing special characters.)*

### 🔄 Lifecycle Steps
1. **Initialization / Mount:** `[file:line]` ...
2. **User Interaction & Validation:** `[file:line]` ...
3. **Data Processing & API Call:** `[file:line]` ...
4. **Side Effects & UI Feedback (Success / Error):** `[file:line]` ...

---

## 4. Data Models, State & API Contracts
- **Core Types / Interfaces:**
  ```typescript
  // Actual type/payload contracts from the codebase
  ```
- **API Endpoints & Query/Store Keys:** ...
- **Persistence & Side Effects (URL Params / Storage / Cookies / Events):** ...

---

## 5. Hidden Business Rules, UX States & Edge Cases
- **Inline Business Rules:** Special `if` conditions, guards, formulas, and fallback values (`[file:line]`).
- **UX States:** How Loading, Error, Empty, and Disabled states are handled.
- **Gotchas & Fragile Points:** Critical side effects or tech debt a developer modifying this code must know.
```

---

### 4. Output & Save Location Handling (Mandatory Check)

#### Case A: User Specified a Save Path in the Prompt
*(e.g., `/erdemuslu-doc analyze auth flow and save to docs/auth-flow.md`)*
1. If the target path is under `.ai/`, ensure `.ai/` is excluded in `.git/info/exclude`:
   ```bash
   # worktree-safe: .git may be a file, always use git-common-dir
   EXCLUDE="$(git rev-parse --path-format=absolute --git-common-dir)/info/exclude"
   grep -qxF ".ai/" "$EXCLUDE" 2>/dev/null || echo ".ai/" >> "$EXCLUDE"
   ```
2. Write the document directly to the requested path and return a clickable link.

#### Case B: No Save Path Specified (Default)
1. Present the complete analysis in chat.
2. **Do not write to disk yet.** Ask where to save it using clear options:

```markdown
---
💾 **Where should I save this document?**
1. **`.ai/docs/<topic-slug>.md`** *(Git-ignored local working note — automatically readable by `/erdemuslu-frame` and `/erdemuslu-spec`)*
2. **`docs/<topic-slug>.md`** *(Project documentation folder — tracked in Git)*
3. **Custom path** *(e.g., your notes vault or another folder — reply with the path)*
4. **Don't save** *(Keep it in chat only)*
```

3. Once the user picks an option, write the file accordingly (adding `.ai/` to `.git/info/exclude` if option `1` is chosen).

---

**Closing rule:** Always end the response with a **🙋 Needs Your Input** section (translated to the active response language) consolidating every question or decision waiting on the user; if none, write "None".
