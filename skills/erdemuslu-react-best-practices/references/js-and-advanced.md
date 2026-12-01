# 10. JS Hot Paths & Advanced React Patterns (`LOW-MEDIUM`)

Apply JS hot-path optimizations on large collections (`1,000+` items), per-keystroke handlers, or tight loops—never at the cost of readability on tiny arrays.

---

## JavaScript Hot Paths (`js-`)

### `js-set-map-lookups` & `js-index-maps`
Replace repeated `.includes()` / `.find()` inside loops (`O(n * m)`) with a pre-built `Set` or `Map` (`O(n + m)`).

```ts
// ❌ O(n * m)
const enriched = orders.map((o) => ({
  ...o,
  user: users.find((u) => u.id === o.userId),
}));

// ✅ O(n + m)
const userById = new Map(users.map((u) => [u.id, u]));
const enriched = orders.map((o) => ({ ...o, user: userById.get(o.userId) }));
```

---

### `js-combine-iterations` & `js-flatmap-filter`
On large arrays, merge chained `.filter().map()` passes into a single loop or `.flatMap()` to avoid intermediate array allocations.

```ts
// ❌ Two passes + extra array
const activeEmails = users.filter((u) => u.active).map((u) => u.email);

// ✅ Single pass when array is large / hot
const activeEmails = users.flatMap((u) => (u.active ? [u.email] : []));
```

---

### `js-tosorted-immutable`
Never call mutating `.sort()` or `.reverse()` directly on React props or state arrays. Use `.toSorted()` / `.toReversed()` (or `[...arr].sort()` if targeting older runtimes).

```ts
// ❌ Mutates React prop/state array in place
const sorted = items.sort((a, b) => a.price - b.price);

// ✅ Immutable sort
const sorted = items.toSorted((a, b) => a.price - b.price);
```

---

### `js-min-max-loop`
Find min/max in a single `O(n)` pass instead of sorting (`O(n log n)`).

```ts
// ❌ O(n log n) + allocates sorted copy
const latest = items.toSorted((a, b) => b.updatedAt - a.updatedAt)[0];

// ✅ O(n) single pass
let latest = items[0];
for (const item of items) {
  if (item.updatedAt > latest.updatedAt) latest = item;
}
```

---

### `js-hoist-regexp`
Hoist constant `RegExp` instances outside loops and component renders so patterns aren't recompiled repeatedly.

```ts
const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
```

---

### `js-batch-dom-css`
Avoid interleaving DOM layout reads (`offsetHeight`, `getBoundingClientRect`) and writes inside loops (forced synchronous layout / thrashing). Read first, then batch writes via class toggles or `cssText`.

---

### `js-cache-property-access`
In tight loops over thousands of items, cache repeated deep property chains (`const { locale } = config.i18n`) into a local variable.

---

### `js-cache-function-results`
Memoize pure, repeated expensive computations (date formatters `Intl.DateTimeFormat`, regex parsing, slugification) in a bounded module-level `Map`.

```ts
const formatterCache = new Map<string, Intl.NumberFormat>();
export function getCurrencyFormatter(locale: string, currency: string) {
  const key = `${locale}:${currency}`;
  let fmt = formatterCache.get(key);
  if (!fmt) {
    fmt = new Intl.NumberFormat(locale, { style: 'currency', currency });
    formatterCache.set(key, fmt);
  }
  return fmt;
}
```

---

### `js-cache-storage`
`localStorage.getItem` is synchronous I/O. Cache frequently read values in memory and update the cache on writes (and on `window` `storage` events if cross-tab sync is needed).

---

### `js-length-check-first` & `js-early-exit`
Return early on invalid/trivial cases, and compare `.length` before running element-by-element array or string comparisons.

---

### `js-request-idle-callback`
Defer non-urgent background work (search index warming, non-critical telemetry) to `requestIdleCallback` (with a `setTimeout` fallback for Safari).

---

## Advanced React Patterns (`advanced-`)

### `advanced-effect-event-deps`
In React 19.2+, wrap non-reactive callbacks called inside `useEffect` (logging, toast, latest props) with `useEffectEvent` and **omit** the resulting function from the `useEffect` dependency array so the effect only re-subscribes when true reactive inputs change.

```tsx
const onConnected = useEffectEvent(() => {
  showToast(`Connected to ${roomId} as ${theme}`);
});

useEffect(() => {
  const conn = createConnection(roomId);
  conn.on('connected', onConnected);
  conn.connect();
  return () => conn.disconnect();
}, [roomId]); // `onConnected` intentionally omitted
```

---

### `advanced-event-handler-refs` & `advanced-use-latest`
When `useEffectEvent` isn't available, keep a ref synced to the latest callback/value (`useLatest`) so long-lived subscriptions (WebSocket, keyboard shortcuts, observers) stay stable without stale closures.

```ts
export function useLatest<T>(value: T) {
  const ref = useRef(value);
  useLayoutEffect(() => {
    ref.current = value;
  });
  return ref;
}
```

---

### `advanced-init-once`
Run one-time app/SDK initialization (analytics init, error tracking setup, singleton clients) at module scope or behind a module-level guard—never inside a `useEffect` where React StrictMode or layout remounts will initialize it twice.

```ts
let initialized = false;
export function ensureAnalyticsInit() {
  if (initialized || typeof window === 'undefined') return;
  initialized = true;
  analytics.init(process.env.NEXT_PUBLIC_ANALYTICS_KEY!);
}
```
