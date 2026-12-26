// LIFE-182: offline tests for the Apple purchase-verification route.
import { createAppleHandler, type WriteResult } from "./handler.ts";
import { createAppleVerifyHandler } from "./purchase_verify.ts";
import {
  AppleApiNotFound,
  fetchAppleSubscriptionStatus,
  fetchAppleTransactionInfo,
} from "./app_store_api.ts";
import type { SubscriptionRow } from "../_shared/types.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const USER = "11111111-1111-4111-8111-111111111111";
const OTHER = "22222222-2222-4222-8222-222222222222";
const BUNDLE = "com.mustafakaankocak.lifeos";
const PRODUCT = "com.mustafakaankocak.lifeos.pro.monthly";

// A "JWS" in these tests is plain JSON; the fake verifier parses it.
const jws = (o: unknown) => JSON.stringify(o);
const fakeVerify = <T>(s: string): Promise<T> => {
  try {
    return Promise.resolve(JSON.parse(s) as T);
  } catch {
    return Promise.reject(new Error("bad_jws"));
  }
};

// A throwaway P-256 key generated for this test run, as PKCS#8 PEM. The PEM
// label is assembled at run time so no private-key armour sits in the source.
async function throwawayKeyPem(): Promise<string> {
  const k = await crypto.subtle.generateKey(
    { name: "ECDSA", namedCurve: "P-256" },
    true,
    ["sign", "verify"],
  );
  const der = new Uint8Array(
    await crypto.subtle.exportKey("pkcs8", k.privateKey),
  );
  const label = ["PRIVATE", "KEY"].join(" ");
  const armour = (edge: string) => `-----${edge} ${label}-----`;
  return [armour("BEGIN"), btoa(String.fromCharCode(...der)), armour("END")]
    .join("\n");
}

function tx(over: Record<string, unknown> = {}) {
  return {
    transactionId: "2000000000002",
    originalTransactionId: "2000000000001",
    bundleId: BUNDLE,
    productId: PRODUCT,
    environment: "Production",
    appAccountToken: USER,
    signedDate: Date.parse("2026-12-10T10:00:00Z"),
    expiresDate: Date.parse("2027-01-10T10:00:00Z"),
    ...over,
  };
}

function makeStore() {
  const rows = new Map<string, SubscriptionRow>();
  let writes = 0;
  return {
    rows,
    get writes() {
      return writes;
    },
    findExisting: (id: string) => {
      const r = rows.get(id);
      return Promise.resolve(
        // Mirrors index.ts findExisting's select.
        r
          ? {
            user_id: r.user_id,
            store_event_at: r.store_event_at ?? null,
            status: r.status,
            tier: r.tier,
            period: r.period,
            product_id: r.product_id,
            expires_at: r.expires_at ?? null,
          }
          : null,
      );
    },
    // Mirrors index.ts: first owner wins.
    writeSubscription: (row: SubscriptionRow): Promise<WriteResult> => {
      const cur = rows.get(row.original_transaction_id);
      if (cur?.user_id && row.user_id && cur.user_id !== row.user_id) {
        return Promise.resolve({ kind: "owner_conflict" });
      }
      writes++;
      rows.set(row.original_transaction_id, {
        ...row,
        user_id: row.user_id ?? cur?.user_id ?? null,
      });
      return Promise.resolve({ kind: "written" });
    },
    binds: 0,
    bindFails: false,
    // Mirrors index.ts bindOwner: only user_id changes, only on an unowned row
    // or one this same user already owns.
    bindOwner(id: string, userId: string): Promise<"bound" | "owner_conflict"> {
      this.binds++;
      if (this.bindFails) return Promise.reject(new Error("db down"));
      const cur = rows.get(id);
      if (!cur || (cur.user_id && cur.user_id !== userId)) {
        return Promise.resolve("owner_conflict");
      }
      rows.set(id, { ...cur, user_id: userId });
      return Promise.resolve("bound");
    },
  };
}

function setup(opts: {
  tx?: Record<string, unknown>;
  status?: number;
  user?: { id: string; isAnonymous: boolean } | null;
  store?: ReturnType<typeof makeStore>;
  notFound?: boolean;
  timeout?: boolean;
  /** Get Transaction Info answer: an originalTransactionId, or "notfound". */
  infoOriginal?: string | "notfound" | "error" | "timeout" | "badjws";
  /** Signed renewal info beside the transaction. */
  renewal?: Record<string, unknown>;
  /** Accounts that no longer exist; every other id lives. */
  gone?: string[] | "unclear";
} = {}) {
  const asked: string[] = [];
  const store = opts.store ?? makeStore();
  let apiCalls = 0;
  let infoCalls = 0;
  const handler = createAppleVerifyHandler({
    accountGone: (id, witness) => {
      asked.push(`${id}:${witness}`);
      return opts.gone === "unclear"
        ? Promise.reject(new Error("account_lookup_failed"))
        : Promise.resolve((opts.gone ?? []).includes(id));
    },
    bundleId: BUNDLE,
    allowedEnvironments: ["Production"],
    getUser: () =>
      Promise.resolve(
        opts.user === undefined ? { id: USER, isAnonymous: false } : opts.user,
      ),
    fetchStatus: () => {
      apiCalls++;
      if (opts.notFound) return Promise.reject(new AppleApiNotFound());
      if (opts.timeout) {
        return Promise.reject(new DOMException("timed out", "TimeoutError"));
      }
      return Promise.resolve({
        environment: "Production" as const,
        lastTransactions: [{
          originalTransactionId: "2000000000001",
          status: opts.status ?? 1,
          signedTransactionInfo: jws(tx(opts.tx)),
          signedRenewalInfo: opts.renewal && jws(opts.renewal),
        }],
      });
    },
    fetchTransactionInfo: (id) => {
      infoCalls++;
      if (opts.infoOriginal === "notfound" || opts.infoOriginal === undefined) {
        return Promise.reject(new AppleApiNotFound());
      }
      if (opts.infoOriginal === "error") {
        return Promise.reject(new Error("apple_api_failed: 503"));
      }
      if (opts.infoOriginal === "timeout") {
        return Promise.reject(new DOMException("timed out", "TimeoutError"));
      }
      if (opts.infoOriginal === "badjws") return Promise.resolve("not-a-jws");
      return Promise.resolve(
        jws(tx({
          transactionId: id,
          originalTransactionId: opts.infoOriginal,
        })),
      );
    },
    verifyJws: fakeVerify,
    verifyDeviceJws: fakeVerify,
    findExisting: store.findExisting,
    writeSubscription: store.writeSubscription,
    bindOwner: (id, userId) => store.bindOwner(id, userId),
  });
  return {
    infoCalls: () => infoCalls,
    asked,
    handler,
    store,
    calls: () => apiCalls,
  };
}

