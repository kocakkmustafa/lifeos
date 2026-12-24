// L2-184: a notice that names another account, or none, never changes the
// owner, and notices out of order or twice give the result of one pass in
// order. The fake store applies the two database rules the write relies on:
// first owner wins (store_subscription_write) and an older store time never
// overwrites a newer one (subscriptions_reject_stale_notification).
import { createRtdnHandler, upsertErrorFromWrite } from "./handler.ts";
import {
  type SubscriptionsDb,
  writeSubscription,
} from "./subscription_write.ts";
import type {
  GooglePlaySubscriptionPurchaseV2,
  SubscriptionRow,
} from "../_shared/types.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

const BUYER = "3f2b8c1e-4d5a-4b6c-8e7f-0a1b2c3d4e5f";
const OTHER = "9a8b7c6d-1111-4222-8333-444455556666";
const TOKEN = "purchase-a";
const PRODUCT = "lifeos.premium.monthly";
const PACKAGE = "com.mustafakaankocak.lifeos";

type Row = Record<string, unknown>;

function store(initial: Row) {
  const rows = new Map<string, Row>([[TOKEN, { ...initial }]]);
  const db: SubscriptionsDb = {
    rpc: (fn, args) => {
      if (fn !== "store_subscription_write") throw new Error(`rpc ${fn}`);
      const p = JSON.parse(JSON.stringify(args.p_row)) as Row;
      const old = rows.get(TOKEN);
      const owner = p.user_id == null ? null : String(p.user_id);
      if (!old) {
        rows.set(TOKEN, p);
        return Promise.resolve({ data: "written", error: null });
      }
      if (owner && old.user_id != null && old.user_id !== owner) {
        return Promise.resolve({ data: "owner_conflict", error: null });
      }
      const at = p.store_event_at as string | null;
      const oldAt = old.store_event_at as string | null;
      // The trigger keeps the stored row and the call still succeeds.
      if (at && oldAt && Date.parse(at) < Date.parse(oldAt)) {
        return Promise.resolve({ data: "written", error: null });
      }
      const { user_id: _u, ...rest } = p;
      rows.set(TOKEN, {
        ...old,
        ...(owner ? p : rest),
        store_event_at: at ?? oldAt,
      });
      return Promise.resolve({ data: "written", error: null });
    },
  };
  return { db, get: () => rows.get(TOKEN)! };
}

type Notice = {
  name: string;
  at: number;
  /** obfuscatedExternalAccountId as Play answers it for this event. */
  account: string | null;
  state: string;
};

function handlerFor(
  s: ReturnType<typeof store>,
  byMessage: Map<string, Notice>,
) {
  const seen = new Set<string>();
  let current: Notice | null = null;
  const handler = createRtdnHandler({
    claimantGone: () => Promise.resolve(false),
    packageName: PACKAGE,
    verifyPushOidc: async () => null,
    fetchPurchase: async () =>
      ({
        subscriptionState: current!.state,
        externalAccountIdentifiers: current!.account === null
          ? {}
          : { obfuscatedExternalAccountId: current!.account },
        latestOrderId: `order-${current!.name}`,
        lineItems: [{
          productId: PRODUCT,
          expiryTime: new Date(current!.at + 30 * 86_400_000).toISOString(),
          autoRenewingPlan: { autoRenewEnabled: true },
        }],
      }) as unknown as GooglePlaySubscriptionPurchaseV2,
    upsertSubscription: async (row: SubscriptionRow) => ({
      error: upsertErrorFromWrite(await writeSubscription(s.db, row)),
    }),
    // The ledger gate: a message already processed is a duplicate.
    recordEvent: (_store, id, fields) => {
      if (fields) return Promise.resolve("new");
      if (seen.has(id)) return Promise.resolve("duplicate");
      return Promise.resolve("new");
    },
    releaseEvent: async () => {},
    completeEvent: (_store, id) => {
      seen.add(id);
      return Promise.resolve();
    },
  });
  return async (messageId: string) => {
    current = byMessage.get(messageId)!;
    const res = await handler(
      new Request("http://localhost/google-rtdn", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({
          message: {
            messageId,
            data: btoa(JSON.stringify({
              version: "1.0",
              packageName: PACKAGE,
              eventTimeMillis: String(current.at),
              subscriptionNotification: {
                version: "1.0",
                notificationType: 2,
                purchaseToken: TOKEN,
                subscriptionId: PRODUCT,
              },
            })),
          },
        }),
      }),
    );
    assert(res.status === 200, `${messageId}: ${res.status}`);
  };
}

