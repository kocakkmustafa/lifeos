// L2-148: the watcher's mail. What it does: handler.ts. How it is switched on:
// docs/MAINTENANCE_TIMES.md.
import { closedWhenIncomplete } from "../_shared/required_env.ts";
import { serviceKeyFor } from "../_shared/service_key.ts";
import { createAlarmHandler } from "./handler.ts";
import { isAddress, isHost, type Mailbox, sendMail } from "./smtp.ts";
import { databasePorts } from "./transport.ts";

const url = Deno.env.get("SUPABASE_URL") ?? "";
const callKey = Deno.env.get("OPS_CALL_KEY") ?? "";
const box: Mailbox = {
  host: Deno.env.get("OPS_MAIL_HOST") ?? "",
  user: Deno.env.get("OPS_MAIL_USER") ?? "",
  password: Deno.env.get("OPS_MAIL_PASSWORD") ?? "",
  from: Deno.env.get("OPS_MAIL_FROM") ?? "",
  to: Deno.env.get("OPS_MAIL_TO") ?? "",
};

// Set but unusable is closed as well, and by name.
const unusable = [
  callKey.length < 32 && "OPS_CALL_KEY",
  !isHost(box.host) && "OPS_MAIL_HOST",
  !isAddress(box.from) && "OPS_MAIL_FROM",
  !isAddress(box.to) && "OPS_MAIL_TO",
].filter(Boolean);

let handler: (req: Request) => Response | Promise<Response> = () =>
  Response.json({ error: "unavailable" }, { status: 503 });
if (unusable.length > 0) {
  console.error(`ops-alarm is closed, not usable: ${unusable.join(", ")}`);
} else {
  try {
    handler = createAlarmHandler({
      callKey,
      ...databasePorts(url, serviceKeyFor("ops-alarm")),
      send: (mail) => sendMail(box, mail),
    });
  } catch {
    console.error("ops-alarm is closed, not usable: SUPABASE_URL");
  }
}
Deno.serve(closedWhenIncomplete("ops-alarm", "main", handler));
