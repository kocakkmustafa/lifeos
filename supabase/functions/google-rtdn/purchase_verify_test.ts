// LIFE-182: offline tests for the Google Play purchase-verification route.
import {
  acknowledgeSubscription,
  createGoogleVerifyHandler,
  GOOGLE_CLOCK_MARGIN_MS,
  isFresh,
  RESTORE_FUTURE_SKEW_MS,
  RESTORE_REPAIR_AFTER_MS,
} from "./purchase_verify.ts";
import {
  fetchOrder,
  type GooglePlayOrder,
  refundVerdict,
} from "./order_refund.ts";
import type {
  GooglePlayProductPurchase,
  GooglePlaySubscriptionPurchaseV2,
  SubscriptionRow,
} from "../_shared/types.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const USER = "11111111-1111-4111-8111-111111111111";
const OTHER = "22222222-2222-4222-8222-222222222222";
const PRODUCT = "com.mustafakaankocak.lifeos.pro.monthly";
const TOKEN = "purchase-token-abc.123";

/** A time inside the LIFE-182 protection window (2 min ago, real clock). */
const freshAt = () => new Date(Date.now() - 2 * 60_000).toISOString();

function purchase(
  over: Partial<GooglePlaySubscriptionPurchaseV2> = {},
): GooglePlaySubscriptionPurchaseV2 {
  return {
    subscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
    acknowledgementState: "ACKNOWLEDGEMENT_STATE_PENDING",
    externalAccountIdentifiers: { obfuscatedExternalAccountId: USER },
    lineItems: [{
      productId: PRODUCT,
      expiryTime: "2027-01-10T10:00:00Z",
      autoRenewingPlan: { autoRenewEnabled: true },
    }],
    ...over,
  };
}

/**
 * Mimics the subscriptions_reject_stale_notification trigger
 * (20260821120000_distrust_stored_clock.sql) for an UPSERT in the fake store:
 * a NULL incoming store_event_at takes the stored one (and the row IS
 * written); an incoming stamp older than the stored one leaves the row as it
 * was; otherwise the row is replaced. A stored stamp beyond the database
 * clock + 1 day (max_plausible) is treated as absent, as the trigger does.
 */
function triggerWrite(
  rows: Map<string, SubscriptionRow>,
  incoming: SubscriptionRow,
  dbNowMs: number = Date.now(),
): void {
  const key = incoming.original_transaction_id;
  const old = rows.get(key);
  if (!old) {
    rows.set(key, incoming);
    return;
  }
  const storedAt = old.store_event_at ?? null;
  const oldAt = storedAt && Date.parse(storedAt) > dbNowMs + 24 * 3600_000
    ? null
    : storedAt;
  const next = {
    ...incoming,
    store_event_at: incoming.store_event_at ?? oldAt,
  };
  if (
    oldAt && next.store_event_at &&
    Date.parse(next.store_event_at) < Date.parse(oldAt)
  ) return;
  rows.set(key, next);
}

function setup(opts: {
  purchase?: GooglePlaySubscriptionPurchaseV2;
  user?: { id: string; isAnonymous: boolean } | null;
  ackFails?: boolean;
  rows?: Map<string, SubscriptionRow>;
  dbFails?: boolean;
  fetchFails?: boolean;
  now?: Date;
  /** purchases.products.get answer; "fails" rejects. */
  product?: GooglePlayProductPurchase | "fails";
  /** Runs between the owner read and the write (a race). */
  beforeWrite?: (rows: Map<string, SubscriptionRow>) => void;
  bindFails?: boolean;
  /** Accounts that no longer exist; every other id lives. */
  gone?: string[] | "unclear";
  /** orders.get answer; "fails" rejects. */
  order?: GooglePlayOrder | "fails";
  /** L2-184: let Play test purchases in (as a closed test would). */
  allowSandbox?: boolean;
} = {}) {
  const asked: string[] = [];
  const binds: string[] = [];
  const reads: string[] = [];
  const rows = opts.rows ?? new Map<string, SubscriptionRow>();
  const acks: string[] = [];
  const handler = createGoogleVerifyHandler({
    ...(opts.allowSandbox
      ? { allowedEnvironments: ["Production", "Sandbox"] as const }
      : {}),
    fetchOrder: (orderId) => {
      reads.push(`order:${orderId}`);
      return opts.order === "fails"
        ? Promise.reject(new Error("google_order_read_failed: 403"))
        : Promise.resolve(
          opts.order ?? { purchaseToken: TOKEN, state: "PROCESSED" },
        );
    },
    accountGone: (id, witness) => {
      asked.push(`${id}:${witness}`);
      return opts.gone === "unclear"
        ? Promise.reject(new Error("account_lookup_failed"))
        : Promise.resolve((opts.gone ?? []).includes(id));
    },
    getUser: () =>
      Promise.resolve(
        opts.user === undefined ? { id: USER, isAnonymous: false } : opts.user,
      ),
    fetchPurchase: () => {
      reads.push("subscription");
      return opts.fetchFails
        ? Promise.reject(new DOMException("timed out", "TimeoutError"))
        : Promise.resolve(opts.purchase ?? purchase());
    },
    fetchProduct: (productId) => {
      reads.push(productId);
      return !opts.product || opts.product === "fails"
        ? Promise.reject(new Error("google_play_api_failed: 503"))
        : Promise.resolve(opts.product);
    },
    // Mirrors store_subscription_bind_owner: one conditional update.
    bindOwner: (token, userId) => {
      binds.push(token);
      if (opts.bindFails) return Promise.reject(new Error("db down"));
      const cur = rows.get(token);
      if (!cur || (cur.user_id && cur.user_id !== userId)) {
        return Promise.resolve("owner_conflict" as const);
      }
      rows.set(token, { ...cur, user_id: userId });
      return Promise.resolve("bound" as const);
    },
    findOwner: (token) => {
      const r = rows.get(token);
      return Promise.resolve(r ?? null);
    },
    upsertSubscription: (row) => {
      if (opts.dbFails) return Promise.resolve({ error: { message: "db" } });
      opts.beforeWrite?.(rows);
      // First owner wins, as in store_subscription_write.
      const owner = rows.get(row.original_transaction_id)?.user_id;
      if (owner && row.user_id && owner !== row.user_id) {
        return Promise.resolve({
          error: { message: "owner_conflict", kind: "owner_conflict" },
        });
      }
      triggerWrite(rows, row, (opts.now ?? new Date()).getTime());
      return Promise.resolve({ error: null });
    },
    now: opts.now ? () => opts.now! : undefined,
    acknowledge: (productId, token) => {
      if (opts.ackFails) return Promise.reject(new Error("boom"));
      acks.push(`${productId}:${token}`);
      return Promise.resolve();
    },
  });
  return { handler, rows, acks, binds, reads, asked };
}

