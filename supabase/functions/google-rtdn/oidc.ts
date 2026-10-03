// This authorization boundary is used by the production HTTP entry point.
// JWT signature/issuer/expiry stay in the production crypto verifier.
export type PushOidcConfiguration = {
  audience: string;
  serviceAccountEmail: string;
  // Legacy configuration remains readable, but cannot disable authorization.
  requireOidc: boolean;
};
export type PushVerificationOptions = {
  issuer: string[];
  audience: string;
};
export type PushJwtVerifier = (
  token: string,
  options: PushVerificationOptions,
) => Promise<Record<string, unknown>>;
const GOOGLE_OIDC_ISSUERS = [
  "https://accounts.google.com",
  "accounts.google.com",
];
export function createPushOidcVerifier(
  config: PushOidcConfiguration,
  verifyJwt: PushJwtVerifier,
) {
  /**
   * Verify the Pub/Sub push OIDC token on the request. FAIL-CLOSED:
   *   - missing/malformed Authorization header → reject
   *   - bad signature / wrong issuer → reject (jose throws)
   *   - missing audience or push service-account configuration → reject
   *   - audience mismatch / email claim ≠ configured push SA → reject
   *
   * Returns null on success, or a fixed error code on rejection. A signed Google
   * token alone is not authorization for this application's push endpoint.
   */
  return async (req: Request): Promise<string | null> => {
    const audience = config.audience.trim();
    const serviceAccountEmail = config.serviceAccountEmail.trim();
    if (!audience || !serviceAccountEmail) {
      return "oidc_configuration_missing";
    }

    const authHeader = req.headers.get("Authorization") ??
      req.headers.get("authorization");
    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      return "missing_oidc_token";
    }
    const token = authHeader.slice("Bearer ".length).trim();
    if (!token) return "empty_oidc_token";

    let claims: Record<string, unknown>;
    try {
      const verifyOpts: PushVerificationOptions = {
        issuer: GOOGLE_OIDC_ISSUERS,
        audience,
      };
      claims = await verifyJwt(token, verifyOpts);
    } catch (_err) {
      return "oidc_verify_failed";
    }

    const email = claims["email"];
    const emailVerified = claims["email_verified"];
    if (email !== serviceAccountEmail || emailVerified !== true) {
      return "oidc_email_mismatch";
    }

    return null;
  };
}
