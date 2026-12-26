import {
  createDeleteAccountHandler,
  type DeleteAccountDependencies,
} from "./handler.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

const USER = "11111111-1111-1111-1111-111111111111";

type Session = { authAgeSeconds: number | null; isAnonymous: boolean };

function setup(
  allowedOrigins: string[] = [],
  session: Session = { authAgeSeconds: 30, isAnonymous: false },
) {
  const calls = { cleanup: 0, intent: 0, receipt: 0 };
  const deps: DeleteAccountDependencies = {
    allowedOrigins,
    authenticate: (h) =>
      Promise.resolve(
        h === "Bearer good" ? { userId: USER, ...session } : { error: "bad" },
      ),
    prepareIntent: () => {
      calls.intent++;
      return Promise.resolve({ kind: "ready" as const });
    },
    deleteDataThenAuth: () => {
      calls.cleanup++;
      return Promise.resolve({ completed: true as const, tablesProcessed: 3 });
    },
    completeReceipt: () => {
      calls.receipt++;
      return Promise.resolve(true);
    },
  };
  const handler = createDeleteAccountHandler(deps);
  const post = (body: BodyInit | null, headers: Record<string, string> = {}) =>
    handler(
      new Request("https://x.test/delete-account", {
        method: "POST",
        headers: { authorization: "Bearer good", ...headers },
        body,
      }),
    );
  return { handler, post, calls };
}

Deno.test("oversize body (Content-Length) → 413 and nothing is deleted", async () => {
  const f = setup();
  const payload = JSON.stringify({
    idempotencyKey: "k".repeat(16),
    pad: "x".repeat(5000),
  });
  const res = await f.post(payload, {
    "content-length": String(payload.length),
  });
  assert(res.status === 413, `status ${res.status}`);
  assert((await res.json()).error === "payload_too_large", "error code");
  assert(f.calls.cleanup === 0 && f.calls.intent === 0, "no deletion");
});

Deno.test("oversize chunked body without Content-Length → 413, nothing deleted", async () => {
  const f = setup();
  const chunk = new TextEncoder().encode("x".repeat(1024));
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
      headers: { authorization: "Bearer good" },
      body: stream,
      // deno-lint-ignore no-explicit-any -- `duplex` is missing in the RequestInit type
      duplex: "half",
    } as any),
  );
  assert(res.status === 413, `status ${res.status}`);
  assert(f.calls.cleanup === 0, "no deletion");
});

Deno.test("an unauthenticated caller gets 401 before any body read", async () => {
  const f = setup();
  const res = await f.handler(
    new Request("https://x.test/", {
      method: "POST",
      body: "x".repeat(9000),
    }),
  );
  assert(res.status === 401, `status ${res.status}`);
});

Deno.test("old clients: empty body and invalid key still delete (backward compatible)", async () => {
  const f = setup();
  assert((await f.post(null)).status === 200, "empty body");
  assert((await f.post("not json")).status === 200, "non-JSON body");
  assert(
    (await f.post(JSON.stringify({ idempotencyKey: "short" }))).status === 200,
    "invalid key",
  );
  assert(f.calls.intent === 0 && f.calls.cleanup === 3, "no intent, 3 deletes");
});

Deno.test("a valid idempotency key goes through the intent step", async () => {
  const f = setup();
  const res = await f.post(JSON.stringify({ idempotencyKey: "abcdefgh1234" }));
  assert(res.status === 200, `status ${res.status}`);
  assert(f.calls.intent === 1, "intent prepared");
});

Deno.test("CORS: no wildcard and no CORS headers by default", async () => {
  const f = setup();
  const res = await f.post(null, { origin: "https://evil.example" });
  assert(res.status === 200, `status ${res.status}`);
  assert(!res.headers.has("access-control-allow-origin"), "no ACAO header");
});

Deno.test("CORS: preflight from an unlisted origin gets no allow headers", async () => {
  const f = setup(["https://app.example"]);
  const res = await f.handler(
    new Request("https://x.test/", {
      method: "OPTIONS",
      headers: { origin: "https://evil.example" },
    }),
  );
  assert(!res.headers.has("access-control-allow-origin"), "no ACAO header");
});

Deno.test("CORS: a listed origin is echoed exactly, never *", async () => {
  const f = setup(["https://app.example"]);
  const pre = await f.handler(
    new Request("https://x.test/", {
      method: "OPTIONS",
      headers: { origin: "https://app.example" },
    }),
  );
  assert(
    pre.headers.get("access-control-allow-origin") === "https://app.example",
    "preflight echoes origin",
  );
  assert(pre.headers.get("vary") === "Origin", "Vary: Origin");
  const res = await f.post(null, { origin: "https://app.example" });
  assert(
    res.headers.get("access-control-allow-origin") === "https://app.example",
    "response echoes origin",
  );
});

Deno.test("CORS: the 413 response carries the same CORS policy", async () => {
  const f = setup(["https://app.example"]);
  const res = await f.post("x".repeat(5000), { origin: "https://app.example" });
  assert(res.status === 413, `status ${res.status}`);
  assert(
    res.headers.get("access-control-allow-origin") === "https://app.example",
    "413 echoes origin",
  );
});

