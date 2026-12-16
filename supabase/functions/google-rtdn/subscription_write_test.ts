import { createRtdnHandler, upsertErrorFromWrite } from "./handler.ts";
import { createGoogleVerifyHandler } from "./purchase_verify.ts";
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
          eq: (c2: string, v2: string) => {
            // `.or("user_id.is.null,user_id.eq.<id>")` (YENI-74): the update
            // matches only an unowned row or one owned by <id>.
            let onlyOwner: string | null = null;
            const q = lazy(() => {
              patches.push({ ...patch });
              const k = `${c1 === "store" ? v1 : v2}|${
                c1 === "store" ? v2 : v1
              }`;
              const existing = rows.get(k);
              if (!existing) return [];
              if (
                onlyOwner !== null && existing.user_id != null &&
                String(existing.user_id).toLowerCase() !== onlyOwner
              ) return [];
              rows.set(k, { ...existing, ...patch });
              return [{
                original_transaction_id: existing.original_transaction_id,
              }];
            });
            return {
              ...q,
              or: (filter: string) => {
                const m = /^user_id\.is\.null,user_id\.eq\.(.+)$/.exec(filter);
                if (!m) throw new Error(`unexpected or-filter ${filter}`);
                onlyOwner = m[1].toLowerCase();
                return q;
              },
            };
          },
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
  opts: { state?: string; events?: Array<{ id: string; e: Row }> } = {},
) {
  let n = 0;
  // Like Postgres: a write that would STORE a user missing from auth.users
  // fails with 23503 (subscriptions.user_id FK), mapped by upsertErrorFromDb.
  // INSERT ... ON CONFLICT DO NOTHING on an existing row stores nothing (no
  // FK check); a conditional UPDATE that matches no row stores nothing either.
  const failed = {
    error: { message: "fk violation", code: "23503" },
    data: null,
  };
  const failing = {
    // deno-lint-ignore no-explicit-any
    then: (res: any, rej: any) => Promise.resolve(failed).then(res, rej),
    select: (_c: string) => Promise.resolve(failed),
  };
  const isDeleted = (id: unknown) =>
    typeof id === "string" && deleted.has(id.toLowerCase());
  const fkDb = {
    from: (t: "subscriptions") => {
      const table = f.db.from(t);
      return {
        ...table,
        upsert: (row: SubscriptionRow, opts: Row) => {
          const exists = f.rows.has(
            `${row.store}|${row.original_transaction_id}`,
          );
          if (isDeleted(row.user_id) && !(exists && opts.ignoreDuplicates)) {
            f.upserts.push({ row: { ...row }, opts });
            return failing;
          }
          return table.upsert(row, opts as { onConflict: string });
        },
        update: (patch: Row) => {
          if (!isDeleted(patch.user_id)) return table.update(patch);
          const owner = String(patch.user_id).toLowerCase();
          return {
            eq: (_c1: string, _v1: string) => ({
              eq: (_c2: string, v2: string) => ({
                or: (_filter: string) => {
                  const cur = f.rows.get(`google|${v2}`);
                  const matches = cur !== undefined &&
                    (cur.user_id == null ||
                      String(cur.user_id).toLowerCase() === owner);
                  if (matches) return failing;
                  const none = { error: null, data: [] };
                  return {
                    // deno-lint-ignore no-explicit-any
                    then: (res: any, rej: any) =>
                      Promise.resolve(none).then(res, rej),
                    select: (_c: string) => Promise.resolve(none),
                  };
                },
              }),
            }),
          };
        },
      };
    },
  } as unknown as SubscriptionsDb;
  const handler = createRtdnHandler({
    packageName: "com.mustafakaankocak.lifeos",
    verifyPushOidc: async () => null,
    fetchPurchase: async () =>
      ({
        subscriptionState: opts.state ?? "SUBSCRIPTION_STATE_ACTIVE",
        externalAccountIdentifiers: ids,
        latestOrderId: "order-a",
        lineItems: [{
          productId: "lifeos.premium.monthly",
          expiryTime: "2099-01-01T00:00:00Z",
          autoRenewingPlan: { autoRenewEnabled: true },
        }],
      }) as unknown as GooglePlaySubscriptionPurchaseV2,
    upsertSubscription: async (row) => ({
      error: upsertErrorFromWrite(await writeSubscription(fkDb, row)),
    }),
    recordEvent: async (_store, id, e) => {
      if (e) opts.events?.push({ id, e: { ...e } as Row });
      return "new";
    },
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
  assert(unowned.get()!.status === "active", "unowned row updated");
});

// YENI-74: first verified owner wins, as in apple-asn-v2 (LIFE-170) and the
// redrive SQL (20261211000000). Play fixes obfuscatedExternalAccountId on a
// purchase token at purchase time, so no legitimate flow sends another owner
// for the same row (scratch note tasarim-google-ilk-sahip.md).
Deno.test("YENI-74: a different valid UUID never moves the bound owner: 200 skipped, row untouched, ledger owner_conflict without the id", async () => {
  const f = fakeDb([boundRow(BUYER)]);
  const events: Array<{ id: string; e: Row }> = [];
  const res = await wired(
    f,
    { obfuscatedExternalAccountId: OTHER },
    new Set(),
    { events },
  )();
  assert(res.status === 200, `status ${res.status}`);
  const body = await res.json();
  assert(body.skipped === true, "skipped");
  assert(body.reason === "owner_conflict", `reason ${body.reason}`);
  const r = f.get()!;
  assert(r.user_id === BUYER, `owner moved: ${r.user_id}`);
  assert(r.status === "expired", "active state of another owner not applied");
  assert(r.last_notification_type === "OLD", "row untouched");
  const conflict = events.filter((x) => x.e.outcome === "owner_conflict");
  assert(
    conflict.length === 1,
    `owner_conflict ledger rows: ${conflict.length}`,
  );
  assert(conflict[0].e.userId == null, "ledger carries no owner id");
  assert(
    !JSON.stringify(conflict[0]).toLowerCase().includes(OTHER),
    "claimed id in the ledger row",
  );
  assert(
    !events.some((x) => x.e.outcome === "applied"),
    "no applied lineage",
  );
});

Deno.test("YENI-74: an entitlement-removing state from another UUID still lands on the bound owner", async () => {
  const f = fakeDb([{ ...boundRow(BUYER), status: "active" }]);
  const events: Array<{ id: string; e: Row }> = [];
  const res = await wired(
    f,
    { obfuscatedExternalAccountId: OTHER },
    new Set(),
    { state: "SUBSCRIPTION_STATE_EXPIRED", events },
  )();
  assert(res.status === 200, `status ${res.status}`);
  const r = f.get()!;
  assert(r.user_id === BUYER, `owner moved: ${r.user_id}`);
  assert(r.status === "expired", `expiry not applied: ${r.status}`);
  assert(
    !JSON.stringify(r).toLowerCase().includes(OTHER),
    "claimed id of another account stored in the bound owner's row",
  );
  assert(
    JSON.stringify(r.raw_payload).includes("[other-account]"),
    "claimed id replaced by a marker",
  );
  const conflict = events.filter((x) => x.e.outcome === "owner_conflict");
  assert(
    conflict.length === 1,
    `owner_conflict ledger rows: ${conflict.length}`,
  );
  assert(conflict[0].e.userId == null, "ledger carries no owner id");
});

// YENI-74 review P3: when the entitlement-removing rewrite after an owner
// conflict fails, the :error ledger row keeps a redrive payload. That payload
// is written for the bound owner's row, so the claimed id of the other
// account must not be in it, in any letter case or field.
Deno.test("YENI-74: a failed restrictive rewrite after an owner conflict leaves no other-account id in the redrive payload", async () => {
  for (const claimed of [OTHER, OTHER.toUpperCase()]) {
    const events: Array<{ id: string; e: Row }> = [];
    const writes: SubscriptionRow[] = [];
    const handler = createRtdnHandler({
      packageName: "com.mustafakaankocak.lifeos",
      verifyPushOidc: async () => null,
      fetchPurchase: async () =>
        ({
          subscriptionState: "SUBSCRIPTION_STATE_EXPIRED",
          externalAccountIdentifiers: {
            obfuscatedExternalAccountId: claimed,
            obfuscatedExternalProfileId: claimed,
          },
          latestOrderId: "order-a",
          lineItems: [{
            productId: "lifeos.premium.monthly",
            expiryTime: "2020-02-01T00:00:00Z",
            autoRenewingPlan: { autoRenewEnabled: false },
          }],
        }) as unknown as GooglePlaySubscriptionPurchaseV2,
      // First write: the row is bound to BUYER (owner conflict). The unowned
      // rewrite then fails with a transient database error.
      upsertSubscription: async (row) => {
        writes.push(JSON.parse(JSON.stringify(row)));
        return writes.length === 1
          ? { error: { message: "owner_conflict", kind: "owner_conflict" } }
          : { error: { message: "connection reset" } };
      },
      recordEvent: async (_store, id, e) => {
        if (e) events.push({ id, e: JSON.parse(JSON.stringify(e)) as Row });
        return "new";
      },
      releaseEvent: async () => {},
      completeEvent: async () => {},
    });
    const res = await handler(
      new Request("http://localhost/google-rtdn", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({
          message: {
            messageId: "m-redrive",
            data: btoa(JSON.stringify({
              version: "1.0",
              packageName: "com.mustafakaankocak.lifeos",
              eventTimeMillis: "1790899200000",
              subscriptionNotification: {
                version: "1.0",
                notificationType: 13,
                purchaseToken: TOKEN,
                subscriptionId: "lifeos.premium.monthly",
              },
            })),
          },
        }),
      }),
    );
    assert(res.status === 500, `status ${res.status}`);
    assert(writes.length === 2, `writes: ${writes.length}`);
    assert(
      String(writes[0].user_id).toLowerCase() === OTHER,
      "first write carries the claimed owner",
    );
    assert(writes[1].user_id === null, "rewrite is unowned");
    assert(
      !JSON.stringify(writes[1]).toLowerCase().includes(OTHER),
      "claimed id in the rewrite",
    );
    const errors = events.filter((x) => x.e.outcome === "error");
    assert(errors.length === 1, `error ledger rows: ${errors.length}`);
    const ledger = errors[0];
    assert(ledger.e.userId == null, "error ledger row carries no owner id");
    assert(
      !JSON.stringify(ledger).toLowerCase().includes(OTHER),
      `claimed id in the error ledger row (${claimed})`,
    );
    const redrive = ledger.e.redrivePayload as Row;
    assert(redrive !== undefined && redrive !== null, "redrive payload kept");
    assert(redrive.user_id === null, "redrive user_id is null");
    assert(
      JSON.stringify(redrive.raw_payload).includes("[other-account]"),
      "claimed id replaced by a marker in the redrive raw_payload",
    );
    // Fields the redrive SQL (20261211000000) reads are still present.
    assert(redrive.store === "google", "store");
    assert(
      redrive.original_transaction_id === TOKEN,
      "original_transaction_id",
    );
    assert(redrive.status === "expired", `status ${redrive.status}`);
    assert(redrive.product_id === "lifeos.premium.monthly", "product_id");
    assert(typeof redrive.store_event_at === "string", "store_event_at");
    assert(
      !events.some((x) => x.e.outcome === "owner_conflict"),
      "restrictive state is not recorded as skipped",
    );
  }
});

