// L2-166: the token endpoint without a database. The cases against a real one
// are in refusals_local_test.ts.
import { createTokenHandler, Redeemed } from "./token.ts";

function assert(c: unknown, m = "assertion failed"): asserts c {
  if (!c) throw new Error(m);
}
const read = async (name: string) =>
  JSON.parse(
    await Deno.readTextFile(new URL(`./testdata/${name}`, import.meta.url)),
  );
const resource = "https://fixture.invalid/functions/v1/mcp";

async function fixture(over: Partial<Redeemed> = {}) {
  const grant = await read("code_grant.json");
  const sample = await read("dart_envelope.json");
  const calls: string[][] = [];
  const handler = createTokenHandler({
    resource,
    redeem: (...a) => {
      calls.push(a);
      return Promise.resolve({
        tokenId: sample.token.slice(5, 37),
        wrappedKey: grant.wrappedKey.join(""),
        categories: ["health", "life"],
        expiresIn: 900,
        ...over,
      });
    },
  });
  const form: Record<string, string> = {
    grant_type: "authorization_code",
    code: grant.code,
    code_verifier: grant.codeVerifier,
    client_id: "c-1",
    redirect_uri: "https://client.example/cb",
    resource,
  };
  const post = (body: BodyInit, headers: Record<string, string> = {}) =>
    handler(
      new Request("https://x/mcp/token", { method: "POST", body, headers }),
    );
  return { handler, calls, form, post, grant, sample };
}

Deno.test("the fixed example opens: code and verifier leave only as digests", async () => {
  const { calls, form, post, grant, sample } = await fixture();
  const res = await post(new URLSearchParams(form));
  const body = await res.json();
  assert(res.status === 200 && body.access_token === sample.token);
  assert(body.scope === "read:health read:life" && body.expires_in === 900);
  assert(res.headers.get("cache-control") === "no-store");
  assert(calls.length === 1 && calls[0][3] === grant.codeChallenge);
  assert(/^[0-9a-f]{64}$/.test(calls[0][0]));
  assert(
    !calls[0].includes(form.code) && !calls[0].includes(grant.codeVerifier),
  );
});

Deno.test("a malformed request never reaches the database", async () => {
  const { handler, calls, form, post } = await fixture();
  assert((await handler(new Request("https://x/mcp/token"))).status === 405);
  const status = async (r: Promise<Response>, code: number, error: string) => {
    const res = await r;
    assert(res.status === code && (await res.json()).error === error, error);
  };
  await status(
    post(JSON.stringify(form), { "content-type": "application/json" }),
    400,
    "invalid_request",
  );
  await status(
    post(new URLSearchParams({ ...form, more: "x".repeat(5000) })),
    413,
    "invalid_request",
  );
  await status(
    post(new URLSearchParams({ ...form, code: "short" })),
    400,
    "invalid_grant",
  );
  for (
    const odd of [
      { client_id: "a\u0000b" },
      { client_id: "x".repeat(65) },
      { redirect_uri: "https://client.example/cb\u0000" },
      { redirect_uri: "https://" + "x".repeat(500) },
    ] as Record<string, string>[]
  ) {
    await status(
      post(new URLSearchParams({ ...form, ...odd })),
      400,
      "invalid_grant",
    );
  }
  for (const name of Object.keys(form)) {
    const { [name]: _, ...rest } = form;
    await status(post(new URLSearchParams(rest)), 400, "invalid_request");
  }
  assert(calls.length === 0);
});

Deno.test("a key sealed for another token is a refusal, an outage a 503", async () => {
  const wrong = await fixture({ tokenId: "f".repeat(32) });
  const res = await wrong.post(new URLSearchParams(wrong.form));
  assert(res.status === 400 && (await res.json()).error === "invalid_grant");
  const down = createTokenHandler({
    resource,
    redeem: () => Promise.reject(new Error("database_unavailable")),
  });
  const out = await down(
    new Request("https://x/mcp/token", {
      method: "POST",
      body: new URLSearchParams(wrong.form),
    }),
  );
  assert(out.status === 503);
});