const call = (
  handler: (r: Request) => Promise<Response>,
  headers: Record<string, string> = { authorization: "Bearer user.jwt.value" },
  body: unknown = { purchaseToken: TOKEN, productId: PRODUCT },
) =>
  handler(
    new Request("https://x.test/google-rtdn/verify", {
      method: "POST",
      headers,
      body: JSON.stringify(body),
    }),
  );

Deno.test("verify: no JWT is 401", async () => {
  const s = setup();
  assert((await call(s.handler, {})).status === 401);
  assert(s.rows.size === 0 && s.acks.length === 0);
});

Deno.test("verify: anonymous user is 401", async () => {
  const s = setup({ user: { id: USER, isAnonymous: true } });
  assert((await call(s.handler)).status === 401);
  assert(s.rows.size === 0);
});

Deno.test("verify: a Pub/Sub push body is never accepted", async () => {
  const s = setup();
  const res = await call(s.handler, { authorization: "Bearer a.b.c" }, {
    message: { data: "e30=" },
  });
  assert(res.status === 400 && s.rows.size === 0);
});

Deno.test("verify: another account's purchase is 403, no write, no acknowledge", async () => {
  const s = setup({
    purchase: purchase({
      externalAccountIdentifiers: { obfuscatedExternalAccountId: OTHER },
    }),
  });
  const res = await call(s.handler);
  assert(res.status === 403);
  assert((await res.json()).error === "account_id_mismatch");
  assert(s.rows.size === 0 && s.acks.length === 0);
});

Deno.test("verify: purchase with no account id is 403", async () => {
  const s = setup({ purchase: purchase({ externalAccountIdentifiers: {} }) });
  assert((await call(s.handler)).status === 403 && s.rows.size === 0);
});

// YENI-68: same owner read as the RTDN webhook (googlePurchaseOwner).
Deno.test("YENI-68 verify: externalAccountId alone is account_id_missing", async () => {
  const s = setup({
    purchase: purchase({
      externalAccountIdentifiers: { externalAccountId: USER },
    }),
  });
  const res = await call(s.handler);
  assert(res.status === 403 && s.rows.size === 0);
  assert((await res.json()).error === "account_id_missing");
});

Deno.test("YENI-68 verify: upper-case own id is accepted and written lower-case", async () => {
  const s = setup({
    purchase: purchase({
      externalAccountIdentifiers: {
        obfuscatedExternalAccountId: USER.toUpperCase(),
      },
    }),
  });
  const res = await call(s.handler);
  assert(res.status === 200, `status ${res.status}`);
  assert(s.rows.get(TOKEN)?.user_id === USER);
});

Deno.test("verify: product not in the catalogue is 400; product not on the purchase is 400", async () => {
  const s = setup();
  assert(
    (await call(s.handler, undefined, {
      purchaseToken: TOKEN,
      productId: "evil.product",
    })).status === 400,
  );
  const s2 = setup({
    purchase: purchase({
      lineItems: [{ productId: "com.mustafakaankocak.lifeos.plus.monthly" }],
    }),
  });
  assert((await call(s2.handler)).status === 400 && s2.rows.size === 0);
});

Deno.test("verify: valid purchase is written to the signed-in account and acknowledged", async () => {
  const s = setup();
  const res = await call(s.handler);
  assert(res.status === 200);
  const body = await res.json();
  assert(body.ok && body.acknowledged === true && body.tier === "pro");
  assert(s.rows.get(TOKEN)?.user_id === USER);
  assert(s.acks.length === 1 && s.acks[0] === `${PRODUCT}:${TOKEN}`);
});

Deno.test("verify: already acknowledged purchase is not acknowledged again", async () => {
  const s = setup({
    purchase: purchase({
      acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
    }),
  });
  const res = await call(s.handler);
  assert(res.status === 200 && (await res.json()).acknowledged === false);
  assert(s.acks.length === 0 && s.rows.size === 1);
});

Deno.test("verify: acknowledge failure has its own code and the entitlement stays written", async () => {
  const s = setup({ ackFails: true });
  const res = await call(s.handler);
  assert(res.status === 502);
  const body = await res.json();
  assert(body.error === "acknowledge_failed" && body.entitlement_written);
  assert(s.rows.get(TOKEN)?.status === "active");
});

Deno.test("verify: pending purchase grants nothing and is not acknowledged", async () => {
  const s = setup({
    purchase: purchase({ subscriptionState: "SUBSCRIPTION_STATE_PENDING" }),
  });
  assert((await call(s.handler)).status === 409);
  assert(s.rows.size === 0 && s.acks.length === 0);
});

Deno.test("verify: a row already owned by another account is 403 owner_conflict, no write, no acknowledge", async () => {
  const rows = new Map<string, SubscriptionRow>();
  rows.set(TOKEN, {
    user_id: OTHER,
    store: "google",
    product_id: PRODUCT,
    tier: "pro",
    period: "monthly",
    status: "active",
    original_transaction_id: TOKEN,
  });
  const s = setup({ rows });
  const res = await call(s.handler);
  assert(res.status === 403 && (await res.json()).error === "owner_conflict");
  assert(rows.get(TOKEN)?.user_id === OTHER && s.acks.length === 0);
});

Deno.test("verify: a failed database write means no acknowledge", async () => {
  const s = setup({ dbFails: true });
  const res = await call(s.handler);
  assert(res.status === 500 && (await res.json()).error === "db_write_failed");
  assert(s.acks.length === 0 && s.rows.size === 0);
});

Deno.test("verify: a store API timeout is 502 store_api_failed and writes nothing", async () => {
  const s = setup({ fetchFails: true });
  const res = await call(s.handler);
  assert(res.status === 502 && (await res.json()).error === "store_api_failed");
  assert(s.rows.size === 0 && s.acks.length === 0);
});

