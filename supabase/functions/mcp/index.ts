import { createMcpHandler } from "./handler.ts";
import { createTokenHandler, isTokenPath } from "./token.ts";
import { discoveryResponse } from "./discovery.ts";
import { refusalReport, serviceOpen, supabasePorts } from "./transport.ts";
import { closedWhenIncomplete } from "../_shared/required_env.ts";
import { countingRefusals } from "../_shared/refused_calls.ts";
import { serviceKeyFor } from "../_shared/service_key.ts";
import { stoppable } from "../_shared/service_stop.ts";

// K6-A salt-okunur MCP. Ortam eksikse kapalı döner (503).
const url = Deno.env.get("SUPABASE_URL") ?? "";
const key = serviceKeyFor("mcp");
let handler: (req: Request) => Promise<Response> = () =>
  Promise.resolve(Response.json({ error: "unavailable" }, { status: 503 }));
try {
  const ports = supabasePorts(url, key);
  const read = createMcpHandler(ports);
  const token = createTokenHandler(ports);
  handler = countingRefusals(
    "mcp",
    // L2-167: the discovery data first; it reads nothing and is the same for all.
    async (req) =>
      discoveryResponse(req, ports.resource) ??
        await (isTokenPath(req) ? token(req) : read(req)),
    refusalReport(url, key),
  );
} catch { /* closed */ }
// L2-223: the stop switch for external access; every path, the token exchange
// too. A stopped call is no refusal of a caller and is not counted as one.
Deno.serve(
  closedWhenIncomplete(
    "mcp",
    "main",
    stoppable("external", handler, serviceOpen(url, key)),
  ),
);
