// L2-148: fetches the waiting alarms and mails them. Called every five minutes by
// a job in the database, with a key of its own.
//
// POST  checks, mails what waits, and marks it. 502 when the mail or the
//       database did not work: nothing is marked, the next call tries again.
//       A crash between "taken by the mail server" and "marked" repeats a mail;
//       it never loses one.
// GET   is the watcher itself at work? 200 yes, 503 no.
import { readLimitedText } from "../_shared/body_limit.ts";
import { buildMail, readTaken } from "./message.ts";
import { type Mail, MailError } from "./smtp.ts";

export type Dependencies = {
  callKey: string;
  take(): Promise<unknown>;
  sent(lease: string): Promise<unknown>;
  failed(lease: string, code: number): Promise<unknown>;
  status(): Promise<unknown>;
  send(mail: Mail): Promise<void>;
};

const answer = (body: unknown, status = 200) => Response.json(body, { status });

/** Compares digests, so the time says nothing about the key. */
async function sameKey(given: string, wanted: string): Promise<boolean> {
  const digest = async (text: string) =>
    new Uint8Array(
      await crypto.subtle.digest("SHA-256", new TextEncoder().encode(text)),
    );
  const [a, b] = await Promise.all([digest(given), digest(wanted)]);
  return a.reduce((diff, byte, i) => diff | (byte ^ b[i]), 0) === 0;
}

export function createAlarmHandler(
  d: Dependencies,
): (req: Request) => Promise<Response> {
  return async (req) => {
    if (!await sameKey(req.headers.get("x-ops-call-key") ?? "", d.callKey)) {
      await req.body?.cancel();
      return answer({ error: "unauthorized" }, 401);
    }
    if (req.method === "GET") {
      try {
        const status = await d.status() as { watching?: unknown };
        return answer(status, status.watching === true ? 200 : 503);
      } catch {
        return answer({ error: "database_unavailable" }, 503);
      }
    }
    if (req.method !== "POST") {
      await req.body?.cancel();
      return answer({ error: "method_not_allowed" }, 405);
    }
    try {
      await readLimitedText(req, 1024); // nothing in it is used
    } catch {
      return answer({ error: "payload_too_large" }, 413);
    }

    let taken;
    try {
      taken = readTaken(await d.take());
    } catch {
      console.error("ops-alarm: the database did not hand out the alarms");
      return answer({ error: "database_unavailable" }, 502);
    }
    if (taken === null) return answer({ sent: false });

    try {
      await d.send(buildMail(taken));
    } catch (error) {
      const code = error instanceof MailError ? error.code : 0;
      console.error(`ops-alarm: the mail was not taken (${code})`);
      try {
        await d.failed(taken.lease, code);
      } catch {
        console.error("ops-alarm: the failure could not be written down");
      }
      return answer({ error: "mail_failed" }, 502);
    }

    try {
      if (await d.sent(taken.lease) === true) return answer({ sent: true });
    } catch { /* below */ }
    console.error("ops-alarm: mailed but not marked, the mail will come again");
    return answer({ error: "not_marked" }, 502);
  };
}
