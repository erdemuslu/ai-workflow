---
name: erdemuslu-prototype
description: "Build a throwaway prototype to settle a UI or state-flow question: toggleable UI variations on a temporary route, or a single-file HTML state sandbox."
---

# Fast Throwaway UI & State Prototype Builder (`/erdemuslu-prototype`)

## Objective
When the user is unsure *"How should this UI look?"* or *"Does this state/logic flow feel right?"*, build a **fast, throwaway prototype** to settle the question visually in minutes — **without** setting up Storybook, writing tests, or polluting production modules.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep code identifiers, routes, and file paths in English.

---

## Workflow

### 1. Pick the Prototype Mode
Determine which question is being answered (ask 1 quick question only if genuinely ambiguous):

- **Mode A — UI Variations (*"How should it look / which layout works best?"*):**
  - Build **2 to 3 distinct UI/UX variations** on a single temporary route inside the project, using the repo's existing design system / Tailwind / UI primitives (consult `erdemuslu-ui-design/references/anti-slop-and-craft.md` and `modes-and-layout.md` so each variation reflects a genuinely distinct layout/density choice, not generic cards). Route location by router:
    - Next.js App Router: `app/prototype/<name>/page.tsx` → `/prototype/<name>`. (A `_`-prefixed folder is a private folder in App Router and produces no route.)
    - Next.js Pages Router: `pages/prototype/<name>.tsx`.
    - Other routers: register one temporary `/prototype/<name>` route.
  - Add the prototype folder path to `$(git rev-parse --path-format=absolute --git-common-dir)/info/exclude` so it can never be committed.
  - Add a **floating bottom switcher bar** and URL query param (`?variant=a|b|c`) so the user can toggle between variations instantaneously.
  - Surface mock states (e.g., Loading / Empty / Error / Populated toggles) right in the floating bar so every UX state can be inspected without backend setup.

- **Mode B — Logic / State Machine Sandbox (*"Does this flow / state logic work as expected?"*):**
  - Generate a **single, self-contained HTML file** (`.ai/prototypes/<name>.html`) with zero build step (opens directly in any browser).
  - Include interactive trigger buttons, guided scenario tabs (happy path + edge cases), and a live JSON state inspector panel showing every state transition in real time.

### 2. Prototype Rules (Strict)
1. **Clearly Marked Throwaway:** UI prototypes live only under the temporary `prototype/` route folder; HTML prototypes under `.ai/prototypes/`. Both paths are git-excluded. Production components stay untouched.
2. **In-Memory Only:** Never touch production databases or real mutating APIs; use realistic mock data in memory.
3. **Skip the Polish:** No unit tests, no Storybook, no premature abstractions. Optimize purely for **speed of learning**.
4. **Surface the State:** Make state changes and active variant names clearly visible on screen.

---

## Output Structure (Chat Response)

1. **🧪 Prototype Mode & Location:** Which mode was generated and clickable file path.
2. **🚀 How to Run:**
   - UI variation: Dev server URL (e.g., `http://localhost:3000/prototype/<name>?variant=a`).
   - Logic HTML: File path to open directly in the browser.
3. **🎛️ Variations / Scenarios:** What you can compare (A vs B vs C).
4. **Next Step:** *"Once you pick a direction, tell me which variation won; I'll clean up the prototype and carry the decision into `/erdemuslu-frame` or `/erdemuslu-spec`."*

---

**Closing rule:** Always end the response with a **🙋 Needs Your Input** section (translated to the active response language) consolidating every question or decision waiting on the user; if none, write "None".
