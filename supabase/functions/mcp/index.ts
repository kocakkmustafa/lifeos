import { createMcpHandler } from "./handler.ts";
import { refusalReport, supabasePorts } from "./transport.ts";
import { closedWhenIncomplete } from "../_shared/required_env.ts";
import { countingRefusals } from "../_shared/refused_calls.ts";
import { serviceKeyFor } from "../_shared/service_key.ts";

// K6-A salt-okunur MCP. Ortam eksikse kapalı döner (503).
const url = Deno.env.get("SUPABASE_URL") ?? "";
const key = serviceKeyFor("mcp");
let handler: (req: Request) => Promise<Response> = () =>
  Promise.resolve(Response.json({ error: "unavailable" }, { status: 503 }));
try {
  handler = countingRefusals(
    "mcp",
    createMcpHandler(supabasePorts(url, key)),
    refusalReport(url, key),
  );
} catch { /* closed */ }
Deno.serve(closedWhenIncomplete("mcp", "main", handler));
