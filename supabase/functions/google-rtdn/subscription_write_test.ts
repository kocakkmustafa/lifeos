import { createRtdnHandler, upsertErrorFromDb } from "./handler.ts";
import {
  type SubscriptionsDb,
  writeSubscription,
} from "./subscription_write.ts";
import type {
  GooglePlaySubscriptionPurchaseV2,
  SubscriptionRow,
} from "../_shared/types.ts";

const BUYER = "3f2b8c1e-4d5a-4b6c-8e7f-0a1b2c3d4e5f";
const OTHER = "9a8b7c6d-1111-4222-8333-444455556666";
const TOKEN = "purchase-a";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

type Row = Record<string, unknown>;

// In-memory stand-in for the slice of supabase-js the helper uses. Rows are
// keyed on store + original_transaction_id like the real unique index.
function fakeDb(initial: Row[] = []) {
  const rows = new Map<string, Row>();
  const key = (r: Row) => `${r.store}|${r.original_transaction_id}`;
  for (const r of initial) rows.set(key(r), { ...r });
  const patches: Row[] = [];
  const upserts: Array<{ row: Row; opts: Row }> = [];

  const lazy = (run: () => Row[]) => {
    let memo: { error: null; data: Row[] } | null = null;
    const exec = () => memo ??= { error: null, data: run() };
    return {
      // deno-lint-ignore no-explicit-any
      then: (res: any, rej: any) => Promise.resolve(exec()).then(res, rej),
      select: (_cols: string) => Promise.resolve(exec()),
    };
  };

  const db = {
    from: (_table: "subscriptions") => ({
      upsert: (row: SubscriptionRow, opts: Row) => {
        upserts.push({ row: { ...row }, opts });
        return lazy(() => {
          const k = key(row as unknown as Row);
          const existing = rows.get(k);
          if (existing && opts.ignoreDuplicates) return [];
          rows.set(k, { ...(existing ?? {}), ...row });
          return [{ original_transaction_id: row.original_transaction_id }];
        });
      },
      update: (patch: Row) => ({
        eq: (c1: string, v1: string) => ({
          eq: (c2: string, v2: string) =>
            lazy(() => {
              patches.push({ ...patch });
              const k = `${c1 === "store" ? v1 : v2}|${
                c1 === "store" ? v2 : v1
              }`;
              const existing = rows.get(k);
              if (!existing) return [];
              rows.set(k, { ...existing, ...patch });
              return [{
                original_transaction_id: existing.original_transaction_id,
              }];
            }),
        }),
      }),
    }),
  };
  return {
    db: db as unknown as SubscriptionsDb,
    rows,
    patches,
    upserts,
    get: () => rows.get(`google|${TOKEN}`),
  };
}

const boundRow = (userId: string | null): Row => ({
  user_id: userId,
  store: "google",
  original_transaction_id: TOKEN,
  product_id: "lifeos.premium.monthly",
  tier: "premium",
  period: "monthly",
  status: "expired",
  expires_at: "2020-01-01T00:00:00Z",
  last_notification_type: "OLD",
});

type Ids = Record<string, unknown>;

// Handler wired to the real helper + fake db; Play returns an active purchase
// with the given externalAccountIdentifiers.
function wired(
  f: ReturnType<typeof fakeDb>,
  ids: Ids,
  deleted: Set<string> = new Set(),
) {
  let n = 0;
  // Like index.ts: an owned write naming a user missing from auth.users fails
  // with Postgres 23503 (subscriptions.user_id FK), mapped by upsertErrorFromDb.
  const fkDb = {
    from: (t: "subscriptions") => {
      const table = f.db.from(t);
      return {
        ...table,
        upsert: (row: SubscriptionRow, opts: Row) => {
          if (row.user_id && deleted.has(row.user_id.toLowerCase())) {
            f.upserts.push({ row: { ...row }, opts });
            const failed = {
              error: { message: "fk violation", code: "23503" },
              data: null,
            };
            return {
              // deno-lint-ignore no-explicit-any
              then: (res: any, rej: any) =>
                Promise.resolve(failed).then(res, rej),
              select: (_c: string) => Promise.resolve(failed),
            };
          }
          return table.upsert(row, opts as { onConflict: string });
        },
      };
    },
  } as unknown as SubscriptionsDb;
  const handler = createRtdnHandler({
    packageName: "com.mustafakaankocak.lifeos",
    verifyPushOidc: async () => null,
    fetchPurchase: async () =>
      ({
        subscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
        externalAccountIdentifiers: ids,
        latestOrderId: "order-a",
        lineItems: [{
          productId: "lifeos.premium.monthly",
          expiryTime: "2099-01-01T00:00:00Z",
          autoRenewingPlan: { autoRenewEnabled: true },
        }],
      }) as unknown as GooglePlaySubscriptionPurchaseV2,
    upsertSubscription: async (row) => ({
      error: upsertErrorFromDb((await writeSubscription(fkDb, row)).error),
    }),
    recordEvent: async () => "new",
    releaseEvent: async () => {},
    completeEvent: async () => {},
  });
  return () =>
    handler(
      new Request("http://localhost/google-rtdn", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({
          message: {
            messageId: `m-${n++}`,
            data: btoa(JSON.stringify({
              version: "1.0",
              packageName: "com.mustafakaankocak.lifeos",
              eventTimeMillis: "1790899200000",
              subscriptionNotification: {
                version: "1.0",
                notificationType: 4,
                purchaseToken: TOKEN,
                subscriptionId: "lifeos.premium.monthly",
              },
            })),
          },
        }),
      }),
    );
}