const call = (
  handler: (r: Request) => Promise<Response>,
  headers: Record<string, string> = { authorization: "Bearer user.jwt.value" },
  body: unknown = { transactionId: "2000000000002" },
) =>
  handler(
    new Request("https://x.test/apple-asn-v2/verify", {
      method: "POST",
      headers,
      body: JSON.stringify(body),
    }),
  );

Deno.test("verify: no JWT is 401 and nothing is fetched or written", async () => {
  const s = setup();
  const res = await call(s.handler, {});
  assert(res.status === 401);
  assert(s.calls() === 0 && s.store.writes === 0);
});

Deno.test("verify: anonymous user is 401", async () => {
  const s = setup({ user: { id: USER, isAnonymous: true } });
  const res = await call(s.handler);
  assert(res.status === 401);
  assert((await res.json()).error === "anonymous_user_not_allowed");
  assert(s.calls() === 0 && s.store.writes === 0);
});

Deno.test("verify: invalid JWT is 401", async () => {
  const s = setup({ user: null });
  assert((await call(s.handler)).status === 401);
});

Deno.test("verify: a webhook body is never accepted on the verify route", async () => {
  const s = setup();
  const res = await call(s.handler, { authorization: "Bearer a.b.c" }, {
    signedPayload: "x.y.z",
  });
  assert(res.status === 400 && s.store.writes === 0);
});

Deno.test("verify: another account's receipt is 403 and writes nothing", async () => {
  const s = setup({ tx: { appAccountToken: OTHER } });
  const res = await call(s.handler);
  assert(res.status === 403);
  assert((await res.json()).error === "account_token_mismatch");
  assert(s.store.writes === 0);
});

Deno.test("verify: receipt without an account token is 403", async () => {
  const s = setup({ tx: { appAccountToken: undefined } });
  assert((await call(s.handler)).status === 403 && s.store.writes === 0);
});

Deno.test("verify: a row already owned by someone else is 403", async () => {
  const store = makeStore();
  store.rows.set("2000000000001", {
    user_id: OTHER,
    store: "apple",
    product_id: PRODUCT,
    tier: "pro",
    period: "monthly",
    status: "active",
    original_transaction_id: "2000000000001",
  });
  const s = setup({ store });
  const res = await call(s.handler);
  assert(res.status === 403 && store.writes === 0);
  assert(store.rows.get("2000000000001")?.user_id === OTHER);
});

Deno.test("verify: wrong bundle, wrong environment, unknown product are 400", async () => {
  for (
    const [over, code] of [
      [{ bundleId: "com.evil.app" }, "bundle_id_mismatch"],
      [{ environment: "Sandbox" }, "environment_mismatch"],
      [
        { productId: "com.mustafakaankocak.lifeos.gold.monthly" },
        "unknown_product",
      ],
    ] as const
  ) {
    const s = setup({ tx: over });
    const res = await call(s.handler);
    assert(res.status === 400, code);
    assert((await res.json()).error === code, code);
    assert(s.store.writes === 0);
  }
});

Deno.test("verify: valid receipt is written to the signed-in account", async () => {
  const s = setup();
  const res = await call(s.handler);
  assert(res.status === 200);
  const body = await res.json();
  assert(body.ok && body.status === "active" && body.tier === "pro");
  const row = s.store.rows.get("2000000000001");
  assert(row?.user_id === USER && row.status === "active");
  assert(row.last_notification_type === "CLIENT_VERIFY");
});

Deno.test("verify: a store API timeout is 502 store_api_failed and writes nothing", async () => {
  const s = setup({ timeout: true });
  const res = await call(s.handler);
  assert(res.status === 502 && (await res.json()).error === "store_api_failed");
  assert(s.store.writes === 0);
});

Deno.test("verify: a transaction without signedDate is still written (no ordering to compare)", async () => {
  const s = setup({ tx: { signedDate: undefined } });
  const res = await call(s.handler);
  assert(res.status === 200);
  const row = s.store.rows.get("2000000000001");
  assert(row?.user_id === USER && row.store_event_at === null);
});

Deno.test("verify: restore with an OLDER renewal transactionId resolves through Get Transaction Info", async () => {
  const s = setup({ infoOriginal: "2000000000001" });
  const res = await call(s.handler, undefined, {
    transactionId: "2000000000099",
  });
  assert(res.status === 200);
  assert(s.infoCalls() === 1);
  const row = s.store.rows.get("2000000000001");
  assert(row?.user_id === USER && row.status === "active");
});

