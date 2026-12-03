// LIFE-192: the gateway's REAL transport against the LOCAL Supabase stack with a
// new-style `sb_secret_` key. Skipped unless the local-stack names are granted
// (functions/README.md, "Local stack probe"):
//   deno test --frozen --no-prompt --allow-net=127.0.0.1:3110 \
//     --allow-env=LIFEOS_LOCAL_API_URL,LIFEOS_LOCAL_SECRET_KEY,LIFEOS_LOCAL_PUBLISHABLE_KEY \
//     --config supabase/functions/ai-gateway/deno.json supabase/functions/ai-gateway/secret_key_local_test.ts
// What it proves is the LOCAL gateway's behaviour; the hosted platform is not
// exercised here (never connected to).
import { supabasePorts } from "./transport.ts";
import {
  createProbeUser,
  deleteProbeUser,
  readLocalStack,
} from "../_shared/local_stack.ts";

const stack = readLocalStack();

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

// supabasePorts accepts https URLs only; the fetcher keeps that production
// check intact and points the request at the local stack. Header NAMES sent
// are recorded (never values).
function localFetcher(origin: string, seen: string[][]): typeof fetch {
  return (input, init) => {
    const url = new URL(String(input));
    seen.push(Object.keys((init?.headers ?? {}) as Record<string, string>));
    return fetch(new URL(url.pathname + url.search, origin), init);
  };
}

Deno.test({
  name:
    "rpc with an sb_secret_ key (apikey only) runs the service-only policy function",
  ignore: stack === null,
  async fn() {
    const seen: string[][] = [];
    const ports = supabasePorts(
      "https://stack.invalid",
      stack!.secretKey,
      localFetcher(stack!.url, seen),
    );
    const policy = await ports.policy();
    assert(policy && typeof policy === "object", "policy row not returned");
    assert(seen.length === 1, "one request expected");
    assert(
      seen[0].includes("apikey") && !seen[0].includes("Authorization"),
      `headers sent: ${seen[0].join(",")}`,
    );
  },
});

Deno.test({
  name: "control: the publishable key (apikey only) cannot run that function",
  ignore: stack === null,
  async fn() {
    const res = await fetch(`${stack!.url}/rest/v1/rpc/ai_gateway_policy`, {
      method: "POST",
      headers: {
        apikey: stack!.publishableKey,
        "Content-Type": "application/json",
      },
      body: "{}",
    });
    const body = await res.json().catch(() => ({}));
    // Refused by the database grant (42501), not merely by an unknown key:
    // an invalid key would also get a 401 from the gateway.
    assert(
      (res.status === 401 || res.status === 403) && body.code === "42501",
      `publishable key was not refused with 42501: ${res.status} ${body.code}`,
    );
  },
});

Deno.test({
  name:
    "authenticate: apikey sb_secret_ + a user's bearer token is accepted by /auth/v1/user",
  ignore: stack === null,
  async fn() {
    const user = await createProbeUser(stack!);
    try {
      const seen: string[][] = [];
      const ports = supabasePorts(
        "https://stack.invalid",
        stack!.secretKey,
        localFetcher(stack!.url, seen),
      );
      const caller = await ports.authenticate(
        new Request("http://x.invalid/", {
          headers: { authorization: `Bearer ${user.accessToken}` },
        }),
      );
      assert(caller !== null, "authenticate refused a valid user token");
      assert(caller.userId === user.id, "wrong user id");
      assert(typeof caller.sessionId === "string", "no session id");

      // The same call with the publishable key in `apikey`: the form the
      // review preferred for this one call. Recorded, not required.
      const viaPublishable = await fetch(`${stack!.url}/auth/v1/user`, {
        headers: {
          apikey: stack!.publishableKey,
          Authorization: `Bearer ${user.accessToken}`,
        },
      });
      await viaPublishable.body?.cancel();
      console.log(
        `/auth/v1/user with apikey=publishable + user bearer: ${viaPublishable.status}`,
      );
    } finally {
      await deleteProbeUser(stack!, user.id);
    }
  },
});

Deno.test({
  name: "authenticate: a malformed bearer is refused without a request",
  ignore: stack === null,
  async fn() {
    const seen: string[][] = [];
    const ports = supabasePorts(
      "https://stack.invalid",
      stack!.secretKey,
      localFetcher(stack!.url, seen),
    );
    const caller = await ports.authenticate(
      new Request("http://x.invalid/", {
        headers: { authorization: "Bearer short" },
      }),
    );
    assert(
      caller === null && seen.length === 0,
      "malformed bearer not refused",
    );
  },
});
