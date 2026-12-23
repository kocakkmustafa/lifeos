// Test support (L2-110): starts a function's real index.ts with a made-up
// environment and asks it for an answer. Nothing leaves the process: the values
// are synthetic and every request ends before a store or database is called.
import { REQUIRED_ENV } from "./required_env.ts";
import { type FunctionName, LEGACY_KEY_NAME } from "./service_key.ts";

type Handler = (req: Request) => Response | Promise<Response>;
type Expected = Record<
  string,
  // L2-223: `error` is the expected `{"error": ...}` code; `method` is POST
  // when absent.
  { path: string; status: number; error?: string; method?: string }
>;

/** Every name the given routes need, with a value that opens nothing. */
export function completeEnv(
  fn: FunctionName,
  only?: string,
): Record<string, string> {
  const routes: Record<string, readonly string[]> = REQUIRED_ENV[fn];
  const env: Record<string, string> = { [LEGACY_KEY_NAME]: "synthetic" };
  for (const [route, names] of Object.entries(routes)) {
    if (only && route !== only) continue;
    for (const name of names) env[name] = "synthetic";
  }
  env.SUPABASE_URL = "https://synthetic.invalid";
  return env;
}

/**
 * Loads the entry point under `env` and compares the status per route.
 * `load` must import index.ts under a query of its own (`./index.ts?empty`):
 * a module is evaluated only once per address.
 */
export async function expectAnswers(
  env: Record<string, string>,
  load: () => Promise<unknown>,
  expected: Expected,
  // L2-223: what the stop switch answers (service_open), for the functions
  // that ask it; "unreadable" is an answer of 500. Absent: nothing is stubbed.
  stopSwitch?: boolean | "unreadable",
): Promise<void> {
  if (stopSwitch !== undefined) {
    const realFetch = globalThis.fetch;
    globalThis.fetch = ((input: URL | string, init?: RequestInit) =>
      new URL(String(input)).pathname === "/rest/v1/rpc/service_open"
        ? Promise.resolve(
          stopSwitch === "unreadable"
            ? new Response("no", { status: 500 })
            : Response.json(stopSwitch),
        )
        : realFetch(input, init)) as typeof fetch;
    try {
      return await expectAnswers(env, load, expected);
    } finally {
      globalThis.fetch = realFetch;
    }
  }
  const realServe = Deno.serve;
  const realGet = Deno.env.get;
  const realError = console.error;
  const logged: string[] = [];
  let served: Handler | undefined;
  try {
    Deno.serve = ((handler: Handler) => {
      served = handler;
    }) as unknown as typeof Deno.serve;
    Deno.env.get = (name: string) => env[name];
    console.error = (...parts: unknown[]) => logged.push(parts.join(" "));
    await load();
    if (!served) throw new Error("index.ts did not call Deno.serve");
    for (const [route, want] of Object.entries(expected)) {
      const method = want.method ?? "POST";
      const res = await served(
        new Request(`https://local.invalid${want.path}`, {
          method,
          body: method === "GET" ? undefined : "{}",
        }),
      );
      let got: unknown = undefined;
      if (want.error === undefined) {
        await res.body?.cancel();
      } else {
        got = (await res.json().catch(() => ({}))).error;
      }
      if (res.status !== want.status || got !== want.error) {
        throw new Error(
          `${route}: ${res.status} ${got}, expected ${want.status} ${want.error}`,
        );
      }
    }
  } finally {
    Deno.serve = realServe;
    Deno.env.get = realGet;
    console.error = realError;
  }
  if (logged.some((line) => line.includes("synthetic"))) {
    throw new Error("a value was logged");
  }
}

/**
 * L2-148: a caller this function turns away is counted under the function's own
 * name, with a number and nothing else.
 */
export async function expectCounted(
  fn: FunctionName,
  load: () => Promise<unknown>,
  expected: Expected,
): Promise<void> {
  const realFetch = globalThis.fetch;
  const calls: string[] = [];
  globalThis.fetch = ((input: URL | string, init?: RequestInit) => {
    calls.push(`${new URL(String(input)).pathname} ${init?.body}`);
    return Promise.resolve(Response.json(true));
  }) as typeof fetch;
  try {
    await expectAnswers(completeEnv(fn), load, expected);
    await new Promise((resolve) => setTimeout(resolve, 0));
  } finally {
    globalThis.fetch = realFetch;
  }
  const wanted =
    `/rest/v1/rpc/ops_call_refused {"p_source":"${fn}","p_count":1}`;
  // L2-223: a function behind the stop switch asks it first; that ask is no
  // count of a refusal.
  const counted = calls.filter((c) =>
    !c.startsWith("/rest/v1/rpc/service_open ")
  );
  if (counted.join("|") !== wanted) throw new Error(`called: ${calls}`);
}
