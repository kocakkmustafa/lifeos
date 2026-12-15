import { createRtdnHandler, type RtdnDependencies } from "./handler.ts";
import type {
  GooglePlaySubscriptionPurchaseV2,
  SubscriptionRow,
} from "../_shared/types.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

const BUYER = "3f2b8c1e-4d5a-4b6c-8e7f-0a1b2c3d4e5f";

function fixture() {
  let accountId: string | undefined = BUYER;
  const events: Array<{ id: string; outcome?: string }> = [];
  const gates = new Map<string, boolean>();
  const rows: SubscriptionRow[] = [];
  let verificationFailures = 0;
  let verificationCalls = 0;
  let dbFailures = 0;
  let unauthorized = false;
  let releaseFails = false;
  let modernOrder = false;
  let state: string | undefined = "SUBSCRIPTION_STATE_ACTIVE";
  const deps: RtdnDependencies = {
    packageName: "com.mustafakaankocak.lifeos",
    verifyPushOidc: async () => unauthorized ? "oidc_verify_failed" : null,
    fetchPurchase: async () => {
      verificationCalls++;
      if (verificationFailures-- > 0) throw new Error("fixture Play 503");
      return {
        subscriptionState: state,
        externalAccountIdentifiers: { obfuscatedExternalAccountId: accountId },
        latestOrderId: modernOrder ? undefined : "order-a",
        lineItems: [{
          productId: "lifeos.premium.monthly",
          ...(modernOrder
            ? { latestSuccessfulOrderId: "current-order-a" }
            : {}),
          expiryTime: "2099-01-01T00:00:00Z",
          autoRenewingPlan: { autoRenewEnabled: true },
        }],
      } as GooglePlaySubscriptionPurchaseV2;
    },
    upsertSubscription: async (row) => {
      if (dbFailures-- > 0) return { error: { message: "fixture db failure" } };
      rows.push(row);
      return { error: null };
    },
    recordEvent: async (_store, id, fields) => {
      events.push({ id, outcome: fields?.outcome ?? undefined });
      if (gates.has(id)) return gates.get(id) ? "duplicate" : "unknown";
      gates.set(id, false);
      return "new";
    },
    releaseEvent: async (_store, id) => {
      if (releaseFails) throw new Error("fixture gate delete failure");
      gates.delete(id);
    },
    completeEvent: async (_store, id) => {
      gates.set(id, true);
    },
  };
  const handler = createRtdnHandler(deps);
  const request = (id = "message-a", oneTimeType?: number) =>
    new Request(
      "http://localhost/google-rtdn",
      {
        method: "POST",
        headers: {
          "content-type": "application/json",
          authorization: "Bearer fixture",
        },
        body: JSON.stringify({
          message: {
            messageId: id,
            data: btoa(JSON.stringify({
              version: "1.0",
              packageName: deps.packageName,
              eventTimeMillis: "1790899200000",
              ...(oneTimeType === undefined
                ? {
                  subscriptionNotification: {
                    version: "1.0",
                    notificationType: 4,
                    purchaseToken: "purchase-a",
                    subscriptionId: "lifeos.premium.monthly",
                  },
                }
                : {
                  oneTimeProductNotification: {
                    version: "1.0",
                    notificationType: oneTimeType,
                    purchaseToken: "lifetime-a",
                    sku: "com.mustafakaankocak.lifeos.pro.lifetime",
                  },
                }),
            })),
          },
        }),
      },
    );
  return {
    handler,
    request,
    gates,
    rows,
    events,
    setAccountId: (v: string | undefined) => {
      accountId = v;
    },
    failVerification: () => {
      verificationFailures = 1;
    },
    failDb: () => {
      dbFailures = 1;
    },
    failRelease: () => {
      releaseFails = true;
    },
    useModernOrder: () => {
      modernOrder = true;
    },
    rejectOidc: () => {
      unauthorized = true;
    },
    setState: (value: string | undefined) => {
      state = value;
    },
    verificationCalls: () => verificationCalls,
  };
}

Deno.test("Play verification failure leaves the same message retryable; success deduplicates", async () => {
  const f = fixture();
  f.failVerification();
  const first = await f.handler(f.request());
  assert(first.status === 500, "verification failure asks Pub/Sub to retry");
  assert(f.rows.length === 0, "no unverified entitlement");
  const second = await f.handler(f.request());
  assert(second.status === 200, "successful verification acknowledges retry");
  assert(Number(f.rows.length) === 1, "retry must reach the upsert");
  assert(f.rows[0].user_id === BUYER, "verified owner retained");
  const duplicate = await f.handler(f.request());
  assert(
    (await duplicate.json()).reason === "duplicate",
    "completed event deduplicates",
  );
  assert(
    Number(f.rows.length) === 1 && f.verificationCalls() === 2,
    "exactly one durable write",
  );
});