Deno.test("verify: acknowledge only for an entitled purchase (expired / on hold / lapsed cancelled are not)", async () => {
  for (
    const state of [
      "SUBSCRIPTION_STATE_EXPIRED",
      "SUBSCRIPTION_STATE_ON_HOLD",
      "SUBSCRIPTION_STATE_PAUSED",
    ] as const
  ) {
    const s = setup({ purchase: purchase({ subscriptionState: state }) });
    const res = await call(s.handler);
    assert(res.status === 200 && (await res.json()).acknowledged === false);
    assert(s.acks.length === 0 && s.rows.size === 1, state);
  }
  const lapsed = setup({
    purchase: purchase({
      subscriptionState: "SUBSCRIPTION_STATE_CANCELED",
      lineItems: [{ productId: PRODUCT, expiryTime: "2020-01-01T00:00:00Z" }],
    }),
  });
  assert(
    (await call(lapsed.handler)).status === 200 && lapsed.acks.length === 0,
  );
  const running = setup({
    purchase: purchase({
      subscriptionState: "SUBSCRIPTION_STATE_CANCELED",
      lineItems: [{ productId: PRODUCT, expiryTime: "2999-01-01T00:00:00Z" }],
    }),
  });
  assert(
    (await call(running.handler)).status === 200 && running.acks.length === 1,
  );
  const grace = setup({
    purchase: purchase({
      subscriptionState: "SUBSCRIPTION_STATE_IN_GRACE_PERIOD",
    }),
  });
  assert((await call(grace.handler)).status === 200 && grace.acks.length === 1);
});

Deno.test("verify: store_event_at is taken before the store call", async () => {
  let clock = 0;
  const times = ["2026-12-10T10:00:00.000Z", "2026-12-10T10:00:05.000Z"];
  const rows = new Map<string, SubscriptionRow>();
  const handler = createGoogleVerifyHandler({
    fetchOrder: () => Promise.reject(new Error("not this path")),
    accountGone: () => Promise.reject(new Error("not this path")),
    getUser: () => Promise.resolve({ id: USER, isAnonymous: false }),
    fetchPurchase: () => {
      clock = 1; // time passes while the store answers
      return Promise.resolve(purchase());
    },
    findOwner: () => Promise.resolve(null),
    upsertSubscription: (row) => {
      rows.set(row.original_transaction_id, row);
      return Promise.resolve({ error: null });
    },
    fetchProduct: () => Promise.reject(new Error("not this path")),
    bindOwner: () => Promise.reject(new Error("not this path")),
    acknowledge: () => Promise.resolve(),
    now: () => new Date(times[clock]),
  });
  assert((await call(handler)).status === 200);
  // before the store call, minus the 60 s clock margin; never null
  assert(
    rows.get(TOKEN)?.store_event_at ===
      new Date(Date.parse(times[0]) - GOOGLE_CLOCK_MARGIN_MS).toISOString(),
  );
  assert(GOOGLE_CLOCK_MARGIN_MS === 60_000);
});

Deno.test("verify: a cancellation written by a store notification is not overwritten by an active snapshot", async () => {
  const rows = new Map<string, SubscriptionRow>();
  rows.set(TOKEN, {
    user_id: USER,
    store: "google",
    product_id: PRODUCT,
    tier: "pro",
    period: "monthly",
    status: "cancelled",
    original_transaction_id: TOKEN,
    last_notification_type: "SUBSCRIPTION_CANCELED",
    expires_at: "2027-01-10T10:00:00Z",
    last_notification_at: freshAt(),
  });
  const s = setup({ rows });
  const res = await call(s.handler);
  assert(res.status === 200);
  const body = await res.json();
  assert(body.status === "cancelled" && body.already_bound === true);
  assert(body.subscription_status === "cancelled");
  assert(rows.get(TOKEN)?.status === "cancelled", "row untouched");
  // the acknowledge rule still runs on the live snapshot (active + pending)
  assert(s.acks.length === 1 && body.acknowledged === true);
});

Deno.test("verify: a bound row read without a status still answers a SubscriptionStatus (never null)", async () => {
  const rows = new Map<string, SubscriptionRow>();
  rows.set(TOKEN, {
    user_id: USER,
    store: "google",
    product_id: PRODUCT,
    tier: "pro",
    period: "monthly",
    original_transaction_id: TOKEN,
    last_notification_type: "SUBSCRIPTION_RENEWED",
    store_event_at: freshAt(),
  } as SubscriptionRow);
  const s = setup({ rows });
  const res = await call(s.handler);
  assert(res.status === 200);
  const body = await res.json();
  assert(body.already_bound === true);
  assert(body.status === "active", `status: ${body.status}`);
  assert(body.subscription_status === "active");
});

Deno.test("verify: a bound answer carries every field of the stored row, not the snapshot's", async () => {
  const rows = new Map<string, SubscriptionRow>();
  rows.set(TOKEN, {
    user_id: USER,
    store: "google",
    product_id: "com.mustafakaankocak.lifeos.plus.yearly",
    tier: "plus",
    period: "yearly",
    status: "in_grace_period",
    original_transaction_id: TOKEN,
    last_notification_type: "SUBSCRIPTION_IN_GRACE_PERIOD",
    expires_at: "2027-12-10T10:00:00.000Z",
    store_event_at: freshAt(),
  });
  const s = setup({ rows });
  const body = await (await call(s.handler)).json();
  assert(body.already_bound === true);
  assert(body.status === "in_grace_period", `status: ${body.status}`);
  assert(body.tier === "plus" && body.period === "yearly");
  assert(body.product_id === "com.mustafakaankocak.lifeos.plus.yearly");
  assert(body.expires_at === "2027-12-10T10:00:00.000Z");
  assert(rows.get(TOKEN)?.status === "in_grace_period", "row untouched");
  assert(rows.get(TOKEN)?.last_notification_type !== "CLIENT_VERIFY");

  // A stored row without an expiry (lifetime) answers null, never the
  // snapshot's date.
  rows.set(TOKEN, {
    ...rows.get(TOKEN)!,
    product_id: "com.mustafakaankocak.lifeos.pro.lifetime",
    tier: "pro",
    period: "lifetime",
    status: "active",
    expires_at: null,
  });
  const body2 = await (await call(s.handler)).json();
  assert(body2.already_bound === true && body2.period === "lifetime");
  assert(body2.expires_at === null, `lifetime expires: ${body2.expires_at}`);
});