Deno.test("verify: older renewal id the store does not know (lookup 404) is 404 transaction_not_found", async () => {
  const s = setup({ infoOriginal: "notfound" });
  const res = await call(s.handler, undefined, {
    transactionId: "2000000000099",
  });
  assert(res.status === 404);
  assert((await res.json()).error === "transaction_not_found");
  assert(s.store.writes === 0);
});

Deno.test("verify: older renewal id of ANOTHER purchase that is not in the status list is 404", async () => {
  const s = setup({ infoOriginal: "2999999999999" });
  const res = await call(s.handler, undefined, {
    transactionId: "2000000000099",
  });
  assert(res.status === 404 && s.store.writes === 0);
});

Deno.test("verify: another user's OLDER renewal id is 403 account_token_mismatch, no write", async () => {
  const s = setup({
    tx: { appAccountToken: OTHER },
    infoOriginal: "2000000000001",
  });
  const res = await call(s.handler, undefined, {
    transactionId: "2000000000099",
  });
  assert(res.status === 403);
  assert((await res.json()).error === "account_token_mismatch");
  assert(s.store.writes === 0);
});

Deno.test("verify: Get Transaction Info 5xx or timeout is 502 store_api_failed, no write", async () => {
  for (const infoOriginal of ["error", "timeout"] as const) {
    const s = setup({ infoOriginal });
    const res = await call(s.handler, undefined, {
      transactionId: "2000000000099",
    });
    assert(res.status === 502, infoOriginal);
    assert((await res.json()).error === "store_api_failed", infoOriginal);
    assert(s.store.writes === 0);
  }
});

Deno.test("verify: a corrupt Get Transaction Info JWS is 502 invalid_signature, no write", async () => {
  const s = setup({ infoOriginal: "badjws" });
  const res = await call(s.handler, undefined, {
    transactionId: "2000000000099",
  });
  assert(res.status === 502);
  assert((await res.json()).error === "invalid_signature");
  assert(s.store.writes === 0);
});

Deno.test("api client: Get Transaction Info URL, timeout signal, 404, failure, missing field", async () => {
  const creds = {
    keyId: "K",
    issuerId: "I",
    bundleId: BUNDLE,
    privateKeyPem: await throwawayKeyPem(),
  };
  const seen: Array<{ url: string; signal: boolean }> = [];
  const make = (res: () => Response) =>
    ((u: string, init?: RequestInit) => {
      seen.push({ url: u, signal: init?.signal instanceof AbortSignal });
      return Promise.resolve(res());
    }) as unknown as typeof fetch;

  const signed = await fetchAppleTransactionInfo(
    "2000000000099",
    "Production",
    creds,
    make(() =>
      new Response(JSON.stringify({ signedTransactionInfo: "J.W.S" }))
    ),
  );
  assert(signed === "J.W.S");
  assert(
    seen[0].url ===
      "https://api.storekit.itunes.apple.com/inApps/v1/transactions/2000000000099",
  );
  assert(seen[0].signal, "carries a timeout signal");

  const expectReject = async (
    res: () => Response,
    check: (e: unknown) => boolean,
  ) => {
    let ok = false;
    try {
      await fetchAppleTransactionInfo("1", "Sandbox", creds, make(res));
    } catch (e) {
      ok = check(e);
    }
    assert(ok);
  };
  await expectReject(
    () => new Response("{}", { status: 404 }),
    (e) => e instanceof AppleApiNotFound,
  );
  await expectReject(
    () => new Response("{}", { status: 503 }),
    (e) => e instanceof Error && !(e instanceof AppleApiNotFound),
  );
  await expectReject(
    () => new Response("{}"),
    (e) => e instanceof Error && !(e instanceof AppleApiNotFound),
  );
  assert(seen[seen.length - 1].url.includes("storekit-sandbox"));
});

Deno.test("verify: a direct match does not call Get Transaction Info", async () => {
  const s = setup();
  assert((await call(s.handler)).status === 200 && s.infoCalls() === 0);
});

Deno.test("verify: unknown transaction is 404", async () => {
  const s = setup({ notFound: true });
  assert((await call(s.handler)).status === 404);
});

Deno.test("verify: restore (same user, same receipt) is idempotent", async () => {
  const s = setup();
  assert((await call(s.handler)).status === 200);
  // last_notification_at is our receipt clock; everything else must match.
  const snap = () =>
    JSON.stringify({
      ...s.store.rows.get("2000000000001"),
      last_notification_at: null,
    });
  const first = snap();
  assert((await call(s.handler)).status === 200);
  assert(s.store.rows.size === 1);
  assert(snap() === first);
});

Deno.test("verify: an expired status is written as expired, not active", async () => {
  const s = setup({ status: 2 });
  assert((await call(s.handler)).status === 200);
  assert(s.store.rows.get("2000000000001")?.status === "expired");
});