Deno.test("database failure remains retryable for recurring and lifetime products", async () => {
  for (const kind of [undefined, 1]) {
    const f = fixture();
    f.failDb();
    assert(
      (await f.handler(f.request("db-message", kind))).status === 500,
      "failed write",
    );
    assert(
      (await f.handler(f.request("db-message", kind))).status === 200,
      "write retry",
    );
    assert(f.rows.length === 1, "one applied row after retry");
  }
});

Deno.test("pending, missing and unknown authoritative states never become paid rows", async () => {
  for (
    const state of [
      "SUBSCRIPTION_STATE_PENDING",
      "SUBSCRIPTION_STATE_UNSPECIFIED",
      "SUBSCRIPTION_STATE_PENDING_PURCHASE_CANCELED",
      "FUTURE_UNKNOWN_STATE",
      undefined,
    ]
  ) {
    const f = fixture();
    f.setState(state);
    const response = await f.handler(f.request());
    assert(response.status === 200, "non-entitlement state is acknowledged");
    assert(f.rows.length === 0, `${state} cannot mint paid access`);
  }
});

Deno.test("verified active, grace, hold, paused, cancelled and expired states retain semantics", async () => {
  const states = {
    SUBSCRIPTION_STATE_ACTIVE: "active",
    SUBSCRIPTION_STATE_IN_GRACE_PERIOD: "in_grace_period",
    SUBSCRIPTION_STATE_ON_HOLD: "on_hold",
    SUBSCRIPTION_STATE_PAUSED: "paused",
    SUBSCRIPTION_STATE_CANCELED: "cancelled",
    SUBSCRIPTION_STATE_EXPIRED: "expired",
  };
  for (const [state, expected] of Object.entries(states)) {
    const f = fixture();
    f.setState(state);
    assert((await f.handler(f.request())).status === 200, "verified event");
    assert(f.rows.length === 1 && f.rows[0].status === expected, state);
    assert(
      f.rows[0].expires_at === "2099-01-01T00:00:00Z",
      "paid period retained",
    );
  }
});

Deno.test("OIDC rejection precedes gate, verification and writes", async () => {
  const f = fixture();
  f.rejectOidc();
  assert(
    (await f.handler(f.request())).status === 401,
    "unauthorized push rejected",
  );
  assert(
    f.gates.size === 0 && f.verificationCalls() === 0 && f.rows.length === 0,
    "no side effects",
  );
});

Deno.test("lifetime refund remains terminal with no artificial expiry", async () => {
  const f = fixture();
  assert(
    (await f.handler(f.request("refund", 2))).status === 200,
    "refund ack",
  );
  assert(
    f.rows.length === 1 && f.rows[0].status === "refunded",
    "refund terminal",
  );
  assert(f.rows[0].expires_at === null, "lifetime expiry not invented");
});

Deno.test("an uncleared failed gate cannot silently acknowledge the next delivery", async () => {
  const f = fixture();
  f.failVerification();
  f.failRelease();
  assert(
    (await f.handler(f.request())).status === 500,
    "failed verification stays non-2xx",
  );
  assert(f.gates.has("message-a"), "fixture retains the failed gate");
  assert(
    (await f.handler(f.request())).status === 200,
    "in-flight gate reprocesses",
  );
  assert(f.rows.length === 1, "retry applies the verified purchase");
  assert(
    (await (await f.handler(f.request())).json()).reason === "duplicate",
    "only success deduplicates",
  );
});

Deno.test("current SubscriptionPurchaseV2 preserves its line-item successful order for restore", async () => {
  const f = fixture();
  f.useModernOrder();
  assert(
    (await f.handler(f.request())).status === 200,
    "verified current API shape",
  );
  assert(
    f.rows[0].latest_transaction_id === "current-order-a",
    "native order ID must remain matchable",
  );
  assert(
    f.rows[0].original_transaction_id === "purchase-a",
    "purchase token lineage preserved",
  );
});

Deno.test("non-UUID account id is unattributed: 200, null user_id, no retry loop", async () => {
  for (const bad of ["buyer-a", "'; drop table subscriptions; --"]) {
    const f = fixture();
    f.setAccountId(bad);
    const response = await f.handler(f.request());
    assert(response.status === 200, `${bad} must not cause a 500`);
    assert(f.rows.length === 1, "entitlement row still written");
    assert(f.rows[0].user_id === null, `${bad} must not become user_id`);
    assert(
      f.events.some((e) => e.outcome === "unattributed"),
      "event recorded as unattributed",
    );
    assert(
      !f.events.some((e) => e.outcome === "applied"),
      "never recorded as applied",
    );
  }
});

Deno.test("valid UUID account id is kept verbatim (case preserved) and applied", async () => {
  for (const good of [BUYER, BUYER.toUpperCase()]) {
    const f = fixture();
    f.setAccountId(good);
    const response = await f.handler(f.request());
    assert(response.status === 200, "verified event");
    assert(f.rows[0].user_id === good, "owner kept as-is");
    assert(
      f.events.some((e) => e.outcome === "applied"),
      "event recorded as applied",
    );
  }
});