Deno.test("ordering (trigger mimic): a cancellation with a newer event time written after /verify stays cancelled", async () => {
  const now = new Date("2026-12-10T10:00:00.000Z");
  const s = setup({ now });
  assert((await call(s.handler)).status === 200);
  assert(s.rows.get(TOKEN)?.status === "active");
  // the webhook's row: a cancellation stamped after the verification
  const cancel = {
    ...s.rows.get(TOKEN)!,
    status: "cancelled" as const,
    last_notification_type: "SUBSCRIPTION_CANCELED",
    store_event_at: "2026-12-10T10:00:30.000Z",
  };
  triggerWrite(s.rows, cancel);
  assert(s.rows.get(TOKEN)?.status === "cancelled");
  // and an OLDER webhook row can no longer undo it
  triggerWrite(s.rows, {
    ...cancel,
    status: "active",
    store_event_at: "2026-12-10T09:00:00.000Z",
  });
  assert(s.rows.get(TOKEN)?.status === "cancelled");
});

Deno.test("ordering (trigger mimic): a verification stamped older than the stored one (60 s margin) is discarded", async () => {
  const now = new Date("2026-12-10T10:00:00.000Z");
  const rows = new Map<string, SubscriptionRow>();
  rows.set(TOKEN, {
    user_id: USER,
    store: "google",
    product_id: PRODUCT,
    tier: "pro",
    period: "monthly",
    status: "expired",
    original_transaction_id: TOKEN,
    // an earlier /verify row (so /verify may rewrite it) with a stamp newer
    // than now - 60 s
    last_notification_type: "CLIENT_VERIFY",
    store_event_at: "2026-12-10T09:59:30.000Z",
  });
  const s = setup({ rows, now });
  assert((await call(s.handler)).status === 200);
  assert(rows.get(TOKEN)?.status === "expired", "stale verify write dropped");
  assert(rows.get(TOKEN)?.store_event_at === "2026-12-10T09:59:30.000Z");
});

Deno.test("ordering (trigger mimic): a NULL stamp takes the stored one and is written", () => {
  const rows = new Map<string, SubscriptionRow>();
  const base = {
    user_id: USER,
    store: "google" as const,
    product_id: PRODUCT,
    tier: "pro" as const,
    period: "monthly" as const,
    original_transaction_id: TOKEN,
  };
  triggerWrite(rows, {
    ...base,
    status: "active",
    store_event_at: "2026-12-10T10:00:00.000Z",
  });
  triggerWrite(rows, { ...base, status: "expired", store_event_at: null });
  assert(rows.get(TOKEN)?.status === "expired");
  assert(rows.get(TOKEN)?.store_event_at === "2026-12-10T10:00:00.000Z");
});

Deno.test("verify: a row written by an earlier /verify is refreshed, not treated as bound", async () => {
  const s = setup();
  assert((await call(s.handler)).status === 200);
  const res = await call(s.handler);
  assert((await res.json()).status === "active");
});

Deno.test("restore: the same user verifying the same purchase again is idempotent (no webhook needed)", async () => {
  const s = setup();
  assert((await call(s.handler)).status === 200);
  const first = s.rows.get(TOKEN);
  assert(first?.user_id === USER && first.status === "active");
  assert((await call(s.handler)).status === 200);
  assert(s.rows.size === 1 && s.rows.get(TOKEN)?.user_id === USER);
});

Deno.test("acknowledge client: POSTs the :acknowledge URL and fails on non-2xx", async () => {
  const seen: Array<[string, string | undefined]> = [];
  let signals = 0;
  const fake = ((u: string, init?: RequestInit) => {
    if (init?.signal instanceof AbortSignal) signals++;
    seen.push([u, init?.method]);
    return Promise.resolve(new Response("{}", { status: 200 }));
  }) as unknown as typeof fetch;
  await acknowledgeSubscription("tok", "com.x", PRODUCT, TOKEN, fake);
  assert(signals === 1, "the call carries a timeout signal");
  assert(seen[0][1] === "POST" && seen[0][0].endsWith(`${TOKEN}:acknowledge`));
  assert(seen[0][0].includes(`/purchases/subscriptions/${PRODUCT}/tokens/`));
  const bad = (() =>
    Promise.resolve(
      new Response("{}", { status: 403 }),
    )) as unknown as typeof fetch;
  let threw = false;
  try {
    await acknowledgeSubscription("tok", "com.x", PRODUCT, TOKEN, bad);
  } catch {
    threw = true;
  }
  assert(threw);
});

// ─── LIFE-182 option C (founder 2026-12-16, N = 10 min) ─────────────────────

const C_NOW = new Date("2026-12-16T12:00:00.000Z");
const ago = (ms: number) => new Date(C_NOW.getTime() - ms).toISOString();

function rtdnRow(over: Partial<SubscriptionRow>): Map<string, SubscriptionRow> {
  const rows = new Map<string, SubscriptionRow>();
  rows.set(TOKEN, {
    user_id: USER,
    store: "google",
    product_id: PRODUCT,
    tier: "pro",
    period: "monthly",
    status: "active",
    original_transaction_id: TOKEN,
    last_notification_type: "SUBSCRIPTION_RENEWED",
    expires_at: "2027-01-10T10:00:00Z",
    ...over,
  });
  return rows;
}

const expiredPurchase = () =>
  purchase({
    subscriptionState: "SUBSCRIPTION_STATE_EXPIRED",
    acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
  });

Deno.test("LIFE-182 C: restore repairs an old RTDN row; store says expired -> access closed", async () => {
  const rows = rtdnRow({
    store_event_at: ago(30 * 60_000),
    last_notification_at: ago(30 * 60_000),
  });
  const s = setup({ rows, now: C_NOW, purchase: expiredPurchase() });
  const res = await call(s.handler);
  assert(res.status === 200, `status ${res.status}`);
  const body = await res.json();
  assert(body.already_bound !== true, "old row must not be treated as bound");
  assert(body.status === "expired", `answer ${body.status}`);
  const r = rows.get(TOKEN)!;
  assert(r.status === "expired", `row ${r.status}`);
  assert(r.last_notification_type === "CLIENT_VERIFY", "rewritten by verify");
  assert(r.user_id === USER, "owner kept");
  assert(s.acks.length === 0, "an expired purchase is never acknowledged");
});

Deno.test("LIFE-182 C: restore repairs an old RTDN row in the other direction (missed renewal -> active)", async () => {
  const rows = rtdnRow({
    status: "expired",
    last_notification_type: "SUBSCRIPTION_EXPIRED",
    store_event_at: ago(2 * 24 * 3600_000),
    last_notification_at: ago(2 * 24 * 3600_000),
  });
  const s = setup({ rows, now: C_NOW });
  const body = await (await call(s.handler)).json();
  assert(body.status === "active" && body.already_bound !== true);
  assert(rows.get(TOKEN)?.status === "active", "row repaired");
});

