// YENI-46: usage tolerance, malformed JSON and refusal, driven through the
// real handler and the real Haiku adapter over a scripted fetcher (no network,
// synthetic values only). Measured+receipted usage is settled even when the
// output is unusable; unmeasurable usage keeps the G1 uncertain rule.
import {
  CONSENT_VERSION,
  createAiGateway,
  type Dependencies,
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
const RAW_OUT = "ZXQ-model-raw-output-text";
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

type Settle = unknown[];
async function run(
  task: "ask" | "journal_extract",
  patch: Record<string, unknown>,
  settleBehavior: "ok" | "false" | "throw" = "ok",
) {
  const settled: Settle[] = [];
  let reconciles = 0;
  const logs: string[] = [];
  const message = {
    type: "message",
    role: "assistant",
    id: "msg_Synthetic00001",
    model: HAIKU_MODEL,
    stop_reason: "end_turn",
    content: [{ type: "text", text: "Synthetic answer" }],
    usage: { input_tokens: 120, output_tokens: 5 },
    ...patch,
  };
  const provider = createHaikuProvider({
    apiKey: "synthetic-secret-key",
    maxInputEstimateTokens: policy.max_input_estimate_tokens!,
    fetcher: async (url) =>
      Response.json(
        String(url).endsWith("/messages/count_tokens")
          ? { input_tokens: 120 }
          : message,
        { headers: { "request-id": "req_Synthetic00001" } },
      ),
  });
  const deps: Dependencies = {
    authenticate: async () => ({ userId: user, sessionId: session }),
    policy: async () => ({ ...policy }),
    provider: () => provider,
    consentStatus: async () => ({
      granted: true,
      scope: ["normal", "health", "finance"],
    }),
    grantConsent: async () => true,
    withdrawConsent: async () => {},
    reserve: async () => ({ outcome: "reserved", lease }),
    estimateReservation: async () => true,
    settle: async (...args) => {
      settled.push(args);
      if (settleBehavior === "throw" && args[4] === "succeeded") {
        throw new Error("db down");
      }
      return !(settleBehavior === "false" && args[4] === "succeeded");
    },
    reconcile: async () => {
      reconciles++;
      return true;
    },
  };
  const original = console.error;
  console.error = (...a: unknown[]) => logs.push(a.map(String).join(" "));
  let res: Response;
  try {
    res = await createAiGateway(deps)(
      new Request("https://fixture.invalid/ai-gateway", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({
          id,
          task,
          text: "Synthetic question",
          consentVersion: CONSENT_VERSION,
          policyVersion: policy.version,
        }),
      }),
    );
  } finally {
    console.error = original;
  }
  const body = await res.text();
  return { res, body, settled, logs, reconciles: () => reconciles };
}
const goodUsageCost = 120 * 100 + 5 * 500;
const jsonText = (text: string) => ({ content: [{ type: "text", text }] });

Deno.test("(a) unknown new usage fields (flat and nested) still count as verified usage", async () => {
  const r = await run("ask", {
    usage: {
      input_tokens: 120,
      output_tokens: 5,
      brand_new_counter: 7,
      brand_new_group: { a: { b: 1 }, c: "x" },
      service_tier: "standard",
      inference_geo: "global",
    },
  });
  assert(r.res.status === 200, `status ${r.res.status}`);
  assert(r.settled.length === 1 && r.settled[0][4] === "succeeded");
  assert(r.settled[0][3] === goodUsageCost);
});

Deno.test("(b) missing, negative or text known counters take the uncertain path", async () => {
  for (
    const usage of [
      { output_tokens: 5 },
      { input_tokens: 120 },
      { input_tokens: 120, output_tokens: -1 },
      { input_tokens: "120", output_tokens: 5 },
      { input_tokens: 120, output_tokens: 5, cache_read_input_tokens: 3 },
    ]
  ) {
    const r = await run("ask", { usage });
    assert(r.res.status === 409, `status ${r.res.status}`);
    assert(r.settled.length === 1 && r.settled[0][4] === "uncertain");
  }
});

Deno.test("(c) malformed JSON with verified usage settles the measured cost and answers model_output_invalid", async () => {
  for (
    const text of [`${RAW_OUT} {not json`, "[1,2]", '{"unrelated":true}']
  ) {
    const r = await run("journal_extract", jsonText(text));
    assert(r.res.status === 502, `status ${r.res.status}`);
    assert(JSON.parse(r.body).error === "model_output_invalid");
    assert(r.settled.length === 1);
    assert(
      r.settled[0][4] === "succeeded" && r.settled[0][3] === goodUsageCost,
    );
    assert(
      JSON.stringify(r.settled[0][5]) ===
        '{"inputTokens":120,"outputTokens":5}',
    );
  }
});

Deno.test("(c2) schema-invalid JSON object with verified usage is settled too", async () => {
  const r = await run(
    "journal_extract",
    jsonText('{"confidence":5,"actions":[]}'),
  );
  assert(r.res.status === 502 && r.settled[0][4] === "succeeded");
  assert(JSON.parse(r.body).error === "model_output_invalid");
});

