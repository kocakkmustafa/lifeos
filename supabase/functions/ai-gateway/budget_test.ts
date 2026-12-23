// L2-113: what is not counted, background work and the budget of the policy.
// The real handler with the real adapter over a scripted fetcher; no network.
import {
  CONSENT_VERSION,
  createAiGateway,
  type Dependencies,
  type Policy,
} from "./handler.ts";
import { createHaikuProvider, HAIKU_MODEL } from "./haiku.ts";
import { supabasePorts } from "./transport.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}
const user = "10000000-0000-4000-8000-000000000001";
const session = "20000000-0000-4000-8000-000000000001";
const id = "30000000-0000-4000-8000-000000000001";
const lease = "40000000-0000-4000-8000-000000000001";
const policy: Policy = {
  enabled: true,
  version: id,
  provider: "anthropic",
  model: HAIKU_MODEL,
  billing_version: "haiku55-estimate-margin-20261016",
  daily_requests: 20,
  requests_per_minute: 2,
  concurrent_requests: 1,
  global_concurrent_requests: 1,
  max_input_bytes: 4096,
  max_input_estimate_tokens: 8192,
  input_context_ceiling_tokens: 1048576,
  estimate_margin_percent: 25,
  estimate_padding_tokens: 256,
  long_input_nano_usd_per_token: 500,
  long_output_nano_usd_per_token: 2500,
  max_output_tokens: 512,
  max_output_bytes: 8192,
  input_nano_usd_per_token: 100,
  output_nano_usd_per_token: 500,
  total_budget_nano_usd: null,
  daily_budget_nano_usd: 1_000_000_000,
  monthly_budget_nano_usd: 10_000_000_000,
};

async function run(o: {
  count?: () => Response;
  messages?: () => Response;
  release?: Dependencies["release"];
  outcome?: string;
  body?: Record<string, unknown>;
}) {
  const paths: string[] = [];
  const settled: string[] = [];
  const backgrounds: unknown[] = [];
  let released = 0;
  const provider = createHaikuProvider({
    apiKey: "synthetic",
    maxInputEstimateTokens: 8192,
    fetcher: async (url) => {
      const path = String(url).replace("https://api.anthropic.com/v1/", "");
      paths.push(path);
      return path === "messages/count_tokens"
        ? (o.count ?? (() => Response.json({ input_tokens: 100 })))()
        : (o.messages ?? (() => new Response(null, { status: 500 })))();
    },
  });
  const deps: Dependencies = {
    authenticate: async () => ({ userId: user, sessionId: session }),
    policy: async () => ({ ...policy }),
    provider: () => provider,
    consentStatus: async () => ({ granted: true, scope: ["normal"] }),
    grantConsent: async () => true,
    withdrawConsent: async () => {},
    reserve: async (...args) => {
      backgrounds.push(args[6]);
      return { outcome: o.outcome ?? "reserved", lease };
    },
    estimateReservation: async () => true,
    release: async (c, r, l) => {
      assert(c.userId === user && r === id && l === lease);
      released++;
      return await (o.release ?? (async () => true))(c, r, l);
    },
    settle: async (_c, _r, _l, _cost, outcome) => {
      settled.push(outcome);
      return true;
    },
  };
  const log = console.error;
  console.error = () => {};
  try {
    const res = await createAiGateway(deps)(
      new Request("https://fixture.invalid/ai-gateway", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({
          id,
          task: "ask",
          text: "Synthetic question",
          consentVersion: CONSENT_VERSION,
          policyVersion: policy.version,
          ...o.body,
        }),
      }),
    );
    return {
      status: res.status,
      error: (await res.json()).error,
      paths,
      settled,
      backgrounds,
      released,
    };
  } finally {
    console.error = log;
  }
}

