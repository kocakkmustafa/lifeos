// Apple JWS verification (App Store Server Notifications V2).
//
// Apple signs notifications with an ECDSA leaf certificate; the JWS header
// `x5c` carries the full chain: [leaf, intermediate, Apple Root CA G3]. The
// trust contract is FAIL-CLOSED and validates the WHOLE chain:
//
//   1. x5c MUST be exactly [leaf, intermediate, root] (length === 3).
//   2. The root (x5c[2]) MUST match Apple's embedded Root CA G3 byte-for-byte
//      (trust-anchor pinning).
//   3. Each certificate's signature MUST verify against its issuer's public
//      key:  leaf ⟵ intermediate ⟵ root.
//   4. Every certificate MUST be within its notBefore/notAfter validity window.
//   5. The leaf MUST carry Apple's marker OID 1.2.840.113635.100.6.11.1 and the
//      intermediate 1.2.840.113635.100.6.2.1 (LIFE-170). Without them any
//      certificate Apple's intermediate ever issued — e.g. for another Apple
//      programme — would be accepted as a notification signer.
//   6. Only THEN do we trust the leaf public key to verify the JWS signature.
//
// Any failure throws → the caller does not upsert (fail-closed).

import * as jose from "npm:jose@5.9.6";
// npm specifier: integrity comes from the npm registry, not from a CDN rebuild
// (LIFE-241: esm.sh served a transitive module whose hash no longer matched).
import * as x509 from "npm:@peculiar/x509@1.12.3";

// ─── Apple Root CA G3 (PEM) ──────────────────────────────────────────────────
// Distributed by Apple at https://www.apple.com/certificateauthority/
// Embedded as a constant so the function has no runtime fetch dependency.
export const APPLE_ROOT_CA_G3_PEM = `-----BEGIN CERTIFICATE-----
MIICQzCCAcmgAwIBAgIILcX8iNLFS5UwCgYIKoZIzj0EAwMwZzEbMBkGA1UEAwwS
QXBwbGUgUm9vdCBDQSAtIEczMSYwJAYDVQQLDB1BcHBsZSBDZXJ0aWZpY2F0aW9u
IEF1dGhvcml0eTETMBEGA1UECgwKQXBwbGUgSW5jLjELMAkGA1UEBhMCVVMwHhcN
MTQwNDMwMTgxOTA2WhcNMzkwNDMwMTgxOTA2WjBnMRswGQYDVQQDDBJBcHBsZSBS
b290IENBIC0gRzMxJjAkBgNVBAsMHUFwcGxlIENlcnRpZmljYXRpb24gQXV0aG9y
aXR5MRMwEQYDVQQKDApBcHBsZSBJbmMuMQswCQYDVQQGEwJVUzB2MBAGByqGSM49
AgEGBSuBBAAiA2IABJjpLz1AcqTtkyJygRMc3RCV8cWjTnHcFBbZDuWmBSp3ZHtf
TjjTuxxEtX/1H7YyYl3J6YRbTzBPEVoA/VhYDKX1DyxNB0cTddqXl5dvMVztK517
IDvYuVTZXpmkOlEKMaNCMEAwHQYDVR0OBBYEFLuw3qFYM4iapIqZ3r6966/ayySr
MA8GA1UdEwEB/wQFMAMBAf8wDgYDVR0PAQH/BAQDAgEGMAoGCCqGSM49BAMDA2gA
MGUCMQCD6cHEFl4aXTQY2e3v9GwOAEZLuN+yRhHFD/3meoyhpmvOwgPUnPWTxnS4
at+qIxUCMG1mihDK1A3UT82NQz60imOlM27jbdoXt2QfyFMm+YhidDkLF1vLUagM
6BgD56KyKA==
-----END CERTIFICATE-----`;

/** Marker extension on the leaf certificate Apple signs notifications with. */
export const APPLE_LEAF_OID = "1.2.840.113635.100.6.11.1";
/** Marker extension on the intermediate that issues those leaves. */
export const APPLE_INTERMEDIATE_OID = "1.2.840.113635.100.6.2.1";

/** How far Apple's clock may run ahead of ours for a copy signed just now. */
const SIGNED_DATE_SKEW_MS = 5 * 60_000;

