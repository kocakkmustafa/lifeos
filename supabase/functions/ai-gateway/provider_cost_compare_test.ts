// L2-115: cost of the two billing adapters the gateway has had, CALCULATED from
// the prices in the code for three made-up request sizes. No provider call, no
// measurement. The table in docs/AI_PROVIDER_CHANGE.md is these numbers; this
// test keeps both in step.
//
// - "envelope" (20261016110204_ai_gateway_money_envelope_review.sql): flat
//   500 / 2500 nanoUSD per input / output token, and every request held the
//   whole published context (1,048,576 tokens) plus the output cap.
// - "estimate" (20261016112952, billing version haiku55-estimate-margin-20261016,
//   the one in force): 100 / 500 nanoUSD per token up to 100,000 input tokens,
//   500 / 2500 above, and the hold is the counted input with margin and padding.
// Both for the same model; the published price page lists 0.10 / 0.50 USD per
// million tokens up to 100,000 input tokens and 0.50 / 2.50 above.
import { estimatedReserve, type Policy, usageCost } from "./handler.ts";
import { HAIKU_INPUT_CONTEXT_CEILING, HAIKU_MODEL } from "./haiku.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

// The documented defaults of policy A (docs/AI_GATEWAY.md, "Economic policy A").
const estimate: Policy = {
  enabled: true,
  version: "50000000-0000-4000-8000-0000000c0575",
  provider: "anthropic",
  model: HAIKU_MODEL,
  billing_version: "haiku55-estimate-margin-20261016",
  daily_requests: 20,
  requests_per_minute: 2,
  concurrent_requests: 1,
  global_concurrent_requests: 1,
  max_input_bytes: 4096,
  max_input_estimate_tokens: 8192,
  input_context_ceiling_tokens: HAIKU_INPUT_CONTEXT_CEILING,
  estimate_margin_percent: 25,
  estimate_padding_tokens: 256,
  max_output_tokens: 512,
  max_output_bytes: 8192,
  input_nano_usd_per_token: 100,
  output_nano_usd_per_token: 500,
  long_input_nano_usd_per_token: 500,
  long_output_nano_usd_per_token: 2500,
  total_budget_nano_usd: null,
};
// The envelope adapter: one flat price, no long-context step.
const envelope = { input: 500, output: 2500 };
const envelopeHold = (p: Policy) =>
  HAIKU_INPUT_CONTEXT_CEILING * envelope.input +
  p.max_output_tokens! * envelope.output;
const envelopeCost = (inputs: number, outputs: number) =>
  inputs * envelope.input + outputs * envelope.output;

// Made-up sizes: counted input tokens = billed input tokens (an assumption).
const sizes = [
  { name: "small", input: 300, output: 80 },
  { name: "medium", input: 2000, output: 300 },
  { name: "large", input: 8000, output: 512 },
];
// nanoUSD: [estimate hold, estimate charge, envelope hold, envelope charge]
const expected: Record<string, number[]> = {
  small: [1_595_500, 70_000, 525_568_000, 350_000],
  medium: [2_658_000, 350_000, 525_568_000, 1_750_000],
  large: [6_408_000, 1_056_000, 525_568_000, 5_280_000],
};

Deno.test("cost of both billing adapters for three request sizes (calculated)", () => {
  for (const s of sizes) {
    const got = [
      estimatedReserve(estimate, s.input),
      usageCost(estimate, s.input, s.output),
      envelopeHold(estimate),
      envelopeCost(s.input, s.output),
    ];
    assert(
      JSON.stringify(got) === JSON.stringify(expected[s.name]),
      `${s.name}: ${JSON.stringify(got)}`,
    );
    // The adapter in force charges a fifth of the envelope for every size and
    // never holds more than the envelope did.
    assert(got[1] * 5 === got[3], `${s.name}: charge ratio`);
    assert(got[0] < got[2], `${s.name}: hold`);
  }
  // A day of 20 large requests stays below one envelope hold.
  assert(20 * expected.large[1] < expected.large[2], "day of large requests");
});

Deno.test("above 100,000 input tokens the estimate adapter charges the long price", () => {
  // Not reachable under policy A (8192 counted tokens at most); the step exists
  // because the provider prices a whole request by its input length.
  assert(usageCost(estimate, 100_000, 10) === 100_000 * 100 + 10 * 500);
  assert(usageCost(estimate, 100_001, 10) === 100_001 * 500 + 10 * 2500);
  assert(usageCost(estimate, 100_001, 10) === envelopeCost(100_001, 10));
});
