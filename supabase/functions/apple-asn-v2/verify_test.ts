import * as jose from "https://deno.land/x/jose@v5.9.6/index.ts";
import * as x509 from "https://esm.sh/@peculiar/x509@1.12.3";
import {
  APPLE_INTERMEDIATE_OID,
  APPLE_LEAF_OID,
  verifyAppleJws,
} from "./verify.ts";

// Chains are generated here with a TEST root injected as the trust anchor, so
// the real Apple root is never needed and no real key material is involved.

const alg = { name: "ECDSA", namedCurve: "P-256", hash: "SHA-256" };
const marker = (oid: string) =>
  new x509.Extension(oid, false, new Uint8Array([0x05, 0x00]));

async function keys() {
  return await crypto.subtle.generateKey(alg, true, ["sign", "verify"]);
}

async function pem(cert: x509.X509Certificate) {
  return cert.toString("pem");
}

async function build(opts: {
  leafOid?: boolean;
  interOid?: boolean;
  leafSignedByRogue?: boolean;
}) {
  const now = Date.now();
  const nb = new Date(now - 86_400_000), na = new Date(now + 86_400_000);
  const rootK = await keys(), interK = await keys(), leafK = await keys();
  const rogueK = await keys();
  const root = await x509.X509CertificateGenerator.createSelfSigned({
    serialNumber: "01",
    name: "CN=Test Root",
    notBefore: nb,
    notAfter: na,
    signingAlgorithm: alg,
    keys: rootK,
  });
  const inter = await x509.X509CertificateGenerator.create({
    serialNumber: "02",
    subject: "CN=Test Inter",
    issuer: root.subject,
    notBefore: nb,
    notAfter: na,
    signingAlgorithm: alg,
    publicKey: interK.publicKey,
    signingKey: rootK.privateKey,
    extensions: opts.interOid === false ? [] : [marker(APPLE_INTERMEDIATE_OID)],
  });
  const leaf = await x509.X509CertificateGenerator.create({
    serialNumber: "03",
    subject: "CN=Test Leaf",
    issuer: inter.subject,
    notBefore: nb,
    notAfter: na,
    signingAlgorithm: alg,
    publicKey: leafK.publicKey,
    signingKey: opts.leafSignedByRogue ? rogueK.privateKey : interK.privateKey,
    extensions: opts.leafOid === false ? [] : [marker(APPLE_LEAF_OID)],
  });
  const b64 = (c: x509.X509Certificate) =>
    btoa(String.fromCharCode(...new Uint8Array(c.rawData)));
  const token = await new jose.SignJWT({ hello: "world" })
    .setProtectedHeader({ alg: "ES256", x5c: [b64(leaf), b64(inter), b64(root)] })
    .sign(leafK.privateKey);
  return { token, rootPem: await pem(root) };
}

async function rejects(p: Promise<unknown>, code: string) {
  try {
    await p;
  } catch (e) {
    if (String((e as Error).message) === code) return;
    throw new Error(`expected ${code}, got ${(e as Error).message}`);
  }
  throw new Error(`expected ${code}, but it verified`);
}

Deno.test("a well-formed chain with Apple markers verifies", async () => {
  const c = await build({});
  const p = await verifyAppleJws<{ hello: string }>(c.token, {
    rootPem: c.rootPem,
  });
  if (p.hello !== "world") throw new Error("payload");
});

Deno.test("forged chain: root is not Apple's pinned root", async () => {
  const c = await build({});
  // Default options use the real Apple root, which this chain does not carry.
  await rejects(verifyAppleJws(c.token), "jws_root_mismatch");
});

Deno.test("leaf without the Apple OID is rejected", async () => {
  const c = await build({ leafOid: false });
  await rejects(
    verifyAppleJws(c.token, { rootPem: c.rootPem }),
    "jws_leaf_missing_apple_oid",
  );
});

Deno.test("intermediate without the Apple OID is rejected", async () => {
  const c = await build({ interOid: false });
  await rejects(
    verifyAppleJws(c.token, { rootPem: c.rootPem }),
    "jws_intermediate_missing_apple_oid",
  );
});

Deno.test("leaf not signed by the intermediate is rejected", async () => {
  const c = await build({ leafSignedByRogue: true });
  await rejects(
    verifyAppleJws(c.token, { rootPem: c.rootPem }),
    "jws_leaf_not_signed_by_intermediate",
  );
});

Deno.test("expired chain is rejected", async () => {
  const c = await build({});
  await rejects(
    verifyAppleJws(c.token, {
      rootPem: c.rootPem,
      now: new Date(Date.now() + 10 * 86_400_000),
    }),
    "jws_cert_expired",
  );
});
