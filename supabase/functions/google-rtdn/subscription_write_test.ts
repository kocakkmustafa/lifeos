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

// In-memory stand-in for public.store_subscription_write (LIFE-192 slice 3b,
// migration 20261216800000; the real SQL is pinned by
// supabase/tests/store_subscription_write_contract.sql). Rows are keyed on
// store + original_transaction_id like the real unique index:
//   - absent row → inserted (an absent auto_renew is the column default true);
//   - present row → with an owner, only an unowned row or the same owner
//     matches (else owner_conflict); the UPDATE writes the keys of p_row,
//     without user_id when there is no owner (`patches` records it);
//   - a write that would STORE a user in `deleted` fails with 23503 (FK); a
//     conflicting owner matches no row, so no FK check fires.
// `upserts` records every p_row sent (one per write call).
function fakeDb(initial: Row[] = []) {
  const rows = new Map<string, Row>();
  const key = (r: Row) => `${r.store}|${r.original_transaction_id}`;
  for (const r of initial) rows.set(key(r), { ...r });
  const patches: Row[] = [];
  const upserts: Array<{ row: Row }> = [];
  const deleted = new Set<string>();
  const fk = {
    data: null,
    error: { message: "fk violation", code: "23503" },
  };

  const apply = (p: Row) => {
    const k = key(p);
    const existing = rows.get(k);
    const owner = p.user_id == null ? null : String(p.user_id).toLowerCase();
    if (!existing) {
      if (owner && deleted.has(owner)) return fk;
      rows.set(k, { auto_renew: true, ...p });
      return { data: "written", error: null };
    }
    if (
      owner && existing.user_id != null &&
      String(existing.user_id).toLowerCase() !== owner
    ) return { data: "owner_conflict", error: null };
    const { user_id: _owner, ...rest } = p;
    const patch = owner ? p : rest;
    if (owner && deleted.has(owner)) return fk;
    patches.push({ ...patch });
    rows.set(k, { ...existing, ...patch });
    return { data: "written", error: null };
  };

  const db: SubscriptionsDb = {
    rpc: (fn, args) => {
      if (fn !== "store_subscription_write") throw new Error(`rpc ${fn}`);
      const sent = JSON.parse(JSON.stringify(args.p_row)) as Row;
      upserts.push({ row: sent });
      return Promise.resolve(apply(sent));
    },
  };
  return {
    db,
    rows,
    patches,
    upserts,
    deleted,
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
  opts: {
    state?: string;
    events?: Array<{ id: string; e: Row }>;
    goneFails?: boolean;
  } = {},
) {
  let n = 0;
  // Like Postgres: a write that would STORE a user missing from auth.users
  // fails with 23503 (subscriptions.user_id FK), mapped by upsertErrorFromDb.
  // INSERT ... ON CONFLICT DO NOTHING on an existing row stores nothing (no
  // FK check); a conditional UPDATE that matches no row stores nothing either.
  for (const id of deleted) f.deleted.add(id.toLowerCase());
  const handler = createRtdnHandler({
    // Mirrors index.ts: another owner's row, and is the named account gone?
    claimantGone: (_token, claimed) =>
      opts.goneFails
        ? Promise.reject(new Error("account_lookup_failed"))
        : Promise.resolve(f.deleted.has(claimed.toLowerCase())),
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
      error: upsertErrorFromWrite(await writeSubscription(f.db, row)),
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
      claimantGone: () => Promise.resolve(false),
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
    fetchOrder: () => Promise.reject(new Error("not this path")),
    accountGone: () => Promise.reject(new Error("not this path")),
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
    fetchProduct: () => Promise.reject(new Error("not this path")),
    bindOwner: () => Promise.reject(new Error("not this path")),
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
  // The RPC receives the explicit null (the SQL never takes user_id from the
  // key rule; store_subscription_write_contract.sql).
  assert(f.upserts.length === 1, "one write call");
  assert(
    "user_id" in f.upserts[0].row && f.upserts[0].row.user_id === null,
    "p_row carries user_id: null",
  );
  assert(f.get()!.user_id === BUYER, "owner kept");
});

/** A db whose RPC answers `out` and records what it was sent. */
function answering(out: { data: unknown; error: unknown }) {
  const calls: Array<{ fn: string; args: unknown }> = [];
  const db = {
    rpc: (fn: string, args: unknown) => {
      calls.push({ fn, args: JSON.parse(JSON.stringify(args)) });
      return Promise.resolve(out);
    },
  } as unknown as SubscriptionsDb;
  return { db, calls };
}

Deno.test("writeSubscription: null owner with zero updated rows returns row_vanished", async () => {
  // The RPC's INSERT met a row that was gone before its UPDATE.
  const { db } = answering({ data: "row_vanished", error: null });
  const out = await writeSubscription(
    db,
    boundRow(null) as unknown as SubscriptionRow,
  );
  assert(out.error?.message === "row_vanished", `got ${out.error?.message}`);
  assert(out.ownerConflict === undefined, "not an owner conflict");
});

Deno.test("writeSubscription: owned-row db error keeps its code (23503 passthrough)", async () => {
  const { db } = answering({
    data: null,
    error: { message: "fk violation", code: "23503" },
  });
  const out = await writeSubscription(
    db,
    boundRow(BUYER) as unknown as SubscriptionRow,
  );
  assert(out.error?.message === "fk violation", "message kept");
  assert(out.error?.code === "23503", `code lost: ${out.error?.code}`);
});

// LIFE-192 slice 3b: one RPC call with exactly { p_row: row }, the row sent
// key-for-key as built (what the old upsert/update sent), and only an answer
// that fits the row is a verdict.
Deno.test("LIFE-192 3b writeSubscription: one store_subscription_write call with the row unchanged", async () => {
  const row = {
    ...boundRow(BUYER),
    grace_period_expires_at: null,
  } as unknown as SubscriptionRow;
  const { db, calls } = answering({ data: "written", error: null });
  const out = await writeSubscription(db, row);
  assert(out.error === null && out.ownerConflict === undefined, "written");
  assert(calls.length === 1, `${calls.length} calls`);
  assert(calls[0].fn === "store_subscription_write", calls[0].fn);
  assert(
    JSON.stringify(calls[0].args) === JSON.stringify({ p_row: row }),
    `sent ${JSON.stringify(calls[0].args)}`,
  );
});

Deno.test("LIFE-192 3b writeSubscription: owner_conflict only for an owned row; anything else that does not fit is an error, never a success or a conflict", async () => {
  const owned = boundRow(BUYER) as unknown as SubscriptionRow;
  const unowned = boundRow(null) as unknown as SubscriptionRow;
  const conflict = await writeSubscription(
    answering({ data: "owner_conflict", error: null }).db,
    owned,
  );
  assert(
    conflict.error === null && conflict.ownerConflict === true,
    "owned row: owner_conflict",
  );
  const cases: Array<[unknown, SubscriptionRow]> = [
    ["owner_conflict", unowned],
    ["row_vanished", owned],
    [null, owned],
    [true, unowned],
    ["WRITTEN", owned],
    [["written"], owned],
  ];
  for (const [data, row] of cases) {
    const out = await writeSubscription(
      answering({ data, error: null }).db,
      row,
    );
    assert(
      out.error?.message === "unexpected answer from the write RPC" &&
        out.ownerConflict === undefined,
      `answer ${JSON.stringify(data)} for owner ${row.user_id}: ${
        JSON.stringify(out)
      }`,
    );
  }
});

Deno.test("LIFE-192 3b writeSubscription: a missing RPC (PGRST202) is an error with its code, logged with the migration to apply", async () => {
  const logged: string[] = [];
  const orig = console.error;
  console.error = (...a: unknown[]) => logged.push(a.join(" "));
  try {
    const out = await writeSubscription(
      answering({
        data: null,
        error: { message: "Could not find the function", code: "PGRST202" },
      }).db,
      boundRow(BUYER) as unknown as SubscriptionRow,
    );
    assert(out.error?.code === "PGRST202", `code ${out.error?.code}`);
    assert(out.ownerConflict === undefined, "not a conflict");
  } finally {
    console.error = orig;
  }
  assert(
    logged.some((l) =>
      l.includes("google-rtdn") &&
      l.includes("20261216800000_store_subscription_write")
    ),
    `log: ${logged}`,
  );
});

// ─── YENİ-45 × YENİ-62: deleted owner meets the bound-row guard ─────────────

const DELETED = "5d4c3b2a-aaaa-4bbb-8ccc-ddddeeeeffff";

// YENI-74: on a row bound to a live user, INSERT ... DO NOTHING stores nothing
// and the conditional UPDATE matches no row, so no FK check fires: it is an
// owner conflict, not 23503. L2-181: the live owner restored this purchase
// after the first account was deleted, so its renewals are the live owner's.
Deno.test("L2-181: a renewal that names a deleted buyer reaches the live owner, deleted id absent", async () => {
  const f = fakeDb([boundRow(OTHER)]);
  const events: Array<{ id: string; e: Row }> = [];
  const res = await wired(
    f,
    { obfuscatedExternalAccountId: DELETED },
    new Set([DELETED]),
    { events },
  )();
  assert(res.status === 200, `status ${res.status}`);
  assert((await res.json()).skipped === undefined, "not skipped");
  const r = f.get()!;
  assert(r.user_id === OTHER, `live owner overwritten: ${r.user_id}`);
  assert(r.status === "active", "the renewal is written");
  assert(r.expires_at === "2099-01-01T00:00:00Z", "with its new end");
  assert(
    !JSON.stringify([r, events]).toLowerCase().includes(DELETED),
    "deleted id stored",
  );
  assert(
    events.filter((x) => x.e.outcome).map((x) => x.e.outcome).join() ===
      "applied",
    "ledger says applied",
  );
});

Deno.test("L2-181: no clear answer about the named account is 500 and writes nothing", async () => {
  const f = fakeDb([boundRow(OTHER)]);
  const res = await wired(
    f,
    { obfuscatedExternalAccountId: DELETED },
    new Set([DELETED]),
    { goneFails: true },
  )();
  assert(res.status === 500, `status ${res.status}`);
  assert(f.get()!.status === "expired" && f.patches.length === 0, "untouched");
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

// ─── LIFE-192 slice 3b: per call site, the RPC gets what the upsert got ─────
//
// Before 3b every call site's row went to PostgREST as the upsert body (and,
// minus user_id when unowned, as the update body). Now it goes to
// store_subscription_write as p_row. These tests pin, per call site, that
// p_row is exactly the row the handler built (same keys, same values, absent
// stays absent, null stays null), and the key set each site sends today.

const ALL_KEYS = [
  "auto_renew",
  "environment",
  "expires_at",
  "grace_period_expires_at",
  "last_notification_at",
  "last_notification_subtype",
  "last_notification_type",
  "latest_transaction_id",
  "original_transaction_id",
  "period",
  "product_id",
  "raw_payload",
  "status",
  "store",
  "store_event_at",
  "tier",
  "user_id",
];

/**
 * Handler deps whose upsertSubscription records the row the handler built and
 * then runs the real writeSubscription against the fake RPC.
 */
function recordingUpsert(f: ReturnType<typeof fakeDb>) {
  const built: Row[] = [];
  const upsertSubscription = async (row: SubscriptionRow) => {
    built.push(JSON.parse(JSON.stringify(row)));
    return {
      error: upsertErrorFromWrite(await writeSubscription(f.db, row)),
    };
  };
  return { built, upsertSubscription };
}

function samePerCall(built: Row[], sent: Array<{ row: Row }>, site: string) {
  assert(
    built.length === sent.length,
    `${site}: ${built.length} built, ${sent.length} sent`,
  );
  built.forEach((b, i) => {
    assert(
      JSON.stringify(sent[i].row) === JSON.stringify(b),
      `${site} write ${i}: p_row differs from the row the handler built`,
    );
  });
}

function rtdnRequest(data: unknown, id: string): Request {
  return new Request("http://localhost/google-rtdn", {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({
      message: { messageId: id, data: btoa(JSON.stringify(data)) },
    }),
  });
}

function rtdnHandler(
  rec: ReturnType<typeof recordingUpsert>,
  purchase: Row,
) {
  return createRtdnHandler({
    claimantGone: () => Promise.resolve(false),
    packageName: "com.mustafakaankocak.lifeos",
    verifyPushOidc: async () => null,
    fetchPurchase: async () =>
      purchase as unknown as GooglePlaySubscriptionPurchaseV2,
    upsertSubscription: rec.upsertSubscription,
    recordEvent: async () => "new",
    releaseEvent: async () => {},
    completeEvent: async () => {},
  });
}

const subscriptionNote = (type: number) => ({
  version: "1.0",
  packageName: "com.mustafakaankocak.lifeos",
  eventTimeMillis: "1790899200000",
  subscriptionNotification: {
    version: "1.0",
    notificationType: type,
    purchaseToken: TOKEN,
    subscriptionId: "lifeos.premium.monthly",
  },
});

Deno.test("LIFE-192 3b site G1 (RTDN subscription write): p_row = the built row, all 17 keys, explicit nulls kept", async () => {
  const f = fakeDb();
  const rec = recordingUpsert(f);
  const res = await rtdnHandler(rec, {
    subscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
    externalAccountIdentifiers: { obfuscatedExternalAccountId: BUYER },
    latestOrderId: "order-a",
    lineItems: [{
      productId: "lifeos.premium.monthly",
      expiryTime: "2099-01-01T00:00:00Z",
      autoRenewingPlan: { autoRenewEnabled: false },
    }],
  })(rtdnRequest(subscriptionNote(4), "g1"));
  assert(res.status === 200, `status ${res.status}`);
  samePerCall(rec.built, f.upserts, "G1");
  const p = f.upserts[0].row;
  assert(
    Object.keys(p).sort().join() === ALL_KEYS.join(),
    `keys ${Object.keys(p)}`,
  );
  assert(p.user_id === BUYER && p.store === "google", "owner and store");
  assert(p.grace_period_expires_at === null, "grace explicit null");
  assert(p.last_notification_subtype === null, "subtype explicit null");
  assert(p.auto_renew === false, "auto_renew as Play says");
  assert(p.environment === "Production", "environment");
  assert(
    p.store_event_at === "2026-10-02T00:00:00.000Z",
    `mark ${p.store_event_at}`,
  );
});

Deno.test("LIFE-192 3b site G2 (owner deleted from auth): the unowned retry sends the same keys with user_id null", async () => {
  const f = fakeDb();
  f.deleted.add(DELETED);
  const rec = recordingUpsert(f);
  const res = await rtdnHandler(rec, {
    subscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
    externalAccountIdentifiers: { obfuscatedExternalAccountId: DELETED },
    lineItems: [{
      productId: "lifeos.premium.monthly",
      expiryTime: "2099-01-01T00:00:00Z",
    }],
  })(rtdnRequest(subscriptionNote(4), "g2"));
  assert(res.status === 200, `status ${res.status}`);
  samePerCall(rec.built, f.upserts, "G2");
  assert(f.upserts.length === 2, `writes ${f.upserts.length}`);
  assert(f.upserts[0].row.user_id === DELETED, "first write claims the owner");
  assert(f.upserts[1].row.user_id === null, "retry is unowned");
  for (const w of f.upserts) {
    assert(Object.keys(w.row).sort().join() === ALL_KEYS.join(), "all keys");
  }
  assert(
    f.upserts[1].row.auto_renew === true,
    "auto_renew default of the handler (true)",
  );
});

Deno.test("LIFE-192 3b site G3 (restrictive state after an owner conflict): the retry sends the same keys, user_id null, marker in raw_payload", async () => {
  const f = fakeDb([{ ...boundRow(BUYER), status: "active" }]);
  const rec = recordingUpsert(f);
  const res = await rtdnHandler(rec, {
    subscriptionState: "SUBSCRIPTION_STATE_EXPIRED",
    externalAccountIdentifiers: { obfuscatedExternalAccountId: OTHER },
    lineItems: [{
      productId: "lifeos.premium.monthly",
      expiryTime: "2020-02-01T00:00:00Z",
    }],
  })(rtdnRequest(subscriptionNote(13), "g3"));
  assert(res.status === 200, `status ${res.status}`);
  samePerCall(rec.built, f.upserts, "G3");
  assert(f.upserts.length === 2, `writes ${f.upserts.length}`);
  assert(f.upserts[0].row.user_id === OTHER, "first write claims OTHER");
  assert(f.upserts[1].row.user_id === null, "retry is unowned");
  assert(
    Object.keys(f.upserts[1].row).sort().join() === ALL_KEYS.join(),
    "all keys",
  );
  assert(f.get()!.user_id === BUYER, "bound owner kept");
  assert(f.get()!.status === "expired", "expiry landed on the bound owner");
});

Deno.test("LIFE-192 3b site G4 (one-time product): p_row has NO grace_period_expires_at key, so a stored grace is kept", async () => {
  const stored = {
    ...boundRow(BUYER),
    grace_period_expires_at: "2027-03-01T00:00:00Z",
  };
  const f = fakeDb([stored]);
  const rec = recordingUpsert(f);
  const res = await rtdnHandler(rec, {})(rtdnRequest({
    version: "1.0",
    packageName: "com.mustafakaankocak.lifeos",
    eventTimeMillis: "1790899200000",
    oneTimeProductNotification: {
      version: "1.0",
      notificationType: 2,
      purchaseToken: TOKEN,
      sku: "com.mustafakaankocak.lifeos.pro.lifetime",
    },
  }, "g4"));
  assert(res.status === 200, `status ${res.status}`);
  samePerCall(rec.built, f.upserts, "G4");
  const p = f.upserts[0].row;
  assert(
    Object.keys(p).sort().join() ===
      ALL_KEYS.filter((k) => k !== "grace_period_expires_at").join(),
    `keys ${Object.keys(p).sort()}`,
  );
  assert(p.user_id === null, "unowned");
  assert(p.environment === null && p.expires_at === null, "explicit nulls");
  assert(p.auto_renew === false, "auto_renew false");
  const r = f.get()!;
  assert(r.user_id === BUYER, "owner kept");
  assert(r.status === "refunded", `status ${r.status}`);
  assert(
    r.grace_period_expires_at === "2027-03-01T00:00:00Z",
    "stored grace kept",
  );
});

Deno.test("LIFE-192 3b site G5 (/verify): p_row = the built row, all 17 keys, CLIENT_VERIFY", async () => {
  const f = fakeDb();
  const rec = recordingUpsert(f);
  const handler = createGoogleVerifyHandler({
    fetchOrder: () => Promise.reject(new Error("not this path")),
    accountGone: () => Promise.reject(new Error("not this path")),
    getUser: () => Promise.resolve({ id: BUYER, isAnonymous: false }),
    fetchPurchase: () =>
      Promise.resolve({
        subscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
        acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
        externalAccountIdentifiers: { obfuscatedExternalAccountId: BUYER },
        lineItems: [{
          productId: "com.mustafakaankocak.lifeos.pro.monthly",
          expiryTime: "2099-01-01T00:00:00Z",
          autoRenewingPlan: { autoRenewEnabled: true },
        }],
      } as unknown as GooglePlaySubscriptionPurchaseV2),
    findOwner: () => Promise.resolve(null),
    upsertSubscription: rec.upsertSubscription,
    acknowledge: () => Promise.resolve(),
    fetchProduct: () => Promise.reject(new Error("not this path")),
    bindOwner: () => Promise.reject(new Error("not this path")),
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
  assert(res.status === 200, `status ${res.status}`);
  samePerCall(rec.built, f.upserts, "G5");
  const p = f.upserts[0].row;
  assert(
    Object.keys(p).sort().join() === ALL_KEYS.join(),
    `keys ${Object.keys(p)}`,
  );
  assert(p.user_id === BUYER, "session user");
  assert(p.last_notification_type === "CLIENT_VERIFY", "label");
  assert(p.grace_period_expires_at === null, "grace explicit null");
});
