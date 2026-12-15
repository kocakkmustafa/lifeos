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
