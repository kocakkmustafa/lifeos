import { serviceKeyHeaders } from "../_shared/service_headers.ts";
import {
  ASK_TIMEOUT_MS,
  openFromResponse,
  type StopPart,
} from "../_shared/service_stop.ts";
import { Dependencies, Resolved } from "./handler.ts";
import { Redeemed, TokenDependencies } from "./token.ts";

// Yalnız sunucu ortamından gelen hedefler; istek verisi URL kurmaz. Loglama yok.
export function supabasePorts(
  url: string,
  serviceKey: string,
  fetcher: typeof fetch = fetch,
): Dependencies & TokenDependencies {
  const base = new URL(url);
  if (base.protocol !== "https:" || base.pathname !== "/" || !serviceKey) {
    throw new Error("config");
  }
  // L2-166: the one target this function answers for. A token for another
  // project or function names another address and is unknown here.
  const resource = new URL("/functions/v1/mcp", base).href;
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
    // A function that returns nothing answers 204 without a body.
    return res.status === 204 ? null : await res.json();
  };
  return {
    resource,
    async resolve(tokenId) {
      const r = await rpc("mcp_resolve", {
        p_token_id: tokenId,
        p_resource: resource,
      });
      return (r ?? null) as Resolved | null;
    },
    async recheck(tokenId) {
      const r = await rpc("mcp_recheck", {
        p_token_id: tokenId,
        p_resource: resource,
      });
      // Anything but a list of names is no open access.
      return Array.isArray(r) && r.every((c) => typeof c === "string")
        ? r as string[]
        : null;
    },
    async redeem(codeSha256, clientId, redirectUri, codeChallenge) {
      const r = await rpc("mcp_redeem", {
        p_code_sha256: codeSha256,
        p_client_id: clientId,
        p_redirect_uri: redirectUri,
        p_resource: resource,
        p_code_challenge: codeChallenge,
      });
      return (r ?? null) as Redeemed | null;
    },
    async log(tokenId, tool, category, itemCount, outcome) {
      await rpc("mcp_log", {
        p_token_id: tokenId,
        p_tool: tool,
        p_category: category,
        p_item_count: itemCount,
        p_outcome: outcome,
      });
    },
  };
}

/** L2-148: how many callers were turned away; a number and nothing else. */
export function refusalReport(
  url: string,
  serviceKey: string,
  fetcher: typeof fetch = fetch,
): (count: number) => Promise<{ error: unknown }> {
  const rpc = async (name: string, body: unknown) => {
    const res = await fetcher(new URL(`/rest/v1/rpc/${name}`, url), {
      method: "POST",
      redirect: "error",
      signal: AbortSignal.timeout(5000),
      headers: {
        ...serviceKeyHeaders(serviceKey),
        "Content-Type": "application/json",
      },
      body: JSON.stringify(body),
    });
    await res.body?.cancel();
    return { error: res.ok ? null : res.status };
  };
  return (count) =>
    rpc("ops_call_refused", { p_source: "mcp", p_count: count });
}

/** L2-223: is external access still open? Asked again for every request. */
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
