// YEREL KANIT: bu Deno testi CI'da kosmaz (.github/workflows'ta deno yok);
// yalnizca `deno test` ile yerelde calistirilir.
// SEC-LIFE-01: the gateway must never write user text, model output, ids or
// keys to any console channel. Drives the real handler (and the real Haiku
// adapter for the provider-error cases) over scripted fetchers: no network,
// synthetic values only.
import {
  CONSENT_VERSION,
  createAiGateway,
  type Dependencies,
  type Policy,
  type Provider,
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
// Distinctive markers: anything that shows up in a log line is a leak.
const RAW = "ZXQ-raw-private-diary-line";
const ANSWER = "ZXQ-model-answer-text";
const PROVIDER_BODY = "ZXQ-upstream-echo";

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

function deps(provider: Provider, rpcSeen: string[] = []): Dependencies {
  return {
    authenticate: async () => ({ userId: user, sessionId: session }),
    policy: async () => ({ ...policy }),
    provider: () => provider,
    // Full record: the extraction tasks' floor (LIFE-194) is health + finance.
    consentStatus: async () => ({
      granted: true,
      scope: ["normal", "health", "finance"],
    }),
    grantConsent: async () => true,
    withdrawConsent: async () => {},
    reserve: async (_c, _id, digest, _v, task) => {
      // Reservation port gets digest + task only, never the text.
      rpcSeen.push(JSON.stringify({ digest, task }));
      return { outcome: "reserved", lease };
    },
    estimateReservation: async () => true,
    settle: async (...args) => {
      rpcSeen.push(JSON.stringify(args));
      return true;
    },
  };
}

const post = (patch: Record<string, unknown> = {}, raw?: string) =>
  new Request("https://fixture.invalid/ai-gateway", {
    method: "POST",
    headers: { "content-type": "application/json" },
    body: raw ?? JSON.stringify({
      id,
      task: "ask",
      text: RAW,
      consentVersion: CONSENT_VERSION,
      policyVersion: policy.version,
      ...patch,
    }),
  });

type Console = "log" | "error" | "warn" | "info" | "debug";
const channels: Console[] = ["log", "error", "warn", "info", "debug"];

async function captured(
  run: () => Promise<Response>,
): Promise<{ res: Response; lines: { channel: Console; line: string }[] }> {
  const lines: { channel: Console; line: string }[] = [];
  const originals = channels.map((c) => console[c]);
  for (const c of channels) {
    console[c] = (...args: unknown[]) => {
      lines.push({ channel: c, line: args.map(String).join(" ") });
    };
  }
  try {
    return { res: await run(), lines };
  } finally {
    channels.forEach((c, i) => (console[c] = originals[i]));
  }
}
function noLeak(lines: { line: string }[]) {
  for (const { line } of lines) {
    for (const secret of [RAW, ANSWER, PROVIDER_BODY, apiKey, user, session]) {
      assert(!line.includes(secret), `log leaked ${secret}: ${line}`);
    }
  }
}

Deno.test("success path writes nothing to any console channel", async () => {
  const seen: string[] = [];
  const provider: Provider = {
    complete: async (input) => {
      assert(await input.onEstimate?.(30), "precondition: estimate accepted");
      return { result: ANSWER, inputTokens: 30, outputTokens: 5 };
    },
  };
  const { res, lines } = await captured(() =>
    createAiGateway(deps(provider, seen))(post())
  );
  assert(res.status === 200, `status ${res.status}`);
  assert((await res.json()).result === ANSWER, "precondition: answer returned");
  assert(lines.length === 0, `unexpected logs: ${JSON.stringify(lines)}`);
  // Persistence ports saw no raw text either.
  assert(seen.length >= 2, "precondition: ports were called");
  for (const s of seen) assert(!s.includes(RAW) && !s.includes(ANSWER), s);
});

Deno.test("rejected requests (bad shape, bad consent, bad json) stay silent", async () => {
  const provider: Provider = {
    complete: async () => {
      throw new Error("must not be called");
    },
  };
  const cases = [
    post({ consentVersion: "ai-text-v1" }),
    post({ consentVersion: "ai-text-v2" }),
    post({ policyVersion: "other" }),
    post({ extra: RAW }),
    post({ task: "nope" }),
    post({ text: "   " }),
    post({}, `{"text": "${RAW}"`), // truncated JSON that embeds the text
  ];
  for (const req of cases) {
    const { res, lines } = await captured(() =>
      createAiGateway(deps(provider))(req)
    );
    assert(res.status === 400, `status ${res.status}`);
    assert(lines.length === 0, `unexpected logs: ${JSON.stringify(lines)}`);
    assert(!(await res.text()).includes(RAW), "response echoed raw text");
  }
});

Deno.test("provider failures log one fixed-shape line with no user text", async () => {
  const failures: [string, () => Error | unknown][] = [
    ["plain error", () => new Error("provider_unavailable")],
    ["error carrying text", () => new TypeError(`bad ${RAW}`)],
    ["non-error throw", () => RAW],
    ["message is text, name is fixed", () => {
      const e = new Error(RAW);
      e.name = "Custom";
      return e;
    }],
  ];
  for (const [name, make] of failures) {
    const provider: Provider = {
      complete: async () => {
        throw make();
      },
    };
    const { res, lines } = await captured(() =>
      createAiGateway(deps(provider))(post())
    );
    assert(res.status === 409, `${name}: status ${res.status}`);
    assert(lines.length === 1, `${name}: ${lines.length} log lines`);
    noLeak(lines);
    const parsed = JSON.parse(lines[0].line);
    assert(
      /^(provider_unavailable|exception_[A-Za-z]+|unknown)$/.test(parsed.stage),
      `${name}: unexpected stage ${parsed.stage}`,
    );
    assert(
      Object.keys(parsed).sort().join() ===
        "estimateConfirmed,event,stage,terminal",
      `${name}: unexpected keys ${Object.keys(parsed)}`,
    );
  }
});

Deno.test("real Haiku adapter: upstream error body and bad JSON never reach logs", async () => {
  const scripts: Record<string, () => Response> = {
    http_500_with_echo: () =>
      new Response(JSON.stringify({ error: `${PROVIDER_BODY} ${RAW}` }), {
        status: 500,
      }),
    invalid_json_echo: () =>
      new Response(`${PROVIDER_BODY} ${RAW} not json`, { status: 200 }),
  };
  for (const [name, reply] of Object.entries(scripts)) {
    let providerCalls = 0;
    const provider = createHaikuProvider({
      apiKey,
      maxInputEstimateTokens: policy.max_input_estimate_tokens!,
      fetcher: async () => {
        providerCalls++;
        return reply();
      },
    });
    const { res, lines } = await captured(() =>
      createAiGateway(deps(provider))(post())
    );
    assert(providerCalls >= 1, `${name}: precondition, provider was reached`);
    assert(res.status === 409, `${name}: status ${res.status}`);
    assert(lines.length === 1, `${name}: ${lines.length} log lines`);
    noLeak(lines);
    assert(!(await res.text()).includes(RAW), `${name}: response echoed text`);
  }
});

Deno.test("real SyntaxError path (journal_extract, model text not JSON) logs only exception_SyntaxError", async () => {
  let messageCalls = 0;
  const provider = createHaikuProvider({
    apiKey,
    maxInputEstimateTokens: policy.max_input_estimate_tokens!,
    fetcher: async (url) => {
      if (String(url).endsWith("/messages/count_tokens")) {
        return Response.json({ input_tokens: 120 });
      }
      messageCalls++;
      return Response.json({
        type: "message",
        role: "assistant",
        id: "msg_Synthetic00001",
        model: HAIKU_MODEL,
        stop_reason: "end_turn",
        content: [{ type: "text", text: `${RAW} ${ANSWER} {not json` }],
        usage: { input_tokens: 120, output_tokens: 5 },
      }, { headers: { "request-id": "req_Synthetic00001" } });
    },
  });
  const { res, lines } = await captured(() =>
    createAiGateway(deps(provider))(post({ task: "journal_extract" }))
  );
  assert(messageCalls === 1, "precondition: model call reached JSON.parse");
  // Measured usage + unusable JSON: settled, typed error, no raw text anywhere.
  assert(res.status === 502, `status ${res.status}`);
  assert(lines.length === 1, `${lines.length} log lines`);
  noLeak(lines);
  const parsed = JSON.parse(lines[0].line);
  assert(parsed.stage === "model_output_invalid", `stage ${parsed.stage}`);
});
