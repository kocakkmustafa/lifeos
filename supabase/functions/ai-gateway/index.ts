import { createAiGateway } from "./handler.ts";
import { supabasePorts } from "./transport.ts";

// No provider secret is loaded, no live adapter is registered, and SQL defaults
// disabled with the selected Haiku/20 profile and no money budget. Source only.
const url = Deno.env.get("SUPABASE_URL") ?? "";
const key = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
const disabled = () =>
  Promise.resolve(
    Response.json({ error: "gateway_disabled" }, { status: 503 }),
  );
let handler: (req: Request) => Promise<Response> = disabled;
try {
  handler = createAiGateway(supabasePorts(url, key));
} catch { /* closed */ }
Deno.serve(handler);
