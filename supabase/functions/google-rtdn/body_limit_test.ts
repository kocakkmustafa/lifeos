import { createRtdnHandler, type RtdnDependencies } from "./handler.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

function setup() {
  let writes = 0;
  let oidcCalls = 0;
  const deps: RtdnDependencies = {
    claimantGone: () => Promise.resolve(false),
    packageName: "com.mustafakaankocak.lifeos",
    verifyPushOidc: () => {
      oidcCalls++;
      return Promise.resolve(null);
    },
    fetchPurchase: () => Promise.reject(new Error("must not be called")),
    upsertSubscription: () => {
      writes++;
      return Promise.resolve({ error: null });
    },
    recordEvent: () => Promise.resolve("new"),
    releaseEvent: () => Promise.resolve(),
    completeEvent: () => Promise.resolve(),
  };
  return {
    handler: createRtdnHandler(deps),
    writes: () => writes,
    oidcCalls: () => oidcCalls,
  };
}

Deno.test("oversize body with honest Content-Length → 413, nothing written", async () => {
  const f = setup();
  const res = await f.handler(
    new Request("http://localhost/google-rtdn", {
      method: "POST",
      headers: { "content-length": String(70 * 1024) },
      body: "x".repeat(70 * 1024),
    }),
  );
  assert(res.status === 413, `status ${res.status}`);
  assert((await res.json()).error === "payload_too_large", "error code");
  assert(f.writes() === 0, "no write");
});

Deno.test("oversize chunked body without Content-Length → 413", async () => {
  const f = setup();
  const chunk = new TextEncoder().encode("x".repeat(16 * 1024));
  let sent = 0;
  const stream = new ReadableStream<Uint8Array>({
    pull(controller) {
      if (sent++ < 8) controller.enqueue(chunk);
      else controller.close();
    },
  });
  const res = await f.handler(
    new Request("http://localhost/google-rtdn", {
      method: "POST",
      body: stream,
      // deno-lint-ignore no-explicit-any -- `duplex` is missing in the RequestInit type
      duplex: "half",
    } as any),
  );
  assert(res.status === 413, `status ${res.status}`);
  assert(f.writes() === 0, "no write");
});

Deno.test("an unauthenticated caller is refused before the body is read", async () => {
  let oidc = 0;
  const handler = createRtdnHandler({
    claimantGone: () => Promise.resolve(false),
    packageName: "x",
    verifyPushOidc: () => {
      oidc++;
      return Promise.resolve("oidc_verify_failed");
    },
    fetchPurchase: () => Promise.reject(new Error("no")),
    upsertSubscription: () => Promise.resolve({ error: null }),
    recordEvent: () => Promise.resolve("new"),
    releaseEvent: () => Promise.resolve(),
    completeEvent: () => Promise.resolve(),
  });
  const res = await handler(
    new Request("http://localhost/", {
      method: "POST",
      body: "x".repeat(70 * 1024),
    }),
  );
  assert(res.status === 401 && oidc === 1, `status ${res.status}`);
});
