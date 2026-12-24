// YENI-7: the audit ledger must say which store environment an event came
// from, and no path may label an unknown/test event as Production.
import {
  createRtdnHandler,
  parseGoogleAllowedEnvironments,
  type RtdnDependencies,
  type WebhookFields,
} from "./handler.ts";
import type {
  GooglePlaySubscriptionPurchaseV2,
  SubscriptionRow,
} from "../_shared/types.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

type Recorded = { id: string; fields?: WebhookFields };

function fixture(
  opts: {
    testPurchase?: boolean;
    dbFails?: boolean;
    allowSandbox?: boolean;
    state?: string;
  } = {},
) {
  const events: Recorded[] = [];
  const rows: SubscriptionRow[] = [];
  const deps: RtdnDependencies = {
    claimantGone: () => Promise.resolve(false),
    packageName: "com.mustafakaankocak.lifeos",
    ...(opts.allowSandbox
      ? {
        allowedEnvironments: parseGoogleAllowedEnvironments(
          "Production,Sandbox",
        ),
      }
      : {}),
    verifyPushOidc: async () => null,
    fetchPurchase: async () =>
      ({
        subscriptionState: opts.state ?? "SUBSCRIPTION_STATE_ACTIVE",
        ...(opts.testPurchase ? { testPurchase: {} } : {}),
        externalAccountIdentifiers: { obfuscatedExternalAccountId: "buyer-a" },
        latestOrderId: "order-a",
        lineItems: [{
          productId: "lifeos.premium.monthly",
          expiryTime: "2099-01-01T00:00:00Z",
          autoRenewingPlan: { autoRenewEnabled: true },
        }],
      }) as GooglePlaySubscriptionPurchaseV2,
    upsertSubscription: async (row) => {
      if (opts.dbFails) return { error: { message: "fixture db failure" } };
      rows.push(row);
      return { error: null };
    },
    recordEvent: async (_store, id, fields) => {
      events.push({ id, fields });
      return "new";
    },
    releaseEvent: async () => {},
    completeEvent: async () => {},
  };
  const handler = createRtdnHandler(deps);
  const send = (payload: Record<string, unknown>) =>
    handler(
      new Request("http://localhost/google-rtdn", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({
          message: {
            messageId: "m-1",
            data: btoa(JSON.stringify({
              version: "1.0",
              packageName: deps.packageName,
              eventTimeMillis: "1790899200000",
              ...payload,
            })),
          },
        }),
      }),
    );
  const sub = {
    subscriptionNotification: {
      version: "1.0",
      notificationType: 4,
      purchaseToken: "purchase-a",
      subscriptionId: "lifeos.premium.monthly",
    },
  };
  const oneTime = {
    oneTimeProductNotification: {
      version: "1.0",
      notificationType: 1,
      purchaseToken: "lifetime-a",
      sku: "com.mustafakaankocak.lifeos.pro.lifetime",
    },
  };
  return { events, rows, send, sub, oneTime };
}

const withEnv = (e: Recorded[]) =>
  e.filter((x) => x.fields?.environment !== undefined);

Deno.test("Play test notification is ledgered as Sandbox and creates no subscription", async () => {
  const f = fixture();
  assert(
    (await f.send({ testNotification: { version: "1.0" } })).status === 200,
    "ack",
  );
  assert(f.rows.length === 0, "no subscription row from a test ping");
  const ev = withEnv(f.events);
  assert(ev.length === 1, "one ledger entry with environment");
  assert(ev[0].fields?.environment === "Sandbox", "test ping is Sandbox");
  assert(ev[0].fields?.outcome === "test_notification", "outcome labelled");
});

Deno.test("testPurchase subscription, let in on purpose, is Sandbox in row and ledger", async () => {
  const f = fixture({ testPurchase: true, allowSandbox: true });
  assert((await f.send(f.sub)).status === 200, "ack");
  assert(f.rows[0].environment === "Sandbox", "row Sandbox");
  const ev = withEnv(f.events);
  assert(
    ev.length === 1 && ev[0].fields?.environment === "Sandbox",
    "ledger Sandbox",
  );
});

Deno.test("real subscription is Production in row and ledger", async () => {
  const f = fixture();
  assert((await f.send(f.sub)).status === 200, "ack");
  assert(f.rows[0].environment === "Production", "row Production");
  assert(
    withEnv(f.events)[0].fields?.environment === "Production",
    "ledger Production",
  );
});

Deno.test("lifetime one-time product: environment unknown, never Production", async () => {
  const f = fixture();
  assert((await f.send(f.oneTime)).status === 200, "ack");
  assert(
    f.rows[0].environment === null,
    "row stays NULL (not counted as Production)",
  );
  const ev = withEnv(f.events);
  assert(
    ev.length === 1 && ev[0].fields?.environment === "Unknown",
    "ledger Unknown",
  );
});

Deno.test("failed writes are ledgered with an explicit environment, never Production by default", async () => {
  const lifetime = fixture({ dbFails: true });
  assert((await lifetime.send(lifetime.oneTime)).status === 500, "retryable");
  assert(
    withEnv(lifetime.events)[0].fields?.environment === "Unknown",
    "lifetime failure Unknown",
  );
  const recurring = fixture({
    dbFails: true,
    testPurchase: true,
    allowSandbox: true,
  });
  assert((await recurring.send(recurring.sub)).status === 500, "retryable");
  assert(
    withEnv(recurring.events)[0].fields?.environment === "Sandbox",
    "test purchase failure Sandbox",
  );
});

// L2-184: a test purchase never gives a right in production.
Deno.test("L2-184: by default a test purchase writes no right and is ledgered as Sandbox", async () => {
  const f = fixture({ testPurchase: true });
  const res = await f.send(f.sub);
  assert(res.status === 200, "ack: a redelivery would change nothing");
  assert(f.rows.length === 0, "no row, so no right");
  const ev = withEnv(f.events);
  assert(ev.length === 1, "one ledger entry");
  assert(ev[0].fields?.environment === "Sandbox", "ledger Sandbox");
  assert(ev[0].fields?.outcome === "test_purchase_refused", "outcome named");
});

Deno.test("L2-184: the end of a test purchase is still written (it only takes away)", async () => {
  const f = fixture({
    testPurchase: true,
    state: "SUBSCRIPTION_STATE_EXPIRED",
  });
  assert((await f.send(f.sub)).status === 200, "ack");
  assert(f.rows.length === 1, "written");
  assert(f.rows[0].status === "expired", "an end, never a right");
  assert(f.rows[0].environment === "Sandbox", "row Sandbox");
});

Deno.test("L2-184: only an explicit Sandbox opts in to test purchases", () => {
  for (
    const raw of [undefined, null, "", "  ", "Production", "sandbox", "x,y"]
  ) {
    assert(
      parseGoogleAllowedEnvironments(raw).join() === "Production",
      String(raw),
    );
  }
  assert(
    parseGoogleAllowedEnvironments(" Production , Sandbox ").join() ===
      "Production,Sandbox",
    "list",
  );
});