Deno.test("unattributed notification keeps the bound owner and updates the other fields", async () => {
  const f = fakeDb([boundRow(BUYER)]);
  const res = await wired(f, {})();
  assert(res.status === 200, `status ${res.status}`);
  const r = f.get()!;
  assert(r.user_id === BUYER, "owner must stay BUYER");
  assert(r.status === "active", "status updated");
  assert(r.expires_at === "2099-01-01T00:00:00Z", "expires_at updated");
  assert(r.last_notification_type !== "OLD", "last_notification_type updated");
});

Deno.test("non-UUID account id keeps the bound owner", async () => {
  const f = fakeDb([boundRow(BUYER)]);
  const res = await wired(f, { obfuscatedExternalAccountId: "buyer-a" })();
  assert(res.status === 200, `status ${res.status}`);
  assert(f.get()!.user_id === BUYER, "owner must stay BUYER");
  assert(f.get()!.status === "active", "status updated");
});

Deno.test("unattributed notification for a missing row inserts a null-owner row", async () => {
  const f = fakeDb();
  const res = await wired(f, {})();
  assert(res.status === 200, `status ${res.status}`);
  const r = f.get();
  assert(r !== undefined, "row inserted");
  assert(r.user_id === null, "user_id null");
  assert(r.status === "active", "status set");
});

Deno.test("valid UUID writes the row with that owner and binds an unowned row", async () => {
  const fresh = fakeDb();
  assert(
    (await wired(fresh, { obfuscatedExternalAccountId: BUYER })())
      .status === 200,
    "fresh 200",
  );
  assert(fresh.get()!.user_id === BUYER, "fresh row owned by UUID");

  const unowned = fakeDb([boundRow(null)]);
  assert(
    (await wired(unowned, { obfuscatedExternalAccountId: BUYER })())
      .status === 200,
    "unowned 200",
  );
  assert(unowned.get()!.user_id === BUYER, "unowned row bound to UUID");
  assert(
    unowned.upserts.every((u) => u.opts.ignoreDuplicates === undefined),
    "valid owner uses the plain upsert",
  );
});

Deno.test("a different valid UUID overwrites the bound owner (current behaviour, pinned)", async () => {
  const f = fakeDb([boundRow(BUYER)]);
  const res = await wired(f, { obfuscatedExternalAccountId: OTHER })();
  assert(res.status === 200, `status ${res.status}`);
  assert(f.get()!.user_id === OTHER, "owner overwritten with OTHER");
});

Deno.test("empty-string obfuscated id is unattributed and keeps the bound owner", async () => {
  const f = fakeDb([boundRow(BUYER)]);
  await wired(f, { obfuscatedExternalAccountId: "" })();
  assert(f.get()!.user_id === BUYER, "owner kept");
  const g = fakeDb();
  await wired(g, { obfuscatedExternalAccountId: "" })();
  assert(g.get()!.user_id === null, "null owner");
});

Deno.test("non-string obfuscated id is unattributed", async () => {
  const f = fakeDb();
  await wired(f, { obfuscatedExternalAccountId: 12345 })();
  assert(f.get()!.user_id === null, "null owner");
});

// YENI-68: the webhook reads the owner as /verify does; externalAccountId is
// never an owner (it used to be a fallback here, while /verify refused it).
Deno.test("externalAccountId alone is unattributed (same as /verify)", async () => {
  const f = fakeDb();
  await wired(f, { externalAccountId: BUYER })();
  assert(f.get()!.user_id === null, "externalAccountId not used");
});

