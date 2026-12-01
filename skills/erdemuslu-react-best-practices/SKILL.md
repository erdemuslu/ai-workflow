---
name: erdemuslu-react-best-practices
description: "React, Next.js, TypeScript, TanStack Query, Zustand, and Tailwind best practices & performance reference. Use when writing, reviewing, or refactoring React/Next.js code, optimizing waterfalls, bundle size, RSC boundaries, re-renders, hydration, or state architecture."
---

# React & Next.js Best Practices (`/erdemuslu-react-best-practices`)

Priority-ranked engineering reference for writing, reviewing, and refactoring React and Next.js codebases. Built with progressive disclosure: read this index first, then load **only** the `references/*.md` files matching the code you are touching.

> Adapted from Vercel's `react-best-practices` (MIT License) and extended for daily TypeScript, TanStack Query, Zustand, and Tailwind workflows.

---

## Operating Rules

1. **Detect Stack First:** Check `package.json` before applying framework rules. Skip Next.js RSC/App Router rules in pure Vite/CRA SPAs; skip manual `useMemo`/`useCallback`/`React.memo` advice when React Compiler (`babel-plugin-react-compiler` / `reactCompiler: true`) is active.
2. **Repo Conventions Win:** Project-level `CLAUDE.md`, `AGENTS.md`, and ESLint/TS config override generic guidelines here.
3. **Progressive Loading:** Load only the 1–3 reference files relevant to the task or diff. Never bulk-load all references unless performing a full architectural audit.
4. **No Premature Optimization:** Prioritize `CRITICAL` and `HIGH` issues (waterfalls, bundle bloat, RSC leaks, type escapes, stale state) over micro-optimizations. Never add blanket `useMemo`/`useCallback` without a concrete re-render or compute path.
5. **Output Mode:**
   - **As a shared reference** (invoked from `erdemuslu-implement`, `erdemuslu-review`, `erdemuslu-frontend-audit`, or `erdemuslu-perf-audit`): cite rule IDs (e.g. `async-parallel`, `rerender-derived-state-no-effect`) inside the caller's output format.
   - **Standalone** (`/erdemuslu-react-best-practices` on a file, component, or diff): respond in the language of the user's prompt or active conversation (default: English), ranked by impact (`CRITICAL` → `LOW`), with `[file:line]`, rule ID, 1-line mechanism, and **Before → After** TypeScript snippets. End with **🙋 Needs Your Input** (translated to the active response language).

---

## Categories by Priority

| # | Category | Impact | Prefix | Reference |
| :--- | :--- | :--- | :--- | :--- |
| 1 | Eliminating Async Waterfalls | **CRITICAL** | `async-` | [`references/async-waterfalls.md`](references/async-waterfalls.md) |
| 2 | Bundle Size Optimization | **CRITICAL** | `bundle-` | [`references/bundle-optimization.md`](references/bundle-optimization.md) |
| 3 | Server & Next.js App Router | **HIGH** | `server-` | [`references/server-rsc.md`](references/server-rsc.md) |
| 4 | TypeScript & Component Contracts | **HIGH** | `ts-` | [`references/typescript-contracts.md`](references/typescript-contracts.md) |
| 5 | Client Data Fetching & Storage | **MEDIUM-HIGH** | `client-` | [`references/client-data-fetching.md`](references/client-data-fetching.md) |
| 6 | State Architecture (Local, Zustand, Context) | **MEDIUM-HIGH** | `state-` | [`references/state-management.md`](references/state-management.md) |
| 7 | Re-render Optimization | **MEDIUM** | `rerender-` | [`references/rerender-optimization.md`](references/rerender-optimization.md) |
| 8 | Rendering, Hydration & Media | **MEDIUM** | `rendering-` | [`references/rendering-performance.md`](references/rendering-performance.md) |
| 9 | Tailwind CSS & Component Styling | **MEDIUM** | `style-` | [`references/tailwind-styling.md`](references/tailwind-styling.md) |
| 10 | JS Hot Paths & Advanced React | **LOW-MEDIUM** | `js-`, `advanced-` | [`references/js-and-advanced.md`](references/js-and-advanced.md) |

---

## Quick Reference Index

### 1. Eliminating Async Waterfalls (`references/async-waterfalls.md`)
- `async-cheap-condition-before-await` — Check cheap sync guards before awaiting remote/flag calls
- `async-defer-await` — Move `await` into the branch that actually needs the value
- `async-parallel` — Run independent promises concurrently via `Promise.all` / `Promise.allSettled`
- `async-dependencies` — Start partial-dependency chains early instead of serializing all awaits
- `async-api-routes` — Kick off independent promises early and await late in route handlers / server actions
- `async-suspense-boundaries` — Stream slow subtrees behind `<Suspense>` instead of blocking the whole page

