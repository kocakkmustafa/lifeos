// L2-110: the entry point itself, started the way the platform starts it: closed
// (503) while a value is missing, and with all of them it goes on to its own
// checks.
import { completeEnv, expectAnswers } from "../_shared/entry_point_check.ts";

Deno.test("delete-account: closed without its environment", () =>
  expectAnswers({}, () => import("./index.ts?empty"), {
    main: { path: "/delete-account", status: 503 },
  }));

Deno.test("delete-account: a complete environment opens it to its own checks", () =>
  expectAnswers(
    completeEnv("delete-account"),
    () => import("./index.ts?complete"),
    {
      main: { path: "/delete-account", status: 401 },
    },
  ));

// The key that travels beside the caller's own JWT when the caller is looked up.
async function keySentToAuth(
  env: Record<string, string>,
  load: () => Promise<unknown>,
): Promise<string | null> {
  const real = {
    serve: Deno.serve,
    get: Deno.env.get,
    fetch: globalThis.fetch,
  };
  let served: ((req: Request) => Response | Promise<Response>) | undefined;
  let sent: Headers | undefined;
  try {
    Deno.serve = ((handler: typeof served) => {
      served = handler;
    }) as unknown as typeof Deno.serve;
    Deno.env.get = (name: string) => env[name];
    globalThis.fetch = ((input: URL | string, init?: RequestInit) => {
      if (new URL(String(input)).pathname === "/auth/v1/user") {
        sent = new Headers(init?.headers);
      }
      return Promise.resolve(Response.json({ msg: "no" }, { status: 401 }));
    }) as typeof fetch;
    await load();
    const res = await served!(
      new Request("https://local.invalid/delete-account", {
        method: "POST",
        headers: { Authorization: "Bearer callers-own-token" },
        body: "{}",
      }),
    );
    await res.body?.cancel();
    if (res.status !== 401) throw new Error(`status ${res.status}`);
  } finally {
    Deno.serve = real.serve;
    Deno.env.get = real.get;
    globalThis.fetch = real.fetch;
  }
  if (sent?.get("authorization") !== "Bearer callers-own-token") {
    throw new Error("the caller's own token did not travel");
  }
  return sent.get("apikey");
}

Deno.test("delete-account: the caller is looked up with the new publishable key, without the old name", async () => {
  const env = completeEnv("delete-account");
  delete env.SUPABASE_ANON_KEY;
  env.SUPABASE_PUBLISHABLE_KEYS = JSON.stringify({
    default: "sb_publishable_synthetic",
  });
  const key = await keySentToAuth(env, () => import("./index.ts?new-key"));
  if (key !== "sb_publishable_synthetic") throw new Error("another key");
});

Deno.test("delete-account: with only the old name the caller is looked up as before", async () => {
  const key = await keySentToAuth(
    completeEnv("delete-account"),
    () => import("./index.ts?old-key"),
  );
  if (key !== "synthetic") throw new Error("another key");
});
