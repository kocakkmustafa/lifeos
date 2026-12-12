import {
  createDeleteAccountHandler,
  type DeleteAccountDependencies,
} from "./handler.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

const USER = "11111111-1111-1111-1111-111111111111";

function setup(allowedOrigins: string[] = []) {
  const calls = { cleanup: 0, intent: 0 };
  const deps: DeleteAccountDependencies = {
    allowedOrigins,
    authenticate: (h) =>
      Promise.resolve(
        h === "Bearer good" ? { userId: USER } : { error: "bad" },
      ),
    prepareIntent: () => {
      calls.intent++;
      return Promise.resolve({ kind: "ready" as const });
    },
    deleteDataThenAuth: () => {
      calls.cleanup++;
      return Promise.resolve({ completed: true as const, tablesProcessed: 3 });
    },
    completeReceipt: () => Promise.resolve(true),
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
      // deno-lint-ignore no-explicit-any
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
      // deno-lint-ignore no-explicit-any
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
