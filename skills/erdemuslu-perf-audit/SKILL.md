---
name: erdemuslu-perf-audit
description: "Diagnose browser freezes, jank, re-render storms, layout thrashing, and memory leaks on a page, component, or interaction: static code-path analysis plus live measurement when a browser is available."
---

# Frontend Performance & Browser Freeze Profiler (`/erdemuslu-perf-audit`)

## Objective
Diagnose **why a page, component, or interaction freezes the browser**, drops frames, or leaks memory — and provide exact, high-impact optimization patches backed by `[file:line]` evidence.

> **Language Rule:** Respond in the language of the user's prompt or active conversation (default: English). Keep code identifiers and file paths in English.

---

## Workflow

### 1. Scope the Target & Symptom
Identify what is being profiled from the user's prompt:
- **Route / Page** (e.g., `app/dashboard/page.tsx`)
- **Component / Feature** (e.g., `DataTable`, filter sidebar, chat stream)
- **Specific Interaction / Freeze** (e.g., *"Typing in search freezes the tab for 2 seconds"*)

Trace the full render & execution tree for that target (page → child components → hooks → stores/context → data transformations).

### 2. Static Main-Thread & Render Pathology Scan
For React/Next.js targets, consult `erdemuslu-react-best-practices` and load only the matching `references/*.md` files (`async-waterfalls.md`, `bundle-optimization.md`, `rerender-optimization.md`, `rendering-performance.md`, `state-management.md`, `js-and-advanced.md`) to cite rule IDs alongside `[file:line]` evidence.

Audit the target code path across 5 high-impact performance dimensions:

1. **🔴 Synchronous Main-Thread Blockers (Freeze Causes):**
   - `O(n²)` nested loops, heavy `.filter()`/`.map()`/`.sort()` chains running during render or on every keystroke without memoization/debouncing.
   - Expensive `JSON.parse`, `JSON.stringify`, `structuredClone`, regex backtracking, or heavy date/markdown parsing on the main thread.
   - Synchronous `localStorage` / `sessionStorage` reads inside render loops.
2. **⚛️ React Re-Render Storms:**
   - Context `<Provider value={{ ... }}>` creating a fresh object/function reference on every parent render, re-rendering the entire subtree.
   - Unstable inline props (`style={{...}}`, `() => ...`) passed to heavy memoized children or large lists.
   - `useEffect` feedback loops (`stateA` updates → effect triggers `stateB` → re-renders → updates `stateA`).
   - Rendering 200+ DOM-heavy list/table rows without virtualization (`@tanstack/react-virtual` / windowing) or `startTransition` / `useDeferredValue`.
3. **📐 Layout Thrashing & Paint Bottlenecks:**
   - Reading layout properties (`offsetHeight`, `scrollHeight`, `getBoundingClientRect()`) interleaved with DOM/style writes inside loops or scroll/resize handlers.
   - Unthrottled `scroll` / `mousemove` / `resize` listeners.
   - Heavy CSS effects (`backdrop-filter`, large `box-shadow`, un-composited animations) on large scrolling containers.
4. **🧠 Memory Leaks (Progressive Slowdown / Tab Crash):**
   - `setInterval`, `setTimeout`, `addEventListener`, `ResizeObserver`, `IntersectionObserver`, or WebSocket/SSE streams missing cleanup in `useEffect` `return () => ...`.
   - `fetch` requests missing `AbortController` on unmount or rapid filter changes.
   - Unbounded module-level caches/arrays growing across navigations.
5. **📦 Bundle & Parse Overhead:**
   - Heavy libraries imported eagerly on initial route load instead of `next/dynamic` / `React.lazy`.

### 3. Live Measurement / Feedback Loop (When Dev Server or Browser Tooling Is Available)
If a local dev server URL or browser/DevTools/Playwright tool is available in the environment:
- Measure **Long Tasks (`> 50ms`)**, **Interaction to Next Paint (INP)**, **DOM Node Count** (flag if `> 1,500–3,000` nodes in one view), and **JS Heap Size** before vs after triggering the interaction.
- If no browser tool is available, provide a 5-line `performance.now()` or React `<Profiler>` measurement snippet the user can drop in to verify the exact millisecond gain.

---

## Output Structure

Present findings ranked strictly by **estimated main-thread impact**:

```markdown
# ⚡ Performance & Browser Freeze Analysis: <Page / Feature>

- **Analyzed Scope:** `<route / component list>`
- **Measurement Mode:** 🟢 Live Measured / 🟡 Static Code Analysis *(when no live URL/browser tool is available)*

---

## 🔴 1. Critical Freeze Causes (Main-Thread Blockers)
- **[file:line] <Title>** *(Estimated Impact: High)*
  - **Why It Freezes:** <1–2 sentence technical mechanism — e.g. 5,000 rows synchronously filtered and rendered without virtualization on every keystroke.>
  - **Fix (Before → After):**
    ```tsx
    // ❌ Current
    ...
    // ✅ Optimized (`useDeferredValue` / `useMemo` / virtualization / Web Worker)
    ...
    ```

## 🟡 2. Re-Render Storms & Layout Thrashing
- **[file:line] <Title>** ...

## 🟢 3. Memory Leaks & Bundle Improvements
- **[file:line] <Title>** ...

---

## 📊 Verification Plan (Before vs After)
1. <Measurement step / `performance.now()` or DevTools Performance trace metric to compare>
```

---

**Closing rule:** Always end the response with a **🙋 Needs Your Input** section (translated to the active response language) consolidating every question or decision waiting on the user; if none, write "None".
