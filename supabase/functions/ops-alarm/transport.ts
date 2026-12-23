import { serviceKeyHeaders } from "../_shared/service_headers.ts";
import type { Dependencies } from "./handler.ts";

// Only values of the server's own environment choose where a call goes.
export function databasePorts(
  url: string,
  serviceKey: string,
  fetcher: typeof fetch = fetch,
): Pick<Dependencies, "take" | "sent" | "failed" | "status"> {
  const base = new URL(url);
  if (base.protocol !== "https:" || base.pathname !== "/" || !serviceKey) {
    throw new Error("config");
  }
  const rpc = async (name: string, body: unknown = {}): Promise<unknown> => {
    const res = await fetcher(new URL(`/rest/v1/rpc/${name}`, base), {
      method: "POST",
      redirect: "error",
      signal: AbortSignal.timeout(10_000),
      headers: {
        ...serviceKeyHeaders(serviceKey),
        "Content-Type": "application/json",
      },
      body: JSON.stringify(body),
    });
    if (!res.ok) {
      await res.body?.cancel();
      throw new Error("database_unavailable");
    }
    return await res.json();
  };
  return {
    take: () => rpc("ops_alarm_take"),
    sent: (lease) => rpc("ops_alarm_sent", { p_lease: lease }),
    failed: (lease, code) =>
      rpc("ops_alarm_failed", { p_lease: lease, p_code: code }),
    status: () => rpc("ops_alarm_status"),
  };
}
