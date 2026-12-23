// LIFE-192: the service key header shape follows the key. A new sb_secret_ key
// is not a JWT and must never be sent as `Authorization: Bearer`.
import { supabasePorts } from "./transport.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const policy = {
  version: "p1",
  daily_budget_nano_usd: 1,
  monthly_budget_nano_usd: 1,
};

function recording() {
  const calls: { url: string; headers: Headers }[] = [];
  const fetcher: typeof fetch = async (url, init) => {
    calls.push({ url: String(url), headers: new Headers(init?.headers) });
    return Response.json(policy);
  };
  return { calls, fetcher };
}

Deno.test("sb_secret_ key: RPC carries apikey only, no Authorization", async () => {
  const { calls, fetcher } = recording();
  const d = supabasePorts(
    "https://fixture.invalid",
    "sb_secret_fixture",
    fetcher,
  );
  await d.policy();
  assert(calls.length === 1 && calls[0].url.endsWith("/ai_gateway_policy"));
  const h = calls[0].headers;
  assert(h.get("apikey") === "sb_secret_fixture", "apikey");
  assert(h.get("authorization") === null, "no bearer for a non-JWT key");
  assert(h.get("content-type") === "application/json", "content type kept");
});

Deno.test("legacy JWT service key: RPC keeps both headers (unchanged)", async () => {
  const { calls, fetcher } = recording();
  const d = supabasePorts(
    "https://fixture.invalid",
    "legacy.fixture.key",
    fetcher,
  );
  await d.policy();
  const h = calls[0].headers;
  assert(h.get("apikey") === "legacy.fixture.key", "apikey");
  assert(h.get("authorization") === "Bearer legacy.fixture.key", "bearer");
});

Deno.test("user verification never sends the service key as the bearer", async () => {
  const calls: Headers[] = [];
  const fetcher: typeof fetch = async (_url, init) => {
    calls.push(new Headers(init?.headers));
    return new Response("{}", { status: 401 });
  };
  const userToken = "a.b.c".padEnd(40, "x");
  for (const key of ["sb_secret_fixture", "legacy.fixture.key"]) {
    const d = supabasePorts("https://fixture.invalid", key, fetcher);
    await d.authenticate(
      new Request("https://fixture.invalid", {
        headers: { authorization: `Bearer ${userToken}` },
      }),
    );
  }
  assert(calls.length === 2, "one Auth call per key");
  for (const h of calls) {
    assert(h.get("authorization") === `Bearer ${userToken}`, "caller's token");
  }
  assert(calls[0].get("apikey") === "sb_secret_fixture", "apikey is the key");
});