Deno.test("LIFE-182 C: a fresh RTDN row (event < 10 min) is never overwritten, even when the store says expired", async () => {
  const rows = rtdnRow({
    store_event_at: ago(RESTORE_REPAIR_AFTER_MS - 1000),
    last_notification_at: ago(RESTORE_REPAIR_AFTER_MS - 1000),
  });
  const s = setup({ rows, now: C_NOW, purchase: expiredPurchase() });
  const body = await (await call(s.handler)).json();
  assert(body.already_bound === true, "fresh row is bound");
  assert(body.status === "active", `answer ${body.status}`);
  assert(rows.get(TOKEN)?.status === "active", "row untouched");
  assert(rows.get(TOKEN)?.last_notification_type === "SUBSCRIPTION_RENEWED");
});

Deno.test("LIFE-182 C: a newly ARRIVED notification with an old event time is protected (arrival counts)", async () => {
  const rows = rtdnRow({
    store_event_at: ago(60 * 60_000),
    last_notification_at: ago(60_000),
  });
  const s = setup({ rows, now: C_NOW, purchase: expiredPurchase() });
  const body = await (await call(s.handler)).json();
  assert(body.already_bound === true, "recent arrival is bound");
  assert(rows.get(TOKEN)?.status === "active", "row untouched");
});

Deno.test("LIFE-182 C: window edge is exactly 10 minutes; unreadable/missing times are repairable", () => {
  const nowMs = C_NOW.getTime();
  assert(RESTORE_REPAIR_AFTER_MS === 10 * 60_000, "N = 10 min");
  assert(
    isFresh(
      { user_id: USER, store_event_at: ago(RESTORE_REPAIR_AFTER_MS - 1) },
      nowMs,
    ),
    "just inside is fresh",
  );
  assert(
    !isFresh(
      { user_id: USER, store_event_at: ago(RESTORE_REPAIR_AFTER_MS) },
      nowMs,
    ),
    "exactly N old is repairable",
  );
  assert(
    isFresh({ user_id: USER, store_event_at: ago(-5 * 60_000) }, nowMs),
    "a future stamp (clock skew) is fresh",
  );
  // #585 P3: a stamp far in the future must not keep a row "fresh" for good.
  // Same bound as the database trigger's max_plausible (now + 1 day): inside
  // it the trigger would drop a repair silently, so the row stays fresh.
  assert(
    RESTORE_FUTURE_SKEW_MS === 24 * 60 * 60_000,
    "future skew bound = the DB's 1 day",
  );
  assert(
    isFresh(
      { user_id: USER, store_event_at: ago(-3 * 60 * 60_000) },
      nowMs,
    ),
    "3 h ahead: the trigger still trusts it, so not repaired here",
  );
  assert(
    isFresh(
      { user_id: USER, store_event_at: ago(-RESTORE_FUTURE_SKEW_MS) },
      nowMs,
    ),
    "exactly 1 day ahead is still trusted (fresh)",
  );
  assert(
    !isFresh(
      { user_id: USER, store_event_at: ago(-RESTORE_FUTURE_SKEW_MS - 1) },
      nowMs,
    ),
    "more than 1 day ahead is not trusted: repairable",
  );
  assert(
    !isFresh(
      {
        user_id: USER,
        store_event_at: ago(-30 * 60 * 60_000),
        last_notification_at: ago(-26 * 60 * 60_000),
      },
      nowMs,
    ),
    "both stamps implausibly ahead: repairable",
  );
  assert(
    isFresh(
      {
        user_id: USER,
        store_event_at: ago(-30 * 60 * 60_000),
        last_notification_at: ago(60_000),
      },
      nowMs,
    ),
    "an implausible event stamp does not hide a fresh arrival",
  );
  assert(!isFresh({ user_id: USER }, nowMs), "no times: repairable");
  assert(
    !isFresh({
      user_id: USER,
      store_event_at: "garbage",
      last_notification_at: null,
    }, nowMs),
    "unparseable: repairable",
  );
});

Deno.test("LIFE-182 C: a repair never beats a newer stored event time (trigger still orders it)", async () => {
  // Arrival is old but the stored event time is AHEAD of our stamp (now - 60 s);
  // isFresh protects it already, and the trigger would drop the write anyway.
  const rows = rtdnRow({
    store_event_at: ago(30_000),
    last_notification_at: ago(30 * 60_000),
  });
  const s = setup({ rows, now: C_NOW, purchase: expiredPurchase() });
  await call(s.handler);
  assert(rows.get(TOKEN)?.status === "active", "newer stored info kept");
});

