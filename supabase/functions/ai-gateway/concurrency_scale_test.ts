// deno-lint-ignore-file require-await -- the fakes keep the async shape of the real calls
// LIFE-011: global concurrency range (<= 64) and Retry-After on 429s.
import {
  CONSENT_VERSION,
  createAiGateway,
  Dependencies,
  Policy,
  RETRY_AFTER_CONCURRENT_SECONDS,
  RETRY_AFTER_OWN_PLACE_MAX_SECONDS,
  RETRY_AFTER_RATE_SECONDS,
  type Reservation,
} from "./handler.ts";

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
  provider: "synthetic",
  model: "fixture",
  billing_version: "test-prices-not-live",
  daily_requests: 2,
  requests_per_minute: 2,
  concurrent_requests: 1,
  global_concurrent_requests: 1,
  max_input_bytes: 100,
  max_input_estimate_tokens: 200,
  input_context_ceiling_tokens: 200,
  estimate_margin_percent: 0,
  estimate_padding_tokens: 0,
  long_input_nano_usd_per_token: 10,
  long_output_nano_usd_per_token: 20,
  max_output_tokens: 50,
  max_output_bytes: 500,
  input_nano_usd_per_token: 10,
  output_nano_usd_per_token: 20,
  total_budget_nano_usd: 10000,
};

function gateway(
  global: number,
  outcome: string,
  extra: Record<string, unknown> = {},
): { run: () => Promise<Response> } {
  const deps: Dependencies = {
    authenticate: async () => ({ userId: user, sessionId: session }),
    policy: async () => ({ ...policy, global_concurrent_requests: global }),
    provider: () => ({
      complete: async () => ({
        result: "synthetic answer",
        inputTokens: 30,
        outputTokens: 5,
      }),
    }),
    consentStatus: async () => ({ granted: true, scope: ["normal"] }),
    grantConsent: async () => true,
    withdrawConsent: async () => {},
    reserve: async () =>
      outcome === "reserved"
        ? { outcome, lease }
        : { outcome, ...extra } as Reservation,
    settle: async () => true,
  };
  const request = () =>
    new Request("https://fixture.invalid/ai-gateway", {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({
        id,
        task: "ask",
        text: "Synthetic input",
        consentVersion: CONSENT_VERSION,
        policyVersion: policy.version,
      }),
    });
  return { run: () => createAiGateway(deps)(request()) };
}

Deno.test("validPolicy: global_concurrent_requests 16 and 64 accepted, 65 rejected", async () => {
  for (const n of [1, 16, 64]) {
    const res = await gateway(n, "reserved").run();
    assert(res.status === 200, `global=${n} status ${res.status}`);
  }
  const res = await gateway(65, "reserved").run();
  assert(res.status === 503, `65 status ${res.status}`);
  assert((await res.json()).error === "gateway_disabled");
});

Deno.test("429 concurrent_limit and rate_limit carry Retry-After; body and code unchanged", async () => {
  const c = await gateway(16, "concurrent_limit").run();
  assert(c.status === 429);
  assert(
    c.headers.get("retry-after") === String(RETRY_AFTER_CONCURRENT_SECONDS),
  );
  assert(JSON.stringify(await c.json()) === '{"error":"concurrent_limit"}');
  const r = await gateway(16, "rate_limit").run();
  assert(r.status === 429);
  assert(r.headers.get("retry-after") === String(RETRY_AFTER_RATE_SECONDS));
  assert(JSON.stringify(await r.json()) === '{"error":"rate_limit"}');
  const d = await gateway(16, "daily_limit").run();
  assert(d.status === 429 && d.headers.get("retry-after") === null);
});

Deno.test("429 concurrent_limit: the wait the database names for the own place, else 3 s", async () => {
  for (const wait of [3, 570, RETRY_AFTER_OWN_PLACE_MAX_SECONDS]) {
    const r = await gateway(1, "concurrent_limit", { retry_after: wait }).run();
    assert(r.status === 429, "status " + r.status);
    assert(r.headers.get("retry-after") === String(wait), "wait " + wait);
    assert((await r.json()).error === "concurrent_limit");
  }
  // Out of range or not a whole number: the short wait as before, never a
  // value the client would refuse or a wait longer than the closing time.
  for (const wait of [0, 2, 601, 3.5, "570", null, -1, Number.NaN]) {
    const r = await gateway(1, "concurrent_limit", { retry_after: wait }).run();
    assert(
      r.headers.get("retry-after") === String(RETRY_AFTER_CONCURRENT_SECONDS),
      "wait " + String(wait) + ": " + r.headers.get("retry-after"),
    );
  }
});
