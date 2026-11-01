import * as jose from "https://deno.land/x/jose@v5.9.6/index.ts";
import { createPushOidcVerifier, type PushOidcConfiguration } from "./oidc.ts";

const audience = "https://lifeos.example/functions/v1/google-rtdn";
const email = "lifeos-push@example.iam.gserviceaccount.com";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

async function fixture(config?: Partial<PushOidcConfiguration>) {
  const keys = await jose.generateKeyPair("RS256");
  let verificationCalls = 0;
  const verifier = createPushOidcVerifier({
    audience,
    serviceAccountEmail: email,
    requireOidc: true,
    ...config,
  }, async (token, options) => {
    verificationCalls++;
    return (await jose.jwtVerify(token, keys.publicKey, options)).payload;
  });
  const signedToken = (
    claims: jose.JWTPayload = {},
    key: CryptoKey | jose.KeyLike = keys.privateKey,
  ) =>
    new jose.SignJWT({ email, email_verified: true, ...claims })
      .setProtectedHeader({ alg: "RS256" })
      .setIssuer(
        (claims.iss as string | undefined) ?? "https://accounts.google.com",
      )
      .setAudience((claims.aud as string | undefined) ?? audience)
      .setExpirationTime(claims.exp ?? "5m")
      .sign(key);
  const request = (token?: string) =>
    new Request("https://lifeos.example/google-rtdn", {
      method: "POST",
      ...(token === undefined
        ? {}
        : { headers: { authorization: `Bearer ${token}` } }),
    });
  return {
    verifier,
    signedToken,
    request,
    verificationCalls: () => verificationCalls,
  };
}

Deno.test("missing push identity configuration rejects an otherwise signed Google token", async () => {
  const f = await fixture({ audience: "", serviceAccountEmail: "" });
  const token = await f.signedToken({
    aud: "https://other.example",
    email: "other@example.com",
  });
  assert(
    await f.verifier(f.request(token)) === "oidc_configuration_missing",
    "no configured authorization identity",
  );
  assert(
    f.verificationCalls() === 0,
    "configuration rejection precedes JWT/network work",
  );
});

Deno.test("either missing audience or missing service account fails closed", async () => {
  for (
    const config of [{ audience: "" }, { serviceAccountEmail: "" }, {
      audience: "   ",
    }]
  ) {
    const f = await fixture(config);
    assert(
      await f.verifier(f.request(await f.signedToken())) ===
        "oidc_configuration_missing",
      "both expected claims are mandatory",
    );
  }
});

Deno.test("the old explicit OIDC disable flag cannot admit an unauthenticated push", async () => {
  const f = await fixture({
    audience: "",
    serviceAccountEmail: "",
    requireOidc: false,
  });
  assert(
    await f.verifier(f.request()) === "oidc_configuration_missing",
    "no public unauthenticated write mode",
  );
});

Deno.test("configured signature, issuer, audience and verified push identity accept legitimate delivery", async () => {
  const f = await fixture();
  for (const issuer of ["https://accounts.google.com", "accounts.google.com"]) {
    assert(
      await f.verifier(f.request(await f.signedToken({ iss: issuer }))) ===
        null,
      "valid configured caller",
    );
  }
  assert(f.verificationCalls() === 2, "real JWT verifier exercised");
});

Deno.test("legacy disable flag with configured identity still requires a valid token", async () => {
  const f = await fixture({ requireOidc: false });
  assert(
    await f.verifier(f.request()) === "missing_oidc_token",
    "flag cannot disable authentication",
  );
  assert(
    await f.verifier(f.request(await f.signedToken())) === null,
    "configured legitimate delivery remains available",
  );
});

Deno.test("foreign audience, email, issuer, expired and unverified identities are rejected", async () => {
  const f = await fixture();
  for (
    const claims of [
      { aud: "https://other.example" },
      { email: "other@example.iam.gserviceaccount.com" },
      { email_verified: false },
      { iss: "https://other.example" },
      { exp: 1 },
    ]
  ) {
    assert(
      await f.verifier(f.request(await f.signedToken(claims))) !== null,
      "foreign or stale caller",
    );
  }
  const foreignKeys = await jose.generateKeyPair("RS256");
  assert(
    await f.verifier(
      f.request(await f.signedToken({}, foreignKeys.privateKey)),
    ) === "oidc_verify_failed",
    "foreign signature",
  );
});

Deno.test("missing, empty and malformed bearer tokens are rejected before JWT work", async () => {
  const f = await fixture();
  assert(
    await f.verifier(f.request()) === "missing_oidc_token",
    "missing header",
  );
  // Fetch Headers normalizes the trailing whitespace in "Bearer ". Either
  // malformed-header rejection is safe; no JWT work may happen yet.
  assert(await f.verifier(f.request("")) !== null, "empty token");
  assert(
    f.verificationCalls() === 0,
    "missing and empty headers do no JWT work",
  );
  assert(
    await f.verifier(f.request("not-a-jwt")) === "oidc_verify_failed",
    "invalid JWT",
  );
});
