import {
  createRtdnHandler,
  insertLedgerRow,
  type RtdnDependencies,
  upsertErrorFromDb,
  type WebhookFields,
} from "./handler.ts";
import type {
  GooglePlaySubscriptionPurchaseV2,
  SubscriptionRow,
} from "../_shared/types.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

type LedgerRow = {
  user_id: string | null;
  redrive_payload: Record<string, unknown> | null;
  detail: Record<string, unknown> | null;
};

const BUYER = "3f2b8c1e-4d5a-4b6c-8e7f-0a1b2c3d4e5f";

function fixture() {
  let accountId: string | undefined = BUYER;
  let identifiers:
    | GooglePlaySubscriptionPurchaseV2["externalAccountIdentifiers"]
    | null = null;
  const gates = new Map<string, boolean>();
  const rows: SubscriptionRow[] = [];
  const deletedUsers = new Set<string>();
  const events: { id: string; outcome?: string; fields: WebhookFields }[] = [];
  let verificationFailures = 0;
  let verificationCalls = 0;
  let dbFailures = 0;
  let dbErrorFirst = false;
  let unauthorized = false;
  let releaseFails = false;
  let modernOrder = false;
  let state: string | undefined = "SUBSCRIPTION_STATE_ACTIVE";
  const deps: RtdnDependencies = {
    claimantGone: () => Promise.resolve(false),
    packageName: "com.mustafakaankocak.lifeos",
    verifyPushOidc: async () => unauthorized ? "oidc_verify_failed" : null,
    fetchPurchase: async () => {
      verificationCalls++;
      if (verificationFailures-- > 0) {
        throw new Error("fixture Play 503 for /tokens/purchase-a");
      }
      return {
        subscriptionState: state,
        externalAccountIdentifiers: identifiers ??
          { obfuscatedExternalAccountId: accountId },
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
      if (dbErrorFirst && dbFailures > 0) {
        dbFailures--;
        return { error: { message: "fixture db failure" } };
      }
      // Model of subscriptions.user_id -> auth.users FK (Postgres 23503).
      if (row.user_id && deletedUsers.has(row.user_id)) {
        return { error: { message: "fk", kind: "fk_owner_missing" as const } };
      }
      if (dbFailures-- > 0) return { error: { message: "fixture db failure" } };
      rows.push(row);
      return { error: null };
    },
    // Mirrors index.ts: webhook_events.user_id is an FK to auth.users, so a
    // deleted owner is re-written NULL by insertLedgerRow; a failed insert
    // stores nothing and reports "unknown".
    recordEvent: async (_store, id, fields) => {
      if (fields) {
        let stored: WebhookFields = fields;
        const { error } = await insertLedgerRow(
          (r: LedgerRow) => {
            if (r.user_id && deletedUsers.has(r.user_id)) {
              return Promise.resolve({
                error: { code: "23503", message: "fk" },
              });
            }
            // What was actually inserted (not the pre-redaction fields).
            stored = {
              ...fields,
              userId: r.user_id,
              redrivePayload: r.redrive_payload,
              detail: r.detail,
            };
            return Promise.resolve({ error: null });
          },
          {
            user_id: fields.userId ?? null,
            redrive_payload: fields.redrivePayload ?? null,
            detail: fields.detail ?? null,
          },
        );
        if (error) return "unknown";
        events.push({
          id,
          outcome: stored.outcome ?? undefined,
          fields: stored,
        });
      } else {
        events.push({ id, fields: {} as WebhookFields });
      }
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
  const request = (
    id = "message-a",
    oneTimeType?: number,
    voided?: Record<string, unknown>,
  ) =>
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
              ...(voided
                ? { voidedPurchaseNotification: voided }
                : oneTimeType === undefined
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
    deleteUser: (id: string) => deletedUsers.add(id),
    setAccountId: (v: string | undefined) => {
      accountId = v;
    },
    setIdentifiers: (
      v: GooglePlaySubscriptionPurchaseV2["externalAccountIdentifiers"],
    ) => {
      identifiers = v ?? {};
    },
    failVerification: () => {
      verificationFailures = 1;
    },
    failDb: (n = 1) => {
      dbFailures = n;
    },
    /** A plain (non-FK) failure fires BEFORE the FK check. */
    failDbFirst: () => {
      dbFailures = 1;
      dbErrorFirst = true;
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

Deno.test("YENI-45: deleted buyer (FK 23503) -> unowned row, 200, no deleted id persisted", async () => {
  const f = fixture();
  f.deleteUser(BUYER);
  const res = await f.handler(f.request());
  assert(res.status === 200, `status ${res.status}`);
  assert(f.rows.length === 1, "one row written");
  assert(f.rows[0].user_id === null, "row is unowned");
  assert(
    !JSON.stringify(f.rows[0]).includes(BUYER),
    "deleted id absent from stored row",
  );
  assert(
    !JSON.stringify(f.events).includes(BUYER),
    "deleted id absent from ledger",
  );
  assert(
    f.events.every((e) => e.fields.outcome !== "error"),
    "no error ledger row",
  );
});

Deno.test("YENI-45: deleted buyer + non-FK write failure -> 500, :error ledger row persists without the deleted id", async () => {
  const f = fixture();
  f.deleteUser(BUYER);
  f.failDbFirst();
  const res = await f.handler(f.request());
  assert(res.status === 500, `status ${res.status}`);
  assert(!f.gates.has("message-a"), "gate released");
  const err = f.events.find((e) => e.id === "purchase-a:error");
  assert(!!err, ":error ledger row persisted");
  assert(err.fields.userId === null, "ledger user_id null");
  assert(
    !JSON.stringify(f.events).toLowerCase().includes(BUYER),
    "deleted id in no field of any ledger row",
  );
  assert(
    (err.fields.redrivePayload as { user_id: unknown }).user_id === null,
    "redrive_payload.user_id null",
  );
});

Deno.test("YENI-45: insertLedgerRow redacts redrive_payload and detail on the NULL rewrite", async () => {
  const id = "11111111-1111-1111-1111-111111111111";
  const stored: Record<string, unknown>[] = [];
  const res = await insertLedgerRow((r: Record<string, unknown>) => {
    if (r.user_id) {
      return Promise.resolve({ error: { code: "23503", message: "fk" } });
    }
    stored.push(r);
    return Promise.resolve({ error: null });
  }, {
    user_id: id as string | null,
    redrive_payload: {
      user_id: id,
      original_transaction_id: "tok-1",
      raw_payload: { token: id.toUpperCase(), nested: [id] },
    },
    detail: { message: id, n: 1 },
  });
  assert(res.error === null, "rewrite succeeded");
  assert(stored.length === 1, "one stored row");
  const row = stored[0] as {
    user_id: unknown;
    redrive_payload: { user_id: unknown; original_transaction_id: string };
    detail: { n: number };
  };
  assert(row.user_id === null, "top-level null");
  assert(row.redrive_payload.user_id === null, "redrive user_id null");
  assert(row.redrive_payload.original_transaction_id === "tok-1", "kept");
  assert(row.detail.n === 1, "unrelated detail kept");
  assert(
    !JSON.stringify(row).toLowerCase().includes(id),
    "deleted id (any case) in no field",
  );
});

Deno.test("YENI-45: insertLedgerRow re-writes NULL once on 23503 only", async () => {
  const seen: (string | null)[] = [];
  const ok = await insertLedgerRow((r: { user_id: string | null }) => {
    seen.push(r.user_id);
    return Promise.resolve({
      error: r.user_id ? { code: "23503", message: "fk" } : null,
    });
  }, { user_id: "buyer-a" });
  assert(ok.error === null, "second attempt succeeds");
  assert(seen.length === 2 && seen[1] === null, "retried with user_id null");

  let n = 0;
  const twice = await insertLedgerRow((_r: { user_id: string | null }) => {
    n++;
    return Promise.resolve({ error: { code: "23503", message: "fk" } });
  }, { user_id: "buyer-a" });
  assert(twice.error?.code === "23503" && n === 2, "second 23503 returned");

  let m = 0;
  const other = await insertLedgerRow((_r: { user_id: string | null }) => {
    m++;
    return Promise.resolve({ error: { code: "23505", message: "dup" } });
  }, { user_id: "buyer-a" });
  assert(other.error?.code === "23505" && m === 1, "non-FK not retried");

  assert(
    upsertErrorFromDb({ message: "m", code: "23503" })?.kind ===
      "fk_owner_missing",
    "23503 maps to fk_owner_missing",
  );
  assert(
    upsertErrorFromDb({ message: "fk_owner_missing", code: "23505" })?.kind ===
      undefined,
    "other codes do not map",
  );
  assert(upsertErrorFromDb(null) === null, "no error stays null");
});

Deno.test("YENI-45: redelivery of a deleted buyer's message does not loop", async () => {
  const f = fixture();
  f.deleteUser(BUYER);
  assert((await f.handler(f.request())).status === 200, "first delivery");
  const again = await f.handler(f.request());
  assert(again.status === 200, "second delivery 200");
  assert((await again.json()).reason === "duplicate", "deduplicated");
  // Even with the gate lost (new message id) the NULL write is idempotent.
  assert(
    (await f.handler(f.request("message-b"))).status === 200,
    "fresh message id 200",
  );
  assert(f.rows.every((r) => r.user_id === null), "all writes unowned");
});

Deno.test("YENI-45: failing NULL retry keeps 500 + release and never records the deleted id", async () => {
  const f = fixture();
  f.deleteUser(BUYER);
  f.failDb();
  const res = await f.handler(f.request());
  assert(res.status === 500, `status ${res.status}`);
  assert(!f.gates.has("message-a"), "gate released for store retry");
  const err = f.events.find((e) => e.fields.outcome === "error");
  assert(!!err, "error ledger row written");
  assert(err.fields.userId === null, "ledger user_id null");
  assert(
    !JSON.stringify(err.fields.redrivePayload).includes(BUYER),
    "redrive_payload free of deleted id",
  );
});

Deno.test("YENI-45: non-FK failure keeps old behaviour (500, release, owner kept)", async () => {
  const f = fixture();
  f.failDb();
  const res = await f.handler(f.request());
  assert(res.status === 500, `status ${res.status}`);
  assert(!f.gates.has("message-a"), "gate released");
  const err = f.events.find((e) => e.fields.outcome === "error");
  assert(err?.fields.userId === BUYER, "owner retained on plain failure");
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

// YENI-68: the webhook reads the owner exactly as /verify does
// (googlePurchaseOwner): obfuscatedExternalAccountId only, lower-cased.
Deno.test("valid UUID account id is applied and lower-cased (same as /verify)", async () => {
  for (const good of [BUYER, BUYER.toUpperCase()]) {
    const f = fixture();
    f.setAccountId(good);
    const response = await f.handler(f.request());
    assert(response.status === 200, "verified event");
    assert(f.rows[0].user_id === BUYER, "owner lower-cased");
    assert(
      f.events.some((e) => e.outcome === "applied"),
      "event recorded as applied",
    );
  }
});

Deno.test("YENI-68: externalAccountId alone does not attribute the purchase (/verify refuses it too)", async () => {
  const f = fixture();
  f.setIdentifiers({ externalAccountId: BUYER });
  const response = await f.handler(f.request());
  assert(response.status === 200, "no retry loop");
  assert(f.rows.length === 1, "entitlement row still written");
  assert(f.rows[0].user_id === null, "externalAccountId is not an owner");
  assert(
    f.events.some((e) => e.outcome === "unattributed"),
    "event recorded as unattributed",
  );
});

Deno.test("YENI-68: obfuscatedExternalAccountId wins over a different externalAccountId", async () => {
  const other = "9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d";
  const f = fixture();
  f.setIdentifiers({
    obfuscatedExternalAccountId: BUYER.toUpperCase(),
    externalAccountId: other,
  });
  await f.handler(f.request());
  assert(f.rows[0].user_id === BUYER, "obfuscated id, lower-cased");
});

Deno.test("L2-181: a voided one-time purchase ends the lifetime right, without naming an owner", async () => {
  const f = fixture();
  const voided = {
    purchaseToken: "lifetime-a",
    orderId: "o-1",
    productType: 2,
    refundType: 1,
  };
  const before = Date.now();
  const res = await f.handler(f.request("voided", undefined, voided));
  assert(res.status === 200, `status ${res.status}`);
  assert(f.rows.length === 1, "one write");
  const row = f.rows[0];
  assert(row.status === "refunded", `status ${row.status}`);
  assert(row.original_transaction_id === "lifetime-a", "same purchase");
  assert(
    row.product_id === "com.mustafakaankocak.lifeos.pro.lifetime",
    "lifetime product",
  );
  assert(row.user_id === null, "the stored owner is left to the database");
  // Final: a late delivery must not lose against a restore checked in between.
  assert(Date.parse(row.store_event_at!) >= before, "receipt time");
});

Deno.test("L2-181: a failed write of a voided one-time purchase is retried", async () => {
  const f = fixture();
  f.failDb();
  const voided = { purchaseToken: "lifetime-a", productType: 2, refundType: 1 };
  const send = () => f.handler(f.request("voided", undefined, voided));
  assert((await send()).status === 500, "retry asked");
  assert((await send()).status === 200, "retry works");
  assert(f.rows.length === 1, "applied once");
});

Deno.test("L2-181: a voided subscription or a partial refund writes nothing here", async () => {
  for (
    const over of [
      { productType: 1, refundType: 1 },
      { productType: 2, refundType: 2 },
      {},
    ]
  ) {
    const f = fixture();
    const voided = { purchaseToken: "purchase-a", ...over };
    const res = await f.handler(f.request("voided", undefined, voided));
    assert(res.status === 200 && f.rows.length === 0, JSON.stringify(over));
  }
});

Deno.test("L2-181: a failed Play read does not log the purchase token", async () => {
  const f = fixture();
  f.failVerification();
  const lines: string[] = [];
  const real = console.error;
  console.error = (...a: unknown[]) => {
    lines.push(a.map(String).join(" "));
  };
  try {
    const res = await f.handler(f.request());
    assert(res.status === 500, `status ${res.status}`);
  } finally {
    console.error = real;
  }
  const log = lines.join("\n");
  assert(log.includes("fixture Play 503"), `reason logged: ${log}`);
  assert(!log.includes("purchase-a"), `token logged: ${log}`);
});
