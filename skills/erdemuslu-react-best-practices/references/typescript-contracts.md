# 4. TypeScript & Component Contracts (`HIGH`)

Strong types catch contract regressions at compile time instead of runtime.

---

### `ts-no-unsafe-escapes`
Avoid `any`, unguarded `as` assertions, non-null `!`, and `@ts-ignore`. When an escape is genuinely unavoidable (broken third-party `.d.ts`), narrow via `unknown` + type guard or document a concrete `// Why:` comment.

```ts
// ❌ Silently hides runtime crashes
const user = JSON.parse(raw) as User;
const first = items[0]!;

// ✅ Runtime guard + safe narrowing
const parsed: unknown = JSON.parse(raw);
const user = userSchema.parse(parsed);
const first = items.at(0);
if (!first) return null;
```

---

### `ts-discriminated-unions`
Model mutually exclusive states (async status, modal modes, polymorphic props) as discriminated unions rather than optional boolean/field bags that allow impossible states.

```ts
// ❌ Allows { status: 'success', data: undefined, error: new Error() }
type RequestState<T> = {
  isLoading: boolean;
  data?: T;
  error?: string;
};

// ✅ Impossible states are unrepresentable
type RequestState<T> =
  | { status: 'idle' }
  | { status: 'loading' }
  | { status: 'error'; error: string }
  | { status: 'success'; data: T };
```

---

### `ts-validate-external-boundaries`
TypeScript types vanish at runtime. Validate untrusted external boundaries—API responses, URL search params, `localStorage`, `postMessage`, webhook bodies—with Zod/Valibot or explicit runtime guards before trusting their shape.

```ts
const filterParamsSchema = z.object({
  page: z.coerce.number().int().min(1).catch(1),
  sort: z.enum(['newest', 'popular']).catch('newest'),
});

const filters = filterParamsSchema.parse(Object.fromEntries(searchParams));
```

---

### `ts-narrow-props-and-events`
Extend native element attributes with `React.ComponentPropsWithoutRef<'button'>` (or `ComponentProps<'button'>` in React 19 where `ref` is a normal prop) instead of duplicating HTML prop definitions or typing `props: any`.

```tsx
// ✅ Preserves full native button props + custom variant
type ButtonProps = React.ComponentProps<'button'> & {
  variant?: 'primary' | 'ghost';
};

export function Button({ variant = 'primary', type = 'button', ...rest }: ButtonProps) {
  return <button type={type} {...rest} />;
}
```

---

### `ts-const-assertions-over-enums`
Prefer `as const` objects with derived union types over TypeScript `enum`. They emit zero runtime enum boilerplate, work seamlessly with erasable syntax / `isolatedModules`, and accept plain string literals cleanly.

```ts
// ✅ Zero-overhead, nominal-free, works with literal strings
export const ORDER_STATUS = {
  PENDING: 'pending',
  PAID: 'paid',
  CANCELLED: 'cancelled',
} as const;

export type OrderStatus = (typeof ORDER_STATUS)[keyof typeof ORDER_STATUS];
```

---

### `ts-exhaustive-switch`
Add a `never` exhaustiveness check on discriminated union switches so adding a new union member causes an immediate compile error wherever it wasn't handled.

```ts
function assertNever(value: never): never {
  throw new Error(`Unhandled variant: ${String(value)}`);
}

function getLabel(status: OrderStatus): string {
  switch (status) {
    case 'pending': return 'Pending';
    case 'paid': return 'Paid';
    case 'cancelled': return 'Cancelled';
    default: return assertNever(status);
  }
}
```
