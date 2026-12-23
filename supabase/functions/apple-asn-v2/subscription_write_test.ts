// LIFE-192 slice 3b: apple-asn-v2 writes the subscription row through
// public.store_subscription_write (migration 20261216800000; the SQL is pinned
// by supabase/tests/store_subscription_write_contract.sql). These tests pin
// (1) how the RPC answer maps onto WriteResult, as the old upsert/update code
// did, and (2) per call site, that the RPC receives exactly the row the
// handler built (what the old upsert body was): same keys, same values.
import { createAppleHandler } from "./handler.ts";
import { createAppleVerifyHandler } from "./purchase_verify.ts";
import { AppleApiNotFound } from "./app_store_api.ts";
import { writeSubscription } from "./subscription_write.ts";
import type { StoreSubscriptionWriteDb } from "../_shared/store_subscription_write.ts";
import type { SubscriptionRow } from "../_shared/types.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

type Row = Record<string, unknown>;

const BUNDLE = "com.mustafakaankocak.lifeos";
const OWNER = "11111111-1111-4111-8111-111111111111";
const OTHER = "22222222-2222-4222-8222-222222222222";
const DELETED = "33333333-3333-4333-8333-333333333333";
const OTID = "otid-1";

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
].join();

const row = (userId: string | null): SubscriptionRow => ({
  user_id: userId,
  store: "apple",
  product_id: "lifeos.premium.monthly",
  tier: "pro",
  period: "monthly",
  status: "active",
  original_transaction_id: OTID,
  grace_period_expires_at: null,
});

/** A db whose RPC answers `out` and records what it was sent. */
function answering(out: { data: unknown; error: unknown }) {
  const calls: Array<{ fn: string; args: unknown }> = [];
  const db = {
    rpc: (fn: string, args: unknown) => {
      calls.push({ fn, args: JSON.parse(JSON.stringify(args)) });
      return Promise.resolve(out);
    },
  } as unknown as StoreSubscriptionWriteDb;
  return { db, calls };
}

Deno.test("writeSubscription: one store_subscription_write call with exactly { p_row: row }", async () => {
  const r = row(OWNER);
  const { db, calls } = answering({ data: "written", error: null });
  const out = await writeSubscription(db, r);
  assert(out.kind === "written", out.kind);
  assert(calls.length === 1 && calls[0].fn === "store_subscription_write");
  assert(
    JSON.stringify(calls[0].args) === JSON.stringify({ p_row: r }),
    `sent ${JSON.stringify(calls[0].args)}`,
  );
});

Deno.test("writeSubscription: answers map as the old upsert/update did", async () => {
  const conflict = await writeSubscription(
    answering({ data: "owner_conflict", error: null }).db,
    row(OWNER),
  );
  assert(conflict.kind === "owner_conflict", conflict.kind);
  const vanished = await writeSubscription(
    answering({ data: "row_vanished", error: null }).db,
    row(null),
  );
  assert(
    vanished.kind === "error" && vanished.message === "row_vanished",
    JSON.stringify(vanished),
  );
  // 23503 by CODE → fk_owner_missing (YENİ-45); any other error stays an error.
  const fk = await writeSubscription(
    answering({ data: null, error: { message: "fk", code: "23503" } }).db,
    row(OWNER),
  );
  assert(fk.kind === "fk_owner_missing", fk.kind);
  const other = await writeSubscription(
    answering({ data: null, error: { message: "boom", code: "23514" } }).db,
    row(OWNER),
  );
  assert(
    other.kind === "error" && other.message === "boom",
    JSON.stringify(other),
  );
});

Deno.test("writeSubscription: an answer that does not fit the row is an error, never written or owner_conflict", async () => {
  const cases: Array<[unknown, SubscriptionRow]> = [
    ["owner_conflict", row(null)],
    ["row_vanished", row(OWNER)],
    [null, row(OWNER)],
    [true, row(OWNER)],
    ["WRITTEN", row(null)],
    [["written"], row(OWNER)],
  ];
  for (const [data, r] of cases) {
    const out = await writeSubscription(answering({ data, error: null }).db, r);
    assert(
      out.kind === "error" &&
        out.message === "unexpected answer from the write RPC",
      `answer ${JSON.stringify(data)} owner ${r.user_id}: ${
        JSON.stringify(out)
      }`,
    );
  }
});

