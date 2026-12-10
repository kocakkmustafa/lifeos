import {
  type AppleDependencies,
  createAppleHandler,
  type ExistingSubscription,
} from "./handler.ts";
import type { SubscriptionRow } from "../_shared/types.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

const BUNDLE = "com.mustafakaankocak.lifeos";
const OWNER = "11111111-1111-1111-1111-111111111111";
const OTHER = "22222222-2222-2222-2222-222222222222";

// The fake verifier treats a JWS as `ok:<json>`; anything else is a forged
// chain. Real chain verification is covered in verify_test.ts.
const jws = (o: unknown) => `ok:${JSON.stringify(o)}`;

type Over = {
  type?: string;
  subtype?: string;
  uuid?: string | null;
  signedDate?: number;
  data?: Record<string, unknown> | null;
  tx?: Record<string, unknown> | null;
  outer?: string;
};

function body(o: Over = {}) {
  const tx = o.tx === null ? undefined : {
    transactionId: "t-1",
    originalTransactionId: "otid-1",
    bundleId: BUNDLE,
    productId: "lifeos.premium.monthly",
    environment: "Production",
    appAccountToken: OWNER,
    expiresDate: 4102444800000,
    signedDate: o.signedDate ?? 2000,
    ...(o.tx ?? {}),
  };
  const data = o.data === null ? undefined : {
    bundleId: BUNDLE,
    environment: "Production",
    ...(tx ? { signedTransactionInfo: jws(tx) } : {}),
    ...(o.data ?? {}),
  };
  const payload: Record<string, unknown> = {
    notificationType: o.type ?? "DID_RENEW",
    notificationUUID: o.uuid === null ? undefined : o.uuid ?? "uuid-1",
    signedDate: o.signedDate ?? 2000,
    data,
  };
  if (o.subtype) payload.subtype = o.subtype;
  return { signedPayload: o.outer ?? jws(payload) };
}

