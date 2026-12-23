import { createAiGateway } from "./handler.ts";
import { supabasePorts } from "./transport.ts";
import { closedWhenIncomplete } from "../_shared/required_env.ts";
import { serviceKeyFor } from "../_shared/service_key.ts";

// The company Claude API key comes only from the Edge secret store
// (ANTHROPIC_API_KEY). Without it no provider is registered. SQL keeps the
// policy disabled until an operator enables it (activation plan: report).
const url = Deno.env.get("SUPABASE_URL") ?? "";
const key = serviceKeyFor("ai-gateway");
const anthropicKey = Deno.env.get("ANTHROPIC_API_KEY") ?? "";
const disabled = () =>
  Promise.resolve(
    Response.json({ error: "gateway_disabled" }, { status: 503 }),
  );
let handler: (req: Request) => Promise<Response> = disabled;
try {
  handler = createAiGateway(supabasePorts(url, key, fetch, anthropicKey));
} catch { /* closed */ }
Deno.serve(closedWhenIncomplete("ai-gateway", "main", handler));