Deno.test("YENI-74: the same owner (any letter case) still updates its row", async () => {
  const f = fakeDb([boundRow(BUYER)]);
  const res = await wired(f, {
    obfuscatedExternalAccountId: BUYER.toUpperCase(),
  })();
  assert(res.status === 200, `status ${res.status}`);
  assert(f.get()!.status === "active", "own row updated");
  assert(
    String(f.get()!.user_id).toLowerCase() === BUYER,
    `owner ${f.get()!.user_id}`,
  );
});

Deno.test("YENI-74 writeSubscription: an owned write on a row bound to another user reports ownerConflict and changes nothing", async () => {
  const f = fakeDb([boundRow(BUYER)]);
  const out = await writeSubscription(f.db, {
    ...boundRow(OTHER),
    status: "active",
  } as unknown as SubscriptionRow);
  assert(out.error === null, `error ${out.error?.message}`);
  assert(out.ownerConflict === true, "ownerConflict expected");
  assert(f.get()!.user_id === BUYER, "owner kept");
  assert(f.get()!.status === "expired", "row unchanged");
});

Deno.test("YENI-74 /verify: a different owner bound between the read and the write is 403 owner_conflict", async () => {
  const f = fakeDb();
  const handler = createGoogleVerifyHandler({
    getUser: () => Promise.resolve({ id: OTHER, isAnonymous: false }),
    fetchPurchase: () =>
      Promise.resolve({
        subscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
        acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
        externalAccountIdentifiers: { obfuscatedExternalAccountId: OTHER },
        lineItems: [{
          productId: "com.mustafakaankocak.lifeos.pro.monthly",
          expiryTime: "2099-01-01T00:00:00Z",
          autoRenewingPlan: { autoRenewEnabled: true },
        }],
      } as unknown as GooglePlaySubscriptionPurchaseV2),
    // The read sees no row; BUYER binds it before the write (race).
    findOwner: () => {
      f.rows.set(`google|${TOKEN}`, boundRow(BUYER));
      return Promise.resolve(null);
    },
    upsertSubscription: async (row) => ({
      error: upsertErrorFromWrite(await writeSubscription(f.db, row)),
    }),
    acknowledge: () => Promise.resolve(),
  });
  const res = await handler(
    new Request("https://x.test/google-rtdn/verify", {
      method: "POST",
      headers: { authorization: "Bearer user.jwt.value" },
      body: JSON.stringify({
        purchaseToken: TOKEN,
        productId: "com.mustafakaankocak.lifeos.pro.monthly",
      }),
    }),
  );
  assert(res.status === 403, `status ${res.status}`);
  assert((await res.json()).error === "owner_conflict", "owner_conflict");
  assert(f.get()!.user_id === BUYER, "owner kept");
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
  const failed = { error: { message: "fk violation", code: "23503" } };
  const failing = {
    from: () => ({
      upsert: () => ({
        // deno-lint-ignore no-explicit-any
        then: (res: any, rej: any) => Promise.resolve(failed).then(res, rej),
        select: () => Promise.resolve(failed),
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

// YENI-74: on a row bound to a live user, INSERT ... DO NOTHING stores nothing
// and the conditional UPDATE matches no row, so no FK check fires: it is an
// owner conflict (another owner's active state is not applied), not 23503.
Deno.test("YENI-45 x YENI-62 x YENI-74: deleted buyer on a row bound to a live user -> 200 owner_conflict, live owner and row kept, deleted id absent", async () => {
  const f = fakeDb([boundRow(OTHER)]);
  const res = await wired(
    f,
    { obfuscatedExternalAccountId: DELETED },
    new Set([DELETED]),
  )();
  assert(res.status === 200, `status ${res.status}`);
  assert((await res.json()).reason === "owner_conflict", "owner_conflict");
  const r = f.get()!;
  assert(r.user_id === OTHER, `live owner overwritten: ${r.user_id}`);
  assert(r.status === "expired", "another owner's active state not applied");
  assert(
    !JSON.stringify(r).toLowerCase().includes(DELETED),
    "deleted id stored in the row",
  );
});

Deno.test("YENI-45 x YENI-74: deleted buyer on an UNOWNED row -> update hits the FK, unowned retry writes, deleted id absent", async () => {
  const f = fakeDb([boundRow(null)]);
  const res = await wired(
    f,
    { obfuscatedExternalAccountId: DELETED },
    new Set([DELETED]),
  )();
  assert(res.status === 200, `status ${res.status}`);
  const r = f.get()!;
  assert(r.user_id === null, `row owned: ${r.user_id}`);
  assert(r.status === "active", "status written by the unowned retry");
  assert(
    !JSON.stringify(r).toLowerCase().includes(DELETED),
    "deleted id stored in the row",
  );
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
