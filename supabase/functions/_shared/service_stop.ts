// L2-223: one switch on the server stops AI, sync and external access
// (migration 20261224000000_service_stop_switch.sql, docs/SERVICE_STOP.md).
//
// A function that belongs to a part asks the database before it does anything
// else, for every request: no cache, so a turn of the switch counts for the
// next request and needs no new deploy. An answer other than a plain `true`
// (false, an error, a timeout, a body that is not JSON) is "stopped": when the
// switch cannot be read, nothing gets through.
//
// The stopped answer is 503 with `{"error":"service_paused"}`, the same for
// every caller, before the caller, its token or its body is read. It costs no
// model call, no quota and no budget; the database counts it (service_open).
// The ask itself is a port of each function's own transport, so the authority
// table (authority.json) sees the call where it is made.

type Handler = (req: Request) => Response | Promise<Response>;

export type StopPart = "ai" | "external";

/** Seconds a client is asked to wait before it asks again. */
export const PAUSED_RETRY_AFTER_SECONDS = 900;

/** How long the ask may take before the request counts as stopped. */
export const ASK_TIMEOUT_MS = 2000;

export function pausedResponse(): Response {
  return Response.json({ error: "service_paused" }, {
    status: 503,
    headers: {
      "Retry-After": String(PAUSED_RETRY_AFTER_SECONDS),
      "Cache-Control": "no-store",
    },
  });
}

/**
 * Wraps a function's handler. `isOpen` asks the database for the part;
 * `passes` names the requests the switch leaves alone (see each index.ts).
 */
export function stoppable(
  part: StopPart,
  handler: Handler,
  isOpen: (part: StopPart) => Promise<boolean>,
  passes: (req: Request) => boolean = () => false,
): (req: Request) => Promise<Response> {
  return async (req) => {
    if (!passes(req)) {
      let open = false;
      try {
        open = (await isOpen(part)) === true;
      } catch {
        open = false;
      }
      if (!open) return pausedResponse();
    }
    return await handler(req);
  };
}

/** The shape of the database's answer; anything else is "stopped". */
export async function openFromResponse(res: Response): Promise<boolean> {
  if (!res.ok) {
    await res.body?.cancel();
    return false;
  }
  try {
    return (await res.json()) === true;
  } catch {
    return false;
  }
}