Deno.test("webhook delay: entitlement is present before any webhook; an older webhook cannot overwrite it", async () => {
  const store = makeStore();
  const s = setup({ store });
  assert((await call(s.handler)).status === 200);
  assert(store.rows.get("2000000000001")?.status === "active");

  // A late webhook carrying OLDER information (EXPIRED signed before the verify).
  const webhook = createAppleHandler({
    accountGone: () => Promise.reject(new Error("not this path")),
    bundleId: BUNDLE,
    allowedEnvironments: ["Production"],
    verifyJws: fakeVerify,
    findExisting: store.findExisting,
    writeSubscription: store.writeSubscription,
    recordEvent: () => Promise.resolve("new"),
    releaseEvent: () => Promise.resolve(),
    settleEvent: () => Promise.resolve(),
  });
  const older = tx({ signedDate: Date.parse("2026-12-09T10:00:00Z") });
  const res = await webhook(
    new Request("https://x.test/apple-asn-v2", {
      method: "POST",
      body: JSON.stringify({
        signedPayload: jws({
          notificationType: "EXPIRED",
          notificationUUID: "n-1",
          version: "2.0",
          signedDate: Date.parse("2026-12-09T10:00:00Z"),
          data: {
            bundleId: BUNDLE,
            environment: "Production",
            signedTransactionInfo: jws(older),
          },
        }),
      }),
    }),
  );
  assert(res.status === 200);
  assert((await res.json()).reason === "stale_notification");
  assert(store.rows.get("2000000000001")?.status === "active");
});

Deno.test("verify: an older verification never replaces newer stored information", async () => {
  const store = makeStore();
  const s = setup({
    store,
    tx: { signedDate: Date.parse("2026-12-11T10:00:00Z") },
  });
  assert((await call(s.handler)).status === 200);
  const s2 = setup({
    store,
    status: 2,
    tx: { signedDate: Date.parse("2026-12-01T10:00:00Z") },
  });
  const res = await call(s2.handler);
  assert(res.status === 200);
  const body = await res.json();
  assert(body.stale === true);
  assert(store.rows.get("2000000000001")?.status === "active");
  // The answer reports the stored row that stays in force, not the older
  // snapshot (symmetric with the Google bound-row answer).
  assert(body.status === "active", `stale answer status: ${body.status}`);
  assert(
    body.expires_at === store.rows.get("2000000000001")?.expires_at,
    "stale answer expires_at is the stored one",
  );
});

Deno.test("verify: a stale answer carries every field of the stored row, not the snapshot's", async () => {
  const store = makeStore();
  // A newer store notification wrote a different plan (an upgrade to yearly
  // with its own expiry) for this same purchase and user.
  const stored = {
    user_id: USER,
    store: "apple",
    product_id: "com.mustafakaankocak.lifeos.plus.yearly",
    tier: "plus",
    period: "yearly",
    status: "in_grace_period",
    original_transaction_id: "2000000000001",
    expires_at: "2027-12-10T10:00:00.000Z",
    store_event_at: "2026-12-12T10:00:00.000Z",
  } as SubscriptionRow;
  store.rows.set("2000000000001", stored);
  const s = setup({
    store,
    tx: { signedDate: Date.parse("2026-12-01T10:00:00Z") },
  });
  const res = await call(s.handler);
  assert(res.status === 200);
  const body = await res.json();
  assert(body.stale === true);
  assert(body.status === "in_grace_period", `status: ${body.status}`);
  assert(body.product_id === stored.product_id, `product: ${body.product_id}`);
  assert(body.period === "yearly", `period: ${body.period}`);
  assert(body.tier === "plus", `tier: ${body.tier}`);
  assert(body.expires_at === stored.expires_at, `expires: ${body.expires_at}`);
  assert(store.writes === 0, "nothing written");

  // A stored row without an expiry (lifetime) answers null, never the
  // snapshot's date.
  store.rows.set("2000000000001", {
    ...stored,
    product_id: "com.mustafakaankocak.lifeos.pro.lifetime",
    tier: "pro",
    period: "lifetime",
    status: "active",
    expires_at: null,
  } as SubscriptionRow);
  const res2 = await call(s.handler);
  const body2 = await res2.json();
  assert(body2.stale === true && body2.period === "lifetime");
  assert(body2.expires_at === null, `lifetime expires: ${body2.expires_at}`);
  assert(store.binds === 0, "an owned row is never re-bound");
});

// An UNOWNED row holding newer information (a store notification without an
// account token wrote it) is bound to the user who proved the purchase, as the
// Google route does; the newer stored fields stay as they are.
function unownedNewerRow(): SubscriptionRow {
  return {
    user_id: null,
    store: "apple",
    product_id: "com.mustafakaankocak.lifeos.plus.yearly",
    tier: "plus",
    period: "yearly",
    status: "in_grace_period",
    original_transaction_id: "2000000000001",
    expires_at: "2027-12-10T10:00:00.000Z",
    store_event_at: "2026-12-12T10:00:00.000Z",
  } as SubscriptionRow;
}

Deno.test("verify: a stale verify binds an UNOWNED newer row to this user, fields unchanged", async () => {
  const store = makeStore();
  const before = unownedNewerRow();
  store.rows.set("2000000000001", before);
  const s = setup({
    store,
    tx: { signedDate: Date.parse("2026-12-01T10:00:00Z") },
  });
  const res = await call(s.handler);
  assert(res.status === 200, `status ${res.status}`);
  const body = await res.json();
  assert(body.stale === true && body.ok === true);
  assert(body.status === "in_grace_period", `status: ${body.status}`);
  assert(store.binds === 1, `binds: ${store.binds}`);
  assert(store.writes === 0, "the older snapshot is never written");
  const after = store.rows.get("2000000000001");
  assert(after?.user_id === USER, `owner: ${after?.user_id}`);
  assert(
    JSON.stringify({ ...after, user_id: null }) === JSON.stringify(before),
    "only user_id changed",
  );

  // Restore again: already owned by this user, no second bind.
  const res2 = await call(s.handler);
  assert(res2.status === 200);
  assert(store.binds === 1, "owned row is not re-bound");
});

