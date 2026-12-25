// L2-167: the discovery data, the challenge that points at it, and the limit
// for calls at /token.
import {
  AUTHORIZATION_ENDPOINT,
  discoveryResponse,
  resourceMetadataUrl,
} from "./discovery.ts";
import { createMcpHandler } from "./handler.ts";
import {
  createTokenHandler,
  TOKEN_CALLS_PER_ADDRESS_PER_MINUTE,
  TOKEN_CALLS_PER_MINUTE,
} from "./token.ts";

function assert(c: unknown, m = "assertion failed"): asserts c {
  if (!c) throw new Error(m);
}
const resource = "https://fixture.invalid/functions/v1/mcp";
const get = (path: string, method = "GET") =>
  discoveryResponse(new Request(resource + path, { method }), resource);

Deno.test("the resource metadata names this target and its server", async () => {
  const res = get("/.well-known/oauth-protected-resource")!;
  const body = await res.json();
  assert(res.status === 200);
  assert(body.resource === resource);
  assert(
    JSON.stringify(body.authorization_servers) === JSON.stringify([resource]),
  );
  assert(body.scopes_supported.every((s: string) => s.startsWith("read:")));
  assert(JSON.stringify(body.bearer_methods_supported) === '["header"]');
});

Deno.test("the server metadata: code grant with S256 only, public client, the app approves", async () => {
  const res = get("/.well-known/oauth-authorization-server")!;
  const body = await res.json();
  assert(res.status === 200);
  assert(body.issuer === resource);
  assert(body.token_endpoint === `${resource}/token`);
  assert(body.authorization_endpoint === AUTHORIZATION_ENDPOINT);
  assert(
    AUTHORIZATION_ENDPOINT.startsWith("https://links.yulalab.com/lifeos/auth/"),
  );
  assert(JSON.stringify(body.response_types_supported) === '["code"]');
  assert(
    JSON.stringify(body.grant_types_supported) === '["authorization_code"]',
  );
  assert(JSON.stringify(body.code_challenge_methods_supported) === '["S256"]');
  assert(
    JSON.stringify(body.token_endpoint_auth_methods_supported) === '["none"]',
  );
  // No refresh token and no other grant is offered.
  assert(!JSON.stringify(body).includes("refresh"));
});

Deno.test("only GET, only the two paths; every other request goes on", () => {
  assert(get("/.well-known/oauth-protected-resource", "POST")!.status === 405);
  assert(get("") === null);
  assert(get("/token") === null);
  assert(get("/.well-known/openid-configuration") === null);
});

Deno.test("a refused token points at the discovery data, the same for every refusal", async () => {
  const handler = createMcpHandler({
    resource,
    resolve: () => Promise.resolve(null),
    recheck: () => Promise.resolve(null),
    log: () => Promise.resolve(),
  });
  const ask = (auth?: string) =>
    handler(
      new Request(resource, {
        method: "POST",
        headers: auth ? { authorization: auth } : {},
        body: "{}",
      }),
    );
  const none = await ask();
  const unknown = await ask(`Bearer lmcp_${"0".repeat(32)}.${"A".repeat(43)}`);
  const expected = `Bearer resource_metadata="${
    resourceMetadataUrl(resource)
  }"`;
  for (const res of [none, unknown]) {
    assert(res.status === 401);
    assert(res.headers.get("www-authenticate") === expected);
    assert((await res.text()) === '{"error":"unauthorized"}');
  }
});

function tokenFixture() {
  let t = 0;
  const calls: string[] = [];
  const handler = createTokenHandler({
    resource,
    redeem: (_code, clientId) => {
      calls.push(clientId);
      return Promise.resolve(null);
    },
  }, () => t);
  const post = (address: string | null, clientId = "client-a") =>
    handler(
      new Request(`${resource}/token`, {
        method: "POST",
        headers: {
          "content-type": "application/x-www-form-urlencoded",
          ...(address === null ? {} : { "x-forwarded-for": address }),
        },
        body: new URLSearchParams({
          grant_type: "authorization_code",
          code: "C".repeat(43),
          code_verifier: "v".repeat(43),
          client_id: clientId,
          redirect_uri: "https://client.example/cb",
          resource,
        }),
      }),
    );
  return { handler, post, calls, advance: (ms: number) => (t += ms) };
}

Deno.test("/token: one caller address gets a limited number of calls a minute, then 429 without the database", async () => {
  const f = tokenFixture();
  for (let i = 0; i < TOKEN_CALLS_PER_ADDRESS_PER_MINUTE; i++) {
    assert((await f.post("192.0.2.1, 10.0.0.1")).status === 400);
  }
  const over = await f.post("192.0.2.1");
  assert(over.status === 429);
  assert(over.headers.get("retry-after") === "60");
  assert((await over.json()).error === "temporarily_unavailable");
  assert(f.calls.length === TOKEN_CALLS_PER_ADDRESS_PER_MINUTE);
  // Another caller of the same client is not held by it.
  assert((await f.post("192.0.2.2")).status === 400);
  // Without an address all such calls share one window.
  for (let i = 0; i < TOKEN_CALLS_PER_ADDRESS_PER_MINUTE; i++) {
    await f.post(null);
  }
  assert((await f.post(null)).status === 429);
  // A minute later the first caller may try again.
  f.advance(60_000);
  assert((await f.post("192.0.2.1")).status === 400);
});

Deno.test("/token: all callers together are limited too, also with new addresses", async () => {
  const f = tokenFixture();
  let refused = 0;
  for (let i = 0; i < TOKEN_CALLS_PER_MINUTE + 5; i++) {
    if ((await f.post(`198.51.100.${i}`)).status === 429) refused++;
  }
  assert(refused === 5);
  assert(f.calls.length === TOKEN_CALLS_PER_MINUTE);
});

Deno.test("/token: one address over its own limit takes nothing from the limit of all callers", async () => {
  const f = tokenFixture();
  for (let i = 0; i < TOKEN_CALLS_PER_MINUTE + 10; i++) {
    await f.post("192.0.2.9");
  }
  assert(f.calls.length === TOKEN_CALLS_PER_ADDRESS_PER_MINUTE);
  // Others still reach the exchange.
  assert((await f.post("192.0.2.10")).status === 400);
  assert(f.calls.length === TOKEN_CALLS_PER_ADDRESS_PER_MINUTE + 1);
});
