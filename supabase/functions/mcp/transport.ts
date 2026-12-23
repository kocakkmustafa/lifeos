import { serviceKeyHeaders } from "../_shared/service_headers.ts";
import { Dependencies, Resolved } from "./handler.ts";

// Yalnız sunucu ortamından gelen hedefler; istek verisi URL kurmaz. Loglama yok.
export function supabasePorts(
  url: string,
  serviceKey: string,
  fetcher: typeof fetch = fetch,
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
    async resolve(tokenId) {
      const r = await rpc("mcp_resolve", { p_token_id: tokenId });
      return (r ?? null) as Resolved | null;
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
