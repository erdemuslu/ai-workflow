# 5. Client Data Fetching & Storage (`MEDIUM-HIGH`)

Manage server state cleanly on the client: deduplicate requests, prevent race conditions, and guard browser storage.

---

### `client-query-dedup`
Use **TanStack Query** (`useQuery`) or **SWR** (`useSWR`) instead of ad-hoc fetches so multiple mounted components requesting the same resource share a single in-flight request, cache, and retry policy.

```tsx
// ✅ Shared cache + automatic deduplication across components
export function useUserProfile(userId: string) {
  return useQuery({
    queryKey: userKeys.detail(userId),
    queryFn: ({ signal }) => fetchUser(userId, { signal }),
    staleTime: 60_000,
  });
}
```

---

### `client-no-fetch-in-effect`
When TanStack Query or SWR is installed in the project, avoid raw `useEffect` + `fetch` + `useState` chains. Manual effect fetching drops caching, deduplication, retry, and stale-response protection.

```tsx
// ❌ Re-invents loading/error/race-condition handling poorly
useEffect(() => {
  setLoading(true);
  fetch(`/api/items?q=${query}`).then((r) => r.json()).then(setItems);
}, [query]);

// ✅ Let the query client own server state
const { data: items, isPending, error } = useQuery({
  queryKey: itemKeys.search(query),
  queryFn: ({ signal }) => searchItems(query, { signal }),
});
```

---

### `client-query-key-factory`
Centralize hierarchical query keys per feature so cache reads and `invalidateQueries` never drift or over-invalidate unrelated queries.

```ts
export const projectKeys = {
  all: ['projects'] as const,
  lists: () => [...projectKeys.all, 'list'] as const,
  list: (filters: ProjectFilters) => [...projectKeys.lists(), filters] as const,
  details: () => [...projectKeys.all, 'detail'] as const,
  detail: (id: string) => [...projectKeys.details(), id] as const,
};

// Invalidates only project lists, not unrelated caches
queryClient.invalidateQueries({ queryKey: projectKeys.lists() });
```

---

### `client-select-for-derived-data`
When a component only renders a small slice or derived value from a large query response, use TanStack Query's `select` option so unrelated field changes don't re-render the component.

```tsx
// ✅ Re-renders only when the count changes
const { data: unreadCount = 0 } = useQuery({
  queryKey: notificationKeys.all,
  queryFn: fetchNotifications,
  select: (list) => list.filter((n) => !n.read).length,
});
```

---

### `client-abort-race-conditions`
Whenever manual `fetch` is unavoidable (e.g., streaming or custom non-query hooks), pass an `AbortController.signal` and abort in the `useEffect` cleanup so slower out-of-order responses never overwrite newer state.

```tsx
useEffect(() => {
  const controller = new AbortController();
  fetch(`/api/search?q=${encodeURIComponent(query)}`, { signal: controller.signal })
    .then((r) => r.json())
    .then(setResults)
    .catch((err) => {
      if (err instanceof Error && err.name !== 'AbortError') setError(err);
    });
  return () => controller.abort();
}, [query]);
```

---

### `client-event-listeners`
Deduplicate global `window`/`document` listeners (e.g., `resize`, `keydown`, `online`) when many component instances need the same event—use a shared store/module subscriber with reference counting (`useSyncExternalStore`) instead of attaching `N` identical listeners.

```ts
// ✅ One listener shared across all consumers via useSyncExternalStore
function subscribeOnline(cb: () => void) {
  window.addEventListener('online', cb);
  window.addEventListener('offline', cb);
  return () => {
    window.removeEventListener('online', cb);
    window.removeEventListener('offline', cb);
  };
}
export const useIsOnline = () =>
  useSyncExternalStore(subscribeOnline, () => navigator.onLine, () => true);
```

---

### `client-passive-event-listeners`
Mark `scroll`, `wheel`, `touchstart`, and `touchmove` listeners `{ passive: true }` unless you explicitly call `event.preventDefault()`. Without `passive: true`, browsers delay scrolling while waiting to see if JS cancels the event.

```ts
window.addEventListener('scroll', onScroll, { passive: true });
```

---

### `client-localstorage-schema`
Version `localStorage` keys, store only minimal non-sensitive fields, and wrap reads/writes in `try/catch` (private mode, quota exceeded, corrupted JSON). Never store secrets or auth tokens in `localStorage`.

```ts
const STORAGE_KEY = 'prefs:v2';

export function readPrefs(): Prefs {
  try {
    const raw = window.localStorage.getItem(STORAGE_KEY);
    if (!raw) return DEFAULT_PREFS;
    return prefsSchema.parse(JSON.parse(raw));
  } catch {
    return DEFAULT_PREFS;
  }
}
```
