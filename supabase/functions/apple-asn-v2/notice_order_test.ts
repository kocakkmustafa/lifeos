// L2-184: an App Store notice that names another account, or none, never
// changes the owner, and notices out of order or twice give the result of one
// pass in order. The fake store applies the two database rules the write
// relies on: first owner wins (store_subscription_write) and an older store
// time never overwrites a newer one (subscriptions_reject_stale_notification).
import {
  type AppleDependencies,
  createAppleHandler,
  isTerminalOutcome,
} from "./handler.ts";
import type { SubscriptionRow } from "../_shared/types.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

const BUNDLE = "com.mustafakaankocak.lifeos";
const BUYER = "11111111-1111-1111-1111-111111111111";
const OTHER = "22222222-2222-2222-2222-222222222222";
const OTID = "otid-1";
const jws = (o: unknown) => `ok:${JSON.stringify(o)}`;

type Row = Record<string, unknown>;

type Notice = {
  name: string;
  at: number;
  type: string;
  subtype?: string;
  /** appAccountToken inside the signed transaction; null: none. */
  account: string | null;
};

function store(initial: Row) {
  let row: Row = { ...initial };
  const gates = new Map<string, string>();
  const deps: AppleDependencies = {
    bundleId: BUNDLE,
    allowedEnvironments: ["Production"],
    verifyJws: <T>(s: string) => Promise.resolve(JSON.parse(s.slice(3)) as T),
    findExisting: () =>
      Promise.resolve({
        user_id: row.user_id as string | null,
        store_event_at: row.store_event_at as string | null,
      }),
    accountGone: () => Promise.resolve(false),
    writeSubscription: (p: SubscriptionRow) => {
      const owner = p.user_id ?? null;
      if (owner && row.user_id != null && row.user_id !== owner) {
        return Promise.resolve({ kind: "owner_conflict" as const });
      }
      const at = p.store_event_at ?? null;
      const oldAt = row.store_event_at as string | null;
      // The trigger keeps the stored row and the call still succeeds.
      if (at && oldAt && Date.parse(at) < Date.parse(oldAt)) {
        return Promise.resolve({ kind: "written" as const });
      }
      const { user_id: _u, ...rest } = p;
      row = { ...row, ...(owner ? p : rest), store_event_at: at ?? oldAt };
      return Promise.resolve({ kind: "written" as const });
    },
    recordEvent: (id, fields) => {
      if (gates.has(id)) {
        return Promise.resolve(
          isTerminalOutcome(gates.get(id)) ? "duplicate" : "unknown",
        );
      }
      gates.set(id, fields.outcome ?? "received");
      return Promise.resolve("new");
    },
    releaseEvent: (id) => {
      gates.delete(id);
      return Promise.resolve();
    },
    settleEvent: (id, outcome) => {
      gates.set(id, outcome);
      return Promise.resolve();
    },
  };
  const handler = createAppleHandler(deps);
  const send = async (n: Notice, uuid: string) => {
    const tx = {
      transactionId: `t-${n.name}`,
      originalTransactionId: OTID,
      bundleId: BUNDLE,
      productId: "lifeos.premium.monthly",
      environment: "Production",
      ...(n.account ? { appAccountToken: n.account } : {}),
      expiresDate: n.at + 30 * 86_400_000,
      signedDate: n.at,
    };
    const payload: Record<string, unknown> = {
      notificationType: n.type,
      notificationUUID: uuid,
      signedDate: n.at,
      data: {
        bundleId: BUNDLE,
        environment: "Production",
        signedTransactionInfo: jws(tx),
      },
    };
    if (n.subtype) payload.subtype = n.subtype;
    const res = await handler(
      new Request("https://x.test/", {
        method: "POST",
        body: JSON.stringify({ signedPayload: jws(payload) }),
      }),
    );
    assert(res.status === 200, `${uuid}: ${res.status}`);
  };
  return { send, get: () => row };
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
  store: "apple",
  original_transaction_id: OTID,
  status: "active",
  environment: "Production",
  expires_at: new Date(T0 + 30 * 86_400_000).toISOString(),
  store_event_at: new Date(T0).toISOString(),
};

const NOTICES: Notice[] = [
  { name: "other-renews", at: T0 + 1000, type: "DID_RENEW", account: OTHER },
  { name: "unnamed-renews", at: T0 + 2000, type: "DID_RENEW", account: null },
  {
    name: "other-expires",
    at: T0 + 3000,
    type: "EXPIRED",
    subtype: "VOLUNTARY",
    account: OTHER,
  },
  { name: "buyer-renews", at: T0 + 4000, type: "DID_RENEW", account: BUYER },
];

const view = (r: Row) =>
  JSON.stringify([r.user_id, r.status, r.expires_at, r.store_event_at]);

async function run(order: Notice[], twice: boolean): Promise<Row> {
  const s = store(owned);
  for (const n of order) {
    await s.send(n, `uuid-${n.name}`);
    if (twice) await s.send(n, `uuid-${n.name}`);
  }
  // A redelivery under a new notification id is no duplicate for the ledger;
  // the store time still keeps it from turning the result back.
  if (twice) { for (const n of order) await s.send(n, `uuid-${n.name}-again`); }
  return s.get();
}

Deno.test("L2-184 Apple: notices naming another account or none never change the owner, in any order, once or twice", async () => {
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

Deno.test("L2-184 Apple: without the buyer's notice, the newest end still wins in any order", async () => {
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

Deno.test("L2-184 Apple: the newest notice naming another account gives no right and changes nothing", async () => {
  const late: Notice = {
    name: "other-renews-last",
    at: T0 + 5000,
    type: "DID_RENEW",
    account: OTHER,
  };
  const without = await run(NOTICES, false);
  for (const order of permutations([...NOTICES, late])) {
    const got = await run(order, false);
    assert(got.user_id === BUYER, `owner ${got.user_id}`);
    assert(view(got) === view(without), `${view(got)}`);
  }
});