function permutations<T>(items: T[]): T[][] {
  if (items.length <= 1) return [items];
  return items.flatMap((item, i) =>
    permutations([...items.slice(0, i), ...items.slice(i + 1)]).map((
      rest,
    ) => [item, ...rest])
  );
}

const T0 = Date.parse("2026-12-01T00:00:00Z");
const owned: Row = {
  user_id: BUYER,
  store: "google",
  original_transaction_id: TOKEN,
  product_id: PRODUCT,
  tier: "premium",
  period: "monthly",
  status: "active",
  environment: "Production",
  expires_at: new Date(T0 + 30 * 86_400_000).toISOString(),
  store_event_at: new Date(T0).toISOString(),
};

const NOTICES: Notice[] = [
  {
    name: "other-renews",
    at: T0 + 1000,
    account: OTHER,
    state: "SUBSCRIPTION_STATE_ACTIVE",
  },
  {
    name: "unnamed-renews",
    at: T0 + 2000,
    account: null,
    state: "SUBSCRIPTION_STATE_ACTIVE",
  },
  {
    name: "other-expires",
    at: T0 + 3000,
    account: OTHER,
    state: "SUBSCRIPTION_STATE_EXPIRED",
  },
  {
    name: "buyer-renews",
    at: T0 + 4000,
    account: BUYER,
    state: "SUBSCRIPTION_STATE_ACTIVE",
  },
];

const view = (r: Row) =>
  JSON.stringify([r.user_id, r.status, r.expires_at, r.store_event_at]);

async function run(order: Notice[], twice: boolean): Promise<Row> {
  const s = store(owned);
  const byMessage = new Map(order.map((n) => [n.name, n]));
  const send = handlerFor(s, byMessage);
  for (const n of order) {
    await send(n.name);
    if (twice) await send(n.name);
  }
  // A store redelivery under a new message id is no duplicate for the
  // ledger; the store time still keeps it from turning the result back.
  if (twice) {
    for (const n of order) {
      byMessage.set(`${n.name}:again`, n);
      await send(`${n.name}:again`);
    }
  }
  return s.get();
}

Deno.test("L2-184: notices naming another account or none never change the owner, in any order, once or twice", async () => {
  const inOrder = await run(NOTICES, false);
  assert(inOrder.user_id === BUYER, `owner moved in order: ${inOrder.user_id}`);
  assert(inOrder.status === "active", `in order: ${inOrder.status}`);
  for (const order of permutations(NOTICES)) {
    for (const twice of [false, true]) {
      const got = await run(order, twice);
      const label = `${order.map((n) => n.name).join(" > ")}${
        twice ? " (twice)" : ""
      }`;
      assert(got.user_id === BUYER, `${label}: owner ${got.user_id}`);
      assert(!JSON.stringify(got).includes(OTHER), `${label}: other id kept`);
      assert(view(got) === view(inOrder), `${label}: ${view(got)}`);
    }
  }
});

Deno.test("L2-184: without the buyer's notice, the newest end still wins in any order", async () => {
  const some = NOTICES.filter((n) => n.name !== "buyer-renews");
  const inOrder = await run(some, false);
  assert(inOrder.user_id === BUYER, `owner moved: ${inOrder.user_id}`);
  assert(inOrder.status === "expired", `in order: ${inOrder.status}`);
  for (const order of permutations(some)) {
    for (const twice of [false, true]) {
      const got = await run(order, twice);
      assert(got.user_id === BUYER, `owner ${got.user_id}`);
      assert(view(got) === view(inOrder), `${view(got)}`);
    }
  }
});

Deno.test("L2-184: the newest notice naming another account gives no right and changes nothing", async () => {
  const late: Notice = {
    name: "other-renews-last",
    at: T0 + 5000,
    account: OTHER,
    state: "SUBSCRIPTION_STATE_ACTIVE",
  };
  const without = await run(NOTICES, false);
  for (const order of permutations([...NOTICES, late])) {
    const got = await run(order, false);
    assert(got.user_id === BUYER, `owner ${got.user_id}`);
    assert(view(got) === view(without), `${view(got)}`);
  }
});
