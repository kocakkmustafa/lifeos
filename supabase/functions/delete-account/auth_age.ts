// LIFE-181: account deletion needs a recent sign-in (founder decision
// 2026-12-16: older than 10 minutes → sign in again).
//
// The sign-in time is the `amr[].timestamp` claim of the access token: it is
// the moment the user authenticated and does NOT change when the token is
// refreshed. `iat` changes on every hourly refresh and `user.last_sign_in_at`
// changes when another device signs in, so neither is used.
//
// The JWT is read only AFTER auth.getUser accepted it (and the platform's
// verify_jwt checked the signature), so its payload is decoded here without a
// second signature check. Anything unreadable returns null, which the handler
// treats as stale (fail closed).

export const MAX_AUTH_AGE_SECONDS = 600;

/**
 * The `amr` methods that are a sign-in (L2-121): the same list as the step-up
 * rule of sync_recovery_wrappers_guard. Nothing else counts: token_refresh and
 * anonymous are no sign-in, and a second factor can be added from inside a
 * stolen session, which would make that session fresh.
 *
 * An address change is `email_change` only in the PKCE flow; confirmed with a
 * code or a plain link, Auth calls it `otp`. So this rule needs
 * `double_confirm_changes` (config.toml): then the change also takes the old
 * mailbox, and whoever has that can sign in anyway. A phone change is `otp`
 * too, so it also needs sign-in by phone to stay off (config.toml, auth.sms).
 */
export const SIGN_IN_METHODS: readonly string[] = [
  "password",
  "otp",
  "magiclink",
  "oauth",
  "email/signup",
  "recovery",
  "sso/saml",
  "web3",
];

/**
 * A sign-in further ahead of the server's clock than this does not count, so a
 * timestamp in another unit cannot make a token fresh for ever.
 */
export const MAX_CLOCK_SKEW_SECONDS = 300;

/**
 * The single compact JWT (three base64url parts) of an
 * `Authorization: Bearer <token>` header, or null.
 */
export function bearerToken(authHeader: string): string | null {
  const m = /^Bearer ([\w-]+\.[\w-]+\.[\w-]+)$/.exec(authHeader);
  return m ? m[1] : null;
}

/**
 * The authenticate result for a user that auth.getUser accepted: the sign-in
 * age comes from the same header's JWT, the anonymous flag from the user
 * record (server data, not a token claim).
 */
export function sessionFor(
  authHeader: string,
  user: { id: string; is_anonymous?: boolean },
  nowMs: number,
): { userId: string; authAgeSeconds: number | null; isAnonymous: boolean } {
  const token = bearerToken(authHeader);
  return {
    userId: user.id,
    authAgeSeconds: token === null ? null : authAgeSeconds(token, nowMs),
    isAnonymous: user.is_anonymous === true,
  };
}

/**
 * Seconds since the most recent sign-in recorded in the JWT's `amr` claim, or
 * null when there is none: `amr` missing, empty or unreadable, only methods
 * that are no sign-in, or a time too far in the future. A timestamp up to
 * MAX_CLOCK_SKEW_SECONDS ahead gives 0.
 */
export function authAgeSeconds(jwt: string, nowMs: number): number | null {
  const parts = jwt.split(".");
  if (parts.length !== 3) return null;
  let payload: unknown;
  try {
    const b64 = parts[1].replace(/-/g, "+").replace(/_/g, "/");
    const padded = b64 + "=".repeat((4 - (b64.length % 4)) % 4);
    const bytes = Uint8Array.from(atob(padded), (c) => c.charCodeAt(0));
    payload = JSON.parse(new TextDecoder().decode(bytes));
  } catch (_err) {
    return null;
  }
  if (typeof payload !== "object" || payload === null) return null;
  const amr = (payload as { amr?: unknown }).amr;
  if (!Array.isArray(amr)) return null;
  const now = Math.floor(nowMs / 1000);
  let latest: number | null = null;
  for (const entry of amr) {
    const { method, timestamp: ts } = (entry ?? {}) as {
      method?: unknown;
      timestamp?: unknown;
    };
    if (typeof method !== "string" || !SIGN_IN_METHODS.includes(method)) {
      continue;
    }
    if (typeof ts !== "number" || !Number.isFinite(ts)) continue;
    if (ts > now + MAX_CLOCK_SKEW_SECONDS) continue;
    if (latest === null || ts > latest) latest = ts;
  }
  if (latest === null) return null;
  return Math.max(0, now - latest);
}
