// LIFE-192: the service key header shape follows the key. A new sb_secret_ key
// is not a JWT and must never be sent as `Authorization: Bearer`.
import { supabasePorts } from "./transport.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

function recording() {
  const calls: { url: string; headers: Headers }[] = [];
  const fetcher: typeof fetch = async (url, init) => {
    calls.push({ url: String(url), headers: new Headers(init?.headers) });
    return Response.json(null);
  };
  return { calls, fetcher };
}

Deno.test("sb_secret_ key: mcp RPCs carry apikey only, no Authorization", async () => {
  const { calls, fetcher } = recording();
  const d = supabasePorts(
    "https://fixture.invalid",
    "sb_secret_fixture",
    fetcher,
  );
  await d.resolve("0".repeat(32));
  await d.log("0".repeat(32), "tool", "normal", 0, "ok");
  assert(calls.length === 2, "resolve and log both called");
  assert(
    calls[0].url.endsWith("/mcp_resolve") && calls[1].url.endsWith("/mcp_log"),
  );
  for (const { headers } of calls) {
    assert(headers.get("apikey") === "sb_secret_fixture", "apikey");
    assert(
      headers.get("authorization") === null,
      "no bearer for a non-JWT key",
    );
  }
});

Deno.test("legacy JWT service key: mcp RPCs keep both headers (unchanged)", async () => {
  const { calls, fetcher } = recording();
  const d = supabasePorts(
    "https://fixture.invalid",
    "legacy.fixture.key",
    fetcher,
  );
  await d.resolve("0".repeat(32));
  const h = calls[0].headers;
  assert(h.get("apikey") === "legacy.fixture.key", "apikey");
  assert(h.get("authorization") === "Bearer legacy.fixture.key", "bearer");
});
