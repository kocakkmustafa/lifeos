import { createMcpHandler } from "./handler.ts";
import { createTokenHandler, isTokenPath } from "./token.ts";
import { supabasePorts } from "./transport.ts";
import { closedWhenIncomplete } from "../_shared/required_env.ts";
import { serviceKeyFor } from "../_shared/service_key.ts";

// K6-A salt-okunur MCP. Ortam eksikse kapalı döner (503).
const url = Deno.env.get("SUPABASE_URL") ?? "";
const key = serviceKeyFor("mcp");
let handler: (req: Request) => Promise<Response> = () =>
  Promise.resolve(Response.json({ error: "unavailable" }, { status: 503 }));
try {
  const ports = supabasePorts(url, key);
  const read = createMcpHandler(ports);
  const token = createTokenHandler(ports);
  handler = (req) => isTokenPath(req) ? token(req) : read(req);
} catch { /* closed */ }
Deno.serve(closedWhenIncomplete("mcp", "main", handler));