function fixture(existing: ExistingSubscription = null) {
  const rows: SubscriptionRow[] = [];
  const gates = new Map<string, string>();
  let upserts = 0;
  const deps: AppleDependencies = {
    bundleId: BUNDLE,
    allowedEnvironments: ["Production"],
    verifyJws: <T>(s: string) => {
      if (!s.startsWith("ok:")) {
        return Promise.reject(new Error("jws_root_mismatch"));
      }
      return Promise.resolve(JSON.parse(s.slice(3)) as T);
    },
    findExisting: () => Promise.resolve(existing),
    upsertSubscription: (row) => {
      upserts++;
      rows.push(row);
      return Promise.resolve({ error: null });
    },
    recordEvent: (id) => {
      if (gates.has(id)) return Promise.resolve("duplicate" as const);
      gates.set(id, "received");
      return Promise.resolve("new" as const);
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
  const send = (b: unknown) =>
    handler(
      new Request("https://x.test/", {
        method: "POST",
        body: JSON.stringify(b),
      }),
    );
  return { send, handler, rows, gates, upserts: () => upserts };
}

Deno.test("baseline: a valid verified renewal writes the row", async () => {
  const f = fixture();
  const res = await f.send(body());
  assert(res.status === 200, `status ${res.status}`);
  assert(f.rows.length === 1, "one write");
  assert(f.rows[0].status === "active", "active");
  assert(f.rows[0].user_id === OWNER, "owner");
});

Deno.test("oversize body (Content-Length) → 413, no write", async () => {
  const f = fixture();
  const res = await f.send({ signedPayload: "x".repeat(70 * 1024) });
  assert(res.status === 413, `status ${res.status}`);
  assert((await res.json()).error === "payload_too_large", "error code");
  assert(f.upserts() === 0, "no write");
});

Deno.test("oversize chunked body without Content-Length → 413, no write", async () => {
  const f = fixture();
  const chunk = new TextEncoder().encode("x".repeat(16 * 1024));
  let sent = 0;
  const stream = new ReadableStream<Uint8Array>({
    pull(controller) {
      if (sent++ < 8) controller.enqueue(chunk);
      else controller.close();
    },
  });
  const res = await f.handler(
    new Request("https://x.test/", {
      method: "POST",
      body: stream,
      // deno-lint-ignore no-explicit-any
      duplex: "half",
    } as any),
  );
  assert(res.status === 413, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
});

Deno.test("forged chain: no write", async () => {
  const f = fixture();
  const res = await f.send(body({ outer: "forged.jws.value" }));
  assert(res.status === 400, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
});

Deno.test("forged inner transaction JWS: rejected, no write", async () => {
  const f = fixture();
  const res = await f.send(body({ data: { signedTransactionInfo: "forged" } }));
  assert(res.status === 400, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
});

Deno.test("wrong bundle id: no write", async () => {
  const f = fixture();
  const res = await f.send(body({ data: { bundleId: "com.evil.app" } }));
  assert(res.status === 400, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
});

Deno.test("missing bundle id: rejected (was skipped before)", async () => {
  const f = fixture();
  const res = await f.send(body({ data: { bundleId: undefined } }));
  assert(res.status === 400, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
});

Deno.test("wrong environment: no write", async () => {
  const f = fixture();
  const res = await f.send(
    body({ data: { environment: "Sandbox" }, tx: { environment: "Sandbox" } }),
  );
  assert(res.status === 400, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
});

Deno.test("environment differs between envelope and transaction", async () => {
  const f = fixture();
  const res = await f.send(body({ tx: { environment: "Sandbox" } }));
  assert(res.status === 400, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
});

Deno.test("missing environment: rejected", async () => {
  const f = fixture();
  const res = await f.send(body({ data: { environment: undefined } }));
  assert(res.status === 400, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
});

Deno.test("replay: second delivery acknowledged without a second write", async () => {
  const f = fixture();
  await f.send(body());
  const res = await f.send(body());
  assert(res.status === 200, `status ${res.status}`);
  assert((await res.json()).duplicate === true, "flagged duplicate");
  assert(f.upserts() === 1, "exactly one write");
});

Deno.test("out-of-order: older notification cannot overwrite newer state", async () => {
  const f = fixture({
    user_id: OWNER,
    store_event_at: new Date(5000).toISOString(),
  });
  const res = await f.send(body({ type: "EXPIRED", signedDate: 3000 }));
  assert(res.status === 200, `status ${res.status}`);
  assert((await res.json()).reason === "stale_notification", "stale");
  assert(f.upserts() === 0, "no write");
});

Deno.test("missing identity: no write", async () => {
  const f = fixture();
  const res = await f.send(body({ tx: { originalTransactionId: "" } }));
  assert(res.status === 400, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
});

Deno.test("missing notificationUUID: no write", async () => {
  const f = fixture();
  const res = await f.send(body({ uuid: null }));
  assert(res.status === 400, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
});

Deno.test("account switch: another appAccountToken cannot take over the purchase", async () => {
  const f = fixture({ user_id: OWNER, store_event_at: null });
  const res = await f.send(body({ tx: { appAccountToken: OTHER } }));
  assert(res.status === 200, `status ${res.status}`);
  assert((await res.json()).reason === "owner_conflict", "owner_conflict");
  assert(f.upserts() === 0, "no write");
  assert(f.gates.get("uuid-1") === "owner_conflict", "recorded");
});

Deno.test("account switch: token-less notification cannot orphan an owned purchase", async () => {
  const f = fixture({ user_id: OWNER, store_event_at: null });
  const res = await f.send(body({ tx: { appAccountToken: undefined } }));
  assert((await res.json()).reason === "owner_conflict", "owner_conflict");
  assert(f.upserts() === 0, "no write");
});

Deno.test("same owner renews normally", async () => {
  const f = fixture({
    user_id: OWNER,
    store_event_at: new Date(1000).toISOString(),
  });
  const res = await f.send(body());
  assert(res.status === 200, `status ${res.status}`);
  assert(f.upserts() === 1, "write allowed for the owner");
});

Deno.test("unknown notification type: state unchanged and recorded", async () => {
  const f = fixture();
  const res = await f.send(body({ type: "SOMETHING_NEW" }));
  assert(res.status === 200, `status ${res.status}`);
  assert((await res.json()).reason === "unknown_notification_type", "reason");
  assert(f.upserts() === 0, "no write");
  assert(f.gates.get("uuid-1") === "ignored_unknown_type", "recorded");
});

Deno.test("ownership lookup failure: no write and retry stays possible", async () => {
  const f = fixture();
  // Re-build with a throwing lookup.
  const deps = {
    bundleId: BUNDLE,
    allowedEnvironments: ["Production" as const],
    verifyJws: <T>(s: string) => Promise.resolve(JSON.parse(s.slice(3)) as T),
    findExisting: () => Promise.reject(new Error("db down")),
    upsertSubscription: () => {
      throw new Error("must not write");
    },
    recordEvent: () => Promise.resolve("new" as const),
    releaseEvent: () => {
      released = true;
      return Promise.resolve();
    },
    settleEvent: () => Promise.resolve(),
  };
  let released = false;
  const res = await createAppleHandler(deps)(
    new Request("https://x.test/", {
      method: "POST",
      body: JSON.stringify(body()),
    }),
  );
  assert(res.status === 500, `status ${res.status}`);
  assert(released, "gate released");
  assert(f.upserts() === 0, "unused fixture untouched");
});