Deno.test("(d) malformed JSON with unverifiable usage keeps the G1 uncertain rule", async () => {
  const r = await run("journal_extract", {
    ...jsonText(`${RAW_OUT} {not json`),
    usage: { input_tokens: 120 },
  });
  assert(r.res.status === 409, `status ${r.res.status}`);
  assert(r.settled.length === 1 && r.settled[0][4] === "uncertain");
});

Deno.test("(e) refusal with verified usage settles and answers model_refused", async () => {
  for (const task of ["ask", "journal_extract"] as const) {
    const r = await run(task, { stop_reason: "refusal", content: [] });
    assert(r.res.status === 422, `status ${r.res.status}`);
    assert(JSON.parse(r.body).error === "model_refused");
    assert(r.settled.length === 1);
    assert(
      r.settled[0][4] === "succeeded" && r.settled[0][3] === goodUsageCost,
    );
  }
});

Deno.test("(f) refusal with unverifiable usage keeps the G1 uncertain rule", async () => {
  const r = await run("ask", {
    stop_reason: "refusal",
    content: [],
    usage: { input_tokens: 120, output_tokens: "5" },
  });
  assert(r.res.status === 409, `status ${r.res.status}`);
  assert(r.settled.length === 1 && r.settled[0][4] === "uncertain");
});

Deno.test("(g) error bodies and logs never carry raw model text", async () => {
  const bad = await run("journal_extract", jsonText(`${RAW_OUT} {not json`));
  const refused = await run("ask", {
    stop_reason: "refusal",
    content: [{ type: "text", text: RAW_OUT }],
  });
  for (const r of [bad, refused]) {
    assert(!r.body.includes(RAW_OUT) && !r.body.includes("Synthetic question"));
    assert(r.logs.length === 1 && !r.logs[0].includes(RAW_OUT));
    assert(!JSON.stringify(r.settled).includes(RAW_OUT));
  }
  assert(JSON.parse(bad.logs[0]).stage === "model_output_invalid");
  assert(JSON.parse(refused.logs[0]).stage === "model_refused");
});

Deno.test("(h) non-standard tier/speed/geo labels stay uncertain (price table has no multiplier)", async () => {
  for (
    const extra of [
      { service_tier: "priority" },
      { service_tier: "batch" },
      { speed: "fast" },
      { inference_geo: "eu" },
      { inference_geo: "us" },
    ]
  ) {
    const r = await run("ask", {
      usage: { input_tokens: 120, output_tokens: 5, ...extra },
    });
    assert(r.res.status === 409, `${JSON.stringify(extra)} ${r.res.status}`);
    assert(r.settled.length === 1 && r.settled[0][4] === "uncertain");
  }
  const ok = await run("ask", {
    usage: {
      input_tokens: 120,
      output_tokens: 5,
      service_tier: null,
      speed: "standard",
      inference_geo: "global",
    },
  });
  assert(ok.res.status === 200);
});

Deno.test("(i) truncated or non-text answer: verified usage settles (502), unverified stays uncertain", async () => {
  for (
    const patch of [
      { stop_reason: "max_tokens" },
      { stop_reason: "stop_sequence" },
      { stop_reason: "pause_turn" },
      { stop_reason: "model_context_window_exceeded" },
      { stop_reason: "tool_use" },
      { content: [{ type: "text", text: "a" }, { type: "text", text: "b" }] },
      { content: [{ type: "tool_use", id: "x", name: "y", input: {} }] },
    ]
  ) {
    const r = await run("ask", patch);
    assert(r.res.status === 502, `${JSON.stringify(patch)} ${r.res.status}`);
    assert(JSON.parse(r.body).error === "model_output_invalid");
    assert(r.settled.length === 1 && r.settled[0][4] === "succeeded");
    assert(r.settled[0][3] === goodUsageCost);
    const u = await run("ask", {
      ...patch,
      usage: { input_tokens: 120, output_tokens: "5" },
    });
    assert(u.res.status === 409, `${JSON.stringify(patch)} ${u.res.status}`);
    assert(u.settled.length === 1 && u.settled[0][4] === "uncertain");
  }
});

Deno.test("(j) failing settle on a rejected answer reconciles and answers settlement_unavailable", async () => {
  for (const behavior of ["false", "throw"] as const) {
    const r = await run(
      "journal_extract",
      jsonText("{not json"),
      behavior,
    );
    assert(r.res.status === 503, `${behavior} ${r.res.status}`);
    assert(JSON.parse(r.body).error === "settlement_unavailable");
    assert(r.reconciles() === 1, `${behavior} reconciles ${r.reconciles()}`);
  }
});

Deno.test("(k) ask with empty model text and verified usage is settled", async () => {
  const r = await run("ask", jsonText("   "));
  assert(r.res.status === 502, `status ${r.res.status}`);
  assert(JSON.parse(r.body).error === "model_output_invalid");
  assert(r.settled.length === 1 && r.settled[0][4] === "succeeded");
});
