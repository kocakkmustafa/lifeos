import { createAiGateway } from "./handler.ts";
import { serviceOpen, supabasePorts } from "./transport.ts";
import { closedWhenIncomplete } from "../_shared/required_env.ts";
import { serviceKeyFor } from "../_shared/service_key.ts";
import { stoppable } from "../_shared/service_stop.ts";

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
// L2-223: the stop switch for AI. Giving and taking back consent (PUT, DELETE)
// pass: they reach no model, cost nothing, and taking consent back is a right
// that must work while AI is stopped.
const consentRoute = (req: Request) =>
  req.method === "PUT" || req.method === "DELETE";
Deno.serve(
  closedWhenIncomplete(
    "ai-gateway",
    "main",
    stoppable("ai", handler, serviceOpen(url, key), consentRoute),
  ),
);
