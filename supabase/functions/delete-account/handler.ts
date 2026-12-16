// Request boundary of delete-account, separated from the Supabase ports in
// index.ts so the body cap and the CORS policy can be tested offline.
//
// CORS (YENI-6): the only caller is the native app (supabase-js
// functions.invoke), which sends no Origin and needs no CORS headers. The
// previous `Access-Control-Allow-Origin: *` let ANY website that held a user's
// JWT call an account-erasing endpoint from a browser. CORS headers are now
// sent only to an origin listed in DELETE_ACCOUNT_ALLOWED_ORIGINS (default:
// none), and the header set echoes that single origin with `Vary: Origin`.
import {
  BodyTooLargeError,
  readLimitedText,
  tooLargeResponse,
} from "../_shared/body_limit.ts";
import type { DeletionOutcome, IntentOutcome } from "./deletion_contract.ts";
import { MAX_AUTH_AGE_SECONDS } from "./auth_age.ts";

// The body is at most `{ "idempotencyKey": "<=128 chars>" }`.
export const MAX_BODY_BYTES = 4 * 1024;

export type DeleteAccountDependencies = {
  allowedOrigins: string[];
  /**
   * Resolves the caller from the Authorization header, or says why not.
   * `authAgeSeconds` is the age of the sign-in (null when unreadable);
   * `isAnonymous` exempts an anonymous user from the freshness rule.
   */
  authenticate(
    authHeader: string,
  ): Promise<
    { userId: string; authAgeSeconds: number | null; isAnonymous: boolean } | {
      error: string | null;
    }
  >;
  prepareIntent(userId: string, idempotencyKey: string): Promise<IntentOutcome>;
  deleteDataThenAuth(userId: string): Promise<DeletionOutcome>;
  /** True only when the receipt row was actually marked completed. */
  completeReceipt(
    idempotencyKey: string,
    userId: string,
    tablesProcessed: number,
  ): Promise<boolean>;
};

export function corsHeadersFor(
  req: Request,
  allowedOrigins: string[],
): Record<string, string> {
  const origin = req.headers.get("origin");
  // A literal "*" entry is never honoured: the origin is always echoed back
  // exactly, and a wildcard is never emitted (even for `Origin: *`).
  if (!origin || origin === "*") return {};
  if (!allowedOrigins.some((o) => o !== "*" && o === origin)) return {};
  return {
    "Access-Control-Allow-Origin": origin,
    "Access-Control-Allow-Headers":
      "authorization, x-client-info, apikey, content-type",
    "Access-Control-Allow-Methods": "POST, OPTIONS",
    "Vary": "Origin",
  };
}

export function createDeleteAccountHandler(deps: DeleteAccountDependencies) {
  return async (req: Request): Promise<Response> => {
    const cors = corsHeadersFor(req, deps.allowedOrigins);
    const reply = (body: unknown, status: number) =>
      new Response(JSON.stringify(body), {
        status,
        headers: { ...cors, "Content-Type": "application/json" },
      });

    if (req.method === "OPTIONS") {
      // Preflight is answered only for an allowed origin; others get no CORS
      // headers and the browser blocks the real request.
      return new Response(null, { status: 204, headers: cors });
    }
    if (req.method !== "POST") {
      return reply({ error: "Method not allowed" }, 405);
    }

    // 1. JWT
    const authHeader = req.headers.get("Authorization");
    if (!authHeader || !authHeader.startsWith("Bearer ")) {
      return reply({ error: "Missing authorization header" }, 401);
    }
    const auth = await deps.authenticate(authHeader);
    if (!("userId" in auth)) {
      return reply(
        { error: "Invalid token", details: auth.error ?? undefined },
        401,
      );
    }
    const userId = auth.userId;

    // 1b. Fresh sign-in (LIFE-181), before ANY side effect (body read,
    // receipt row, cleanup RPC, auth deletion). 403, not 401: a client that
    // refreshes its token on 401 and retries would loop, since a refresh does
    // not change `amr`. Anonymous users have no credential to re-enter and
    // are exempt. An unreadable age fails closed.
    if (
      !auth.isAnonymous &&
      (auth.authAgeSeconds === null ||
        auth.authAgeSeconds > MAX_AUTH_AGE_SECONDS)
    ) {
      return reply({
        error: "reauthentication_required",
        max_auth_age_seconds: MAX_AUTH_AGE_SECONDS,
      }, 403);
    }

    // 2. Optional idempotency key — backward compatible (an absent, non-JSON
    // or invalid body means the old no-key behaviour). Only an OVERSIZE body
    // is refused, and only after the caller is authenticated.
    // A body that cannot be READ (stream error, invalid UTF-8) is a failed
    // request: 400, no deletion. Only a JSON parse failure of a body that was
    // read in full falls back to the old no-key behaviour.
    let idempotencyKey: string | null = null;
    let text: string;
    try {
      text = await readLimitedText(req, MAX_BODY_BYTES);
    } catch (err) {
      if (err instanceof BodyTooLargeError) return tooLargeResponse(cors);
      console.warn("[delete-account] request body unreadable; no deletion");
      return reply({ error: "invalid_request" }, 400);
    }
    try {
      const body = JSON.parse(text);
      const raw = body?.idempotencyKey;
      if (typeof raw === "string" && raw.length >= 8 && raw.length <= 128) {
        idempotencyKey = raw;
      }
    } catch (_err) {
      // Not JSON → old behaviour: proceed without an idempotency key.
    }

    if (idempotencyKey) {
      const intent = await deps.prepareIntent(userId, idempotencyKey);
      if (intent.kind === "conflict") {
        return reply({ error: "Deletion request conflict" }, 409);
      }
      if (intent.kind === "error") {
        return reply({ error: "Failed to record deletion intent" }, 500);
      }
      // getUser proved the account exists; even an owned completed receipt
      // cannot prove CURRENT data is erased after a restore, so cleanup runs.
    }

    const outcome = await deps.deleteDataThenAuth(userId);
    if (!outcome.completed) {
      console.error(
        `[delete-account] Incomplete deletion for ${userId}: ${outcome.stage}`,
        outcome.stage === "data" ? outcome.failedTables : [],
      );
      return reply({ error: "Remote account deletion incomplete" }, 500);
    }

    if (idempotencyKey) {
      const ok = await deps.completeReceipt(
        idempotencyKey,
        userId,
        outcome.tablesProcessed,
      );
      if (!ok) return reply({ error: "Deletion receipt unconfirmed" }, 500);
    }

    // PII minimisation (KVKK/GDPR): only the user id is logged, never email.
    console.log(
      `[delete-account] User deleted: ${userId} — 0 table cleanup warnings`,
    );
    return reply({
      success: true,
      userId,
      tablesProcessed: outcome.tablesProcessed,
      warnings: [],
      idempotencyKey,
      replay: false,
    }, 200);
  };
}
