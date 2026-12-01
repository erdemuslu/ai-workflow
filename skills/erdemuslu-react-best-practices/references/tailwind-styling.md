# 9. Tailwind CSS & Component Styling (`MEDIUM`)

Keep Tailwind output predictable, purge-safe, readable, and free of layout shift.

---

### `style-no-dynamic-class-interpolation`
Tailwind extracts classes statically from source text. Never interpolate dynamic values into partial class names—always map to complete static class strings.

```tsx
// ❌ Purged in production builds — Tailwind never sees `bg-red-500`
<span className={`bg-${color}-500 text-${size}`} />

// ✅ Complete static strings in a lookup map
const TONE_CLASSES = {
  danger: 'bg-red-500 text-white',
  success: 'bg-emerald-500 text-white',
  neutral: 'bg-zinc-200 text-zinc-900',
} as const;

<span className={TONE_CLASSES[tone]} />
```

---

### `style-cn-clsx-over-nested-ternaries`
Use the project's `cn()` (`clsx` + `tailwind-merge`) helper for conditional classes instead of nested template-literal ternaries or string concatenation.

```tsx
// ❌ Fragile, hard to scan, conflicting Tailwind classes don't merge
<button className={`px-4 py-2 ${isActive ? 'bg-blue-600 text-white' : disabled ? 'bg-gray-200 text-gray-400' : 'bg-white'} ${className ?? ''}`} />

// ✅ Clean, merge-safe, easy to read
<button
  className={cn(
    'px-4 py-2 bg-white',
    isActive && 'bg-blue-600 text-white',
    disabled && 'bg-gray-200 text-gray-400',
    className,
  )}
/>
```

---

### `style-cva-for-variants`
When a component has 2+ variant axes (`variant`, `size`, `intent`), define them with `cva` (if installed) or a typed `Record` lookup map outside the render function rather than branching inline inside JSX.

```ts
const badgeVariants = cva('inline-flex items-center rounded-full font-medium', {
  variants: {
    variant: {
      default: 'bg-primary text-primary-foreground',
      outline: 'border border-border text-foreground',
    },
    size: {
      sm: 'px-2 py-0.5 text-xs',
      md: 'px-2.5 py-1 text-sm',
    },
  },
  defaultVariants: { variant: 'default', size: 'md' },
});
```

---

### `style-avoid-arbitrary-when-token-exists`
Prefer design tokens / theme utilities (`text-muted-foreground`, `gap-3`, `rounded-lg`) over ad-hoc arbitrary values (`text-[#6b7280]`, `gap-[12px]`). Arbitrary values bypass dark-mode theming and drift from the design system.

---

### `style-layout-stability-dimensions`
Reserve explicit dimensions (`aspect-video`, `size-10`, explicit `width`/`height` on `<Image>`) on async media, avatars, and skeletons so content never jumps when assets load (CLS).