Deno.test("empty obfuscated id does not fall back to externalAccountId", async () => {
  const f = fakeDb();
  await wired(f, {
    obfuscatedExternalAccountId: "",
    externalAccountId: BUYER,
  })();
  assert(f.get()!.user_id === null, "null owner, fallback not taken");
});

Deno.test("writeSubscription: null owner update patch has no user_id key", async () => {
  const f = fakeDb([boundRow(BUYER)]);
  const row = {
    ...boundRow(null),
    status: "active",
  } as unknown as SubscriptionRow;
  const out = await writeSubscription(f.db, row);
  assert(out.error === null, "no error");
  assert(f.patches.length === 1, "one update");
  assert(!("user_id" in f.patches[0]), "patch must not carry user_id");
  assert(f.get()!.user_id === BUYER, "owner kept");
});

Deno.test("writeSubscription: null owner with zero updated rows returns row_vanished", async () => {
  const f = fakeDb();
  // Insert reports a duplicate but the row is gone before the update.
  const db = f.db.from("subscriptions");
  const racing: SubscriptionsDb = {
    from: () => ({
      upsert: (row, opts) => {
        const q = db.upsert(row, opts);
        return opts.ignoreDuplicates
          ? {
            then: (res: never, rej: never) =>
              Promise.resolve({ error: null, data: [] }).then(res, rej),
            select: () => Promise.resolve({ error: null, data: [] }),
          } as unknown as ReturnType<typeof db.upsert>
          : q;
      },
      update: db.update,
    }),
  };
  const out = await writeSubscription(
    racing,
    boundRow(null) as unknown as SubscriptionRow,
  );
  assert(out.error?.message === "row_vanished", `got ${out.error?.message}`);
});

Deno.test("writeSubscription: owned-row db error keeps its code (23503 passthrough)", async () => {
  const failing = {
    from: () => ({
      upsert: () =>
        Promise.resolve({
          error: { message: "fk violation", code: "23503" },
        }),
    }),
  } as unknown as SubscriptionsDb;
  const out = await writeSubscription(
    failing,
    boundRow(BUYER) as unknown as SubscriptionRow,
  );
  assert(out.error?.message === "fk violation", "message kept");
  assert(out.error?.code === "23503", `code lost: ${out.error?.code}`);
});

// ─── YENİ-45 × YENİ-62: deleted owner meets the bound-row guard ─────────────

const DELETED = "5d4c3b2a-aaaa-4bbb-8ccc-ddddeeeeffff";

Deno.test("YENI-45 x YENI-62: deleted buyer on a row bound to a live user -> 200, live owner kept, deleted id absent", async () => {
  const f = fakeDb([boundRow(OTHER)]);
  const res = await wired(
    f,
    { obfuscatedExternalAccountId: DELETED },
    new Set([DELETED]),
  )();
  assert(res.status === 200, `status ${res.status}`);
  const r = f.get()!;
  assert(r.user_id === OTHER, `live owner overwritten: ${r.user_id}`);
  assert(r.status === "active", "status updated by the unowned retry");
  assert(
    !JSON.stringify(r).toLowerCase().includes(DELETED),
    "deleted id stored in the row",
  );
  assert(
    f.upserts.length === 2,
    `owned try + unowned retry: ${f.upserts.length}`,
  );
  assert(f.upserts[1].row.user_id === null, "retry is unowned");
  assert(f.patches.every((p) => !("user_id" in p)), "patch has no user_id");
});

Deno.test("YENI-45 x YENI-62: deleted buyer (upper-case UUID) with no row -> 200, unowned row inserted", async () => {
  const f = fakeDb();
  const res = await wired(
    f,
    { obfuscatedExternalAccountId: DELETED.toUpperCase() },
    new Set([DELETED]),
  )();
  assert(res.status === 200, `status ${res.status}`);
  const r = f.get()!;
  assert(r.user_id === null, `row owned: ${r.user_id}`);
  assert(
    !JSON.stringify(r).toLowerCase().includes(DELETED),
    "deleted id stored in the row",
  );
});

Deno.test("YENI-45 x YENI-62: non-UUID id never reaches the FK path (one unowned write, bound owner kept)", async () => {
  const f = fakeDb([boundRow(OTHER)]);
  // Even if such a value were 'deleted', it must be dropped before any write.
  const res = await wired(
    f,
    { obfuscatedExternalAccountId: "buyer-a" },
    new Set(["buyer-a"]),
  )();
  assert(res.status === 200, `status ${res.status}`);
  assert(f.upserts.length === 1, `writes: ${f.upserts.length}`);
  assert(f.upserts[0].row.user_id === null, "written unowned from the start");
  assert(f.get()!.user_id === OTHER, "bound owner kept");
});
