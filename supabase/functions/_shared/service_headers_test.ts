import { isSecretApiKey, serviceKeyHeaders } from "./service_headers.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

Deno.test("a new sb_secret_ key goes in apikey only, never as a bearer", () => {
  const h = serviceKeyHeaders("sb_secret_fixture");
  assert(h.apikey === "sb_secret_fixture", "apikey carries the key");
  assert(!("Authorization" in h) && !("authorization" in h), "no bearer");
  assert(Object.keys(h).length === 1, "nothing else is added");
});

Deno.test("a legacy JWT service key keeps both headers (behaviour unchanged)", () => {
  const h = serviceKeyHeaders("eyJ.fixture.legacy");
  assert(h.apikey === "eyJ.fixture.legacy", "apikey");
  assert(h.Authorization === "Bearer eyJ.fixture.legacy", "bearer");
});

Deno.test("only the sb_secret_ prefix selects the apikey-only form", () => {
  assert(isSecretApiKey("sb_secret_x"), "sb_secret_ is a secret key");
  for (const k of ["sb_publishable_x", "SB_SECRET_x", " sb_secret_x", "x"]) {
    assert(!isSecretApiKey(k), `${k} is not treated as a new secret key`);
  }
});
