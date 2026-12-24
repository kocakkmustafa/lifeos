import {
  Caller,
  ConsentState,
  Dependencies,
  Policy,
  Reservation,
} from "./handler.ts";
import { createHaikuProvider, SUPPORTED_MODELS } from "./haiku.ts";
import { serviceKeyHeaders } from "../_shared/service_headers.ts";
import {
  ASK_TIMEOUT_MS,
  openFromResponse,
  type StopPart,
} from "../_shared/service_stop.ts";

// REST ports avoid adding/updating mobile or Edge dependencies. All destinations
// come from server environment, never request JSON. No request/response logging.
export function supabasePorts(
  url: string,
  serviceKey: string,
  fetcher: typeof fetch = fetch,
  // Company Claude API key from the Edge secret store (never request data,
  // never logged). Absent => no provider, the gateway stays unavailable.
  anthropicApiKey = "",
): Dependencies {
  const base = new URL(url);
  if (base.protocol !== "https:" || base.pathname !== "/" || !serviceKey) {
    throw new Error("config");
  }
  const rpc = async (name: string, body: unknown): Promise<unknown> => {
    const res = await fetcher(new URL(`/rest/v1/rpc/${name}`, base), {
      method: "POST",
      redirect: "error",
      signal: AbortSignal.timeout(5000),
      headers: {
        ...serviceKeyHeaders(serviceKey),
        "Content-Type": "application/json",
      },
      body: JSON.stringify(body),
    });
    if (!res.ok) throw new Error("database_unavailable");
    return await res.json();
  };
  return {
    async authenticate(req): Promise<Caller | null> {
      const bearer = req.headers.get("authorization") ?? "";
      if (!/^Bearer [A-Za-z0-9._-]{20,8192}$/.test(bearer)) return null;
      // Auth server verifies signature/expiry/account existence. Decoding below
      // is not the authentication step. Live session is also checked in SQL.
      const res = await fetcher(new URL("/auth/v1/user", base), {
        redirect: "error",
        signal: AbortSignal.timeout(5000),
        headers: { apikey: serviceKey, Authorization: bearer },
      });
      if (!res.ok) return null;
      const user = await res.json();
      if (user.is_anonymous !== false || typeof user.id !== "string") {
        return null;
      }
      try {
        const part = bearer.slice(7).split(".")[1];
        const jwt = JSON.parse(
          atob(part.replace(/-/g, "+").replace(/_/g, "/")),
        );
        if (
          jwt.sub !== user.id || jwt.role !== "authenticated" ||
          typeof jwt.session_id !== "string"
        ) return null;
        return { userId: user.id, sessionId: jwt.session_id };
      } catch {
        return null;
      }
    },
    async policy() {
      const p = await rpc("ai_gateway_policy", {}) as Policy;
      // Without its budget the policy is from an older database: no request.
      if (!(p?.daily_budget_nano_usd! > 0 && p.monthly_budget_nano_usd! > 0)) {
        throw new Error("budget_missing");
      }
      return p;
    },
    // Registry: the Anthropic adapter, selected by the policy row's provider
    // and an allowlisted model id, only when the server secret is present.
    // The policy itself stays disabled until an operator enables it.
    provider: (p: Policy) =>
      anthropicApiKey && p.provider === "anthropic" && p.model &&
        SUPPORTED_MODELS.has(p.model)
        ? createHaikuProvider({
          apiKey: anthropicApiKey,
          model: p.model,
          maxInputEstimateTokens: p.max_input_estimate_tokens!,
          fetcher,
        })
        : null,
    // Consent record (LIFE-169). The account id always comes from the verified
    // session in `c`, never from request JSON.
    async consentStatus(c, version) {
      return await rpc("ai_gateway_consent_status", {
        p_user: c.userId,
        p_version: version,
      }) as ConsentState;
    },
    async grantConsent(c, version, scope) {
      const res = await rpc("ai_gateway_consent_grant", {
        p_user: c.userId,
        p_session: c.sessionId,
        p_version: version,
        p_scope: scope,
      }) as { granted?: unknown } | null;
      return res?.granted === true;
    },
    async withdrawConsent(c) {
      await rpc("ai_gateway_consent_withdraw", { p_user: c.userId });
    },
    async reserve(c, id, digest, version, task, consent, background) {
      return await rpc("ai_gateway_reserve_consented", {
        p_user: c.userId,
        p_session: c.sessionId,
        p_request: id,
        p_digest: digest,
        p_version: version,
        p_task: task,
        p_consent_version: consent.version,
        p_classes: consent.classes,
        p_background: background === true,
      }) as Reservation;
    },
    async release(c, id, lease) {
      return await rpc("ai_gateway_release", {
        p_user: c.userId,
        p_request: id,
        p_lease: lease,
      }) === true;
    },
    async estimateReservation(c, id, lease, tokens) {
      return await rpc("ai_gateway_estimate_reservation", {
        p_user: c.userId,
        p_request: id,
        p_lease: lease,
        p_estimate: tokens,
      }) === true;
    },
    async reviewRequired(c) {
      const result = await rpc("ai_gateway_review_status", {
        p_user: c.userId,
      });
      if (typeof result !== "boolean") throw new Error("review_unavailable");
      return result;
    },
    async reconcile(c, id, lease, receipt) {
      return await rpc("ai_gateway_reconcile", {
        p_user: c.userId,
        p_request: id,
        p_lease: lease,
        p_receipt: receipt,
      }) === true;
    },
    async settle(c, id, lease, _cost, outcome, usage) {
      if (outcome === "uncertain") {
        // Server-owned current reserve handles an ambiguous repricing response.
        return await rpc("ai_gateway_mark_uncertain", {
          p_user: c.userId,
          p_request: id,
          p_lease: lease,
        }) === true;
      }
      if (!usage) throw new Error("missing_usage");
      return await rpc("ai_gateway_settle_usage", {
        p_user: c.userId,
        p_request: id,
        p_lease: lease,
        p_usage: usage,
      }) === true;
    },
  };
}

/** L2-223: is the part still open? Asked again for every request. */
export function serviceOpen(
  url: string,
  serviceKey: string,
  fetcher: typeof fetch = fetch,
): (part: StopPart) => Promise<boolean> {
  const rpc = (name: string, body: unknown) =>
    fetcher(new URL(`/rest/v1/rpc/${name}`, url), {
      method: "POST",
      redirect: "error",
      signal: AbortSignal.timeout(ASK_TIMEOUT_MS),
      headers: {
        ...serviceKeyHeaders(serviceKey),
        "Content-Type": "application/json",
      },
      body: JSON.stringify(body),
    });
  return async (part) =>
    await openFromResponse(await rpc("service_open", { p_scope: part }));
}