Deno.test("writeSubscription: a missing RPC (PGRST202) is an error, logged with the migration to apply", async () => {
  const logged: string[] = [];
  const orig = console.error;
  console.error = (...a: unknown[]) => logged.push(a.join(" "));
  let out;
  try {
    out = await writeSubscription(
      answering({
        data: null,
        error: { message: "Could not find the function", code: "PGRST202" },
      }).db,
      row(OWNER),
    );
  } finally {
    console.error = orig;
  }
  assert(out.kind === "error", out.kind);
  assert(
    logged.some((l) =>
      l.includes("apple-asn-v2") &&
      l.includes("20261216800000_store_subscription_write")
    ),
    `log: ${logged}`,
  );
});

// ─── Per call site: the RPC gets what the upsert got ────────────────────────

// In-memory stand-in for the RPC (same model as the SQL contract): insert if
// absent; else owner rule, then present keys written (user_id only with an
// owner). A write that would STORE a user in `deleted` fails with 23503.
function fakeRpc(initial: Row | null) {
  let stored: Row | null = initial ? { ...initial } : null;
  const sent: Row[] = [];
  const deleted = new Set<string>();
  const db: StoreSubscriptionWriteDb = {
    rpc: (_fn, args) => {
      const p = JSON.parse(JSON.stringify(args.p_row)) as Row;
      sent.push(p);
      const owner = p.user_id == null ? null : String(p.user_id);
      const fk = { data: null, error: { message: "fk", code: "23503" } };
      if (!stored) {
        if (owner && deleted.has(owner)) return Promise.resolve(fk);
        stored = { auto_renew: true, ...p };
        return Promise.resolve({ data: "written", error: null });
      }
      if (owner && stored.user_id != null && stored.user_id !== owner) {
        return Promise.resolve({ data: "owner_conflict", error: null });
      }
      if (owner && deleted.has(owner)) return Promise.resolve(fk);
      const { user_id: _u, ...rest } = p;
      stored = { ...stored, ...(owner ? p : rest) };
      return Promise.resolve({ data: "written", error: null });
    },
  };
  return { db, sent, deleted, get: () => stored };
}

function recording(f: ReturnType<typeof fakeRpc>) {
  const built: Row[] = [];
  const write = (r: SubscriptionRow) => {
    built.push(JSON.parse(JSON.stringify(r)));
    return writeSubscription(f.db, r);
  };
  return { built, write };
}

function same(built: Row[], sent: Row[], site: string) {
  assert(
    built.length === sent.length,
    `${site}: ${built.length} built, ${sent.length} sent`,
  );
  built.forEach((b, i) =>
    assert(
      JSON.stringify(sent[i]) === JSON.stringify(b),
      `${site} write ${i}: p_row differs from the built row`,
    )
  );
}

const okJws = (o: unknown) => `ok:${JSON.stringify(o)}`;

function webhook(
  f: ReturnType<typeof fakeRpc>,
  rec: ReturnType<typeof recording>,
  readOwner: string | null,
) {
  return createAppleHandler({
    accountGone: () => Promise.resolve(false),
    bundleId: BUNDLE,
    allowedEnvironments: ["Production"],
    verifyJws: <T>(s: string) => Promise.resolve(JSON.parse(s.slice(3)) as T),
    // The read may be older than the row (the race branch).
    findExisting: () =>
      Promise.resolve(
        f.get() ? { user_id: readOwner, store_event_at: null } : null,
      ),
    writeSubscription: rec.write,
    recordEvent: () => Promise.resolve("new"),
    releaseEvent: () => Promise.resolve(),
    settleEvent: () => Promise.resolve(),
  });
}

function notification(type: string, token: string) {
  const tx = {
    transactionId: "t-1",
    originalTransactionId: OTID,
    bundleId: BUNDLE,
    productId: "lifeos.premium.monthly",
    environment: "Production",
    appAccountToken: token,
    expiresDate: 4102444800000,
    signedDate: 2000,
  };
  return new Request("http://localhost/apple-asn-v2", {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: JSON.stringify({
      signedPayload: okJws({
        notificationType: type,
        notificationUUID: `uuid-${type}`,
        signedDate: 2000,
        data: {
          bundleId: BUNDLE,
          environment: "Production",
          signedTransactionInfo: okJws(tx),
        },
      }),
    }),
  });
}

Deno.test("LIFE-192 3b site A1 (webhook write): p_row = the built row, all 17 keys, explicit nulls kept", async () => {
  const f = fakeRpc(null);
  const rec = recording(f);
  const res = await webhook(f, rec, null)(notification("DID_RENEW", OWNER));
  assert(res.status === 200, `status ${res.status}`);
  same(rec.built, f.sent, "A1");
  const p = f.sent[0];
  assert(Object.keys(p).sort().join() === ALL_KEYS, `keys ${Object.keys(p)}`);
  assert(p.user_id === OWNER, "owner");
  assert(p.grace_period_expires_at === null, "grace explicit null");
  assert(p.last_notification_subtype === null, "subtype explicit null");
  assert(p.auto_renew === false, "no renewal info: auto_renew false");
});

