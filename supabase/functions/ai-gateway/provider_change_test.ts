// L2-115: a changed provider answer never becomes a wrong record.
//
// One fixture table of changed provider answers, each driven through the real
// handler and the real Haiku adapter over a scripted fetcher (no network,
// synthetic values only), plus a "try the way back" test for the policy row.
//
// What the adapter relies on (haiku.ts), checked on 2026-12-24 against the
// published Messages API and count_tokens pages and the stop reasons guide:
// - count_tokens: `input_tokens` (integer). Documented response:
//   `{ "input_tokens": number }`.
// - messages: `type: "message"`, `role: "assistant"`, `id` (`msg_...`),
//   `model` (must equal the selected model), `stop_reason`, `content` (exactly
//   one `{type:"text", text}` block for a usable answer), `usage.input_tokens`,
//   `usage.output_tokens`, the known billing dimensions (cache counters,
//   cache_creation, output_tokens_details, server_tool_use) at zero, and
//   `service_tier`/`speed`/`inference_geo` at their standard values; plus the
//   `request-id` response header.
// - Stop reasons the adapter knows: end_turn, max_tokens, stop_sequence,
//   tool_use, pause_turn, refusal, model_context_window_exceeded. The guide
//   now also lists `server_timeout` (beta) and `schema_enforcement_failed`;
//   the adapter does not know them, so they take the uncertain path (rows
//   below). Fields the adapter ignores: stop_sequence, stop_details, container
//   and any field added later.
import {
  CONSENT_VERSION,
  createAiGateway,
  type Dependencies,
  estimatedReserve,
  type Policy,
  type Provider,
  type Task,
} from "./handler.ts";
import { createHaikuProvider, HAIKU_MODEL, SUPPORTED_MODELS } from "./haiku.ts";
import { supabasePorts } from "./transport.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}
const user = "10000000-0000-4000-8000-000000000115";
const session = "20000000-0000-4000-8000-000000000115";
const id = "30000000-0000-4000-8000-000000000115";
const lease = "40000000-0000-4000-8000-000000000115";
const policyA: Policy = {
  enabled: true,
  version: "50000000-0000-4000-8000-00000000000a",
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

const COUNTED = 120;
const baseMessage = () => ({
  type: "message",
  role: "assistant",
  id: "msg_Synthetic00115",
  model: HAIKU_MODEL,
  stop_reason: "end_turn",
  stop_sequence: null,
  content: [{ type: "text", text: "Synthetic answer" }],
  usage: { input_tokens: 120, output_tokens: 5 },
});
const VALID_JOURNAL =
  '{"confidence":0.9,"actions":[{"type":"health_log","date":"2026-12-24","water_ml":500}]}';

// A scripted wire answer: a JSON value, or raw bytes for broken bodies.
type Wire = { json: unknown } | { raw: string; type?: string };
type Money =
  | "measured" // settled exactly once as succeeded with the measured cost
  | "uncertain" // settled exactly once as uncertain with the confirmed reserve (the
  //   database keeps its own row amount: L2-114 contracts)
  | "released" // no paid call, no settle, the hold given back
  | "held_no_release"; // no paid call, release refused: uncertain at max reserve

type Row = {
  name: string;
  task?: Task;
  message?: (m: ReturnType<typeof baseMessage>) => Wire;
  count?: Wire;
  requestId?: string | null;
  release?: boolean;
  status: number;
  error?: string; // absent = 200 with a result
  result?: unknown;
  money: Money;
};

const json = (value: unknown): Wire => ({ json: value });
const patch = (p: Record<string, unknown>) => (m: Record<string, unknown>) =>
  json({ ...m, ...p });
const text = (t: string) => patch({ content: [{ type: "text", text: t }] });

const rows: Row[] = [
  // Control: the unchanged answer.
  {
    name: "unchanged answer",
    status: 200,
    result: "Synthetic answer",
    money: "measured",
  },
  // Missing fields.
  {
    name: "missing content",
    message: patch({ content: undefined }),
    status: 502,
    error: "model_output_invalid",
    money: "measured",
  },
  {
    name: "missing id",
    message: patch({ id: undefined }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  {
    name: "missing stop_reason",
    message: patch({ stop_reason: undefined }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  {
    name: "missing usage",
    message: patch({ usage: undefined }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  {
    name: "missing request-id header",
    requestId: null,
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  // Renamed fields.
  {
    name: "renamed stop_reason -> stopReason",
    message: patch({ stop_reason: undefined, stopReason: "end_turn" }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  {
    name: "renamed usage.input_tokens -> usage.inputTokens",
    message: patch({ usage: { inputTokens: 120, output_tokens: 5 } }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  {
    name: "renamed content[0].text -> content[0].value",
    message: patch({ content: [{ type: "text", value: "Synthetic answer" }] }),
    status: 502,
    error: "model_output_invalid",
    money: "measured",
  },
  // Extra fields: read correctly when nothing known changed.
  {
    name: "extra field at top level",
    message: patch({ brand_new_top: { a: 1 }, stop_details: null }),
    status: 200,
    result: "Synthetic answer",
    money: "measured",
  },
  {
    name: "extra field inside a content block",
    message: patch({
      content: [{
        type: "text",
        text: "Synthetic answer",
        citations: null,
        brand_new_block_field: 1,
      }],
    }),
    status: 200,
    result: "Synthetic answer",
    money: "measured",
  },
  {
    name: "extra field inside usage",
    message: patch({
      usage: { input_tokens: 120, output_tokens: 5, brand_new_label: "x" },
    }),
    status: 200,
    result: "Synthetic answer",
    money: "measured",
  },
  // Wrong types.
  {
    name: "id is a number",
    message: patch({ id: 115 }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  {
    name: "content is a string",
    message: patch({ content: "Synthetic answer" }),
    status: 502,
    error: "model_output_invalid",
    money: "measured",
  },
  {
    name: "usage.output_tokens is a string",
    message: patch({ usage: { input_tokens: 120, output_tokens: "5" } }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  {
    name: "stop_reason is a number",
    message: patch({ stop_reason: 1 }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  // Cut-off answers.
  {
    name: "raw body ends mid-JSON",
    message: () => ({
      raw:
        '{"type":"message","role":"assistant","id":"msg_Synthetic00115","content":[{"type":"te',
    }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  {
    name: "stop_reason max_tokens",
    message: patch({ stop_reason: "max_tokens" }),
    status: 502,
    error: "model_output_invalid",
    money: "measured",
  },
  {
    name: "extraction JSON cut mid-array",
    task: "journal_extract",
    message: text(
      '{"confidence":0.9,"actions":[{"type":"health_log","date":"2026-12-24"',
    ),
    status: 502,
    error: "model_output_invalid",
    money: "measured",
  },
  {
    name: "extraction with one valid and one invalid item is refused whole",
    task: "journal_extract",
    message: text(
      '{"confidence":0.9,"actions":[{"type":"health_log","date":"2026-12-24","water_ml":500},{"type":"health_log","date":"2026-12-24","brand_new_field":1}]}',
    ),
    status: 502,
    error: "model_output_invalid",
    money: "measured",
  },
  {
    name: "extraction fully valid (control)",
    task: "journal_extract",
    message: text(VALID_JOURNAL),
    status: 200,
    result: JSON.parse(VALID_JOURNAL),
    money: "measured",
  },
  // New stop reasons the adapter does not know.
  {
    name: "new stop_reason server_timeout",
    message: patch({ stop_reason: "server_timeout" }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  {
    name: "new stop_reason schema_enforcement_failed",
    message: patch({ stop_reason: "schema_enforcement_failed" }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  // A new model name in the answer.
  {
    name: "new model name in the answer",
    message: patch({ model: "claude-haiku-9-9" }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  // Changed usage block: a known billing dimension non-zero.
  {
    name: "cache read counter > 0",
    message: patch({
      usage: {
        input_tokens: 120,
        output_tokens: 5,
        cache_read_input_tokens: 40,
      },
    }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  {
    name: "cache_creation group counter > 0",
    message: patch({
      usage: {
        input_tokens: 120,
        output_tokens: 5,
        cache_creation: { ephemeral_5m_input_tokens: 9 },
      },
    }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  {
    name: "service_tier priority",
    message: patch({
      usage: { input_tokens: 120, output_tokens: 5, service_tier: "priority" },
    }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  // Empty answers.
  {
    name: "empty body",
    message: () => ({ raw: "" }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  {
    name: "content []",
    message: patch({ content: [] }),
    status: 502,
    error: "model_output_invalid",
    money: "measured",
  },
  {
    name: 'text ""',
    message: text(""),
    status: 502,
    error: "model_output_invalid",
    money: "measured",
  },
  // An answer in an older form: legacy Text Completions, no usage.
  {
    name: "legacy Text Completions shape",
    message: () =>
      json({
        type: "completion",
        id: "compl_Synthetic00115",
        completion: "Synthetic answer",
        stop_reason: "stop_sequence",
        model: HAIKU_MODEL,
      }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  // An HTML error page with 200.
  {
    name: "HTML error page with 200 on messages",
    message: () => ({
      raw: "<!DOCTYPE html><html><body>Service Unavailable</body></html>",
      type: "text/html",
    }),
    status: 409,
    error: "review_required",
    money: "uncertain",
  },
  // Changed count_tokens answers: the paid call never starts.
  {
    name: "count_tokens missing input_tokens",
    count: json({}),
    status: 503,
    error: "provider_unavailable",
    money: "released",
  },
  {
    name: "count_tokens renamed inputTokens",
    count: json({ inputTokens: COUNTED }),
    status: 503,
    error: "provider_unavailable",
    money: "released",
  },
  {
    name: "count_tokens input_tokens is a string",
    count: json({ input_tokens: String(COUNTED) }),
    status: 503,
    error: "provider_unavailable",
    money: "released",
  },
  {
    name: "count_tokens HTML page with 200",
    count: { raw: "<html>oops</html>", type: "text/html" },
    status: 503,
    error: "provider_unavailable",
    money: "released",
  },
  {
    name: "count_tokens changed and the database refuses release",
    count: json({}),
    release: false,
    status: 409,
    error: "review_required",
    money: "held_no_release",
  },
];

function wireResponse(w: Wire, requestId: string | null): Response {
  const headers: Record<string, string> = requestId
    ? { "request-id": requestId }
    : {};
  if ("json" in w) return Response.json(w.json, { headers });
  return new Response(w.raw, {
    headers: { ...headers, "content-type": w.type ?? "application/json" },
  });
}

type Call = { url: string; body: Record<string, unknown> };
function harness(options: {
  policy: () => Policy;
  wire: (url: string) => Wire;
  requestId?: string | null;
  release?: boolean;
  registry?: "transport" | "direct";
  onMessages?: () => void;
}) {
  const settled: unknown[][] = [];
  const released: unknown[][] = [];
  const reserved: unknown[][] = [];
  const calls: Call[] = [];
  const fetcher = (async (url: string | URL | Request, init?: RequestInit) => {
    const u = String(url);
    calls.push({ url: u, body: JSON.parse(String(init?.body ?? "{}")) });
    if (u.endsWith("/v1/messages")) options.onMessages?.();
    return wireResponse(
      options.wire(u),
      options.requestId === undefined
        ? "req_Synthetic00115"
        : options.requestId,
    );
  }) as typeof fetch;
  const ports = supabasePorts(
    "https://fixture.invalid/",
    "synthetic-service-key",
    fetcher,
    "synthetic-secret-key",
  );
  const deps: Dependencies = {
    authenticate: async () => ({ userId: user, sessionId: session }),
    policy: async () => ({ ...options.policy() }),
    provider: options.registry === "direct"
      ? (p: Policy): Provider =>
        createHaikuProvider({
          apiKey: "synthetic-secret-key",
          model: p.model!,
          maxInputEstimateTokens: p.max_input_estimate_tokens!,
          fetcher,
        })
      : ports.provider,
    consentStatus: async () => ({
      granted: true,
      scope: ["normal", "health", "finance"],
    }),
    grantConsent: async () => true,
    withdrawConsent: async () => {},
    reserve: async (...args) => {
      reserved.push(args);
      return { outcome: "reserved", lease };
    },
    estimateReservation: async () => true,
    release: async (...args) => {
      released.push(args);
      return options.release ?? true;
    },
    settle: async (...args) => {
      settled.push(args);
      return true;
    },
    reconcile: async () => true,
  };
  const gateway = createAiGateway(deps);
  const send = async (task: Task, policyVersion: string) => {
    const original = console.error;
    console.error = () => {};
    try {
      const res = await gateway(
        new Request("https://fixture.invalid/ai-gateway", {
          method: "POST",
          headers: { "content-type": "application/json" },
          body: JSON.stringify({
            id,
            task,
            text: "Synthetic entry text",
            consentVersion: CONSENT_VERSION,
            policyVersion,
          }),
        }),
      );
      return { status: res.status, body: await res.json() };
    } finally {
      console.error = original;
    }
  };
  const paidCalls = () =>
    calls.filter((c) => c.url.endsWith("/v1/messages")).length;
  return { send, settled, released, reserved, calls, paidCalls };
}

function runRow(row: Row) {
  return harness({
    policy: () => policyA,
    requestId: row.requestId,
    release: row.release,
    wire: (url) =>
      url.endsWith("/messages/count_tokens")
        ? row.count ?? json({ input_tokens: COUNTED })
        : row.message
        ? row.message(baseMessage())
        : json(baseMessage()),
  });
}

const measuredCost = 120 * policyA.input_nano_usd_per_token! +
  5 * policyA.output_nano_usd_per_token!;

Deno.test("changed provider answers: exact status, code and money per row", async () => {
  for (const row of rows) {
    const h = runRow(row);
    const r = await h.send(row.task ?? "ask", policyA.version!);
    const at = `[${row.name}]`;
    assert(r.status === row.status, `${at} status ${r.status}`);
    if (row.error) {
      assert(r.body.error === row.error, `${at} error ${r.body.error}`);
      // Never a result unless the answer is fully valid.
      assert(!("result" in r.body), `${at} result leaked`);
    } else {
      assert(r.status === 200 && r.body.id === id, `${at} 200 shape`);
      assert(
        JSON.stringify(r.body.result) === JSON.stringify(row.result),
        `${at} result ${JSON.stringify(r.body.result)}`,
      );
    }
    switch (row.money) {
      case "measured":
        assert(h.paidCalls() === 1, `${at} paid calls ${h.paidCalls()}`);
        assert(h.settled.length === 1, `${at} settles ${h.settled.length}`);
        assert(h.settled[0][4] === "succeeded", `${at} ${h.settled[0][4]}`);
        assert(h.settled[0][3] === measuredCost, `${at} cost`);
        assert(h.released.length === 0, `${at} released`);
        break;
      case "uncertain":
        assert(h.paidCalls() === 1, `${at} paid calls ${h.paidCalls()}`);
        assert(h.settled.length === 1, `${at} settles ${h.settled.length}`);
        assert(h.settled[0][4] === "uncertain", `${at} ${h.settled[0][4]}`);
        assert(
          h.settled[0][3] === estimatedReserve(policyA, COUNTED),
          `${at} reserve ${h.settled[0][3]}`,
        );
        assert(h.released.length === 0, `${at} released`);
        break;
      case "released":
        assert(h.paidCalls() === 0, `${at} paid calls ${h.paidCalls()}`);
        assert(h.settled.length === 0, `${at} settles ${h.settled.length}`);
        assert(h.released.length === 1, `${at} releases ${h.released.length}`);
        break;
      case "held_no_release":
        assert(h.paidCalls() === 0, `${at} paid calls ${h.paidCalls()}`);
        assert(h.released.length === 1, `${at} releases ${h.released.length}`);
        assert(h.settled.length === 1, `${at} settles ${h.settled.length}`);
        assert(h.settled[0][4] === "uncertain", `${at} ${h.settled[0][4]}`);
        // No confirmed count: the whole maximum reserve stays held.
        assert(h.settled[0][3] === estimatedReserve(policyA), `${at} reserve`);
        break;
    }
  }
});

const policyB: Policy = {
  ...policyA,
  version: "50000000-0000-4000-8000-00000000000b",
  // The handler and the SQL check (haiku_estimate_profile) pin this model to
  // one billing version and price floors; B only raises prices.
  input_nano_usd_per_token: 200,
  output_nano_usd_per_token: 1000,
  long_input_nano_usd_per_token: 1000,
  long_output_nano_usd_per_token: 5000,
};

Deno.test("way back: policy row switched A -> B while a request is under way", async () => {
  let current = policyA;
  // Same billing version, other prices: anything else for this model is
  // refused as 503 gateway_disabled (see the next test).
  const h = harness({
    policy: () => current,
    wire: (url) =>
      url.endsWith("/messages/count_tokens")
        ? json({ input_tokens: COUNTED })
        : json(baseMessage()),
    // The operator switches the row while the paid call of request 1 runs.
    onMessages: () => {
      current = policyB;
    },
  });
  // 1. Admitted under A: settled with A's prices, once.
  const first = await h.send("ask", policyA.version!);
  assert(first.status === 200, `first ${first.status}`);
  assert(current === policyB, "switch happened mid-request");
  assert(h.settled.length === 1 && h.settled[0][4] === "succeeded");
  assert(h.settled[0][3] === measuredCost, `A cost ${h.settled[0][3]}`);
  assert(h.reserved[0][3] === policyA.version, "reserved under A");
  // 2. A request still carrying A's version: refused, no hold, no paid call.
  const paidBefore = h.paidCalls();
  const callsBefore = h.calls.length;
  const stale = await h.send("ask", policyA.version!);
  assert(
    stale.status === 400,
    `stale ${stale.status} ${JSON.stringify(stale.body)}`,
  );
  assert(stale.body.error === "invalid_request", stale.body.error);
  assert(h.calls.length === callsBefore && h.paidCalls() === paidBefore);
  assert(`${h.reserved.length},${h.settled.length}` === "1,1", "no new hold");
  // 3. A request with B's version goes through and is settled at B's prices.
  const fresh = await h.send("ask", policyB.version!);
  assert(fresh.status === 200, `fresh ${fresh.status}`);
  assert(h.reserved.length === 2 && h.reserved[1][3] === policyB.version);
  assert(`${h.settled.length}` === "2" && h.settled[1][4] === "succeeded");
  assert(
    h.settled[1][3] === 120 * 200 + 5 * 1000,
    `B cost ${h.settled[1][3]}`,
  );
});

Deno.test("way back: a policy naming a model off SUPPORTED_MODELS gives 503 provider_unconfigured, no paid call", async () => {
  const unknown = "claude-haiku-9-9";
  assert(!SUPPORTED_MODELS.has(unknown));
  for (const registry of ["transport", "direct"] as const) {
    const h = harness({
      registry,
      policy: () => ({ ...policyA, model: unknown }),
      wire: () => json(baseMessage()),
    });
    const r = await h.send("ask", policyA.version!);
    assert(r.status === 503, `${registry} ${r.status}`);
    assert(r.body.error === "provider_unconfigured", r.body.error);
    assert(h.calls.length === 0, `${registry} calls ${h.calls.length}`);
    assert(h.reserved.length === 0 && h.settled.length === 0);
  }
  // The reviewed model under another billing version is not served either.
  const other = harness({
    policy: () => ({ ...policyA, billing_version: "synthetic-other-billing" }),
    wire: () => json(baseMessage()),
  });
  const r = await other.send("ask", policyA.version!);
  assert(r.status === 503 && r.body.error === "gateway_disabled", r.body.error);
  assert(other.calls.length === 0 && other.reserved.length === 0);
});
