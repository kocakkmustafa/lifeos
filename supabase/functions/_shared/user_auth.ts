// LIFE-182: the signed-in caller of a purchase-verification route.
//
// apple-asn-v2 and google-rtdn keep `verify_jwt = false` on the platform
// (their store webhooks carry no Supabase JWT), so the verification route asks
// for the user's session JWT IN CODE: `Authorization: Bearer <user JWT>`, read
// through `auth.getUser`. A missing, invalid or ANONYMOUS user is a 401.
// The webhook route never reaches this code, and this route never accepts a
// webhook body (they are told apart by URL path, see isVerifyPath).

export type SessionUser = { id: string; isAnonymous: boolean };

/** Resolves a user JWT to its user (null when the JWT is not valid). Throws on outage. */
export type GetUser = (jwt: string) => Promise<SessionUser | null>;

/** The parts of an `auth.getUser(jwt)` result the adapters read. */
export type GetUserResult = {
  data: { user: { id: string; is_anonymous?: boolean } | null } | null;
  error: { name?: string; status?: number } | null;
};

/**
 * Maps an `auth.getUser(jwt)` result to the GetUser contract.
 * supabase-js RETURNS (does not throw) its errors, outages included, so a
 * blanket `error → null` would turn an auth outage into a 401. Only a 4xx
 * other than 429 means "this JWT is not a valid session" (null); a retryable
 * fetch error, a 5xx, a 429 or an error without a status throws, which
 * authenticateUser answers with 503 auth_unavailable.
 */
export function sessionUserFrom(result: GetUserResult): SessionUser | null {
  const { data, error } = result;
  if (error) {
    const status = error.status ?? 0;
    const invalidSession = error.name !== "AuthRetryableFetchError" &&
      status >= 400 && status < 500 && status !== 429;
    if (invalidSession) return null;
    throw new Error(`auth_unavailable:${error.name ?? "error"}:${status}`);
  }
  const user = data?.user;
  if (!user) return null;
  return { id: user.id, isAnonymous: user.is_anonymous === true };
}

export type AuthResult =
  | { ok: true; userId: string }
  | { ok: false; response: Response };

const BEARER = /^Bearer\s+([A-Za-z0-9._~+/=-]+)$/i;
const UUID_RE =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** The verification route is `<function url>/verify`; everything else is the webhook. */
export function isVerifyPath(req: Request): boolean {
  const path = new URL(req.url).pathname.replace(/\/+$/, "");
  return path.endsWith("/verify");
}

export function jsonResponse(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });
}

export async function authenticateUser(
  req: Request,
  getUser: GetUser,
): Promise<AuthResult> {
  const fail = (error: string, status = 401): AuthResult => ({
    ok: false,
    response: jsonResponse({ error }, status),
  });
  const m = BEARER.exec(req.headers.get("authorization") ?? "");
  if (!m) return fail("unauthorized");
  let user: SessionUser | null;
  try {
    user = await getUser(m[1]);
  } catch (_err) {
    return fail("auth_unavailable", 503);
  }
  if (!user || !UUID_RE.test(user.id)) return fail("unauthorized");
  if (user.isAnonymous) return fail("anonymous_user_not_allowed");
  return { ok: true, userId: user.id.toLowerCase() };
}
