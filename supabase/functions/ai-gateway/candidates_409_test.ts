// Root-cause candidate tests for the first live "Beyne sor" POST (2026-11-05):
// 409 review_required after ~190 ms, row `uncertain`, reservation still at the
// initial (pre-count) estimate, no Anthropic Messages log, no spend.
//
// Every provider failure before a terminal receipt ends in the same response
// (handler.ts catch block), so the HTTP status cannot tell the causes apart;
// only the logged `stage` can. Each test below drives the real handler with the
// real Haiku adapter over a scripted fetcher (no network, no secrets) and pins
// the stage a fresh-account live try must show for that candidate.
//
// Evidence rule used throughout: ai_gateway_estimate_reservation reprices the
// row to estimatedReserve(p, tokens) before any `messages` call. A failure that
// leaves the reservation at estimatedReserve(p) therefore happened at or before
// the estimate RPC; a failure after it settles at the smaller, repriced amount.
import {
  CONSENT_VERSION,
  createAiGateway,
  type Dependencies,
  estimatedReserve,
  type Policy,
} from "./handler.ts";
import { createHaikuProvider, HAIKU_MODEL } from "./haiku.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}
const user = "10000000-0000-4000-8000-000000000001";
const session = "20000000-0000-4000-8000-000000000001";
const id = "30000000-0000-4000-8000-000000000001";
const lease = "40000000-0000-4000-8000-000000000001";
const apiKey = "synthetic-secret-key";

const policy: Policy = {
  enabled: true,
  version: id,
  provider: "anthropic",
  model: HAIKU_MODEL,
  billing_version: "haiku55-estimate-margin-20261016",
  daily_requests: 20,
  requests_per_minute: 5,
  concurrent_requests: 1,
  global_concurrent_requests: 2,
  max_input_bytes: 4096,
  max_input_estimate_tokens: 4000,
  input_context_ceiling_tokens: 1048576,
  estimate_margin_percent: 20,
  estimate_padding_tokens: 100,
  long_input_nano_usd_per_token: 500,
  long_output_nano_usd_per_token: 2500,
  max_output_tokens: 256,
  max_output_bytes: 8192,
  input_nano_usd_per_token: 100,
  output_nano_usd_per_token: 500,
  total_budget_nano_usd: null,
};
const initialReserve = estimatedReserve(policy);
const COUNTED = 120;
const repricedReserve = estimatedReserve(policy, COUNTED);

type Step = (body: Record<string, unknown>) => Response | Promise<Response>;
const ok = (body: unknown): Step => () =>
  Response.json(body, { headers: { "request-id": "req_Synthetic00001" } });
const status = (code: number): Step => () =>
  new Response(JSON.stringify({ error: "synthetic provider body" }), {
    status: code,
  });
const goodMessage = ok({
  type: "message",
  role: "assistant",
  id: "msg_Synthetic00001",
  model: HAIKU_MODEL,
  stop_reason: "end_turn",
  content: [{ type: "text", text: "Synthetic answer" }],
  usage: { input_tokens: COUNTED, output_tokens: 5 },
});

async function run(script: {
  count?: Step;
  messages?: Step;
  estimate?: () => Promise<boolean>;
}) {
  const wire: { path: string; body: Record<string, unknown> }[] = [];
  const fetcher: typeof fetch = async (url, init) => {
    const path = String(url).replace("https://api.anthropic.com/v1/", "");
    const body = JSON.parse(String(init?.body));
    wire.push({ path, body });
    const step = path === "messages/count_tokens"
      ? script.count ?? ok({ input_tokens: COUNTED })
      : script.messages ?? goodMessage;
    return await step(body);
  };
  const provider = createHaikuProvider({
    apiKey,
    maxInputEstimateTokens: policy.max_input_estimate_tokens!,
    fetcher,
  });
  const settled: { amount: number; outcome: string }[] = [];
  let estimateCalls = 0;
  const deps: Dependencies = {
    authenticate: async () => ({ userId: user, sessionId: session }),
    policy: async () => ({ ...policy }),
    provider: () => provider,
    consentStatus: async () => ({ granted: true, scope: ["normal"] }),
    grantConsent: async () => true,
    withdrawConsent: async () => {},
    reserve: async () => ({ outcome: "reserved", lease }),
    estimateReservation: async () => {
      estimateCalls++;
      return await (script.estimate ?? (async () => true))();
    },
    settle: async (_c, _id, _lease, amount, outcome) => {
      settled.push({ amount, outcome });
      return true;
    },
  };
  const logs: string[] = [];
  const original = console.error;
  console.error = (line: unknown) => logs.push(String(line));
  let res: Response;
  try {
    res = await createAiGateway(deps)(
      new Request("https://fixture.invalid/ai-gateway", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({
          id,
          task: "ask",
          text: "Synthetic question",
          consentVersion: CONSENT_VERSION,
          policyVersion: policy.version,
        }),
      }),
    );
  } finally {
    console.error = original;
  }
  assert(logs.length === 1, "exactly one failure log line");
  const log = JSON.parse(logs[0]);
  assert(
    log.event === "ai_gateway_provider_failure" &&
      Object.keys(log).sort().join() ===
        "estimateConfirmed,event,stage,terminal" &&
      !logs[0].includes(apiKey) && !logs[0].includes("synthetic provider body"),
    "log carries a fixed stage only",
  );
  return {
    status: res.status,
    error: (await res.json()).error as string,
    stage: log.stage as string,
    estimateConfirmed: log.estimateConfirmed as boolean,
    settled,
    estimateCalls,
    wire,
  };
}
// The shared 409 shape every pre-receipt failure produces, plus the evidence
// pair: where the row's reservation stood when it was marked uncertain.
function expectUncertain(
  r: Awaited<ReturnType<typeof run>>,
  stage: string,
  amount: number,
) {
  assert(r.status === 409 && r.error === "review_required", "409 shape");
  assert(r.stage === stage, `stage ${r.stage} != ${stage}`);
  assert(
    r.settled.length === 1 && r.settled[0].outcome === "uncertain" &&
      r.settled[0].amount === amount,
    `settled ${JSON.stringify(r.settled)} expected uncertain at ${amount}`,
  );
}