export interface VerifyOptions {
  /** Pinned trust anchor (PEM). Tests inject their own; production never does. */
  rootPem?: string;
  /** Clock for the validity-window check. */
  now?: Date;
  /**
   * L2-181: check the certificates at the payload's own `signedDate` instead of
   * now. Only for a transaction kept on the buyer's device: Apple may have
   * signed it with a certificate that has run out since. Such a copy is
   * evidence of the purchase and never decides its status.
   */
  atSignedDate?: boolean;
}

export async function verifyAppleJws<T>(
  jws: string,
  options: VerifyOptions = {},
): Promise<T> {
  const rootPem = options.rootPem ?? APPLE_ROOT_CA_G3_PEM;
  const now = options.now ?? new Date();

  const protectedHeader = jose.decodeProtectedHeader(jws);
  const x5c = protectedHeader.x5c;
  if (!Array.isArray(x5c) || x5c.length === 0) {
    throw new Error("jws_missing_x5c");
  }
  if (x5c.length !== 3) throw new Error("jws_unexpected_chain_length");

  const rootB64 = stripPem(rootPem).replace(/\s+/g, "");
  if (x5c[2].replace(/\s+/g, "") !== rootB64) {
    throw new Error("jws_root_mismatch");
  }

  let leaf: x509.X509Certificate;
  let intermediate: x509.X509Certificate;
  let root: x509.X509Certificate;
  try {
    leaf = new x509.X509Certificate(x5c[0].replace(/\s+/g, ""));
    intermediate = new x509.X509Certificate(x5c[1].replace(/\s+/g, ""));
    root = new x509.X509Certificate(x5c[2].replace(/\s+/g, ""));
  } catch (_e) {
    throw new Error("jws_cert_parse_failed");
  }

  const requireValidAt = (at: Date) => {
    for (const c of [leaf, intermediate, root]) {
      if (at < c.notBefore || at > c.notAfter) {
        throw new Error("jws_cert_expired");
      }
    }
  };
  if (!options.atSignedDate) requireValidAt(now);

  const leafOk = await leaf.verify({
    publicKey: intermediate.publicKey,
    signatureOnly: true,
  });
  if (!leafOk) throw new Error("jws_leaf_not_signed_by_intermediate");

  const interOk = await intermediate.verify({
    publicKey: root.publicKey,
    signatureOnly: true,
  });
  if (!interOk) throw new Error("jws_intermediate_not_signed_by_root");

  const rootOk = await root.verify({
    publicKey: root.publicKey,
    signatureOnly: true,
  });
  if (!rootOk) throw new Error("jws_root_self_signature_invalid");

  if (!hasExtension(leaf, APPLE_LEAF_OID)) {
    throw new Error("jws_leaf_missing_apple_oid");
  }
  if (!hasExtension(intermediate, APPLE_INTERMEDIATE_OID)) {
    throw new Error("jws_intermediate_missing_apple_oid");
  }

  const publicKey = await jose.importX509(base64ToPem(x5c[0]), "ES256");
  const { payload } = await jose.jwtVerify(jws, publicKey, {
    algorithms: ["ES256"],
  });
  if (options.atSignedDate) {
    // Signed, so the date is the signer's own word; none, or one in the
    // future (beyond the difference of two clocks), is refused.
    const signedDate = payload.signedDate;
    if (
      typeof signedDate !== "number" ||
      signedDate > now.getTime() + SIGNED_DATE_SKEW_MS
    ) {
      throw new Error("jws_signed_date_invalid");
    }
    requireValidAt(new Date(signedDate));
  }
  return payload as unknown as T;
}

function hasExtension(cert: x509.X509Certificate, oid: string): boolean {
  return cert.extensions.some((e) => e.type === oid);
}

/** Strip PEM header/footer/newlines, leaving the base64 body. */
function stripPem(pem: string): string {
  return pem
    .replace(/-----BEGIN [^-]+-----/, "")
    .replace(/-----END [^-]+-----/, "")
    .replace(/\s+/g, "");
}

/** Wrap a base64 cert blob into a PEM block for `jose.importX509`. */
function base64ToPem(b64: string): string {
  const compact = b64.replace(/\s+/g, "");
  const chunks = compact.match(/.{1,64}/g) ?? [compact];
  return `-----BEGIN CERTIFICATE-----\n${
    chunks.join("\n")
  }\n-----END CERTIFICATE-----`;
}