Deno.test("LIFE-192 3b site A2 (owner deleted from auth): the unowned retry sends the same keys with user_id null", async () => {
  const f = fakeRpc(null);
  f.deleted.add(DELETED);
  const rec = recording(f);
  const res = await webhook(f, rec, null)(notification("DID_RENEW", DELETED));
  assert(res.status === 200, `status ${res.status}`);
  same(rec.built, f.sent, "A2");
  assert(f.sent.length === 2, `writes ${f.sent.length}`);
  assert(
    f.sent[0].user_id === DELETED && f.sent[1].user_id === null,
    "retry unowned",
  );
  for (const p of f.sent) {
    assert(Object.keys(p).sort().join() === ALL_KEYS, "all keys");
  }
  assert(f.get()!.user_id === null, "row unowned");
});

Deno.test("LIFE-192 3b site A3 (restrictive state loses the bind race): the retry sends the same keys, user_id null, lands on the bound owner", async () => {
  // The read sees an UNOWNED row; the row is bound to OTHER by the write.
  const f = fakeRpc({
    ...row(OTHER),
    status: "active",
    last_notification_type: "OLD",
  });
  const rec = recording(f);
  const res = await webhook(f, rec, null)(notification("EXPIRED", OWNER));
  assert(res.status === 200, `status ${res.status}`);
  same(rec.built, f.sent, "A3");
  assert(f.sent.length === 2, `writes ${f.sent.length}`);
  assert(
    f.sent[0].user_id === OWNER && f.sent[1].user_id === null,
    "retry unowned",
  );
  assert(Object.keys(f.sent[1]).sort().join() === ALL_KEYS, "all keys");
  assert(f.get()!.user_id === OTHER, "bound owner kept");
  assert(f.get()!.status === "expired", "expiry applied");
  assert(!JSON.stringify(f.get()).includes(OWNER), "claimed id not stored");
});

Deno.test("LIFE-192 3b site A4 (/verify write): p_row = the built row, all 17 keys, CLIENT_VERIFY, session owner", async () => {
  const f = fakeRpc(null);
  const rec = recording(f);
  const tx = {
    transactionId: "2000000000002",
    originalTransactionId: "2000000000001",
    bundleId: BUNDLE,
    productId: "com.mustafakaankocak.lifeos.pro.monthly",
    environment: "Production",
    appAccountToken: OWNER,
    signedDate: Date.parse("2026-12-10T10:00:00Z"),
    expiresDate: Date.parse("2027-01-10T10:00:00Z"),
  };
  const handler = createAppleVerifyHandler({
    accountGone: () => Promise.reject(new Error("not this path")),
    bundleId: BUNDLE,
    allowedEnvironments: ["Production"],
    getUser: () => Promise.resolve({ id: OWNER, isAnonymous: false }),
    fetchStatus: () =>
      Promise.resolve({
        environment: "Production" as const,
        lastTransactions: [{
          originalTransactionId: tx.originalTransactionId,
          status: 1,
          signedTransactionInfo: JSON.stringify(tx),
        }],
      }),
    fetchTransactionInfo: () => Promise.reject(new AppleApiNotFound()),
    verifyJws: <T>(s: string) => Promise.resolve(JSON.parse(s) as T),
    verifyDeviceJws: <T>(s: string) => Promise.resolve(JSON.parse(s) as T),
    findExisting: () => Promise.resolve(null),
    writeSubscription: rec.write,
    bindOwner: () => Promise.reject(new Error("not this path")),
  });
  const res = await handler(
    new Request("https://x.test/apple-asn-v2/verify", {
      method: "POST",
      headers: { authorization: "Bearer user.jwt.value" },
      body: JSON.stringify({ transactionId: tx.transactionId }),
    }),
  );
  assert(res.status === 200, `status ${res.status}`);
  same(rec.built, f.sent, "A4");
  const p = f.sent[0];
  assert(Object.keys(p).sort().join() === ALL_KEYS, `keys ${Object.keys(p)}`);
  assert(p.user_id === OWNER, "session owner");
  assert(p.last_notification_type === "CLIENT_VERIFY", "label");
  assert(p.last_notification_subtype === null, "subtype explicit null");
  assert(
    (p.raw_payload as Row).source === "client_verify",
    "raw_payload source",
  );
});
