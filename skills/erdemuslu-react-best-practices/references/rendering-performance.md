# 8. Rendering, Hydration & Media (`MEDIUM`)

Keep browser paint work light, prevent hydration glitches, and avoid subtle JSX rendering traps.

---

### `rendering-conditional-render`
Prefer explicit ternaries (`count > 0 ? <Badge count={count} /> : null`) over `count && <Badge />`. With `&&`, falsy numbers like `0` or `NaN` render literal `"0"` into the DOM.

```tsx
// ❌ Renders "0" on screen when count is 0
{items.length && <Badge count={items.length} />}

// ✅ Renders nothing when empty
{items.length > 0 ? <Badge count={items.length} /> : null}
```

---

### `rendering-hoist-jsx`
Hoist static, prop-independent JSX elements (constant icons, empty-state illustrations, static dividers) outside the component so React reuses the exact element object instead of reallocating every render.

```tsx
const EMPTY_ICON = <InboxIcon className="size-8 text-muted-foreground" aria-hidden />;

export function EmptyState({ message }: { message: string }) {
  return (
    <div>
      {EMPTY_ICON}
      <p>{message}</p>
    </div>
  );
}
```

---

### `rendering-content-visibility`
For long feeds/tables (hundreds of off-screen rows) where full virtualization isn't warranted, apply CSS `content-visibility: auto` with `contain-intrinsic-size` so the browser skips layout/paint for off-screen rows.

```css
.feed-card {
  content-visibility: auto;
  contain-intrinsic-size: auto 120px;
}
```

---

### `rendering-animate-svg-wrapper`
Animate GPU-composited `transform`/`opacity` on a wrapper `<div>` rather than animating `<svg>` or `<path>` attributes directly, which triggers CPU repaints.

```tsx
// ✅ Composited on GPU
<div className="animate-spin">
  <SpinnerSvg className="size-4" />
</div>
```

---

### `rendering-svg-precision`
Trim excessive decimal coordinates in hand-embedded SVG paths (e.g., 1–2 decimal places via SVGO) to shrink HTML/JSX bundle payload and parse time.

---

### `rendering-hydration-no-flicker`
For client-only initial visual preferences (dark/light theme stored in `localStorage`), avoid rendering a default theme and flipping inside `useEffect` (causes FOUC). Inject a tiny synchronous inline script before paint (e.g., `next-themes`) that sets the root class/attribute prior to hydration.

---

### `rendering-hydration-suppress-warning`
Use `suppressHydrationWarning` **only** on leaf nodes with genuinely unavoidable server/client drift (localized timestamps, relative time, `<html>` theme class)—never on large subtrees to hide real hydration bugs.

```tsx
<time dateTime={isoString} suppressHydrationWarning>
  {formatLocalTime(isoString)}
</time>
```

---

### `rendering-activity`
In React 19.2+ projects, use `<Activity mode={isOpen ? 'visible' : 'hidden'}>` when toggling tabs/sidebars whose DOM/state should be preserved without paying active-effect or high-priority render cost while hidden.

---

### `rendering-usetransition-loading`
Prefer `const [isPending, startTransition] = useTransition()` over manual `setIsLoading(true)` / `try / finally { setIsLoading(false) }` boilerplate for React transitions and async Server Actions.

---

### `rendering-resource-hints`
Use React DOM's built-in resource hints (`preconnect`, `prefetchDNS`, `preload` from `react-dom`) for critical third-party origins, hero images, or fonts needed immediately after navigation.

```tsx
import { preconnect } from 'react-dom';

export function CheckoutShell() {
  preconnect('https://js.stripe.com');
  return <CheckoutForm />;
}
```

---

### `rendering-script-defer-async`
Never place blocking synchronous `<script src="...">` tags in `<head>`. Always set `async` (independent scripts) or `defer` (DOM-dependent scripts), or use `next/script` with `afterInteractive` / `lazyOnload`.