Deno.test("verify: a stale verify losing the bind race to another account is 403 owner_conflict", async () => {
  const store = makeStore();
  store.rows.set("2000000000001", unownedNewerRow());
  // Another account binds the row between our lookup and our bind.
  const realFind = store.findExisting;
  store.findExisting = async (id: string) => {
    const seen = await realFind(id);
    const cur = store.rows.get(id)!;
    store.rows.set(id, { ...cur, user_id: OTHER });
    return seen;
  };
  const s = setup({
    store,
    tx: { signedDate: Date.parse("2026-12-01T10:00:00Z") },
  });
  const res = await call(s.handler);
  assert(res.status === 403, `status ${res.status}`);
  assert((await res.json()).error === "owner_conflict");
  assert(store.rows.get("2000000000001")?.user_id === OTHER, "owner kept");
  assert(store.writes === 0);
});

Deno.test("verify: a stale verify on a row owned by ANOTHER account is 403 and binds nothing", async () => {
  const store = makeStore();
  store.rows.set("2000000000001", { ...unownedNewerRow(), user_id: OTHER });
  const s = setup({
    store,
    tx: { signedDate: Date.parse("2026-12-01T10:00:00Z") },
  });
  const res = await call(s.handler);
  assert(res.status === 403);
  assert((await res.json()).error === "owner_conflict");
  assert(store.binds === 0 && store.writes === 0);
  assert(store.rows.get("2000000000001")?.user_id === OTHER);
});

Deno.test("verify: another account's receipt never binds an unowned row", async () => {
  const store = makeStore();
  store.rows.set("2000000000001", unownedNewerRow());
  const s = setup({
    store,
    tx: {
      signedDate: Date.parse("2026-12-01T10:00:00Z"),
      appAccountToken: OTHER,
    },
  });
  const res = await call(s.handler);
  assert(res.status === 403);
  assert((await res.json()).error === "account_token_mismatch");
  assert(store.binds === 0 && store.writes === 0);
  assert(store.rows.get("2000000000001")?.user_id === null);
});

Deno.test("verify: a failed owner bind is 500 db_write_failed, not ok", async () => {
  const store = makeStore();
  store.rows.set("2000000000001", unownedNewerRow());
  store.bindFails = true;
  const s = setup({
    store,
    tx: { signedDate: Date.parse("2026-12-01T10:00:00Z") },
  });
  const res = await call(s.handler);
  assert(res.status === 500, `status ${res.status}`);
  assert((await res.json()).error === "db_write_failed");
  assert(store.rows.get("2000000000001")?.user_id === null);
});

Deno.test("YENI-45 x LIFE-182: session user deleted before the write (fk_owner_missing) is 500 db_write_failed, never ok", async () => {
  const store = makeStore();
  store.writeSubscription = () => Promise.resolve({ kind: "fk_owner_missing" });
  const s = setup({ store });
  const res = await call(s.handler);
  assert(res.status === 500, `status ${res.status}`);
  const body = await res.json();
  assert(body.error === "db_write_failed", `body ${JSON.stringify(body)}`);
  assert(!body.ok, "must not claim an entitlement that was not stored");
  assert(!store.rows.has("2000000000001"), "nothing stored");
});

Deno.test("api client: Production 404 falls back to Sandbox only when allowed", async () => {
  const pem = await throwawayKeyPem();
  const creds = {
    keyId: "K",
    issuerId: "I",
    privateKeyPem: pem,
    bundleId: BUNDLE,
  };
  const urls: string[] = [];
  let signals = 0;
  const fake = ((u: string, init?: RequestInit) => {
    if (init?.signal instanceof AbortSignal) signals++;
    urls.push(u);
    return Promise.resolve(
      u.includes("sandbox")
        ? new Response(
          JSON.stringify({ data: [{ lastTransactions: [{ status: 1 }] }] }),
        )
        : new Response("{}", { status: 404 }),
    );
  }) as unknown as typeof fetch;
  const ok = await fetchAppleSubscriptionStatus(
    "2000000000002",
    creds,
    ["Production", "Sandbox"],
    fake,
  );
  assert(ok.environment === "Sandbox" && urls.length === 2);
  assert(signals === 2, "every store call carries a timeout signal");
  urls.length = 0;
  let threw = false;
  try {
    await fetchAppleSubscriptionStatus(
      "2000000000002",
      creds,
      ["Production"],
      fake,
    );
  } catch (e) {
    threw = e instanceof AppleApiNotFound;
  }
  assert(threw && urls.length === 1 && !urls[0].includes("sandbox"));
});

Deno.test("verify: an oversize body is 413, also without a Content-Length", async () => {
  const chunk = new TextEncoder().encode("x".repeat(4 * 1024));
  for (const chunked of [false, true]) {
    let sent = 0;
    const stream = new ReadableStream<Uint8Array>({
      pull(controller) {
        if (sent++ < 64) controller.enqueue(chunk);
        else controller.close();
      },
    });
    const s = setup();
    const res = await s.handler(
      new Request("https://x.test/apple-asn-v2/verify", {
        method: "POST",
        headers: { authorization: "Bearer user.jwt.value" },
        body: chunked ? stream : "x".repeat(256 * 1024),
        // deno-lint-ignore no-explicit-any -- `duplex` is missing in the RequestInit type
        duplex: "half",
      } as any),
    );
    assert(res.status === 413, `status ${res.status}`);
    // Reading stopped at the limit: most of the 64 chunks were never asked for.
    assert(sent < 8, `${sent} chunks were read`);
  }
});

// ─── L2-181: purchases without an account token, and the lifetime product ────

