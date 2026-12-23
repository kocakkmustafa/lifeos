import { createMcpHandler } from "./handler.ts";
import { supabasePorts } from "./transport.ts";
import { closedWhenIncomplete } from "../_shared/required_env.ts";
import { serviceKeyFor } from "../_shared/service_key.ts";

// K6-A salt-okunur MCP. Ortam eksikse kapalı döner (503).
const url = Deno.env.get("SUPABASE_URL") ?? "";
const key = serviceKeyFor("mcp");
let handler: (req: Request) => Promise<Response> = () =>
  Promise.resolve(Response.json({ error: "unavailable" }, { status: 503 }));
try {
  handler = createMcpHandler(supabasePorts(url, key));
} catch { /* closed */ }
Deno.serve(closedWhenIncomplete("mcp", "main", handler));
