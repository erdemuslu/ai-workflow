# 2. Bundle Size Optimization (`CRITICAL`)

Every kilobyte shipped to the client increases download, parse, and hydration cost on every route load.

---

### `bundle-barrel-imports`
Import directly from subpath modules instead of giant barrel files (`index.ts` re-exporting hundreds of icons or utilities) unless the bundler explicitly optimizes that package (`optimizePackageImports` in `next.config`).

```ts
// ❌ Pulls barrel module graph when not tree-shaken cleanly
import { Check, X, ChevronDown } from 'lucide-react';
import { debounce } from 'lodash';

// ✅ Direct subpath import (or configure optimizePackageImports in next.config)
import Check from 'lucide-react/dist/esm/icons/check';
import debounce from 'lodash/debounce';
```

---

### `bundle-analyzable-paths`
Keep dynamic `import(...)` and `fs.readFile(...)` paths statically analyzable. Unbounded template strings force bundlers and serverless file tracers to bundle entire directories.

```ts
// ❌ Bundler includes every file under ./locales or even project root
const loadLocale = (lang: string) => import(`./locales/${lang}`);

// ✅ Explicit static map — bundler traces only known modules
const LOCALE_LOADERS = {
  tr: () => import('./locales/tr.json'),
  en: () => import('./locales/en.json'),
} as const;
type Locale = keyof typeof LOCALE_LOADERS;
const loadLocale = (lang: Locale) => LOCALE_LOADERS[lang]();
```

---

### `bundle-dynamic-imports`
Lazy-load heavy client-only libraries (Monaco/CodeMirror, Recharts/ECharts, PDF viewers, rich-text editors, heavy modals) that are not needed for first paint.

```tsx
// ❌ Ships 300KB editor on initial page load even before user clicks "Edit"
import { RichTextEditor } from '@/components/RichTextEditor';

// ✅ Loaded on demand with skeleton fallback
import dynamic from 'next/dynamic';

const RichTextEditor = dynamic(
  () => import('@/components/RichTextEditor').then((m) => m.RichTextEditor),
  { ssr: false, loading: () => <EditorSkeleton /> },
);
```

*(In Vite/SPA React, use `React.lazy(() => import(...))` wrapped in `<Suspense>`.)*

---

### `bundle-defer-third-party`
Load non-critical third-party scripts (analytics, session replay, support chat, A/B testing) after hydration so they never compete with LCP or TBT.

```tsx
// ❌ Eagerly blocks main thread during initial mount
import '@sentry/replay';

// ✅ Load in Next.js Script strategy or post-hydration dynamic import
import Script from 'next/script';

<Script src="https://cdn.example.com/widget.js" strategy="lazyOnload" />
```

---

### `bundle-conditional`
Load feature-gated or role-gated modules inside the code path that activates them rather than top-level imports.

```ts
// ❌ Ships PDF export library to users who never click Export
import { exportToPdf } from '@/lib/pdf-export';

async function onExport(rows: Row[]) {
  return exportToPdf(rows);
}

// ✅ Import only when triggered
async function onExport(rows: Row[]) {
  const { exportToPdf } = await import('@/lib/pdf-export');
  return exportToPdf(rows);
}
```

---

### `bundle-preload`
Trigger the dynamic `import()` on hover/focus intent so the chunk is already cached by the time the user clicks.

```tsx
const loadModal = () => import('@/components/HeavyReportModal');

export function ReportButton({ onOpen }: { onOpen: () => void }) {
  return (
    <button
      type="button"
      onMouseEnter={() => void loadModal()}
      onFocus={() => void loadModal()}
      onClick={onOpen}
    >
      Open Report
    </button>
  );
}
```
