import {
  type AppleDependencies,
  createAppleHandler,
  type ExistingSubscription,
  insertLedgerRow,
  isTerminalOutcome,
  parseAllowedEnvironments,
  type WebhookFields,
  writeFailure,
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

type LedgerRow = {
  user_id: string | null;
  redrive_payload: Record<string, unknown> | null;
  detail: Record<string, unknown> | null;
};

function fixture(
  existing: ExistingSubscription = null,
  opts: {
    lookupFails?: boolean;
    /** Whether an account still exists cannot be said. */
    goneFails?: boolean;
    releaseFails?: boolean;
    /** The read sees an UNOWNED row, but this account binds it before the write. */
    boundBeforeWrite?: string;
    /** Owners deleted from auth: writing them violates the FK (23503). */
    deletedOwners?: string[];
    /** Plain (non-FK) write failures to inject, consumed one per write. */
    writeErrors?: number;
    /** Plain write errors fire BEFORE the FK check (first write fails non-FK). */
    errorFirst?: boolean;
    /** After an owner_conflict answer, the next write fails (plain error). */
    failAfterConflict?: boolean;
  } = {},
) {
  const rows: SubscriptionRow[] = [];
  const events: { id: string; fields: WebhookFields }[] = [];
  const deleted = new Set(opts.deletedOwners ?? []);
  let writeErrors = opts.writeErrors ?? 0;
  const gates = new Map<string, string>();
  let upserts = 0;
  // In-memory model of the subscriptions row; the conditional write mirrors
  // the WHERE semantics index.ts relies on (unowned or same owner only).
  const db = new Map<string, { user_id: string | null }>();
  if (existing) db.set("otid-1", { user_id: existing.user_id });
  let staleRead = opts.boundBeforeWrite !== undefined;
  if (opts.boundBeforeWrite) {
    db.set("otid-1", { user_id: opts.boundBeforeWrite });
  }
  let lookupFails = opts.lookupFails ?? false;
  let releaseFails = opts.releaseFails ?? false;
  const deps: AppleDependencies = {
    bundleId: BUNDLE,
    allowedEnvironments: ["Production"],
    verifyJws: <T>(s: string) => {
      if (!s.startsWith("ok:")) {
        return Promise.reject(new Error("jws_root_mismatch"));
      }
      return Promise.resolve(JSON.parse(s.slice(3)) as T);
    },
    findExisting: () => {
      if (lookupFails) return Promise.reject(new Error("db down"));
      if (staleRead) {
        staleRead = false;
        return Promise.resolve({ user_id: null, store_event_at: null });
      }
      const cur = db.get("otid-1");
      return Promise.resolve(
        cur
          ? { store_event_at: null, ...existing, user_id: cur.user_id }
          : null,
      );
    },
    accountGone: (id, witness) => {
      if (opts.goneFails) return Promise.reject(new Error("db down"));
      if (witness !== db.get("otid-1")?.user_id) {
        return Promise.reject(new Error("the witness is the stored owner"));
      }
      return Promise.resolve(deleted.has(id));
    },
    writeSubscription: (row) => {
      if (opts.errorFirst && writeErrors > 0) {
        writeErrors--;
        return Promise.resolve({ kind: "error" as const, message: "db boom" });
      }
      const owner = db.get(row.original_transaction_id)?.user_id;
      if (
        row.user_id && deleted.has(row.user_id) &&
        (!owner || owner === row.user_id)
      ) {
        return Promise.resolve({ kind: "fk_owner_missing" as const });
      }
      if (writeErrors-- > 0) {
        return Promise.resolve({ kind: "error" as const, message: "db boom" });
      }
      const cur = db.get(row.original_transaction_id);
      if (!cur) {
        db.set(row.original_transaction_id, { user_id: row.user_id });
      } else if (row.user_id) {
        if (cur.user_id && cur.user_id !== row.user_id) {
          if (opts.failAfterConflict) writeErrors = 1;
          return Promise.resolve({ kind: "owner_conflict" as const });
        }
        cur.user_id = row.user_id;
      } // no owner in the row: the owner column is left alone
      upserts++;
      rows.push(row);
      return Promise.resolve({ kind: "written" as const });
    },
    // Mirrors index.ts: webhook_events.user_id is an FK to auth.users, so a
    // deleted owner makes the insert fail with 23503 and insertLedgerRow
    // re-writes it NULL. A failed insert means NO gate row ("unknown").
    recordEvent: async (id, fields) => {
      if (gates.has(id)) {
        return isTerminalOutcome(gates.get(id))
          ? "duplicate" as const
          : "unknown" as const;
      }
      let stored: WebhookFields = fields;
      const { error } = await insertLedgerRow(
        (r: LedgerRow) => {
          if (r.user_id && deleted.has(r.user_id)) {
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
      if (error) return "unknown" as const;
      events.push({ id, fields: stored });
      gates.set(id, fields.outcome);
      return "new" as const;
    },
    releaseEvent: (id) => {
      if (!releaseFails) gates.delete(id);
      return Promise.resolve();
    },
    settleEvent: (id, outcome) => {
      gates.set(id, outcome);
      return Promise.resolve();
    },
  };
  const handler = createAppleHandler(deps);
  const send = (b: unknown, headers: Record<string, string> = {}) =>
    handler(
      new Request("https://x.test/", {
        method: "POST",
        headers,
        body: JSON.stringify(b),
      }),
    );
  return {
    send,
    handler,
    rows,
    events,
    gates,
    db,
    upserts: () => upserts,
    heal: () => {
      lookupFails = false;
      releaseFails = false;
    },
  };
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
  const payload = { signedPayload: "x".repeat(70 * 1024) };
  const res = await f.send(payload, {
    "content-length": String(JSON.stringify(payload).length),
  });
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
      // deno-lint-ignore no-explicit-any -- `duplex` is missing in the RequestInit type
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

Deno.test("token-less notification is applied and cannot orphan an owned purchase", async () => {
  const f = fixture({ user_id: OWNER, store_event_at: null });
  const res = await f.send(
    body({ type: "REFUND", tx: { appAccountToken: undefined } }),
  );
  assert(res.status === 200, `status ${res.status}`);
  assert(f.upserts() === 1, "the refund is written");
  assert(f.rows[0].status === "refunded", "refunded");
  assert(f.db.get("otid-1")!.user_id === OWNER, "owner kept");
  assert(f.gates.get("uuid-1") === "applied", "recorded as applied");
});

Deno.test("a different token cannot stop a REFUND or REVOKE, and still cannot take the row", async () => {
  for (const type of ["REFUND", "REVOKE", "EXPIRED"]) {
    const f = fixture({ user_id: OWNER, store_event_at: null });
    const res = await f.send(
      body({ type, tx: { appAccountToken: OTHER } }),
    );
    assert(res.status === 200, `status ${res.status}`);
    assert(f.upserts() === 1, `${type} applied`);
    assert(f.db.get("otid-1")!.user_id === OWNER, `${type}: owner kept`);
    assert(f.rows[0].user_id === null, `${type}: no owner claim in the write`);
    assertNoOtherAccount(f.rows[0].raw_payload, type);
  }
});

/**
 * YENI-75: the bound owner's row (readable by that owner) must not carry the
 * other account's id; it is replaced by "[other-account]" (as google-rtdn).
 */
function assertNoOtherAccount(value: unknown, label: string, id = OTHER) {
  const json = JSON.stringify(value);
  assert(
    !json.toLowerCase().includes(id.toLowerCase()),
    `${label}: other account id persisted: ${json}`,
  );
  assert(json.includes('"[other-account]"'), `${label}: marker missing`);
}

Deno.test("a different token (any letter case) is redacted from the restrictive write's raw_payload", async () => {
  const mixed = "AbCdEf00-0000-4000-8000-00000000aBcD";
  const f = fixture({ user_id: OWNER, store_event_at: null });
  const res = await f.send(
    body({ type: "REFUND", tx: { appAccountToken: mixed } }),
  );
  assert(res.status === 200, `status ${res.status}`);
  assert(f.upserts() === 1, "refund applied");
  assert(f.db.get("otid-1")!.user_id === OWNER, "owner kept");
  assertNoOtherAccount(f.rows[0].raw_payload, "mixed-case token", mixed);
  const tx =
    (f.rows[0].raw_payload as { transactionInfo: Record<string, unknown> })
      .transactionInfo;
  assert(tx.originalTransactionId === "otid-1", "rest of the payload kept");
});

Deno.test("a different token cannot restore access (SUBSCRIBED/REFUND_REVERSED)", async () => {
  for (const type of ["SUBSCRIBED", "REFUND_REVERSED", "DID_RENEW"]) {
    const f = fixture({ user_id: OWNER, store_event_at: null });
    const res = await f.send(body({ type, tx: { appAccountToken: OTHER } }));
    assert((await res.json()).reason === "owner_conflict", `${type} refused`);
    assert(f.upserts() === 0, `${type}: no write`);
  }
});

Deno.test("restrictive notification (token B) that loses the bind race to A still lands on A", async () => {
  for (const type of ["REFUND", "REVOKE", "EXPIRED"]) {
    const f = fixture(null, { boundBeforeWrite: OWNER });
    const res = await f.send(body({ type, tx: { appAccountToken: OTHER } }));
    assert(res.status === 200, `${type}: status ${res.status}`);
    const j = await res.json();
    assert(j.reason !== "owner_conflict", `${type}: not dropped as conflict`);
    assert(f.upserts() === 1, `${type}: applied once`);
    assert(
      f.rows[0].user_id === null,
      `${type}: written without an owner claim`,
    );
    assert(f.rows[0].status !== "active", `${type}: entitlement removed`);
    assert(f.db.get("otid-1")!.user_id === OWNER, `${type}: owner stays A`);
    assert(f.gates.get("uuid-1") === "applied", `${type}: ledger applied`);
    assertNoOtherAccount(f.rows[0].raw_payload, `${type} race`);
  }
});

Deno.test("restrictive notification that loses the bind race and then fails: no other-account id in the error ledger", async () => {
  const f = fixture(null, { boundBeforeWrite: OWNER, failAfterConflict: true });
  const res = await f.send(
    body({ type: "REFUND", tx: { appAccountToken: OTHER } }),
  );
  assert(res.status === 500, `status ${res.status}`);
  const err = f.events.find((e) => e.id === "uuid-1:error");
  assert(err, "error ledger row recorded");
  assert(err.fields.userId == null, "no owner claim in the error ledger");
  assertNoOtherAccount(err.fields.redrivePayload, "redrive payload");
});

Deno.test("a different token carried only by the renewal info is redacted too (read-time conflict and bind race)", async () => {
  const renewal = jws({
    originalTransactionId: "otid-1",
    productId: "lifeos.premium.monthly",
    autoRenewStatus: 0,
    environment: "Production",
    signedDate: 2000,
    appAccountToken: OTHER,
  });
  const fixtures = [
    ["read-time", fixture({ user_id: OWNER, store_event_at: null })],
    ["race", fixture(null, { boundBeforeWrite: OWNER })],
  ] as const;
  for (const [label, f] of fixtures) {
    const res = await f.send(
      body({
        type: "REFUND",
        tx: { appAccountToken: undefined },
        data: { signedRenewalInfo: renewal },
      }),
    );
    assert(res.status === 200, `${label}: status ${res.status}`);
    assert(f.upserts() === 1, `${label}: refund applied`);
    assert(f.db.get("otid-1")!.user_id === OWNER, `${label}: owner kept`);
    const payload = f.rows[0].raw_payload as {
      renewalInfo: Record<string, unknown>;
    };
    assert(
      payload.renewalInfo.appAccountToken === "[other-account]",
      `${label}: renewal token redacted`,
    );
    assertNoOtherAccount(payload, label);
  }
});

Deno.test("non-restrictive notification (token B) that loses the bind race stays an owner_conflict", async () => {
  const f = fixture(null, { boundBeforeWrite: OWNER });
  const res = await f.send(
    body({ type: "DID_RENEW", tx: { appAccountToken: OTHER } }),
  );
  assert((await res.json()).reason === "owner_conflict", "conflict");
  assert(f.upserts() === 0, "no write");
  assert(f.gates.get("uuid-1") === "owner_conflict", "ledger");
});

Deno.test("L2-181: a renewal that names a deleted account reaches the present owner", async () => {
  for (
    const [label, f] of [
      [
        "read-time",
        fixture({ user_id: OWNER, store_event_at: null }, {
          deletedOwners: [OTHER],
        }),
      ],
      [
        "race",
        fixture({ user_id: OWNER, store_event_at: null }, {
          boundBeforeWrite: OWNER,
          deletedOwners: [OTHER],
        }),
      ],
    ] as const
  ) {
    const res = await f.send(body({ tx: { appAccountToken: OTHER } }));
    assert(res.status === 200, `${label}: status ${res.status}`);
    assert(f.upserts() === 1, `${label}: renewed`);
    assert(f.rows[0].status === "active", `${label}: ${f.rows[0].status}`);
    assert(f.db.get("otid-1")!.user_id === OWNER, `${label}: owner stays`);
    assert(f.gates.get("uuid-1") === "applied", `${label}: ledger`);
    assertNoOtherAccount(f.rows[0].raw_payload, label);
  }
});

Deno.test("L2-181: a later event about a revoked transaction never grants again", async () => {
  const revocationDate = Date.parse("2026-12-12T00:00:00Z");
  for (
    const type of [
      "DID_CHANGE_RENEWAL_STATUS",
      "DID_CHANGE_RENEWAL_PREF",
      "REFUND_DECLINED",
      "SUBSCRIBED",
    ]
  ) {
    for (const named of [OTHER, OWNER]) {
      for (const boundBeforeWrite of [undefined, OWNER]) {
        const f = fixture({ user_id: OWNER, store_event_at: null }, {
          boundBeforeWrite,
          deletedOwners: [OTHER],
        });
        const res = await f.send(
          body({ type, tx: { appAccountToken: named, revocationDate } }),
        );
        assert(res.status === 200, `${type}: status ${res.status}`);
        const row = f.db.get("otid-1")!;
        assert(f.rows[0].status === "revoked", `${type}: ${f.rows[0].status}`);
        assert(row.user_id === OWNER, `${type}: owner stays`);
      }
    }
  }
  // Apple's own reversal gives the right back, an ended one stays ended.
  for (
    const [type, want] of [
      ["REFUND_REVERSED", "active"],
      ["EXPIRED", "expired"],
      ["REFUND", "refunded"],
    ]
  ) {
    const f = fixture({ user_id: OWNER, store_event_at: null });
    await f.send(
      body({ type, tx: { appAccountToken: OWNER, revocationDate } }),
    );
    assert(f.rows[0].status === want, `${type}: ${f.rows[0].status}`);
  }
  // An upgrade refunds the rest of the old plan; the new one runs.
  const up = fixture({ user_id: OWNER, store_event_at: null });
  await up.send(
    body({
      type: "DID_CHANGE_RENEWAL_PREF",
      subtype: "UPGRADE",
      tx: { appAccountToken: OWNER, revocationDate },
    }),
  );
  assert(up.rows[0].status === "active", `upgrade: ${up.rows[0].status}`);
});

Deno.test("L2-181: no clear answer about the named account keeps Apple's retry alive", async () => {
  for (const boundBeforeWrite of [undefined, OWNER]) {
    const f = fixture({ user_id: OWNER, store_event_at: null }, {
      boundBeforeWrite,
      goneFails: true,
    });
    const res = await f.send(body({ tx: { appAccountToken: OTHER } }));
    assert(res.status === 500, `status ${res.status}`);
    assert(f.upserts() === 0, "no write");
    assert(!f.gates.has("uuid-1"), "the gate is open for the retry");
  }
});

Deno.test("a signed renewal info from another environment or transaction cannot supply the owner token", async () => {
  const renewal = (o: Record<string, unknown>) =>
    jws({
      originalTransactionId: "otid-1",
      productId: "lifeos.premium.monthly",
      autoRenewStatus: 1,
      environment: "Production",
      signedDate: 2000,
      appAccountToken: OTHER,
      ...o,
    });
  const run = async (r: string) => {
    const f = fixture();
    const res = await f.send(
      body({
        tx: { appAccountToken: undefined },
        data: { signedRenewalInfo: r },
      }),
    );
    assert(res.status === 200, `status ${res.status}`);
    return f.rows[0].user_id;
  };
  assert((await run(renewal({}))) === OTHER, "matching renewal is a source");
  assert((await run(renewal({ environment: "Sandbox" }))) === null, "env");
  assert(
    (await run(renewal({ originalTransactionId: "otid-x" }))) === null,
    "transaction",
  );
  assert((await run(renewal({ bundleId: "com.evil" }))) === null, "bundle");
});

// YENI-76: an untrusted renewal info is treated as absent: its token, grace
// period and auto-renew flag are not used, and it is not stored raw (it may
// carry a third account's token); only the rejection reasons are kept.
Deno.test("YENI-76: an untrusted renewal info is not stored raw and does not set grace or auto-renew", async () => {
  const GRACE = 4102444800000;
  const renewal = (o: Record<string, unknown>) =>
    jws({
      originalTransactionId: "otid-1",
      productId: "lifeos.premium.monthly",
      autoRenewStatus: 1,
      gracePeriodExpiresDate: GRACE,
      environment: "Production",
      signedDate: 2000,
      appAccountToken: OTHER,
      ...o,
    });
  const cases: Array<[string, Record<string, unknown>, string[]]> = [
    ["env", { environment: "Sandbox" }, ["environment"]],
    ["transaction", { originalTransactionId: "otid-x" }, [
      "original_transaction",
    ]],
    ["bundle", { bundleId: "com.evil" }, ["bundle"]],
    ["all", {
      environment: "Sandbox",
      originalTransactionId: "otid-x",
      bundleId: "com.evil",
    }, ["environment", "original_transaction", "bundle"]],
  ];
  for (const [label, over, reasons] of cases) {
    for (const existing of [null, { user_id: OWNER, store_event_at: null }]) {
      const f = fixture(existing);
      const res = await f.send(
        body({ data: { signedRenewalInfo: renewal(over) } }),
      );
      assert(res.status === 200, `${label}: status ${res.status}`);
      assert(f.upserts() === 1, `${label}: written`);
      const row = f.rows[0];
      assert(row.user_id === OWNER, `${label}: owner from the transaction`);
      assert(
        !JSON.stringify(row).toLowerCase().includes(OTHER),
        `${label}: third-account token stored: ${JSON.stringify(row)}`,
      );
      const payload = row.raw_payload as Record<string, unknown>;
      assert(payload.renewalInfo === null, `${label}: renewalInfo dropped`);
      assert(
        JSON.stringify(payload.renewalInfoRejected) ===
          JSON.stringify(reasons),
        `${label}: reasons ${JSON.stringify(payload.renewalInfoRejected)}`,
      );
      assert(
        (payload.transactionInfo as Record<string, unknown>)
          .originalTransactionId === "otid-1",
        `${label}: transactionInfo kept`,
      );
      assert(
        row.grace_period_expires_at === null,
        `${label}: grace from untrusted renewal`,
      );
      assert(row.auto_renew === false, `${label}: auto_renew from untrusted`);
    }
  }
});

Deno.test("YENI-76: a trusted renewal info is still stored and still sets grace and auto-renew", async () => {
  const f = fixture();
  const res = await f.send(
    body({
      data: {
        signedRenewalInfo: jws({
          originalTransactionId: "otid-1",
          productId: "lifeos.premium.monthly",
          autoRenewStatus: 1,
          gracePeriodExpiresDate: 4102444800000,
          environment: "Production",
          signedDate: 2000,
          appAccountToken: OWNER,
        }),
      },
    }),
  );
  assert(res.status === 200, `status ${res.status}`);
  const row = f.rows[0];
  const payload = row.raw_payload as Record<string, unknown>;
  assert(
    (payload.renewalInfo as Record<string, unknown>).appAccountToken === OWNER,
    "trusted renewal stored",
  );
  assert(!("renewalInfoRejected" in payload), "no rejection marker");
  assert(row.grace_period_expires_at !== null, "grace kept");
  assert(row.auto_renew === true, "auto_renew kept");
});

Deno.test("YENI-76: an untrusted renewal info in a failed write leaves no third-account token in the redrive payload", async () => {
  const f = fixture(null, { writeErrors: 1 });
  const res = await f.send(
    body({
      type: "EXPIRED",
      data: {
        signedRenewalInfo: jws({
          originalTransactionId: "otid-x",
          productId: "lifeos.premium.monthly",
          autoRenewStatus: 0,
          environment: "Production",
          signedDate: 2000,
          appAccountToken: OTHER,
        }),
      },
    }),
  );
  assert(res.status === 500, `status ${res.status}`);
  const err = f.events.find((e) => e.id === "uuid-1:error");
  assert(err, "error ledger row recorded");
  const redrive = err.fields.redrivePayload as Record<string, unknown>;
  assert(
    !JSON.stringify(redrive).toLowerCase().includes(OTHER),
    "third-account token in the redrive payload",
  );
  for (
    const k of [
      "store",
      "status",
      "original_transaction_id",
      "store_event_at",
      "grace_period_expires_at",
      "raw_payload",
    ]
  ) {
    assert(k in redrive, `redrive field ${k} kept`);
  }
  assert(redrive.auto_renew === false, "redrive auto_renew written false");
  const raw = redrive.raw_payload as Record<string, unknown>;
  assert(raw.renewalInfo === null, "redrive raw renewalInfo dropped");
  assert(
    JSON.stringify(raw.renewalInfoRejected) ===
      JSON.stringify(["original_transaction"]),
    `redrive reasons ${JSON.stringify(raw.renewalInfoRejected)}`,
  );
});

// Adversarial review of #620 (P2): a renewal info without an environment
// (older payloads) must not lose a paying user's grace period. As before it
// supplies no owner token, and that token is not stored.
Deno.test("YENI-76: a renewal info without an environment keeps grace and auto-renew but supplies and stores no token", async () => {
  const f = fixture();
  const res = await f.send(
    body({
      type: "DID_FAIL_TO_RENEW",
      subtype: "GRACE_PERIOD",
      tx: { appAccountToken: undefined },
      data: {
        signedRenewalInfo: jws({
          originalTransactionId: "otid-1",
          productId: "lifeos.premium.monthly",
          autoRenewStatus: 1,
          gracePeriodExpiresDate: 4102444800000,
          signedDate: 2000,
          appAccountToken: OTHER,
        }),
      },
    }),
  );
  assert(res.status === 200, `status ${res.status}`);
  const row = f.rows[0];
  assert(row.user_id === null, `owner from renewal token: ${row.user_id}`);
  assert(row.grace_period_expires_at !== null, "grace kept");
  assert(row.auto_renew === true, "auto_renew kept");
  const stored = JSON.parse(JSON.stringify(row));
  assert(
    !JSON.stringify(stored).toLowerCase().includes(OTHER),
    "renewal token stored",
  );
  const raw = stored.raw_payload as Record<string, unknown>;
  assert(
    (raw.renewalInfo as Record<string, unknown>).gracePeriodExpiresDate ===
      4102444800000,
    "rest of the renewal info stored",
  );
  assert(
    raw.renewalInfoTokenIgnored === "environment_missing",
    "marker for the ignored token",
  );
  assert(!("renewalInfoRejected" in raw), "not rejected");
});

Deno.test("concurrent first deliveries with different tokens: exactly one owner, the other is a conflict", async () => {
  const f = fixture();
  const [a, b] = await Promise.all([
    f.send(body({ uuid: "uuid-a", tx: { appAccountToken: OWNER } })),
    f.send(body({ uuid: "uuid-b", tx: { appAccountToken: OTHER } })),
  ]);
  const reasons = [(await a.json()).reason, (await b.json()).reason];
  assert(
    reasons.filter((r) => r === "owner_conflict").length === 1,
    "one conflict",
  );
  assert(f.upserts() === 1, "one write");
  const owner = f.db.get("otid-1")!.user_id;
  assert(owner === OWNER || owner === OTHER, "one owner");
  assert(
    f.gates.get("uuid-a") === "owner_conflict" ||
      f.gates.get("uuid-b") === "owner_conflict",
    "conflict recorded",
  );
});

Deno.test("an unbound row is claimed by the first verified token", async () => {
  const f = fixture({ user_id: null, store_event_at: null });
  const res = await f.send(body());
  assert(res.status === 200 && f.upserts() === 1, "claimed");
  assert(f.db.get("otid-1")!.user_id === OWNER, "owner bound");
});

Deno.test("a non-UUID appAccountToken is treated as absent, never as an owner", async () => {
  const f = fixture();
  await f.send(body({ tx: { appAccountToken: "x,user_id.neq.0" } }));
  assert(f.rows[0].user_id === null, "no owner from a malformed token");
});

Deno.test("allowed environments default to Production only", () => {
  const eq = (a: string[], b: string[]) => a.join() === b.join();
  assert(eq(parseAllowedEnvironments(undefined), ["Production"]), "unset");
  assert(eq(parseAllowedEnvironments(""), ["Production"]), "empty");
  assert(eq(parseAllowedEnvironments(" , bogus"), ["Production"]), "garbage");
  assert(eq(parseAllowedEnvironments("Sandbox"), ["Sandbox"]), "explicit");
  assert(
    eq(parseAllowedEnvironments("Production, Sandbox"), [
      "Production",
      "Sandbox",
    ]),
    "both",
  );
});

Deno.test("TEST notification naming another bundle or environment is refused", async () => {
  const f = fixture();
  const t = (data: Record<string, unknown> | undefined) =>
    f.send({
      signedPayload: jws({
        notificationType: "TEST",
        notificationUUID: "t-1",
        data,
      }),
    });
  assert(
    (await t({ bundleId: "com.evil", environment: "Production" })).status ===
      400,
    "bundle",
  );
  assert(
    (await t({ bundleId: BUNDLE, environment: "Sandbox" })).status === 400,
    "env",
  );
  assert(
    (await t({ bundleId: BUNDLE, environment: "Production" })).status === 200,
    "ours",
  );
  assert((await t(undefined)).status === 200, "no data is acked");
});

Deno.test("inner transaction without an environment is refused", async () => {
  const f = fixture();
  const res = await f.send(body({ tx: { environment: undefined } }));
  assert(res.status === 400, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
});

Deno.test("types without `data` (RESCIND_CONSENT etc.) are acked, logged in the ledger, state unchanged", async () => {
  const f = fixture();
  const res = await f.send({
    signedPayload: jws({
      notificationType: "RESCIND_CONSENT",
      notificationUUID: "uuid-r",
      appData: { bundleId: BUNDLE },
    }),
  });
  assert(res.status === 200, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
  assert(f.gates.get("uuid-r") === "ignored_no_data", "ledger row");
});

Deno.test("a data envelope without a transaction is ledgered, state unchanged", async () => {
  const f = fixture();
  const res = await f.send(body({ tx: null, type: "CONSUMPTION_REQUEST" }));
  assert(res.status === 200, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
  assert(f.gates.get("uuid-1") === "ignored_no_transaction", "ledger row");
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
  const f = fixture({ user_id: OWNER, store_event_at: null }, {
    lookupFails: true,
  });
  const res = await f.send(body());
  assert(res.status === 500, `status ${res.status}`);
  assert(f.upserts() === 0, "no write");
  assert(!f.gates.has("uuid-1"), "gate released");
});

Deno.test("lookup failure AND failed gate cleanup: Apple's retry is processed, not swallowed as a duplicate", async () => {
  const f = fixture({ user_id: OWNER, store_event_at: null }, {
    lookupFails: true,
    releaseFails: true,
  });
  const first = await f.send(body());
  assert(first.status === 500, `status ${first.status}`);
  assert(f.gates.get("uuid-1") === "received", "stale gate row remains");
  f.heal();
  const retry = await f.send(body());
  assert(retry.status === 200, `status ${retry.status}`);
  assert((await retry.json()).duplicate !== true, "not a duplicate");
  assert(f.upserts() === 1, "the retry applied the notification");
  assert(f.gates.get("uuid-1") === "applied", "now final");
});

Deno.test("a write that throws releases the gate and answers 500", async () => {
  const f = fixture();
  const handler = createAppleHandler({
    accountGone: () => Promise.resolve(false),
    bundleId: BUNDLE,
    allowedEnvironments: ["Production"],
    verifyJws: <T>(s: string) => Promise.resolve(JSON.parse(s.slice(3)) as T),
    findExisting: () => Promise.resolve(null),
    writeSubscription: () => Promise.reject(new Error("socket reset")),
    recordEvent: (id) => {
      f.gates.set(id, "received");
      return Promise.resolve("new" as const);
    },
    releaseEvent: (id) => {
      f.gates.delete(id);
      return Promise.resolve();
    },
    settleEvent: () => Promise.resolve(),
  });
  const res = await handler(
    new Request("https://x.test/", {
      method: "POST",
      body: JSON.stringify(body()),
    }),
  );
  assert(res.status === 500, `status ${res.status}`);
  assert(!f.gates.has("uuid-1"), "gate released");
});

Deno.test("YENI-45: deleted owner (FK 23503) -> unowned row, 200, no deleted id persisted", async () => {
  const f = fixture(null, { deletedOwners: [OWNER] });
  const res = await f.send(body());
  assert(res.status === 200, `status ${res.status}`);
  assert(f.rows.length === 1, "one NULL write");
  assert(f.rows[0].user_id === null, "row is unowned");
  assert(!JSON.stringify(f.rows[0]).includes(OWNER), "id absent from row");
  assert(f.gates.get("uuid-1") === "unattributed", "settled terminal");
  assert(
    f.events.every((e) => e.fields.outcome !== "error"),
    "no error ledger row",
  );
  // The "received" gate row exists (re-written NULL) and keeps no deleted id.
  assert(f.events.length >= 1, "gate row created despite the FK");
  assert(
    !JSON.stringify(f.events).includes(OWNER),
    "deleted id absent from ledger",
  );
});

Deno.test("YENI-45: deleted owner + non-FK write failure -> 500, :error ledger row persists without the deleted id", async () => {
  const f = fixture(null, {
    deletedOwners: [OWNER],
    writeErrors: 1,
    errorFirst: true,
  });
  const res = await f.send(body());
  assert(res.status === 500, `status ${res.status}`);
  assert(!f.gates.has("uuid-1"), "gate released");
  const err = f.events.find((e) => e.id === "uuid-1:error");
  assert(!!err, ":error ledger row persisted");
  assert(err.fields.userId === null, "ledger user_id null");
  const dump = JSON.stringify(f.events).toLowerCase();
  assert(!dump.includes(OWNER), "deleted id in no field of any ledger row");
  assert(
    (err.fields.redrivePayload as { user_id: unknown }).user_id === null,
    "redrive_payload.user_id null",
  );
});

Deno.test("YENI-45: insertLedgerRow redacts redrive_payload and detail on the NULL rewrite", async () => {
  const upper = OWNER.toUpperCase();
  const stored: Record<string, unknown>[] = [];
  const res = await insertLedgerRow((r: Record<string, unknown>) => {
    if (r.user_id) {
      return Promise.resolve({ error: { code: "23503", message: "fk" } });
    }
    stored.push(r);
    return Promise.resolve({ error: null });
  }, {
    user_id: OWNER as string | null,
    redrive_payload: {
      user_id: OWNER,
      original_transaction_id: "otid-1",
      raw_payload: { token: upper, nested: [OWNER] },
    },
    detail: { message: OWNER, n: 1 },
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
  assert(row.redrive_payload.original_transaction_id === "otid-1", "kept");
  assert(row.detail.n === 1, "unrelated detail kept");
  assert(
    !JSON.stringify(row).toLowerCase().includes(OWNER),
    "deleted id (any case) in no field",
  );
});

Deno.test("YENI-45: insertLedgerRow re-writes NULL once on 23503 only", async () => {
  const seen: (string | null)[] = [];
  const fkOnce = (r: { user_id: string | null }) => {
    seen.push(r.user_id);
    return Promise.resolve({
      error: r.user_id ? { code: "23503", message: "fk" } : null,
    });
  };
  const ok = await insertLedgerRow(fkOnce, { user_id: OWNER });
  assert(ok.error === null, "second attempt succeeds");
  assert(seen.length === 2 && seen[1] === null, "retried with user_id null");

  const twice: (string | null)[] = [];
  const res = await insertLedgerRow((r: { user_id: string | null }) => {
    twice.push(r.user_id);
    return Promise.resolve({ error: { code: "23503", message: "fk" } });
  }, { user_id: OWNER });
  assert(res.error?.code === "23503", "second 23503 is returned");
  assert(twice.length === 2, "no third attempt");

  let calls = 0;
  const other = await insertLedgerRow((_r: { user_id: string | null }) => {
    calls++;
    return Promise.resolve({ error: { code: "23505", message: "dup" } });
  }, { user_id: OWNER });
  assert(other.error?.code === "23505" && calls === 1, "non-FK not retried");

  assert(
    writeFailure({ message: "m", code: "23503" }).kind === "fk_owner_missing",
    "23503 maps to fk_owner_missing",
  );
  assert(
    writeFailure({ message: "fk_owner_missing", code: "23505" }).kind ===
      "error",
    "other codes (even with a telling message) do not map",
  );
});

Deno.test("YENI-45: redelivery for a deleted owner does not loop", async () => {
  const f = fixture(null, { deletedOwners: [OWNER] });
  assert((await f.send(body())).status === 200, "first");
  const again = await f.send(body());
  assert(again.status === 200, "second 200");
  assert((await again.json()).duplicate === true, "deduplicated");
  assert(f.rows.length === 1, "no second write");
  // Gate lost: a different notification UUID rewrites the same NULL row.
  assert((await f.send(body({ uuid: "uuid-2" }))).status === 200, "fresh uuid");
  assert(f.rows.every((r) => r.user_id === null), "all unowned");
});

Deno.test("YENI-45: failing NULL retry -> 500 + release, deleted id never in ledger/redrive", async () => {
  // First write FK-fails (no error consumed), the NULL retry hits a plain error.
  const f = fixture(null, { deletedOwners: [OWNER], writeErrors: 1 });
  const res = await f.send(body());
  assert(res.status === 500, `status ${res.status}`);
  assert(!f.gates.has("uuid-1"), "gate released");
  const err = f.events.find((e) => e.fields.outcome === "error");
  assert(!!err, "error ledger row");
  assert(err.fields.userId === null, "ledger user_id null");
  assert(
    !JSON.stringify(err.fields.redrivePayload).includes(OWNER),
    "redrive_payload free of deleted id",
  );
});

Deno.test("YENI-45: non-FK failure keeps old behaviour (500, release, owner kept)", async () => {
  const f = fixture(null, { writeErrors: 1 });
  const res = await f.send(body());
  assert(res.status === 500, `status ${res.status}`);
  assert(!f.gates.has("uuid-1"), "gate released");
  const err = f.events.find((e) => e.fields.outcome === "error");
  assert(err?.fields.userId === OWNER, "owner retained on plain failure");
});