Deno.test("a request that ends before the paid call is given back, not charged", async () => {
  for (
    const count of [
      () => new Response(null, { status: 529 }),
      () => Response.json({ input_tokens: 9000 }),
      () => {
        throw new TypeError("synthetic network failure");
      },
    ]
  ) {
    const r = await run({ count });
    assert(r.status === 503 && r.error === "provider_unavailable");
    assert(r.released === 1 && r.settled.length === 0);
    assert(!r.paths.includes("messages"));
  }
});
Deno.test("from the paid call on nothing is given back", async () => {
  const r = await run({});
  assert(r.paths.includes("messages") && r.released === 0);
  assert(r.status === 409 && r.settled.join() === "uncertain");
});
Deno.test("when the database does not give it back, the request stays charged", async () => {
  for (
    const release of [async () => false, async () => {
      throw new Error("database_unavailable");
    }]
  ) {
    const r = await run({
      count: () => new Response(null, { status: 529 }),
      release,
    });
    assert(r.status === 409 && r.settled.join() === "uncertain");
  }
});
Deno.test("a used id of a released request asks for a new one, without a call", async () => {
  const r = await run({ outcome: "released" });
  assert(r.status === 503 && r.error === "provider_unavailable");
  assert(r.paths.length === 0);
});
Deno.test("background work names itself; everything else is a person waiting", async () => {
  assert((await run({})).backgrounds[0] === false);
  assert((await run({ body: { background: false } })).backgrounds[0] === false);
  const r = await run({
    body: { background: true },
    outcome: "background_paused",
  });
  assert(r.backgrounds[0] === true && r.paths.length === 0);
  assert(r.status === 429 && r.error === "background_paused");
  for (const bad of ["true", 1, null]) {
    const b = await run({ body: { background: bad } });
    assert(b.status === 400 && b.backgrounds.length === 0);
  }
});
Deno.test("text the provider cannot read is refused before it takes a place", async () => {
  for (const text of ["a\ud800", "\u0001\u0002", "\u200b", " \n"]) {
    const r = await run({ body: { text } });
    assert(r.status === 400 && r.backgrounds.length === 0, text);
  }
  const history = [{ role: "user", text: "\udc00" }, {
    role: "assistant",
    text: "ok",
  }];
  const h = await run({ body: { history } });
  assert(h.status === 400 && h.backgrounds.length === 0);
  for (
    const text of [
      "?",
      "\u{1f468}\u200d\u{1f469}",
      "\u0645\u0631\u062d\u0628\u0627",
    ]
  ) {
    assert((await run({ body: { text } })).status !== 400, text);
  }
});
Deno.test("the ports: no policy without a budget, background and release as sent", async () => {
  const sent: { url: string; body: Record<string, unknown> }[] = [];
  let answer: unknown = policy;
  const d = supabasePorts("https://fixture.invalid", "server", async (u, i) => {
    sent.push({ url: String(u), body: JSON.parse(String(i?.body)) });
    return Response.json(answer);
  });
  assert((await d.policy()).daily_budget_nano_usd === 1_000_000_000);
  for (
    const missing of ["daily_budget_nano_usd", "monthly_budget_nano_usd"]
  ) {
    for (const value of [undefined, null, 0]) {
      answer = { ...policy, [missing]: value };
      let refused = false;
      try {
        await d.policy();
      } catch {
        refused = true;
      }
      assert(refused, `${missing} ${value}`);
    }
  }
  const c = { userId: user, sessionId: session };
  const consent = { version: CONSENT_VERSION, classes: ["normal" as const] };
  answer = { outcome: "reserved", lease };
  await d.reserve(c, id, "a".repeat(64), id, "ask", consent);
  assert(sent.at(-1)!.body.p_background === false);
  await d.reserve(c, id, "a".repeat(64), id, "ask", consent, true);
  assert(sent.at(-1)!.body.p_background === true);
  answer = true;
  assert(await d.release!(c, id, lease));
  const last = sent.at(-1)!;
  assert(
    last.url.endsWith("/ai_gateway_release") && last.body.p_user === user &&
      last.body.p_request === id && last.body.p_lease === lease,
  );
});