### 2. Bundle Size Optimization (`references/bundle-optimization.md`)
- `bundle-barrel-imports` — Import directly from subpaths; avoid icon/utility barrel files
- `bundle-analyzable-paths` — Keep dynamic import & FS paths statically analyzable
- `bundle-dynamic-imports` — Lazy-load heavy client widgets (charts, editors, modals) via `next/dynamic` or `React.lazy`
- `bundle-defer-third-party` — Load analytics, chat widgets, and logging after hydration
- `bundle-conditional` — Dynamically import feature modules only when the feature is activated
- `bundle-preload` — Preload heavy chunks on hover/focus intent for perceived instant transitions

### 3. Server & Next.js App Router (`references/server-rsc.md`)
- `server-client-boundary` — Push `"use client"` down to interactive leaves; pass RSC children via slots
- `server-auth-actions` — Authenticate and authorize inside every Server Action like an API route
- `server-cache-react` — Use `React.cache()` for per-request deduplication across server components
- `server-cache-lru` — Use bounded LRU/distributed cache for hot cross-request data
- `server-dedup-props` — Avoid passing duplicate/aliased serialized objects across the RSC boundary
- `server-hoist-static-io` — Hoist static asset/font/file reads to module level
- `server-no-shared-module-state` — Never store mutable per-request user state in module-level variables
- `server-serialization` — Pass minimal DTO fields across Server → Client boundaries (never raw DB rows/tokens)
- `server-parallel-fetching` — Restructure sibling Server Components to fetch in parallel, not waterfalls
- `server-parallel-nested-fetching` — Chain nested per-item fetches inside `Promise.all`
- `server-after-nonblocking` — Use `after()` for post-response logging, analytics, and revalidation

### 4. TypeScript & Component Contracts (`references/typescript-contracts.md`)
- `ts-no-unsafe-escapes` — Avoid unjustified `any`, `as`, `!`, and `@ts-ignore`
- `ts-discriminated-unions` — Model mutually exclusive UI/async states as discriminated unions, not boolean bags
- `ts-validate-external-boundaries` — Parse untrusted API/URL/storage payloads at runtime (Zod/Valibot/guards)
- `ts-narrow-props-and-events` — Prefer explicit component prop contracts and `React.ComponentPropsWithoutRef`
- `ts-const-assertions-over-enums` — Prefer `as const` objects + union types over TS `enum`
- `ts-exhaustive-switch` — Enforce exhaustiveness with `never` checks on union switches

### 5. Client Data Fetching & Storage (`references/client-data-fetching.md`)
- `client-query-dedup` — Use TanStack Query / SWR for request deduplication, caching, and retries
- `client-no-fetch-in-effect` — Avoid raw `fetch` + `useState` in `useEffect` when a query client exists
- `client-query-key-factory` — Centralize hierarchical query keys and scope invalidations tightly
- `client-select-for-derived-data` — Use `select` to subscribe components only to the slice they render
- `client-abort-race-conditions` — Pass `AbortSignal` / ignore stale responses on rapid filter or route changes
- `client-event-listeners` — Deduplicate global `window`/`document` listeners and always clean up
- `client-passive-event-listeners` — Mark `scroll`/`wheel`/`touchstart` listeners `{ passive: true }`
- `client-localstorage-schema` — Version, minimize, and safely parse `localStorage` payloads

### 6. State Architecture (`references/state-management.md`)
- `state-colocate-first` — Keep state as close to its consumers as possible before lifting
- `state-url-as-source-of-truth` — Store shareable filters, pagination, tabs, and modals in URL search params
- `state-no-mirroring-data` — Never copy props or TanStack Query server data into local state/Zustand
- `state-zustand-atomic-selectors` — Subscribe to primitive/atomic Zustand slices or use `useShallow`
- `state-zustand-actions-separation` — Keep actions stable; avoid creating fresh objects inside selectors
- `state-split-context-read-write` — Split fast-changing Context state from stable dispatch/actions

