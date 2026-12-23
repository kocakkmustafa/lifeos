// L2-114: a request without an answer. The real handler with the real adapter over
// a scripted fetcher and a small ledger that answers like the database (its rules
// are proved in supabase/tests/ai_gateway_open_requests_contract.sql); no network.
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
const first = "30000000-0000-4000-8000-000000000001";
const second = "30000000-0000-4000-8000-000000000002";
const lease = "40000000-0000-4000-8000-000000000001";
const policy: Policy = {
  enabled: true,
  version: first,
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

type Row = { state: string; counted: boolean; charges: number };

/** What outlives the function: the rows and the calls the provider has seen. */
function world() {
  const rows = new Map<string, Row>();
  let paidCalls = 0;
  let receipts = 0;
  let answer: () => Promise<Response> = () =>
    Promise.resolve(new Response(null, { status: 500 }));

  /** One running function. A new one knows nothing of the one before. */
  const start = () => {
    const deps: Dependencies = {
      providerDeadlineMs: 50,
      authenticate: async () => ({ userId: user, sessionId: session }),
      policy: async () => ({ ...policy }),
      provider: () =>
        createHaikuProvider({
          apiKey: "synthetic",
          maxInputEstimateTokens: 8192,
          fetcher: async (url) => {
            if (String(url).endsWith("count_tokens")) {
              return Response.json({ input_tokens: 100 });
            }
            paidCalls++;
            return await answer();
          },
        }),
      consentStatus: async () => ({ granted: true, scope: ["normal"] }),
      grantConsent: async () => true,
      withdrawConsent: async () => {},
      reserve: async (_c, id) => {
        const row = rows.get(id);
        if (row) return { outcome: row.state };
        rows.set(id, { state: "pending", counted: false, charges: 0 });
        return { outcome: "reserved", lease };
      },
      estimateReservation: async (_c, id) => {
        const row = rows.get(id)!;
        if (row.state !== "pending") return false;
        return row.counted = true;
      },
      release: async () => false,
      reconcile: async () => {
        receipts++;
        return true;
      },
      settle: async (_c, id, _l, _cost, outcome) => {
        const row = rows.get(id)!;
        if (row.state !== "pending") return false;
        row.state = outcome;
        row.charges++;
        return true;
      },
    };
    const handle = createAiGateway(deps);
    return async (id: string) => {
      const res = await handle(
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
      return { status: res.status, error: (await res.json()).error };
    };
  };
  return {
    rows,
    start,
    paidCalls: () => paidCalls,
    receipts: () => receipts,
    onPaidCall: (next: () => Promise<Response>) => answer = next,
  };
}

// The same answer in time is a success, so only the time decides in the late test.
const goodAnswer = () =>
  Response.json({
    id: "msg_synthetic0001",
    type: "message",
    role: "assistant",
    stop_sequence: null,
    model: HAIKU_MODEL,
    stop_reason: "end_turn",
    content: [{ type: "text", text: '{"answer":"late"}' }],
    usage: { input_tokens: 100, output_tokens: 5 },
  }, { headers: { "request-id": "req_synthetic0001" } });

async function quiet(test: () => Promise<void>) {
  const log = console.error;
  console.error = () => {};
  try {
    await test();
  } finally {
    console.error = log;
  }
}

Deno.test("no answer: one paid call and one charge, also after repeats with the same id", () =>
  quiet(async () => {
    const w = world();
    const ask = w.start();
    const r = await ask(first);
    assert(r.status === 409 && r.error === "review_required");
    for (let i = 0; i < 3; i++) {
      const again = await ask(first);
      assert(again.status === 409 && again.error === "uncertain", again.error);
    }
    assert(w.paidCalls() === 1 && w.rows.get(first)!.charges === 1);
  }));

Deno.test("a restarted function does not send a request again that the one before had sent", () =>
  quiet(async () => {
    const w = world();
    // What a function leaves behind that stops in the middle of the paid call.
    w.rows.set(first, { state: "pending", counted: true, charges: 0 });
    const running = await w.start()(first);
    assert(running.status === 409 && running.error === "pending");
    // The database has closed it in the meantime.
    w.rows.set(first, { state: "uncertain", counted: true, charges: 1 });
    const closed = await w.start()(first);
    assert(closed.status === 409 && closed.error === "uncertain");
    assert(w.paidCalls() === 0 && w.rows.get(first)!.charges === 1);
  }));

Deno.test("the answer comes in time: delivered and charged once", () =>
  quiet(async () => {
    const w = world();
    w.onPaidCall(() => Promise.resolve(goodAnswer()));
    const r = await w.start()(first);
    assert(r.status === 200, r.status + " " + r.error);
    const row = w.rows.get(first)!;
    assert(row.state === "succeeded" && row.charges === 1);
  }));

Deno.test("the answer comes after the deadline: no second charge and no late step", () =>
  quiet(async () => {
    const w = world();
    let arrive = (_: Response) => {};
    w.onPaidCall(() => new Promise((resolve) => arrive = resolve));
    const r = await w.start()(first);
    assert(r.status === 409 && r.error === "review_required");
    const before = JSON.stringify(w.rows.get(first));
    arrive(goodAnswer());
    await new Promise((resolve) => setTimeout(resolve, 20));
    assert(
      JSON.stringify(w.rows.get(first)) === before &&
        w.rows.get(first)!.charges === 1,
    );
    assert(w.receipts() === 0, "a late receipt was used");
    assert(w.paidCalls() === 1);
  }));

Deno.test("closed before the count was confirmed: the paid call never starts", () =>
  quiet(async () => {
    const w = world();
    const ask = w.start();
    const set = w.rows.set.bind(w.rows);
    w.rows.set = (id, row) => set(id, { ...row, state: "released" });
    const r = await ask(second);
    assert(r.status === 409, String(r.status));
    assert(w.paidCalls() === 0 && w.rows.get(second)!.charges === 0);
  }));