const LIFETIME = "com.mustafakaankocak.lifeos.pro.lifetime";
const OTID = "2000000000001";
const unlinkedTx = (over: Record<string, unknown> = {}) => ({
  appAccountToken: undefined,
  inAppOwnershipType: "PURCHASED",
  type: "Auto-Renewable Subscription",
  ...over,
});
const bindBody = (shown: Record<string, unknown> = unlinkedTx()) => ({
  transactionId: "2000000000002",
  signedTransaction: jws(tx(shown)),
  bindUnlinked: true,
});
const verify = async (
  handler: (r: Request) => Promise<Response>,
  body: unknown,
): Promise<[number, Record<string, unknown>]> => {
  const res = await call(handler, undefined, body);
  return [res.status, await res.json()];
};

Deno.test("L2-181 verify: an unlinked receipt binds to the first account, the second gets nothing", async () => {
  const store = makeStore();
  const first = setup({ store, tx: unlinkedTx() });
  assert((await verify(first.handler, bindBody()))[0] === 200);
  assert(store.rows.get(OTID)?.user_id === USER && store.binds === 1);

  const before = JSON.stringify(store.rows.get(OTID));
  const second = setup({
    store,
    tx: unlinkedTx(),
    user: { id: OTHER, isAnonymous: false },
  });
  const [status, body] = await verify(second.handler, bindBody());
  assert(status === 403 && body.error === "owner_conflict", `${body.error}`);
  assert(JSON.stringify(store.rows.get(OTID)) === before, "row untouched");

  // The same account again (a new phone) stays fine.
  const again = setup({ store, tx: unlinkedTx() });
  assert((await verify(again.handler, bindBody()))[0] === 200);
  assert(store.rows.get(OTID)?.user_id === USER);
});

Deno.test("L2-181 verify: a bare transaction id, or no restore, never binds an unlinked purchase", async () => {
  const full = bindBody();
  for (
    const body of [
      { transactionId: full.transactionId, bindUnlinked: true },
      { ...full, bindUnlinked: undefined },
      { ...full, bindUnlinked: "true" },
    ]
  ) {
    const s = setup({ tx: unlinkedTx() });
    const [status, answer] = await verify(s.handler, body);
    assert(status === 403 && answer.error === "account_token_missing");
    assert(s.store.writes === 0 && s.store.binds === 0);
  }
});

Deno.test("L2-181 verify: a signed transaction that does not fit is refused before any write", async () => {
  const cases: Array<[Record<string, unknown> | string, number, string]> = [
    ["not-a-jws", 400, "invalid_signed_transaction"],
    [
      unlinkedTx({ transactionId: "9", originalTransactionId: "8" }),
      400,
      "signed_transaction_mismatch",
    ],
    [unlinkedTx({ bundleId: "com.evil.app" }), 400, "bundle_id_mismatch"],
    [unlinkedTx({ environment: "Sandbox" }), 400, "environment_mismatch"],
    // Same transaction id, another purchase.
    [
      unlinkedTx({ originalTransactionId: "2999999999999" }),
      403,
      "account_token_missing",
    ],
    [
      unlinkedTx({ inAppOwnershipType: "FAMILY_SHARED" }),
      403,
      "not_the_purchaser",
    ],
    [unlinkedTx({ inAppOwnershipType: undefined }), 403, "not_the_purchaser"],
    [unlinkedTx({ appAccountToken: OTHER }), 403, "account_token_mismatch"],
  ];
  for (const [shown, want, error] of cases) {
    const s = setup({ tx: unlinkedTx() });
    const body = typeof shown === "string"
      ? { ...bindBody(), signedTransaction: shown }
      : bindBody(shown);
    const [status, answer] = await verify(s.handler, body);
    assert(status === want && answer.error === error, `${answer.error}`);
    assert(s.store.writes === 0 && s.store.binds === 0, error);
  }
});

Deno.test("L2-181 verify: the store's own answer decides ownership type and account", async () => {
  for (
    const [over, error] of [
      [{ inAppOwnershipType: "FAMILY_SHARED" }, "not_the_purchaser"],
      [{ appAccountToken: OTHER }, "account_token_mismatch"],
      [{ appAccountToken: "not-a-uuid" }, "account_token_missing"],
    ] as const
  ) {
    const s = setup({ tx: unlinkedTx(over) });
    const [status, body] = await verify(s.handler, bindBody());
    assert(status === 403 && body.error === error, `${body.error}`);
    assert(s.store.writes === 0 && s.store.binds === 0);
  }
});

Deno.test("L2-181 verify: a failed or lost bind of an unlinked receipt is never ok", async () => {
  const down = makeStore();
  down.bindFails = true;
  const [failed] = await verify(
    setup({ store: down, tx: unlinkedTx() }).handler,
    bindBody(),
  );
  assert(failed === 500, `status ${failed}`);

  const lost = makeStore();
  lost.bindOwner = () => Promise.resolve("owner_conflict");
  const [status, body] = await verify(
    setup({ store: lost, tx: unlinkedTx() }).handler,
    bindBody(),
  );
  assert(status === 403 && body.error === "owner_conflict");
});