Deno.test("#585 P3: a stamp up to 1 day ahead answers bound (the trigger would drop a repair); beyond 1 day the row is repaired", async () => {
  // 3 h ahead: the DB trigger still trusts it, so a repair would be dropped
  // silently; the route must say so (already_bound, stored status), not
  // answer the store's status as if written.
  const near = rtdnRow({
    store_event_at: ago(-3 * 3600_000),
    last_notification_at: ago(30 * 60_000),
  });
  const s1 = setup({ rows: near, now: C_NOW, purchase: expiredPurchase() });
  const b1 = await (await call(s1.handler)).json();
  assert(b1.already_bound === true, "within the DB bound: bound");
  assert(b1.status === "active", `answer is the stored status: ${b1.status}`);
  assert(near.get(TOKEN)?.status === "active", "row untouched");

  // 2 days ahead: the trigger ignores the stored stamp, the repair lands and
  // the answer matches what was written.
  const far = rtdnRow({
    store_event_at: ago(-2 * 24 * 3600_000),
    last_notification_at: ago(30 * 60_000),
  });
  const s2 = setup({ rows: far, now: C_NOW, purchase: expiredPurchase() });
  const b2 = await (await call(s2.handler)).json();
  assert(b2.already_bound !== true, "beyond the DB bound: repaired");
  assert(b2.status === "expired", `answer ${b2.status}`);
  assert(far.get(TOKEN)?.status === "expired", "row repaired");
  assert(far.get(TOKEN)?.last_notification_type === "CLIENT_VERIFY");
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
      new Request("https://x.test/google-rtdn/verify", {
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

// ─── L2-181: purchases without an account id, and the lifetime product ───────

const LIFETIME = "com.mustafakaankocak.lifeos.pro.lifetime";
const BIND = { purchaseToken: TOKEN, productId: PRODUCT, bindUnlinked: true };
const BIND_LIFETIME = { ...BIND, productId: LIFETIME };
const unlinkedPurchase = (
  over: Partial<GooglePlaySubscriptionPurchaseV2> = {},
) => purchase({ externalAccountIdentifiers: undefined, ...over });
const verify = async (
  s: ReturnType<typeof setup>,
  body: unknown,
): Promise<[number, Record<string, unknown>]> => {
  const res = await call(s.handler, undefined, body);
  return [res.status, await res.json()];
};
const stored = (over: Partial<SubscriptionRow> = {}): SubscriptionRow => ({
  user_id: null,
  store: "google",
  product_id: PRODUCT,
  tier: "pro",
  period: "monthly",
  status: "active",
  original_transaction_id: TOKEN,
  store_event_at: "2026-12-01T00:00:00Z",
  last_notification_at: "2026-12-01T00:00:00Z",
  last_notification_type: "SUBSCRIPTION_RENEWED",
  expires_at: "2027-01-10T10:00:00Z",
  ...over,
});

Deno.test("L2-181 verify: an unlinked purchase binds to the first account, the second gets nothing", async () => {
  const rows = new Map<string, SubscriptionRow>();
  const first = setup({ rows, purchase: unlinkedPurchase() });
  const [status] = await verify(first, BIND);
  assert(status === 200, `status ${status}`);
  assert(rows.get(TOKEN)?.user_id === USER, "bound");
  assert(first.binds.length === 1, "owner proven by the bind");

  const before = JSON.stringify(rows.get(TOKEN));
  const second = setup({
    rows,
    purchase: unlinkedPurchase(),
    user: { id: OTHER, isAnonymous: false },
  });
  const [refused, body] = await verify(second, BIND);
  assert(refused === 403 && body.error === "owner_conflict");
  assert(JSON.stringify(rows.get(TOKEN)) === before, "row untouched");
  assert(second.acks.length === 0);

  // The same account again (a new phone) stays fine.
  const again = setup({ rows, purchase: unlinkedPurchase() });
  assert((await verify(again, BIND))[0] === 200);
  assert(rows.get(TOKEN)?.user_id === USER);
});

Deno.test("L2-181 verify: without an explicit restore an unlinked purchase stays account_id_missing", async () => {
  for (const flag of [undefined, false, "true", 1]) {
    const s = setup({ purchase: unlinkedPurchase() });
    const [status, body] = await verify(s, { ...BIND, bindUnlinked: flag });
    assert(status === 403 && body.error === "account_id_missing", `${flag}`);
    assert(s.rows.size === 0 && s.binds.length === 0);
  }
});

Deno.test("L2-181 verify: an id that names something is never overruled by bindUnlinked", async () => {
  for (
    const [ids, error] of [
      [{ obfuscatedExternalAccountId: OTHER }, "account_id_mismatch"],
      [{ obfuscatedExternalAccountId: "not-a-uuid" }, "account_id_missing"],
      [{ externalAccountId: USER }, "account_id_missing"],
    ] as const
  ) {
    const s = setup({
      purchase: purchase({ externalAccountIdentifiers: ids }),
    });
    const [status, body] = await verify(s, BIND);
    assert(status === 403 && body.error === error, `${body.error}`);
    assert(s.rows.size === 0 && s.binds.length === 0);
  }
});

Deno.test("L2-181 verify: a race with a newer unowned notification row still ends bound", async () => {
  const newer = new Date(Date.now() + 60_000).toISOString();
  const s = setup({
    purchase: unlinkedPurchase(),
    beforeWrite: (rows) => {
      rows.set(TOKEN, stored({ store_event_at: newer }));
    },
  });
  assert((await verify(s, BIND))[0] === 200);
  const row = s.rows.get(TOKEN)!;
  assert(row.user_id === USER, "owner bound although the write was dropped");
  assert(row.store_event_at === newer, "the newer row stays");
});

Deno.test("L2-181 verify: another account that binds between read and write wins", async () => {
  const s = setup({
    purchase: unlinkedPurchase(),
    beforeWrite: (rows) => {
      rows.set(TOKEN, stored({ user_id: OTHER }));
    },
  });
  const [status, body] = await verify(s, BIND);
  assert(status === 403 && body.error === "owner_conflict");
  assert(s.rows.get(TOKEN)?.user_id === OTHER && s.acks.length === 0);
});

Deno.test("L2-181 verify: a failed bind is 500 and is not acknowledged", async () => {
  const s = setup({ purchase: unlinkedPurchase(), bindFails: true });
  const [status, body] = await verify(s, BIND);
  assert(status === 500 && body.error === "db_write_failed");
  assert(s.acks.length === 0);
});

Deno.test("L2-181 verify: a new token that names another account's old one is refused", async () => {
  const rows = new Map([[
    "old-token",
    stored({ original_transaction_id: "old-token", user_id: OTHER }),
  ]]);
  const s = setup({
    rows,
    purchase: unlinkedPurchase({ linkedPurchaseToken: "old-token" }),
  });
  const [status, body] = await verify(s, BIND);
  assert(status === 403 && body.error === "owner_conflict");
  assert(!rows.has(TOKEN), "nothing written");
});

Deno.test("L2-181 verify: a lifetime purchase is read as a product and has no expiry", async () => {
  const s = setup({
    product: { purchaseState: 0, acknowledgementState: 0, orderId: "o-1" },
  });
  const [status, body] = await verify(s, BIND_LIFETIME);
  assert(status === 200, `status ${status}`);
  assert(s.reads.join() === `${LIFETIME},order:o-1`, `reads ${s.reads}`);
  assert(body.status === "active" && body.expires_at === null);
  const row = s.rows.get(TOKEN)!;
  assert(row.user_id === USER && row.tier === "pro");
  assert(row.period === "lifetime" && row.auto_renew === false);
  assert(s.acks.join() === `${LIFETIME}:${TOKEN}`);
});

Deno.test("L2-181 verify: a refunded lifetime purchase never grants, whatever Play still says", async () => {
  const canceled = setup({ product: { purchaseState: 1 } });
  const [, body] = await verify(canceled, BIND_LIFETIME);
  assert(body.status === "refunded", `${body.status}`);
  assert(canceled.rows.get(TOKEN)?.status === "refunded");
  assert(canceled.acks.length === 0);

  for (const user_id of [null, USER]) {
    const rows = new Map([[
      TOKEN,
      stored({ user_id, product_id: LIFETIME, status: "refunded" }),
    ]]);
    const s = setup({ rows, product: { purchaseState: 0 } });
    const [status, again] = await verify(s, BIND_LIFETIME);
    assert(status === 200 && again.status === "refunded", `${again.status}`);
    assert(rows.get(TOKEN)?.status === "refunded", "refund stays");
  }
});

Deno.test("L2-181 verify: pending or unreadable lifetime answers write nothing", async () => {
  for (
    const [product, status] of [
      [{ purchaseState: 2 }, 409],
      [{}, 409],
      ["fails", 502],
    ] as const
  ) {
    const s = setup({ product });
    assert((await verify(s, BIND_LIFETIME))[0] === status);
    assert(s.rows.size === 0 && s.binds.length === 0 && s.acks.length === 0);
  }
});

Deno.test("L2-181 acknowledge: the lifetime product uses purchases/products", async () => {
  const urls: string[] = [];
  const fetchFn = ((url: string) => {
    urls.push(url);
    return Promise.resolve(new Response("{}"));
  }) as unknown as typeof fetch;
  await acknowledgeSubscription("t", "app", LIFETIME, "tok", fetchFn);
  assert(urls[0].includes(`/purchases/products/${LIFETIME}/tokens/tok`));
});

Deno.test("L2-181 verify: a token of another one-time product is refused", async () => {
  const s = setup({
    product: { purchaseState: 0, productId: "other.product" },
  });
  const [status, body] = await verify(s, BIND_LIFETIME);
  assert(status === 400 && body.error === "product_mismatch", `${body.error}`);
  assert(s.rows.size === 0 && s.acks.length === 0);
});

Deno.test("L2-181 verify: a row of another account is refused before any write", async () => {
  let writes = 0;
  const s = setup({
    rows: new Map([[TOKEN, stored({ user_id: OTHER })]]),
    purchase: purchase(),
    beforeWrite: () => {
      writes++;
    },
  });
  const [status, body] = await verify(s, BIND);
  assert(status === 403 && body.error === "owner_conflict", `${body.error}`);
  assert(writes === 0, "no write was tried");
});

Deno.test("L2-181 verify: an unowned stored row is bound when Play names this account", async () => {
  const newer = new Date(Date.now() + 60_000).toISOString();
  const s = setup({
    rows: new Map([[TOKEN, stored({ user_id: null, store_event_at: newer })]]),
    purchase: purchase(),
  });
  assert((await verify(s, { ...BIND, bindUnlinked: undefined }))[0] === 200);
  assert(s.rows.get(TOKEN)?.user_id === USER && s.binds.length === 1);
});

// ─── L2-181: the account a purchase names was deleted ────────────────────────

const GONE = "33333333-3333-4333-8333-333333333333";
const NEXT = "44444444-4444-4444-8444-444444444444";
const goneIds = {
  externalAccountIdentifiers: { obfuscatedExternalAccountId: GONE },
};
const paidLifetime = {
  purchaseState: 0,
  orderId: "o-1",
  obfuscatedExternalAccountId: GONE,
};

Deno.test("L2-181 deleted: a purchase of a deleted account is bound once, without its id", async () => {
  const rows = new Map<string, SubscriptionRow>();
  const s = setup({ rows, purchase: purchase(goneIds), gone: [GONE] });
  const [status, body] = await verify(s, BIND);
  assert(status === 200 && body.status === "active", `status ${status}`);
  assert(rows.get(TOKEN)?.user_id === USER, "bound");
  assert(s.asked.join() === `${GONE}:${USER}`, `asked ${s.asked}`);
  assert(s.binds.length === 1, "the bind says who owns it");
  assert(s.acks.length === 1, "acknowledged");
  assert(!JSON.stringify([...rows]).includes(GONE), "deleted id not kept");

  // A second new account comes later; the first new one keeps it.
  const second = setup({
    rows,
    purchase: purchase(goneIds),
    gone: [GONE],
    user: { id: NEXT, isAnonymous: false },
  });
  const [refused, why] = await verify(second, BIND);
  assert(refused === 403 && why.error === "owner_conflict", `${why.error}`);
  assert(rows.get(TOKEN)?.user_id === USER);
  // The new owner on a new phone.
  const again = setup({ rows, purchase: purchase(goneIds), gone: [GONE] });
  assert((await verify(again, BIND))[0] === 200);
});

Deno.test("L2-181 deleted: a living account, or one being deleted, keeps its purchase", async () => {
  // While a deletion runs the account still exists, its rows may be gone.
  const s = setup({ purchase: purchase(goneIds), gone: [] });
  const [status, body] = await verify(s, BIND);
  assert(status === 403 && body.error === "account_id_mismatch");
  assert(s.rows.size === 0 && s.binds.length === 0 && s.acks.length === 0);
});

Deno.test("L2-181 deleted: without a restore the question is not even asked", async () => {
  for (const flag of [undefined, false, "true"]) {
    const s = setup({ purchase: purchase(goneIds), gone: [GONE] });
    const [status, body] = await verify(s, { ...BIND, bindUnlinked: flag });
    assert(status === 403 && body.error === "account_id_mismatch");
    assert(s.asked.length === 0 && s.rows.size === 0);
  }
});

Deno.test("L2-181 deleted: no clear answer binds nothing", async () => {
  const s = setup({ purchase: purchase(goneIds), gone: "unclear" });
  const [status, body] = await verify(s, BIND);
  assert(status === 500 && body.error === "account_lookup_failed");
  assert(s.rows.size === 0 && s.binds.length === 0 && s.acks.length === 0);
});

Deno.test("L2-181 deleted: two new accounts at once, one gets it", async () => {
  const s = setup({
    purchase: purchase(goneIds),
    gone: [GONE],
    beforeWrite: (rows) => {
      rows.set(TOKEN, stored({ user_id: NEXT }));
    },
  });
  const [status, body] = await verify(s, BIND);
  assert(status === 403 && body.error === "owner_conflict");
  assert(s.rows.get(TOKEN)?.user_id === NEXT && s.acks.length === 0);
});

Deno.test("L2-181 deleted: a token that replaced a living account's token is refused", async () => {
  const rows = new Map([[
    "old-token",
    stored({ original_transaction_id: "old-token", user_id: OTHER }),
  ]]);
  const s = setup({
    rows,
    purchase: purchase({ ...goneIds, linkedPurchaseToken: "old-token" }),
    gone: [GONE],
  });
  const [status, body] = await verify(s, BIND);
  assert(status === 403 && body.error === "owner_conflict");
  assert(!rows.has(TOKEN), "nothing written");
});

Deno.test("L2-181 refund: Play's order is asked when the stored refund went with the account", async () => {
  // products.get still says "purchased"; no row is left.
  for (const ids of [{}, { obfuscatedExternalAccountId: undefined }]) {
    for (const state of ["REFUNDED", "CANCELED"]) {
      const s = setup({
        product: { ...paidLifetime, ...ids },
        gone: [GONE],
        order: { purchaseToken: TOKEN, state },
      });
      const [status, body] = await verify(s, BIND_LIFETIME);
      assert(status === 200 && body.status === "refunded", `${body.status}`);
      assert(s.rows.get(TOKEN)?.status === "refunded");
      assert(s.acks.length === 0, "never acknowledged");
      assert(s.reads.includes("order:o-1"), `reads ${s.reads}`);
    }
  }
});

Deno.test("L2-181 refund: a refunded order never binds a stored row that still grants", async () => {
  const s = setup({
    product: paidLifetime,
    gone: [GONE],
    order: { purchaseToken: TOKEN, state: "REFUNDED" },
    beforeWrite: (rows) => {
      rows.set(
        TOKEN,
        stored({
          product_id: LIFETIME,
          store_event_at: new Date(Date.now() + 60_000).toISOString(),
        }),
      );
    },
  });
  const [status, body] = await verify(s, BIND_LIFETIME);
  assert(status === 200 && body.status === "refunded", `${body.status}`);
  const row = s.rows.get(TOKEN)!;
  assert(row.status === "active" && !row.user_id, "stays without an owner");
});

Deno.test("L2-181 refund: a paid lifetime purchase of a deleted account is bound", async () => {
  for (const state of ["PROCESSED", "PARTIALLY_REFUNDED"]) {
    const s = setup({
      product: paidLifetime,
      gone: [GONE],
      order: { purchaseToken: TOKEN, state },
    });
    const [status, body] = await verify(s, BIND_LIFETIME);
    assert(status === 200 && body.status === "active", `${body.status}`);
    assert(s.rows.get(TOKEN)?.user_id === USER);
  }
});

Deno.test("L2-181 refund: an order that cannot be read or does not fit binds nothing", async () => {
  const cases = [
    ["fails", 502, "store_api_failed"],
    [{ purchaseToken: TOKEN, state: "PENDING_REFUND" }, 409, "refund_unclear"],
    [{ purchaseToken: TOKEN, state: "PENDING" }, 409, "refund_unclear"],
    [{ purchaseToken: TOKEN }, 409, "refund_unclear"],
    [{ purchaseToken: "another", state: "PROCESSED" }, 409, "refund_unclear"],
    [{ state: "PROCESSED" }, 409, "refund_unclear"],
  ] as const;
  for (const [order, want, error] of cases) {
    const s = setup({ product: paidLifetime, gone: [GONE], order });
    const [status, body] = await verify(s, BIND_LIFETIME);
    assert(status === want && body.error === error, `${status} ${body.error}`);
    assert(s.rows.size === 0 && s.binds.length === 0 && s.acks.length === 0);
  }
});

Deno.test("L2-181 refund: only a promo code may come without an order", async () => {
  for (const [purchaseType, want] of [[1, 200], [0, 409], [undefined, 409]]) {
    const s = setup({
      product: { purchaseState: 0, purchaseType },
      // A test purchase (type 0) reaches the order check only when let in.
      allowSandbox: true,
    });
    const [status] = await verify(s, BIND_LIFETIME);
    assert(status === want, `type ${purchaseType}: ${status}`);
    assert(s.rows.size === (want === 200 ? 1 : 0));
  }
});

Deno.test("L2-181 refund: the present owner's right does not hang on the order", async () => {
  for (
    const obfuscatedExternalAccountId of [undefined, GONE, USER]
  ) {
    const rows = new Map([[
      TOKEN,
      stored({ user_id: USER, product_id: LIFETIME, period: "lifetime" }),
    ]]);
    const s = setup({
      rows,
      product: { ...paidLifetime, obfuscatedExternalAccountId },
      gone: [GONE],
      order: "fails",
    });
    assert((await verify(s, BIND_LIFETIME))[0] === 200);
    assert(!s.reads.includes("order:o-1"));
  }
});

Deno.test("L2-181 order: URL, time limit, and a failed read throws without the body", async () => {
  assert(
    refundVerdict({ purchaseToken: "a", state: "REFUNDED" }, "b") === "unclear",
  );
  let seen = "";
  let signal: unknown;
  const answer = (res: Response) =>
    ((url: string, init: RequestInit) => {
      seen = url;
      signal = init.signal;
      return Promise.resolve(res);
    }) as unknown as typeof fetch;
  const order = await fetchOrder(
    "t",
    "com.example",
    "GPA.1/2",
    answer(Response.json({ state: "PROCESSED" })),
  );
  assert(order.state === "PROCESSED" && signal instanceof AbortSignal);
  assert(
    seen.endsWith(
      "/androidpublisher/v3/applications/com.example/orders/GPA.1%2F2",
    ),
    seen,
  );
  let thrown = "";
  try {
    await fetchOrder(
      "t",
      "com.example",
      "o",
      answer(new Response("private", { status: 403 })),
    );
  } catch (e) {
    thrown = (e as Error).message;
  }
  assert(thrown === "google_order_read_failed: 403", thrown);
});

// L2-184: a test purchase never gives a right in production, by restore either.
Deno.test("L2-184: by default a test purchase is refused, subscription and lifetime", async () => {
  const sub = setup({ purchase: purchase({ testPurchase: {} }) });
  const [subStatus, subBody] = await verify(sub, BIND);
  assert(
    subStatus === 400 && subBody.error === "environment_mismatch",
    `sub ${subStatus} ${subBody.error}`,
  );
  assert(sub.rows.size === 0 && sub.binds.length === 0);
  assert(sub.acks.length === 0);

  const life = setup({ product: { purchaseState: 0, purchaseType: 0 } });
  const [lifeStatus, lifeBody] = await verify(life, BIND_LIFETIME);
  assert(
    lifeStatus === 400 && lifeBody.error === "environment_mismatch",
    `life ${lifeStatus} ${lifeBody.error}`,
  );
  assert(life.rows.size === 0 && life.binds.length === 0);
  assert(life.acks.length === 0);
});

Deno.test("L2-184: a test purchase let in on purpose is written as Sandbox", async () => {
  const s = setup({
    purchase: purchase({ testPurchase: {} }),
    allowSandbox: true,
  });
  const [status, body] = await verify(s, BIND);
  assert(status === 200, `${status} ${body.error}`);
  assert([...s.rows.values()][0].environment === "Sandbox");
});
