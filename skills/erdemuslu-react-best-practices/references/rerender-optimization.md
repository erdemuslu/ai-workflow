# 7. Re-render Optimization (`MEDIUM`)

> **React Compiler note:** If the project enables React Compiler (`reactCompiler: true` / `babel-plugin-react-compiler`), skip manual `useMemo`, `useCallback`, and `React.memo` advice unless profiling proves a bailout. Structural rules (`rerender-derived-state-no-effect`, `rerender-no-inline-components`, `rerender-move-effect-to-event`, `rerender-defer-reads`) still apply everywhere.

---

### `rerender-no-inline-components`
Never define a component inside another component's body. Every parent render creates a brand-new function identity, forcing React to **unmount and remount** the subtree (destroying DOM focus, scroll, and local state).

```tsx
// ❌ Unmounts & loses input focus on every Parent render
function Parent() {
  function Row({ name }: { name: string }) {
    return <div>{name}</div>;
  }
  return <Row name="Ali" />;
}

// ✅ Top-level component declaration
function Row({ name }: { name: string }) {
  return <div>{name}</div>;
}
function Parent() {
  return <Row name="Ali" />;
}
```

---

### `rerender-derived-state-no-effect`
Compute derived values synchronously during render instead of storing them in state and syncing via `useEffect`.

```tsx
// ❌ Double render + flicker
const [filtered, setFiltered] = useState(items);
useEffect(() => {
  setFiltered(items.filter((i) => i.active));
}, [items]);

// ✅ Derived inline (wrap in useMemo only if items is large/expensive)
const filtered = items.filter((i) => i.active);
```

---

### `rerender-move-effect-to-event`
Logic triggered by a specific user action (form submit, button click, toast on save) belongs in the **event handler**, not in a `useEffect` watching a flag.

```tsx
// ❌ Effect runs accidentally on remount / StrictMode
useEffect(() => {
  if (submitted) trackEvent('checkout_submitted');
}, [submitted]);

// ✅ Fires exactly once when the user clicks
function handleSubmit() {
  submitOrder();
  trackEvent('checkout_submitted');
}
```

---

### `rerender-defer-reads`
Don't subscribe a component to fast-changing state (searchParams, store value) if it only reads that value inside an event handler—read it on demand inside the callback (`useStore.getState()`, `window.location.search`, or a ref).

```tsx
// ❌ Re-renders button every time any query param changes
const searchParams = useSearchParams();
const handleShare = () => copyLink(searchParams.get('ref'));

// ✅ Zero subscription overhead
const handleShare = () => {
  const ref = new URLSearchParams(window.location.search).get('ref');
  copyLink(ref);
};
```

---

### `rerender-derived-state`
Subscribe to a derived boolean or coarse primitive instead of a continuous high-churn value (e.g., `isMobile` instead of raw `window.innerWidth`).

```tsx
// ❌ Re-renders on every pixel of resize
const width = useWindowWidth();
const isMobile = width < 768;

// ✅ Re-renders only when crossing the 768px breakpoint
const isMobile = useMediaQuery('(max-width: 767px)');
```

---

### `rerender-functional-setstate`
Use functional updates (`setCount((c) => c + 1)`) when new state depends on previous state. This avoids stale closures and removes state from callback dependencies.

```tsx
// ❌ Callback identity changes on every item addition
const addItem = useCallback((item: Item) => setItems([...items, item]), [items]);

// ✅ Stable callback with empty deps
const addItem = useCallback((item: Item) => {
  setItems((prev) => [...prev, item]);
}, []);
```

---

### `rerender-lazy-state-init`
Pass a function to `useState(() => ...)` when computing the initial value is non-trivial (`JSON.parse`, `localStorage`, array construction). Passing the value directly re-executes the expression on every render even though React ignores it.

```tsx
// ❌ Parses JSON on every single render
const [draft, setDraft] = useState(JSON.parse(localStorage.getItem('draft') ?? '{}'));

// ✅ Runs once on initial mount
const [draft, setDraft] = useState(() => readDraftFromStorage());
```

---

### `rerender-memo`
Extract an expensive subtree into a `React.memo` child **only** when the parent re-renders frequently for unrelated reasons and the child's props can remain referentially stable.

---

### `rerender-memo-with-default-value`
Hoist default non-primitive props (`items = []`, `config = {}`, `onClick = () => {}`) to module-level constants so they don't break `React.memo` or effect dependencies on every render.

```tsx
// ❌ New [] reference every render when prop is omitted
const List = memo(function List({ items = [] }: { items?: Item[] }) { ... });

// ✅ Stable module-level reference
const EMPTY_ITEMS: Item[] = [];
const List = memo(function List({ items = EMPTY_ITEMS }: { items?: Item[] }) { ... });
```

---

### `rerender-dependencies`
Depend on primitive fields in `useEffect`/`useMemo` instead of whole objects whose reference may change even when the relevant field did not.

```tsx
// ❌ Re-runs whenever any user field or wrapper object changes
useEffect(() => {
  syncAnalyticsUser(user.id);
}, [user]);

// ✅ Re-runs only when user.id actually changes
useEffect(() => {
  syncAnalyticsUser(user.id);
}, [user.id]);
```

---

### `rerender-simple-expression-in-memo`
Don't wrap cheap primitive expressions (`a + b`, `!isLoading && items.length > 0`) in `useMemo`. The hook overhead costs more than the expression and adds visual noise.

---

### `rerender-split-combined-hooks`
Split a `useEffect` or `useMemo` that mixes unrelated dependencies so changing one dependency doesn't re-run expensive work belonging to another.

---

### `rerender-transitions`
Wrap non-urgent UI updates (switching heavy tabs, updating large filter results) in `startTransition` so typing and clicks stay immediate.

```tsx
const [isPending, startTransition] = useTransition();

function selectTab(nextTab: TabId) {
  startTransition(() => setActiveTab(nextTab));
}
```

---

### `rerender-use-deferred-value`
Keep controlled inputs responsive while rendering a heavy filtered list by passing a deferred value to the memoized list.

```tsx
const [query, setQuery] = useState('');
const deferredQuery = useDeferredValue(query);
// Input binds to `query`; heavy <FilteredResults query={deferredQuery} /> lags gracefully
```

---

### `rerender-use-ref-transient-values`
Store high-frequency transient values that don't need to trigger visual React renders (pointer coordinates, drag deltas, timer IDs, previous scroll offset) in `useRef` instead of `useState`.
