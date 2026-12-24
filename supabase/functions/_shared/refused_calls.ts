// L2-148: a door that turns callers away says how many, so that many of them
// become an alarm. Only the number leaves here: no address, token or header.
//
// Best effort. The first refusal is reported at once, then every tenth or the
// next one after ten seconds; an instance that ends takes at most nine with it.
// A report that fails is logged and dropped: the caller's answer never waits for
// it and never changes.
type Handler = (req: Request) => Response | Promise<Response>;

const EVERY = 10;
const PAUSE_MS = 10_000;
const REPORT_MS = 5_000;

/** L2-184: the answers of a restore that the store's own ownership rules
 * refuse rightly, reached only with a purchase the store itself vouched for
 * (the purchase belongs to another account). A shared store account meets them
 * in normal use, so they are counted apart and never raise the alarm. An
 * answer that a caller can reach with a bare transaction id is not here. */
const OWNERSHIP_VERDICTS = new Set([
  "owner_conflict",
  "not_the_purchaser",
  "account_id_missing",
  "account_id_mismatch",
]);

/** A 403 whose body is exactly one of the ownership verdicts above. */
export async function isOwnershipVerdict(res: Response): Promise<boolean> {
  if (res.status !== 403) return false;
  try {
    const body = JSON.parse(await res.clone().text());
    return typeof body === "object" && body !== null &&
      Object.keys(body).length === 1 && OWNERSHIP_VERDICTS.has(body.error);
  } catch {
    return false;
  }
}

/** 401 and 403 (except an ownership verdict), a store notice whose signature
 * is not the store's, and a code for external access that is wrong, used or
 * expired. */
export async function isRefusal(res: Response): Promise<boolean> {
  if (res.status === 401) return true;
  if (res.status === 403) return !await isOwnershipVerdict(res);
  if (res.status !== 400) return false;
  return /"invalid_(signature|grant)"/.test(await res.clone().text());
}

export function countingRefusals(
  name: string,
  handler: Handler,
  report: (count: number) => PromiseLike<{ error: unknown }>,
  now: () => number = Date.now,
  reportMs = REPORT_MS,
): (req: Request) => Promise<Response> {
  let pending = 0;
  let last = -Infinity;
  let busy = false;
  // L2-184: rightly refused restores of this instance, logged as a number only.
  let verdicts = 0;

  const flush = async () => {
    busy = true;
    try {
      while (pending > 0 && (pending >= EVERY || now() - last >= PAUSE_MS)) {
        const count = pending;
        pending = 0;
        last = now();
        const { error } = await inTime(report(count), reportMs);
        if (error) throw new Error("not taken");
      }
    } catch {
      // Not the reason: it can hold an address.
      console.error(`${name}: refused calls were not counted`);
    } finally {
      busy = false;
    }
  };

  return async (req) => {
    const res = await handler(req);
    try {
      if (await isRefusal(res)) {
        pending++;
        if (!busy) keepAlive(flush());
      } else if (await isOwnershipVerdict(res)) {
        verdicts++;
        if (verdicts === 1 || verdicts % EVERY === 0) {
          console.info(`${name}: ${verdicts} restores refused by ownership`);
        }
      }
    } catch {
      console.error(`${name}: refused calls were not counted`);
    }
    return res;
  };
}

/** A report that hangs must not end the counting of this instance. */
async function inTime<T>(work: PromiseLike<T>, ms: number): Promise<T> {
  let timer: ReturnType<typeof setTimeout> | undefined;
  try {
    return await Promise.race([
      work,
      new Promise<never>((_, reject) => {
        timer = setTimeout(() => reject(new Error("too late")), ms);
      }),
    ]);
  } finally {
    clearTimeout(timer);
  }
}

/** Lets the platform finish the report after the answer has gone out. */
function keepAlive(work: Promise<void>): void {
  const runtime = (globalThis as {
    EdgeRuntime?: { waitUntil?: (p: Promise<unknown>) => void };
  }).EdgeRuntime;
  runtime?.waitUntil?.(work);
}