Deno.test("sanity: repriced reserve is strictly below the initial reserve", () => {
  assert(repricedReserve < initialReserve);
});

// ---- Candidates at or before the estimate RPC: fit the evidence -----------
// (row stays at the initial reserve, estimateConfirmed=false)

Deno.test("C1 count_tokens HTTP 400 (bad parameter): provider_http_count_tokens_400", async () => {
  const r = await run({ count: status(400) });
  expectUncertain(r, "provider_http_count_tokens_400", initialReserve);
  assert(r.estimateCalls === 0 && !r.estimateConfirmed);
  assert(r.wire.length === 1 && r.wire[0].path === "messages/count_tokens");
});
Deno.test("C2 count_tokens HTTP 401 (key invalid): provider_http_count_tokens_401", async () => {
  const r = await run({ count: status(401) });
  expectUncertain(r, "provider_http_count_tokens_401", initialReserve);
  assert(r.estimateCalls === 0 && r.wire.length === 1);
});
Deno.test("C3 count_tokens HTTP 404 (model name rejected): provider_http_count_tokens_404", async () => {
  const r = await run({ count: status(404) });
  expectUncertain(r, "provider_http_count_tokens_404", initialReserve);
  assert(r.estimateCalls === 0 && r.wire.length === 1);
  assert(r.wire[0].body.model === HAIKU_MODEL);
});
Deno.test("C4 count_tokens transport failure (network/TLS): exception_TypeError", async () => {
  const r = await run({
    count: () => {
      throw new TypeError("synthetic network failure");
    },
  });
  expectUncertain(r, "exception_TypeError", initialReserve);
  assert(r.estimateCalls === 0 && r.wire.length === 1);
});
Deno.test("C5 count_tokens answer above max_input_estimate_tokens: provider_input_limit", async () => {
  const r = await run({
    count: ok({ input_tokens: policy.max_input_estimate_tokens! + 1 }),
  });
  expectUncertain(r, "provider_input_limit", initialReserve);
  assert(r.estimateCalls === 0 && r.wire.length === 1);
});
Deno.test("C6 count_tokens answer malformed (no input_tokens): provider_input_limit", async () => {
  const r = await run({ count: ok({ unexpected: true }) });
  expectUncertain(r, "provider_input_limit", initialReserve);
  assert(r.estimateCalls === 0);
});
Deno.test("C7 estimate RPC refuses (false): estimate_unconfirmed, messages never sent", async () => {
  const r = await run({ estimate: async () => false });
  expectUncertain(r, "estimate_unconfirmed", initialReserve);
  assert(r.estimateCalls === 1 && !r.estimateConfirmed);
  assert(r.wire.length === 1 && r.wire[0].path === "messages/count_tokens");
});
Deno.test("C8 estimate RPC transport/database error: database_unavailable, messages never sent", async () => {
  const r = await run({
    estimate: async () => {
      throw new Error("database_unavailable");
    },
  });
  expectUncertain(r, "database_unavailable", initialReserve);
  assert(r.estimateCalls === 1 && !r.estimateConfirmed);
  assert(r.wire.length === 1);
});

// ---- Candidates after the estimate RPC: do NOT fit the evidence -----------
// (the row would have been repriced down before `messages` was sent)

Deno.test("M1 messages HTTP 400 (service_tier/output_config rejected): reprice happened first", async () => {
  const r = await run({ messages: status(400) });
  expectUncertain(r, "provider_http_messages_400", repricedReserve);
  assert(r.estimateConfirmed && r.estimateCalls === 1);
  assert(r.wire.length === 2 && r.wire[1].path === "messages");
  const sent = r.wire[1].body;
  assert(
    sent.service_tier === "standard_only" &&
      JSON.stringify(sent.output_config) === '{"effort":"low"}',
    "the two suspect parameters are exactly what messages sends",
  );
  assert(
    !("service_tier" in r.wire[0].body) && !("output_config" in r.wire[0].body),
    "count_tokens never carries them",
  );
  assert(r.settled[0].amount < initialReserve);
});
Deno.test("M2 messages HTTP 401/404 (key or model rejected on generation): reprice happened first", async () => {
  for (const code of [401, 404]) {
    const r = await run({ messages: status(code) });
    expectUncertain(r, `provider_http_messages_${code}`, repricedReserve);
    assert(r.estimateConfirmed && r.settled[0].amount < initialReserve);
  }
});
Deno.test("M3 messages answer fails validation (usage/stop_reason): provider_output after reprice", async () => {
  const r = await run({
    messages: ok({
      type: "message",
      role: "assistant",
      id: "msg_Synthetic00001",
      model: HAIKU_MODEL,
      stop_reason: "end_turn",
      content: [{ type: "text", text: "Synthetic answer" }],
      usage: { input_tokens: COUNTED, output_tokens: 5, service_tier: "batch" },
    }),
  });
  // service_tier "batch" is not terminalReady, so no receipt is recorded and
  // the answer stays review_required; it still follows the reprice.
  assert(r.status === 409 && r.error === "review_required");
  assert(r.estimateConfirmed && r.stage === "provider_output");
  assert(r.settled[0].amount < initialReserve);
});
