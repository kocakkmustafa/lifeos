// Test support (L2-110): starts a function's real index.ts with a made-up
// environment and asks it for an answer. Nothing leaves the process: the values
// are synthetic and every request ends before a store or database is called.
import { REQUIRED_ENV } from "./required_env.ts";
import { type FunctionName, LEGACY_KEY_NAME } from "./service_key.ts";

type Handler = (req: Request) => Response | Promise<Response>;
type Expected = Record<string, { path: string; status: number }>;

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
): Promise<void> {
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
    for (const [route, { path, status }] of Object.entries(expected)) {
      const res = await served(
        new Request(`https://local.invalid${path}`, {
          method: "POST",
          body: "{}",
        }),
      );
      await res.body?.cancel();
      if (res.status !== status) {
        throw new Error(`${route}: ${res.status}, expected ${status}`);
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
  if (calls.join("|") !== wanted) throw new Error(`called: ${calls}`);
}
