# 6. State Architecture — Local State, Zustand & Context (`MEDIUM-HIGH`)

Choose the narrowest state scope that fits the lifecycle: local state → URL params → server cache (TanStack Query) → global client store (Zustand / Context).

---

### `state-colocate-first`
Keep UI state (`isOpen`, hover index, draft input) inside the component that owns it. Only lift state when siblings must coordinate; never dump transient component UI flags into a global store.

---

### `state-url-as-source-of-truth`
Store shareable/bookmarkable view state—active tab, search query, filters, sort order, pagination, selected entity ID—in URL search params (`useSearchParams` / `nuqs`) instead of duplicating it in `useState` or Zustand.

```tsx
// ❌ Lost on refresh, unshareable, drifts out of sync with URL
const [page, setPage] = useState(1);
const [sort, setSort] = useState<'asc' | 'desc'>('desc');

// ✅ Survives refresh, back/forward navigation, and link sharing
const searchParams = useSearchParams();
const page = Number(searchParams.get('page') ?? 1);
```

---

### `state-no-mirroring-data`
Never copy props or TanStack Query `data` into `useState` or Zustand via `useEffect`. Mirroring creates stale snapshots and double renders. Derive during render or read directly from the single source of truth.

```tsx
// ❌ Stale mirror + extra render pass
const { data: user } = useUserQuery(id);
const [fullName, setFullName] = useState('');
useEffect(() => {
  if (user) setFullName(`${user.firstName} ${user.lastName}`);
}, [user]);

// ✅ Single source of truth
const { data: user } = useUserQuery(id);
const fullName = user ? `${user.firstName} ${user.lastName}` : '';
```

*(Exception: initializing an editable form draft from initial server data—use `key={entity.id}` or form library `values`/`defaultValues` instead of an effect sync.)*

---

### `state-zustand-atomic-selectors`
Never call `useStore()` without a selector or return a new object `{ a, b }` without `useShallow`—both cause re-renders on **every** unrelated store update.

```tsx
// ❌ Re-renders on any change in the entire store
const { sidebarOpen, theme } = useAppStore();

// ❌ Fresh object reference every snapshot → infinite loop / constant re-render
const { sidebarOpen, theme } = useAppStore((s) => ({
  sidebarOpen: s.sidebarOpen,
  theme: s.theme,
}));

// ✅ Atomic primitive selectors (best)
const sidebarOpen = useAppStore((s) => s.sidebarOpen);
const theme = useAppStore((s) => s.theme);

// ✅ Or useShallow when selecting multiple fields
import { useShallow } from 'zustand/react/shallow';
const { sidebarOpen, theme } = useAppStore(
  useShallow((s) => ({ sidebarOpen: s.sidebarOpen, theme: s.theme })),
);
```

---

### `state-zustand-actions-separation`
Keep Zustand actions stable (defined once in `create(...)`, or grouped under an immutable `actions` object) so components that only trigger actions never re-render when state changes.

```ts
type FilterStore = {
  query: string;
  onlyActive: boolean;
  actions: {
    setQuery: (q: string) => void;
    toggleActive: () => void;
  };
};

export const useFilterStore = create<FilterStore>((set) => ({
  query: '',
  onlyActive: false,
  actions: {
    setQuery: (query) => set({ query }),
    toggleActive: () => set((s) => ({ onlyActive: !s.onlyActive })),
  },
}));

// Action-only consumer never re-renders when `query` changes
export const useFilterActions = () => useFilterStore((s) => s.actions);
```

---

### `state-split-context-read-write`
When using React Context for frequently changing state, split the changing **state** context from the stable **actions/dispatch** context and memoize provider values. Otherwise every consumer—even action-only buttons—re-renders on every state change.

```tsx
const ModalStateContext = createContext<ModalState | null>(null);
const ModalActionsContext = createContext<ModalActions | null>(null);

export function ModalProvider({ children }: { children: React.ReactNode }) {
  const [state, setState] = useState<ModalState>({ open: false });
  const actions = useMemo<ModalActions>(
    () => ({
      open: (id: string) => setState({ open: true, id }),
      close: () => setState({ open: false }),
    }),
    [],
  );

  return (
    <ModalActionsContext value={actions}>
      <ModalStateContext value={state}>{children}</ModalStateContext>
    </ModalActionsContext>
  );
}
```