Deno.test("a body stream that errors while being read → 400, nothing deleted", async () => {
  const f = setup();
  const stream = new ReadableStream<Uint8Array>({
    start(controller) {
      controller.enqueue(new TextEncoder().encode('{"idempotencyKey":'));
      controller.error(new Error("connection reset"));
    },
  });
  const res = await f.handler(
    new Request("https://x.test/", {
      method: "POST",
      headers: { authorization: "Bearer good" },
      body: stream,
      // deno-lint-ignore no-explicit-any -- `duplex` is missing in the RequestInit type
      duplex: "half",
    } as any),
  );
  assert(res.status === 400, `status ${res.status}`);
  assert(f.calls.cleanup === 0 && f.calls.intent === 0, "no deletion");
});

Deno.test("an unparseable (non-JSON) body still falls back to keyless deletion", async () => {
  const f = setup();
  const res = await f.post("not json");
  assert(res.status === 200, `status ${res.status}`);
  assert(f.calls.cleanup === 1 && f.calls.intent === 0, "keyless delete");
});

Deno.test("CORS: a '*' allowlist entry is never honoured, even for Origin: *", async () => {
  const f = setup(["*", "https://app.example"]);
  for (const origin of ["*", "https://evil.example"]) {
    const res = await f.post(null, { origin });
    assert(
      res.headers.get("access-control-allow-origin") === null,
      `no ACAO for ${origin}`,
    );
  }
  const ok = await f.post(null, { origin: "https://app.example" });
  assert(
    ok.headers.get("access-control-allow-origin") === "https://app.example",
    "exact origin still echoed",
  );
});

// LIFE-181: deletion needs a sign-in no older than 10 minutes.
// A valid-length idempotency key (8–128 chars); not a credential.
const KEYED = JSON.stringify({ idempotencyKey: "k".repeat(12) });

async function assertReauth(res: Response, f: ReturnType<typeof setup>) {
  assert(res.status === 403, `status ${res.status}`);
  const body = await res.json();
  assert(body.error === "reauthentication_required", `error ${body.error}`);
  assert(body.max_auth_age_seconds === 600, `max ${body.max_auth_age_seconds}`);
  assert(
    f.calls.intent === 0 && f.calls.cleanup === 0 && f.calls.receipt === 0,
    `no side effect ${JSON.stringify(f.calls)}`,
  );
}

Deno.test("LIFE-181: sign-in 9 min 59 s ago → deletion proceeds", async () => {
  const f = setup([], { authAgeSeconds: 599, isAnonymous: false });
  const res = await f.post(KEYED);
  assert(res.status === 200, `status ${res.status}`);
  assert(f.calls.cleanup === 1 && f.calls.receipt === 1, "deleted");
});

Deno.test("LIFE-181: sign-in exactly 10 min ago → deletion proceeds", async () => {
  const f = setup([], { authAgeSeconds: 600, isAnonymous: false });
  assert((await f.post(KEYED)).status === 200, "600 s is still fresh");
});

Deno.test("LIFE-181: sign-in 10 min 1 s ago → 403, no receipt, no RPC, no auth delete", async () => {
  const f = setup([], { authAgeSeconds: 601, isAnonymous: false });
  await assertReauth(await f.post(KEYED), f);
});

Deno.test("LIFE-181: stale session without a key (old client) → 403 too", async () => {
  const f = setup([], { authAgeSeconds: 3600, isAnonymous: false });
  await assertReauth(await f.post(null), f);
});

Deno.test("LIFE-181: unreadable sign-in age (no amr) → 403 (fail closed)", async () => {
  const f = setup([], { authAgeSeconds: null, isAnonymous: false });
  await assertReauth(await f.post(KEYED), f);
});

Deno.test("LIFE-181: freshness is checked before the body is read (oversize → 403, not 413)", async () => {
  const f = setup([], { authAgeSeconds: 601, isAnonymous: false });
  await assertReauth(await f.post("x".repeat(5000)), f);
});

Deno.test("LIFE-181: the 403 carries the same CORS policy", async () => {
  const f = setup(["https://app.example"], {
    authAgeSeconds: 601,
    isAnonymous: false,
  });
  const res = await f.post(KEYED, { origin: "https://app.example" });
  assert(
    res.headers.get("access-control-allow-origin") === "https://app.example",
    "403 echoes origin",
  );
  await assertReauth(res, f);
});

Deno.test("LIFE-181: an anonymous user is exempt, even with an old or unreadable age", async () => {
  for (const age of [601, 86_400, null]) {
    const f = setup([], { authAgeSeconds: age, isAnonymous: true });
    const res = await f.post(KEYED);
    assert(res.status === 200, `age ${age}: status ${res.status}`);
    assert(f.calls.cleanup === 1, `age ${age}: deleted`);
  }
});

Deno.test("LIFE-181: an invalid token is still 401, not 403", async () => {
  const f = setup([], { authAgeSeconds: 601, isAnonymous: false });
  const res = await f.post(KEYED, { authorization: "Bearer bad" });
  assert(res.status === 401, `status ${res.status}`);
  assert(f.calls.cleanup === 0, "no deletion");
});