### 7. Re-render Optimization (`references/rerender-optimization.md`)
- `rerender-defer-reads` — Don't subscribe to state read only inside event callbacks
- `rerender-memo` — Extract expensive subtrees into `React.memo` only when props stay stable
- `rerender-memo-with-default-value` — Hoist default non-primitive props (`[]`, `{}`) to module constants
- `rerender-dependencies` — Depend on primitives in `useEffect`/`useMemo`, not whole objects
- `rerender-derived-state` — Subscribe to derived booleans/primitives instead of raw high-churn values
- `rerender-derived-state-no-effect` — Compute derived values during render, not via `useEffect` + `setState`
- `rerender-functional-setstate` — Use functional `setState(prev => ...)` to keep callbacks stable
- `rerender-lazy-state-init` — Pass an initializer function `useState(() => ...)` for expensive initial values
- `rerender-simple-expression-in-memo` — Skip `useMemo` for cheap primitive expressions
- `rerender-split-combined-hooks` — Split hooks with independent lifecycles or dependencies
- `rerender-move-effect-to-event` — Run user-triggered side effects in event handlers, not `useEffect`
- `rerender-transitions` — Wrap non-urgent state updates in `startTransition`
- `rerender-use-deferred-value` — Keep inputs responsive by deferring heavy filtered/rendered trees
- `rerender-use-ref-transient-values` — Store rapid transient values (cursor, timers, scroll) in `useRef`
- `rerender-no-inline-components` — Never declare component functions inside another component's render

### 8. Rendering, Hydration & Media (`references/rendering-performance.md`)
- `rendering-animate-svg-wrapper` — Animate a GPU-composited wrapper `div`, not the `<svg>` itself
- `rendering-content-visibility` — Apply `content-visibility: auto` + `contain-intrinsic-size` to long lists
- `rendering-hoist-jsx` — Hoist static, prop-independent JSX outside component render
- `rendering-svg-precision` — Trim excessive decimal precision in inline SVG paths
- `rendering-hydration-no-flicker` — Use a tiny blocking script for theme/client-only initial visual state
- `rendering-hydration-suppress-warning` — Use `suppressHydrationWarning` strictly for unavoidable leaf mismatches (timestamps/locales)
- `rendering-activity` — Use React `<Activity>` to preserve state of hidden tabs/panels where supported
- `rendering-conditional-render` — Use explicit ternary (`count > 0 ? ... : null`) instead of `count && ...`
- `rendering-usetransition-loading` — Prefer `useTransition` `isPending` over manual loading booleans for transitions
- `rendering-resource-hints` — Use React DOM `preload` / `preconnect` / `prefetchDNS` for critical assets
- `rendering-script-defer-async` — Mark third-party `<script>` tags `async` or `defer`

### 9. Tailwind CSS & Component Styling (`references/tailwind-styling.md`)
- `style-no-dynamic-class-interpolation` — Use complete static class strings so Tailwind's scanner retains them
- `style-cn-clsx-over-nested-ternaries` — Compose conditional classes with `cn()` / `clsx` instead of nested ternaries
- `style-cva-for-variants` — Extract multi-axis component variants into `cva` or a lookup map
- `style-avoid-arbitrary-when-token-exists` — Prefer theme tokens over one-off arbitrary `[#...]` / `[13px]` values
- `style-layout-stability-dimensions` — Reserve explicit aspect ratios / dimensions on media and skeletons to prevent CLS

### 10. JS Hot Paths & Advanced React (`references/js-and-advanced.md`)
- `js-batch-dom-css` — Batch DOM/style writes via classes or `cssText` to avoid layout thrashing
- `js-index-maps` — Build a `Map` once for repeated ID lookups instead of `.find()` in loops
- `js-cache-property-access` — Cache deeply nested property lookups inside hot loops
- `js-cache-function-results` — Memoize pure, repeated expensive computations in a bounded module `Map`
- `js-cache-storage` — Cache repeated `localStorage`/`sessionStorage` reads in memory
- `js-combine-iterations` — Merge chained `.filter().map()` passes over large arrays into a single pass
- `js-length-check-first` — Short-circuit array/string equality with `.length` before element scans
- `js-early-exit` — Return early to flatten branches and skip unnecessary work
- `js-hoist-regexp` — Hoist constant `new RegExp(...)` outside loops and renders
- `js-min-max-loop` — Find min/max in `O(n)` instead of sorting (`O(n log n)`)
- `js-set-map-lookups` — Use `Set.has` / `Map.get` (`O(1)`) over `Array.includes` (`O(n)`)
- `js-tosorted-immutable` — Prefer `.toSorted()` / `.toReversed()` over mutating `.sort()` on props/state
- `js-flatmap-filter` — Use `.flatMap()` to filter and transform in one allocation
- `js-request-idle-callback` — Defer non-critical telemetry/indexing to `requestIdleCallback`
- `advanced-effect-event-deps` — Keep `useEffectEvent` callbacks out of `useEffect` dependency arrays
- `advanced-event-handler-refs` — Stabilize subscriptions with latest-handler refs when `useEffectEvent` isn't available
- `advanced-init-once` — Guard one-time app/SDK initialization outside React render/effect lifecycles
- `advanced-use-latest` — Use a `useLatest` ref hook to read fresh values in stable callbacks
