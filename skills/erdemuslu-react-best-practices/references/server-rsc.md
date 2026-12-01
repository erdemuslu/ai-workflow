# 3. Server & Next.js App Router (`HIGH`)

Apply these rules when the project uses Next.js App Router / React Server Components (RSC). Skip in pure client-only SPAs.

---

### `server-client-boundary`
Keep layouts and pages as Server Components; push `"use client"` down to the smallest interactive leaf. Pass Server Components into Client wrappers via `children` or named slots.

```tsx
// ❌ Marks entire page + static content as client bundle
'use client';
export default function ProductPage({ product }: Props) {
  const [open, setOpen] = useState(false);
  return (
    <main>
      <StaticProductSpecs product={product} />
      <button type="button" onClick={() => setOpen(true)}>Buy</button>
      {open ? <BuyDialog /> : null}
    </main>
  );
}

// ✅ Server page + tiny interactive leaf
export default async function ProductPage({ params }: Props) {
  const product = await getProduct((await params).id);
  return (
    <main>
      <StaticProductSpecs product={product} />
      <BuyButton productId={product.id} />
    </main>
  );
}
```

---

### `server-auth-actions`
Server Actions are public HTTP endpoints. Always verify authentication, authorization (ownership/role), and input schema inside every `"use server"` function—never rely on UI visibility or middleware alone.

```ts
'use server';
export async function deleteProject(projectId: string) {
  const session = await getSession();
  if (!session) throw new Error('Unauthorized');

  const parsedId = z.string().uuid().parse(projectId);
  const project = await db.project.findFirst({
    where: { id: parsedId, ownerId: session.userId },
  });
  if (!project) throw new Error('Forbidden');

  await db.project.delete({ where: { id: parsedId } });
}
```

---

### `server-cache-react`
Wrap per-request server helpers (current user, workspace lookup) with `React.cache()` so multiple Server Components in the same render pass share a single query.

```ts
import { cache } from 'react';

// Deduplicated automatically per server request
export const getCurrentUser = cache(async () => {
  const session = await getSession();
  if (!session) return null;
  return db.user.findUnique({ where: { id: session.userId } });
});
```

---

### `server-cache-lru`
For hot read-only data shared across requests (feature config, public catalog), use a bounded LRU cache (with TTL & max entries) or Next.js cache APIs (`use cache` / `unstable_cache` / Redis) rather than unbounded in-memory objects.

---

### `server-serialization`
Serialize only the fields the Client Component actually renders. Passing raw ORM/DB objects bloats the RSC flight payload and risks leaking sensitive fields (`passwordHash`, internal tokens).

```tsx
// ❌ Sends full user + relations + private columns to client HTML payload
<ProfileCard user={dbUser} />

// ✅ Narrow DTO across RSC boundary
<ProfileCard
  user={{ id: dbUser.id, name: dbUser.name, avatarUrl: dbUser.avatarUrl }}
/>
```

---

### `server-dedup-props`
Avoid passing the same large array/object multiple times under different prop names or derived copies across an RSC boundary—each distinct object reference gets serialized separately in the Flight payload.

```tsx
// ❌ Serializes items twice in Flight payload
<Table items={items} sortedItems={[...items].sort(byName)} />

// ✅ Pass once; sort/derive on the consumer side if needed
<Table items={items} />
```

---

### `server-hoist-static-io`
Hoist static file reads (fonts for OG images, static JSON/markdown templates) to module scope so they run once per server instance instead of on every request.

```ts
// ✅ Loaded once at module init (or cached promise)
const fontPromise = fs.readFile(new URL('./Inter-Bold.ttf', import.meta.url));

export async function GET() {
  const font = await fontPromise;
  return generateOgImage(font);
}
```

---

### `server-no-shared-module-state`
Never store request-scoped or user-scoped mutable state in module-level variables (`let currentUser = ...`). Concurrent server requests share module memory and will leak data across users.

---

### `server-parallel-fetching`
When parent and child Server Components both fetch independent data, avoid awaiting in parent before rendering children. Split into sibling async components or start promises at the top.

```tsx
// ❌ Child waits for Parent's await before starting its own fetch
export default async function Page({ params }: Props) {
  const user = await getUser(params.id);
  return (
    <>
      <Header user={user} />
      <SlowActivityFeed userId={params.id} />
    </>
  );
}

// ✅ Sibling async components fetch concurrently
export default function Page({ params }: Props) {
  return (
    <>
      <Suspense fallback={<HeaderSkeleton />}>
        <UserHeader id={params.id} />
      </Suspense>
      <Suspense fallback={<FeedSkeleton />}>
        <SlowActivityFeed userId={params.id} />
      </Suspense>
    </>
  );
}
```

---

### `server-parallel-nested-fetching`
When each item in a list requires a follow-up fetch, chain the nested fetch inside `Promise.all` (or batch with `WHERE id IN (...)` — preferred!) instead of awaiting inside a `for` loop.

```ts
// ❌ N sequential queries
const results = [];
for (const org of orgs) {
  results.push(await getOrgMembers(org.id));
}

// ✅ Batch query if supported, otherwise parallelized
const results = await Promise.all(orgs.map((org) => getOrgMembers(org.id)));
```

---

### `server-after-nonblocking`
Use Next.js `after()` (from `next/server`) for post-response side effects (audit logs, analytics, webhook pings) so users don't wait for non-critical I/O.

```ts
import { after } from 'next/server';

export async function POST(req: Request) {
  const order = await createOrder(await req.json());
  after(async () => {
    await logAuditEvent('order.created', order.id);
  });
  return NextResponse.json(order, { status: 201 });
}
```
