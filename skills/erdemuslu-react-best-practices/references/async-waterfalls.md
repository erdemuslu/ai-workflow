# 1. Eliminating Async Waterfalls (`CRITICAL`)

Sequential `await` calls multiply network latency. Eliminate waterfalls before touching micro-optimizations.

---

### `async-cheap-condition-before-await`
Check cheap synchronous guards (permissions, feature flags already in memory, input validation) before awaiting remote calls.

```ts
// ❌ Awaits remote config even when input is invalid
async function submitOrder(userId: string, items: Item[]) {
  const flags = await getFeatureFlags(userId);
  if (items.length === 0) return { ok: false };
  return processOrder(items, flags);
}

// ✅ Cheap sync exit first
async function submitOrder(userId: string, items: Item[]) {
  if (items.length === 0) return { ok: false };
  const flags = await getFeatureFlags(userId);
  return processOrder(items, flags);
}
```

---

### `async-defer-await`
Move `await` into the branch that actually consumes the result so skipped paths never pay the wait.

```ts
// ❌ Blocks even when skipProcessing is true
async function handleRequest(userId: string, skipProcessing: boolean) {
  const userData = await fetchUserData(userId);
  if (skipProcessing) return { skipped: true };
  return processUserData(userData);
}

// ✅ Await only inside the consuming branch
async function handleRequest(userId: string, skipProcessing: boolean) {
  if (skipProcessing) return { skipped: true };
  const userData = await fetchUserData(userId);
  return processUserData(userData);
}
```

---

### `async-parallel`
Run independent async calls concurrently with `Promise.all` (or `Promise.allSettled` when partial failure is acceptable).

```ts
// ❌ 3 sequential round trips
const user = await fetchUser(id);
const posts = await fetchPosts(id);
const stats = await fetchStats(id);

// ✅ 1 concurrent round trip
const [user, posts, stats] = await Promise.all([
  fetchUser(id),
  fetchPosts(id),
  fetchStats(id),
]);
```

---

### `async-dependencies`
When tasks have partial dependencies (e.g., `B` depends on `A`, `C` is independent), start `A` and `C` immediately and chain `B` off `A` instead of awaiting `A` before starting `C`.

```ts
// ❌ C waits for A unnecessarily
const user = await fetchUser(id);
const [profile, notifications] = await Promise.all([
  fetchProfile(user.orgId),
  fetchNotifications(id),
]);

// ✅ Start independent work immediately; chain dependent work
const userPromise = fetchUser(id);
const notificationsPromise = fetchNotifications(id);
const profilePromise = userPromise.then((u) => fetchProfile(u.orgId));

const [user, profile, notifications] = await Promise.all([
  userPromise,
  profilePromise,
  notificationsPromise,
]);
```

---

### `async-api-routes`
In Next.js Route Handlers and Server Actions, kick off independent promises before awaiting auth/session checks **only if** the kicked-off data is safe or auth is independent; otherwise await auth first, then immediately parallelize all authorized queries.

```ts
// ❌ Sequential after auth
export async function GET() {
  const session = await getSession();
  if (!session) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });

  const workspace = await getWorkspace(session.userId);
  const billing = await getBilling(session.userId);
  return NextResponse.json({ workspace, billing });
}

// ✅ Auth guard first, then parallel queries
export async function GET() {
  const session = await getSession();
  if (!session) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });

  const [workspace, billing] = await Promise.all([
    getWorkspace(session.userId),
    getBilling(session.userId),
  ]);
  return NextResponse.json({ workspace, billing });
}
```

---

### `async-suspense-boundaries`
Wrap slow data-fetching Server Components in `<Suspense>` so fast shell content streams immediately instead of blocking the entire route.

```tsx
// ❌ Slow analytics blocks page header and primary feed
export default async function DashboardPage() {
  const [feed, slowAnalytics] = await Promise.all([getFeed(), getSlowAnalytics()]);
  return (
    <>
      <Feed items={feed} />
      <AnalyticsChart data={slowAnalytics} />
    </>
  );
}

// ✅ Stream slow section independently
export default function DashboardPage() {
  return (
    <>
      <Suspense fallback={<FeedSkeleton />}>
        <FeedSection />
      </Suspense>
      <Suspense fallback={<ChartSkeleton />}>
        <AnalyticsSection />
      </Suspense>
    </>
  );
}
```