function lifetimeSetup(
  info: Record<string, unknown> | Error,
  verifyJws: typeof fakeVerify = fakeVerify,
) {
  const store = makeStore();
  let statusCalls = 0;
  const handler = createAppleVerifyHandler({
    accountGone: () => Promise.reject(new Error("not this path")),
    bundleId: BUNDLE,
    allowedEnvironments: ["Production"],
    getUser: () => Promise.resolve({ id: USER, isAnonymous: false }),
    fetchStatus: () => {
      statusCalls++;
      return Promise.reject(new AppleApiNotFound());
    },
    fetchTransactionInfo: () =>
      info instanceof Error
        ? Promise.reject(info)
        : Promise.resolve(jws(tx(info))),
    verifyJws,
    verifyDeviceJws: fakeVerify,
    findExisting: store.findExisting,
    writeSubscription: store.writeSubscription,
    bindOwner: (id, userId) => store.bindOwner(id, userId),
  });
  return { handler, store, statusCalls: () => statusCalls };
}
const lifetimeTx = (over: Record<string, unknown> = {}) =>
  unlinkedTx({
    productId: LIFETIME,
    type: "Non-Consumable",
    expiresDate: undefined,
    ...over,
  });

Deno.test("L2-181 verify: a lifetime purchase is bound with no expiry", async () => {
  const s = lifetimeSetup(lifetimeTx());
  const [status, body] = await verify(s.handler, bindBody(lifetimeTx()));
  assert(status === 200, `status ${status}`);
  assert(body.status === "active" && body.expires_at === null);
  assert(s.statusCalls() === 0, "no subscription status asked");
  const row = s.store.rows.get(OTID)!;
  assert(row.user_id === USER && row.period === "lifetime");
});

Deno.test("L2-181 verify: a refunded lifetime purchase is revoked although the device copy is not", async () => {
  const s = lifetimeSetup(
    lifetimeTx({ revocationDate: Date.parse("2026-12-12T00:00:00Z") }),
  );
  const [, body] = await verify(s.handler, bindBody(lifetimeTx()));
  assert(body.status === "revoked", `${body.status}`);
  assert(s.store.rows.get(OTID)?.status === "revoked");
});

Deno.test("L2-181 verify: an unclear lifetime answer writes nothing", async () => {
  for (
    const [info, want] of [
      [new Error("apple_api_failed: 503"), 502],
      [new AppleApiNotFound(), 404],
      [lifetimeTx({ type: "Consumable" }), 400],
      // A subscription answer for a one-time purchase, whatever its type says.
      [unlinkedTx({ type: "Non-Consumable" }), 400],
      [unlinkedTx(), 400],
    ] as const
  ) {
    const s = lifetimeSetup(info);
    const [status] = await verify(s.handler, bindBody(lifetimeTx()));
    assert(status === want, `status ${status}, expected ${want}`);
    assert(s.store.writes === 0 && s.store.binds === 0);
  }
});

Deno.test("L2-181 verify: a renewal that names an account is never overruled, trusted or not", async () => {
  const s = setup({
    tx: unlinkedTx(),
    renewal: { appAccountToken: OTHER, originalTransactionId: "7" },
  });
  const [status, body] = await verify(s.handler, bindBody());
  assert(status === 403 && body.error === "account_token_missing");
  assert(s.store.writes === 0 && s.store.binds === 0);
});

Deno.test("L2-181 verify: the device copy has its own check, the store's answer keeps the strict one", async () => {
  // The certificate of the kept copy has run out: only the strict check minds.
  const kept = jws(tx(lifetimeTx({ signedDate: 1 })));
  const strict =
    ((value: string) =>
      value === kept
        ? Promise.reject(new Error("jws_cert_expired"))
        : fakeVerify(value)) as typeof fakeVerify;
  const body = { ...bindBody(), signedTransaction: kept };
  const ok = lifetimeSetup(lifetimeTx(), strict);
  assert((await verify(ok.handler, body))[0] === 200);
  assert(ok.store.rows.get(OTID)?.user_id === USER);

  // The same old signature as the STORE's answer is refused.
  const old = lifetimeSetup(lifetimeTx({ signedDate: 1 }), strict);
  assert((await verify(old.handler, body))[0] === 502);
  assert(old.store.writes === 0 && old.store.binds === 0);
});

// ─── L2-181: the account a purchase names was deleted ────────────────────────

const GONE = "33333333-3333-4333-8333-333333333333";
const NEXT = "44444444-4444-4444-8444-444444444444";
const goneTx = (over: Record<string, unknown> = {}) =>
  unlinkedTx({ appAccountToken: GONE, ...over });

Deno.test("L2-181 deleted: a receipt of a deleted account is bound once, without its id", async () => {
  const store = makeStore();
  const s = setup({
    store,
    tx: goneTx({ appAccountToken: GONE.toUpperCase() }),
    gone: [GONE],
  });
  const [status, body] = await verify(s.handler, bindBody(goneTx()));
  assert(status === 200 && body.status === "active", `status ${status}`);
  assert(store.rows.get(OTID)?.user_id === USER && store.binds === 1, "bound");
  assert(s.asked.join() === `${GONE}:${USER}`, `asked ${s.asked}`);
  assert(!JSON.stringify([...store.rows]).toLowerCase().includes(GONE));

  const second = setup({
    store,
    tx: goneTx(),
    gone: [GONE],
    user: { id: NEXT, isAnonymous: false },
  });
  const [refused, why] = await verify(second.handler, bindBody(goneTx()));
  assert(refused === 403 && why.error === "owner_conflict", `${why.error}`);
  assert(store.rows.get(OTID)?.user_id === USER);
});

Deno.test("L2-181 deleted: a living account, or one being deleted, keeps its receipt", async () => {
  // While a deletion runs the account still exists, its rows may be gone.
  const s = setup({ tx: goneTx(), gone: [] });
  const [status, body] = await verify(s.handler, bindBody(goneTx()));
  assert(status === 403 && body.error === "account_token_mismatch");
  assert(s.store.writes === 0 && s.store.binds === 0);
});

