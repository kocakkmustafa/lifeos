// LIFE-182: offline tests for the Google Play purchase-verification route.
import {
  acknowledgeSubscription,
  createGoogleVerifyHandler,
} from "./purchase_verify.ts";
import type {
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

function setup(opts: {
  purchase?: GooglePlaySubscriptionPurchaseV2;
  user?: { id: string; isAnonymous: boolean } | null;
  ackFails?: boolean;
  rows?: Map<string, SubscriptionRow>;
} = {}) {
  const rows = opts.rows ?? new Map<string, SubscriptionRow>();
  const acks: string[] = [];
  const handler = createGoogleVerifyHandler({
    getUser: () =>
      Promise.resolve(
        opts.user === undefined ? { id: USER, isAnonymous: false } : opts.user,
      ),
    fetchPurchase: () => Promise.resolve(opts.purchase ?? purchase()),
    upsertSubscription: (row) => {
      rows.set(row.original_transaction_id, row);
      return Promise.resolve({ error: null });
    },
    acknowledge: (productId, token) => {
      if (opts.ackFails) return Promise.reject(new Error("boom"));
      acks.push(`${productId}:${token}`);
      return Promise.resolve();
    },
  });
  return { handler, rows, acks };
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

Deno.test("webhook delay: entitlement is bound to the account without any RTDN; restore is idempotent", async () => {
  const s = setup();
  assert((await call(s.handler)).status === 200);
  const first = s.rows.get(TOKEN);
  assert(first?.user_id === USER && first.status === "active");
  assert((await call(s.handler)).status === 200);
  assert(s.rows.size === 1 && s.rows.get(TOKEN)?.user_id === USER);
});

Deno.test("acknowledge client: POSTs the :acknowledge URL and fails on non-2xx", async () => {
  const seen: Array<[string, string | undefined]> = [];
  const fake = ((u: string, init?: RequestInit) => {
    seen.push([u, init?.method]);
    return Promise.resolve(new Response("{}", { status: 200 }));
  }) as unknown as typeof fetch;
  await acknowledgeSubscription("tok", "com.x", PRODUCT, TOKEN, fake);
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