Deno.test("L2-181 deleted: no clear answer binds nothing", async () => {
  const s = setup({ tx: goneTx(), gone: "unclear" });
  const [status, body] = await verify(s.handler, bindBody(goneTx()));
  assert(status === 500 && body.error === "account_lookup_failed");
  assert(s.store.writes === 0 && s.store.binds === 0);
});

Deno.test("L2-181 deleted: without the buyer's proof the answer tells nothing about the account", async () => {
  const full = bindBody(goneTx());
  const family = goneTx({ inAppOwnershipType: "FAMILY_SHARED" });
  const cases: Array<
    [Record<string, unknown>, Record<string, unknown>, string]
  > = [
    // A bare number, no restore, or the signed copy of another purchase.
    [goneTx(), { transactionId: full.transactionId }, "account_token_mismatch"],
    [
      goneTx(),
      { transactionId: full.transactionId, bindUnlinked: true },
      "account_token_mismatch",
    ],
    [goneTx(), { ...full, bindUnlinked: undefined }, "account_token_mismatch"],
    [
      goneTx(),
      bindBody(goneTx({ originalTransactionId: "2999999999999" })),
      "account_token_mismatch",
    ],
    // A family member's copy, whichever side says so.
    [family, bindBody(family), "not_the_purchaser"],
    [goneTx(), bindBody(family), "not_the_purchaser"],
    [family, bindBody(goneTx()), "not_the_purchaser"],
  ];
  for (const [answer, body, error] of cases) {
    // The same answer whether the account lives or not, and it is not asked.
    for (const gone of [[GONE], []]) {
      const s = setup({ tx: answer, gone });
      const [status, out] = await verify(s.handler, body);
      assert(status === 403 && out.error === error, `${out.error}`);
      assert(s.asked.length === 0, "asked");
      assert(s.store.writes === 0 && s.store.binds === 0);
    }
  }
});

Deno.test("L2-181 deleted: every account the receipt names has to be gone", async () => {
  const renewal = (appAccountToken: string, over = {}) => ({
    appAccountToken,
    originalTransactionId: OTID,
    environment: "Production",
    ...over,
  });
  const cases = [
    { shown: goneTx({ appAccountToken: OTHER }) },
    { shown: goneTx({ appAccountToken: "not-a-uuid" }) },
    { shown: goneTx(), renewal: renewal(OTHER) },
    // Not trusted as an owner, but it still names a living account.
    { shown: goneTx(), renewal: renewal(OTHER, { environment: "Sandbox" }) },
  ];
  for (const c of cases) {
    const s = setup({ tx: goneTx(), renewal: c.renewal, gone: [GONE] });
    const [status, body] = await verify(s.handler, bindBody(c.shown));
    assert(status === 403 && body.error === "account_token_mismatch");
    assert(s.store.writes === 0 && s.store.binds === 0);
  }
  // Two deleted accounts: neither id is kept.
  const s = setup({
    tx: goneTx(),
    renewal: renewal(NEXT),
    gone: [GONE, NEXT],
  });
  assert((await verify(s.handler, bindBody(goneTx())))[0] === 200);
  const kept = JSON.stringify([...s.store.rows]);
  assert(!kept.includes(GONE) && !kept.includes(NEXT));
});

Deno.test("L2-181 deleted: two new accounts at once, one gets it", async () => {
  const lost = makeStore();
  lost.bindOwner = () => Promise.resolve("owner_conflict");
  const s = setup({ store: lost, tx: goneTx(), gone: [GONE] });
  const [status, body] = await verify(s.handler, bindBody(goneTx()));
  assert(status === 403 && body.error === "owner_conflict");
});

Deno.test("L2-181 refund: Apple's signed answer tells it after the account is gone", async () => {
  const revocationDate = Date.parse("2026-12-12T00:00:00Z");
  const s = lifetimeSetup(lifetimeTx({ revocationDate }));
  assert(s.store.rows.size === 0, "nothing is stored any more");
  const [, body] = await verify(s.handler, bindBody(lifetimeTx()));
  assert(body.status === "revoked", `${body.status}`);
  const sub = setup({ tx: goneTx({ revocationDate }), gone: [GONE] });
  const [, again] = await verify(sub.handler, bindBody(goneTx()));
  assert(again.status === "revoked", `${again.status}`);
});

Deno.test("L2-181 refund: a revoked purchase never binds a stored row that still grants", async () => {
  const revocationDate = Date.parse("2026-12-12T00:00:00Z");
  for (const race of [false, true]) {
    // First a normal purchase, to have the row a notification leaves unowned.
    const first = setup({ tx: goneTx(), gone: [GONE] });
    assert((await verify(first.handler, bindBody(goneTx())))[0] === 200);
    const newer: SubscriptionRow = {
      ...first.store.rows.get(OTID)!,
      user_id: null,
      status: "active",
      store_event_at: "2099-01-01T00:00:00Z",
    };
    const store = makeStore();
    if (race) {
      // The newer row lands between the read and the write; ours is dropped.
      store.writeSubscription = () => {
        store.rows.set(OTID, newer);
        return Promise.resolve({ kind: "written" });
      };
    } else {
      store.rows.set(OTID, newer);
    }
    const s = setup({ store, tx: goneTx({ revocationDate }), gone: [GONE] });
    const [status, body] = await verify(s.handler, bindBody(goneTx()));
    assert(status === 200 && body.status === "revoked", `${body.status}`);
    assert(store.binds === 0 && !store.rows.get(OTID)!.user_id, `${race}`);
  }
});
