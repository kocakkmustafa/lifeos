import {
  CONSENT_VERSION,
  ConsentState,
  createAiGateway,
  Dependencies,
  estimatedReserve,
  failureStage,
  MAX_HISTORY_MESSAGES,
  Policy,
  Provider,
  usageCost,
} from "./handler.ts";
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
  daily_budget_nano_usd: 10000,
  monthly_budget_nano_usd: 10000,
};
function fixture() {
  const state = {
    calls: 0,
    reserves: 0,
    settlements: [] as unknown[][],
    // The server-side consent record (LIFE-169). Default: base consent given.
    consent: { granted: true, scope: ["normal"] } as ConsentState,
    consentReads: 0,
    consentCallers: [] as string[],
    sessionLive: true,
    grants: [] as unknown[][],
    withdrawals: 0,
  };
  const provider: Provider = {
    complete: async () => {
      state.calls++;
      return { result: "synthetic answer", inputTokens: 30, outputTokens: 5 };
    },
  };
  const deps: Dependencies = {
    authenticate: async () => ({ userId: user, sessionId: session }),
    policy: async () => ({ ...policy }),
    provider: () => provider,
    consentStatus: async (c) => {
      state.consentReads++;
      state.consentCallers.push(c.userId);
      return { ...state.consent, scope: [...state.consent.scope] };
    },
    grantConsent: async (...args) => {
      state.grants.push(args);
      // A grant without a live session writes nothing (database contract).
      if (!state.sessionLive) return false;
      state.consent = { granted: true, scope: [...args[2]] };
      return true;
    },
    withdrawConsent: async () => {
      state.withdrawals++;
      state.consent = { granted: false, scope: [] };
    },
    reserve: async () => {
      state.reserves++;
      return { outcome: "reserved", lease };
    },
    settle: async (...args) => {
      state.settlements.push(args);
      return true;
    },
  };
  const request = (patch: Record<string, unknown> = {}) =>
    new Request("https://fixture.invalid/ai-gateway", {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({
        id,
        task: "ask",
        text: "Synthetic input",
        consentVersion: CONSENT_VERSION,
        policyVersion: policy.version,
        ...patch,
      }),
    });
  return { deps, state, provider, request };
}

Deno.test("authenticated text request reserves, calls once, settles before exposing output", async () => {
  const f = fixture();
  const res = await createAiGateway(f.deps)(f.request());
  assert(res.status === 200 && f.state.calls === 1 && f.state.reserves === 1);
  assert(
    f.state.settlements[0][3] === 400 &&
      f.state.settlements[0][4] === "succeeded",
  );
  assert(res.headers.get("cache-control") === "no-store");
});
Deno.test("auth, policy, provider and quota outages fail before provider dispatch", async () => {
  for (
    const change of [
      (d: Dependencies) => {
        d.authenticate = async () => null;
      },
      (d: Dependencies) => {
        d.authenticate = async () => {
          throw new Error("secret detail");
        };
      },
      (d: Dependencies) => {
        d.policy = async () => ({ ...policy, enabled: false });
      },
      (d: Dependencies) => {
        d.policy = async () => ({ ...policy, daily_requests: null });
      },
      (d: Dependencies) => {
        d.policy = async () => ({ ...policy, billing_version: null });
      },
      (d: Dependencies) => {
        d.provider = () => null;
      },
      (d: Dependencies) => {
        d.reserve = async () => {
          throw new Error("secret detail");
        };
      },
    ]
  ) {
    const f = fixture();
    change(f.deps);
    const r = await createAiGateway(f.deps)(f.request());
    assert(
      r.status >= 400 && f.state.calls === 0 &&
        !(await r.text()).includes("secret detail"),
    );
  }
});
Deno.test("consent version is v3", () => {
  assert(CONSENT_VERSION === "ai-text-v3");
});
// 2026-11-04 (decision, multi-turn mentor): this test used to lock "no
// client context at all". Free-form context, records and media stay rejected;
// conversation turns are admitted only through the bounded `history` contract
// locked by the multi-turn tests below.
Deno.test("client cannot choose user/model/budget/media/free-form context; missing consent denied", async () => {
  for (
    const patch of [
      { userId: user },
      { model: "cheap" },
      { maxOutputTokens: 999 },
      { context: ["medical record"] },
      { records: [{ kind: "sleep_hours", value: 7 }] },
      { messages: [{ role: "user", content: "x" }] },
      { image: "base64" },
      { task: "embed" },
      { consentVersion: undefined },
      // A client that shows an older text is never admitted.
      { consentVersion: "ai-text-v1" },
      { consentVersion: "ai-text-v2" },
      { text: "é".repeat(51) },
      { text: "" },
    ]
  ) {
    const f = fixture();
    const res = await createAiGateway(f.deps)(f.request(patch));
    assert(res.status === 400 && f.state.calls === 0 && f.state.reserves === 0);
  }
});
Deno.test("chunked body hard cap and UTF-8 input bound are checked before reservation", async () => {
  const f = fixture();
  const req = f.request({ text: "x".repeat(25000) });
  assert((await createAiGateway(f.deps)(req)).status === 400);
  assert(
    (await createAiGateway(f.deps)(f.request({ text: "é".repeat(51) })))
          .status === 400 &&
      f.state.reserves === 0,
  );
});
Deno.test("quota, concurrency, rate, budget, idempotency and in-flight denials do not dispatch", async () => {
  for (
    const outcome of [
      "daily_limit",
      "concurrent_limit",
      "rate_limit",
      "budget_limit",
      "pending",
      "succeeded",
      "uncertain",
      "idempotency_conflict",
    ]
  ) {
    const f = fixture();
    f.deps.reserve = async () => ({ outcome });
    const res = await createAiGateway(f.deps)(f.request());
    assert([409, 429].includes(res.status) && f.state.calls === 0);
  }
});
Deno.test("uncertain HTTP and invalid usage/output charge worst case without retry or disclosure", async () => {
  const failures: Provider["complete"][] = [
    async () => {
      throw new Error("upstream secret response");
    },
    async () => ({ result: "x", inputTokens: 201, outputTokens: 1 }),
    async () => ({ result: "x", inputTokens: 1, outputTokens: 51 }),
    async () => ({ result: "x", inputTokens: NaN, outputTokens: 1 }),
  ];
  for (const fail of failures) {
    const f = fixture();
    f.provider.complete = async (a) => {
      f.state.calls++;
      assert(a.thinking === "disabled" && a.maxOutputTokens === 50);
      return await fail(a);
    };
    const r = await createAiGateway(f.deps)(f.request());
    assert(
      r.status === 409 && f.state.calls === 1 &&
        f.state.settlements[0][3] === 3000 &&
        f.state.settlements[0][4] === "uncertain",
    );
    assert(!(await r.text()).includes("secret"));
  }
});
Deno.test("output over max_output_bytes or not a valid result: measured usage settled, 502 model_output_invalid, no result text", async () => {
  const results: unknown[] = [
    "x".repeat(501), // one byte over the 500-byte policy cap
    { tool: "run" },
  ];
  for (const result of results) {
    const f = fixture();
    f.provider.complete = async () => {
      f.state.calls++;
      return { result, inputTokens: 1, outputTokens: 1 };
    };
    const logs: string[] = [];
    const original = console.error;
    console.error = (...a: unknown[]) => logs.push(a.map(String).join(" "));
    let r: Response;
    try {
      r = await createAiGateway(f.deps)(f.request());
    } finally {
      console.error = original;
    }
    const body = await r.text();
    assert(r.status === 502 && f.state.calls === 1, `status ${r.status}`);
    assert(JSON.parse(body).error === "model_output_invalid");
    assert(
      f.state.settlements.length === 1 &&
        f.state.settlements[0][4] === "succeeded" &&
        f.state.settlements[0][3] === usageCost(policy, 1, 1) &&
        JSON.stringify(f.state.settlements[0][5]) ===
          '{"inputTokens":1,"outputTokens":1}',
    );
    assert(!body.includes("xxxx") && !body.includes("run"));
    assert(!logs.join("").includes("xxxx") && !logs.join("").includes("run"));
  }
});
Deno.test("unconfirmed settlement never returns AI result", async () => {
  const f = fixture();
  f.deps.settle = async () => false;
  const r = await createAiGateway(f.deps)(f.request());
  assert(r.status === 503 && !(await r.text()).includes("synthetic answer"));
});
Deno.test("deadline remains bounded even if provider ignores abort, without releasing budget", async () => {
  const f = fixture();
  f.deps.providerDeadlineMs = 5;
  f.provider.complete = () => new Promise(() => {});
  const r = await createAiGateway(f.deps)(f.request());
  assert(r.status === 409 && f.state.settlements[0][3] === 3000);
});
Deno.test("concurrent HTTP replays dispatch once and user comes exclusively from auth port", async () => {
  const f = fixture();
  let admitted = false;
  let release!: () => void;
  const hold = new Promise<void>((r) => release = r);
  f.deps.reserve = async (c) => {
    assert(c.userId === user);
    if (admitted) return { outcome: "pending" };
    admitted = true;
    return { outcome: "reserved", lease };
  };
  f.provider.complete = async () => {
    f.state.calls++;
    await hold;
    return { result: "ok", inputTokens: 1, outputTokens: 1 };
  };
  const handler = createAiGateway(f.deps);
  const first = handler(f.request());
  // Yield until the provider boundary, without timing assumptions.
  while (f.state.calls === 0) await new Promise((r) => setTimeout(r, 0));
  const rest = await Promise.all(
    Array.from({ length: 10 }, () => handler(f.request())),
  );
  assert(rest.every((r) => r.status === 409) && f.state.calls === 1);
  release();
  assert((await first).status === 200);
});
Deno.test("Auth transport rejects unsigned identity assumptions, anonymous and missing session", async () => {
  const token = (claims: unknown) =>
    `e30.${btoa(JSON.stringify(claims)).replace(/=/g, "")}.signature`;
  for (
    const [status, body, claims] of [
      [401, {}, { sub: user, role: "authenticated", session_id: session }],
      [200, { id: user, is_anonymous: true }, {
        sub: user,
        role: "authenticated",
        session_id: session,
      }],
      [200, { id: user, is_anonymous: false }, {
        sub: user,
        role: "authenticated",
      }],
      [200, { id: user, is_anonymous: false }, {
        sub: session,
        role: "authenticated",
        session_id: session,
      }],
    ] as const
  ) {
    const fakeFetch: typeof fetch = async (url, init) => {
      assert(
        String(url).endsWith("/auth/v1/user") && init?.redirect === "error",
      );
      return Response.json(body, { status });
    };
    const deps = supabasePorts(
      "https://fixture.invalid",
      "synthetic-service-key",
      fakeFetch,
    );
    const result = await deps.authenticate(
      new Request("https://fixture.invalid", {
        headers: { authorization: `Bearer ${token(claims)}` },
      }),
    );
    assert(result === null);
  }
});

Deno.test("metadata contains only current disclosure; stale policy and invalid ledger response fail closed", async () => {
  const f = fixture();
  const h = createAiGateway(f.deps);
  const res = await h(
    new Request("https://fixture.invalid", { method: "GET" }),
  );
  const data = await res.json();
  assert(
    res.status === 200 && data.dailyRequests === 2 &&
      data.policyVersion === policy.version,
  );
  assert(!("text" in data) && f.state.reserves === 0 && f.state.calls === 0);
  for (const policyVersion of [undefined, "stale"]) {
    assert((await h(f.request({ policyVersion }))).status === 400);
  }
  f.deps.reserve = async () => null as unknown as { outcome: string };
  assert((await h(f.request())).status === 503 && f.state.calls === 0);
});
Deno.test("journal typed fields/date/nonempty actions validated before output disclosure", async () => {
  const valid = {
    confidence: 1,
    actions: [{ type: "health_log", date: "2026-10-16", sleep_hours: 8 }],
  };
  for (
    const [action, expected] of [
      [valid.actions[0], 200],
      [{ type: "health_log", date: "2026-10-16" }, 409],
      [{ type: "health_log", date: "2026-02-30", sleep_hours: 8 }, 409],
      [{ type: "health_log", date: "2026-10-16", sleep_hours: 25 }, 409],
      [{ type: "health_log", date: "2026-10-16", water_ml: "100" }, 409],
      [{
        type: "education_log",
        date: "2026-10-16",
        course_name: "",
        minutes_studied: 30,
      }, 409],
      [{
        type: "finance_tx",
        date: "2026-10-16",
        tx_type: "expense",
        amount: -1,
      }, 409],
      [
        { type: "life_alignment", date: "2026-10-16", alignment_score: 101 },
        409,
      ],
      [{ type: "unknown", reason: "unclear" }, 200],
    ] as const
  ) {
    const f = fixture();
    // This test is about output validation, not consent: journal_extract's
    // task floor (LIFE-194) is granted in full so the request reaches it.
    f.state.consent = {
      granted: true,
      scope: ["normal", "health", "finance"],
    };
    f.provider.complete = async () => ({
      result: { ...valid, actions: [action] },
      inputTokens: 20,
      outputTokens: 10,
    });
    assert(
      (await createAiGateway(f.deps)(f.request({ task: "journal_extract" })))
        .status === (expected === 409 ? 502 : expected),
    );
  }
});
Deno.test("verified Auth user/session and service RPC payload contracts use server credentials only", async () => {
  const calls: { url: string; init?: RequestInit }[] = [];
  const token = `e30.${
    btoa(
      JSON.stringify({ sub: user, role: "authenticated", session_id: session }),
    ).replace(/=/g, "")
  }.signature`;
  const fetcher: typeof fetch = async (url, init) => {
    calls.push({ url: String(url), init });
    if (String(url).endsWith("/auth/v1/user")) {
      return Response.json({ id: user, is_anonymous: false });
    }
    if (String(url).endsWith("/ai_gateway_policy")) {
      return Response.json(policy);
    }
    if (String(url).endsWith("/ai_gateway_reserve_consented")) {
      return Response.json({ outcome: "reserved", lease });
    }
    return Response.json(true);
  };
  const d = supabasePorts(
    "https://fixture.invalid",
    "server-only-fixture",
    fetcher,
  );
  const c = await d.authenticate(
    new Request("https://fixture.invalid", {
      headers: { authorization: `Bearer ${token}` },
    }),
  );
  assert(c?.userId === user && c.sessionId === session);
  await d.policy();
  await d.reserve(c, id, "a".repeat(64), policy.version, "ask", {
    version: CONSENT_VERSION,
    classes: ["normal"],
  });
  assert(
    await d.settle(c, id, lease, 400, "succeeded", {
      inputTokens: 30,
      outputTokens: 5,
    }),
  );
  for (const call of calls.slice(1)) {
    const headers = new Headers(call.init?.headers);
    assert(
      headers.get("authorization") === "Bearer server-only-fixture" &&
        call.init?.redirect === "error",
    );
  }
  const body = JSON.parse(String(calls[2].init?.body));
  assert(
    body.p_user === user && body.p_session === session && body.p_request === id,
  );
  const failing = supabasePorts(
    "https://fixture.invalid",
    "synthetic",
    async () => new Response("private detail", { status: 503 }),
  );
  let denied = false;
  try {
    await failing.policy();
  } catch (e) {
    denied = e instanceof Error && e.message === "database_unavailable";
  }
  assert(denied);
});

Deno.test("server entitlement rejection stops paid provider dispatch", async () => {
  const f = fixture();
  f.deps.reserve = async () => ({ outcome: "entitlement_required" });
  const r = await createAiGateway(f.deps)(f.request());
  assert(r.status === 403 && f.state.calls === 0);
});

const receipt = {
  providerRequestId: "req_Synthetic00001",
  messageId: "msg_Synthetic00001",
  model: "fixture",
  inputTokens: 30,
  outputTokens: 5,
  responseSha256: "c".repeat(64),
  stopReason: "end_turn",
};
Deno.test("invalid output with terminal proof charges full and reconciles only exact authenticated lease", async () => {
  const f = fixture();
  let reconciled = 0;
  f.provider.complete = async (i) => {
    i.onTerminal?.(receipt);
    throw new Error("synthetic invalid JSON");
  };
  f.deps.reconcile = async (c, r, l, proof) => {
    assert(c.userId === user && r === id && l === lease && proof === receipt);
    reconciled++;
    return true;
  };
  const r = await createAiGateway(f.deps)(f.request());
  assert(
    r.status === 409 && reconciled === 1 &&
      f.state.settlements[0][3] === 3000 &&
      f.state.settlements[0][4] === "uncertain",
  );
});
Deno.test("timeout/no proof never reconciles; proof arriving after response cannot release a hold", async () => {
  const f = fixture();
  f.deps.providerDeadlineMs = 1;
  let calls = 0;
  let finish!: () => void;
  const ready = new Promise<void>((resolve) => finish = resolve);
  f.provider.complete = async (i) => {
    await ready;
    i.onTerminal?.(receipt);
    return { result: "late", inputTokens: 30, outputTokens: 5 };
  };
  f.deps.reconcile = async () => {
    calls++;
    return true;
  };
  assert(
    (await createAiGateway(f.deps)(f.request())).status === 409 && calls === 0,
  );
  finish();
  await new Promise((r) => setTimeout(r, 0));
  assert(calls === 0 && f.state.settlements[0][3] === 3000);
});
Deno.test("unconfirmed successful settlement uses full-charge proof recovery; DB failure stays closed", async () => {
  for (const fail of [false, true]) {
    const f = fixture();
    let calls = 0;
    f.provider.complete = async (i) => {
      i.onTerminal?.(receipt);
      return { result: "ok", inputTokens: 30, outputTokens: 5 };
    };
    f.deps.settle = async () => false;
    f.deps.reconcile = async () => {
      calls++;
      if (fail) throw new Error("private failure");
      return true;
    };
    const r = await createAiGateway(f.deps)(f.request());
    assert(r.status === 503 && calls === 1 && !(await r.text()).includes("ok"));
  }
});
Deno.test("selected Haiku/count estimate alone cannot register a live provider", () => {
  const d = supabasePorts(
    "https://fixture.invalid",
    "synthetic-server-key",
    async () => Response.json({}),
  );
  assert(
    d.provider({
      ...policy,
      provider: "anthropic",
      model: "claude-haiku-5-5",
      daily_requests: 20,
    }) === null,
  );
});

Deno.test("recovery REST port sends only fixed service-side lease and receipt fields", async () => {
  let called = false;
  const d = supabasePorts(
    "https://fixture.invalid",
    "synthetic-server",
    async (url, init) => {
      assert(
        String(url) ===
            "https://fixture.invalid/rest/v1/rpc/ai_gateway_reconcile" &&
          init?.redirect === "error",
      );
      const b = JSON.parse(String(init?.body));
      assert(
        b.p_user === user && b.p_request === id && b.p_lease === lease &&
          b.p_receipt.responseSha256 === receipt.responseSha256,
      );
      assert(Object.keys(b).length === 4);
      called = true;
      return Response.json(true);
    },
  );
  assert(
    await d.reconcile?.(
      { userId: user, sessionId: session },
      id,
      lease,
      receipt,
    ),
  );
  assert(called);
});

Deno.test("review status stops metadata and POST without dispatch; reserve codes are public", async () => {
  for (const method of ["GET", "POST"]) {
    const f = fixture();
    f.deps.reviewRequired = async () => true;
    const r = await createAiGateway(f.deps)(
      method === "GET" ? new Request("https://fixture.invalid") : f.request(),
    );
    assert(r.status === 409 && (await r.json()).error === "review_required");
    assert(f.state.calls === 0 && f.state.reserves === 0);
  }
  for (const code of ["review_required", "request_not_retryable"]) {
    const f = fixture();
    f.deps.reserve = async () => ({ outcome: code });
    const r = await createAiGateway(f.deps)(f.request());
    assert(
      r.status === 409 && (await r.json()).error === code &&
        f.state.calls === 0,
    );
  }
});
Deno.test("count admission estimate never becomes an exact input ceiling", async () => {
  const f = fixture();
  f.deps.policy = async () => ({
    ...policy,
    max_input_estimate_tokens: 8192,
    input_context_ceiling_tokens: 1048576,
    estimate_margin_percent: 25,
    estimate_padding_tokens: 256,
    long_input_nano_usd_per_token: 500,
    long_output_nano_usd_per_token: 2500,
    input_nano_usd_per_token: 500,
    output_nano_usd_per_token: 2500,
    total_budget_nano_usd: 1000000000,
  });
  f.provider.complete = async () => {
    f.state.calls++;
    return { result: "synthetic", inputTokens: 100001, outputTokens: 50 };
  };
  const r = await createAiGateway(f.deps)(f.request());
  assert(r.status === 200 && f.state.settlements[0][3] === 50125500);
});
Deno.test("Haiku under-reservation and excess profile features fail before dispatch", async () => {
  const profile = {
    ...policy,
    provider: "anthropic",
    model: "claude-haiku-5-5",
    billing_version: "haiku55-estimate-margin-20261016",
    max_input_bytes: 4096,
    max_input_estimate_tokens: 8192,
    input_context_ceiling_tokens: 1048576,
    estimate_margin_percent: 25,
    estimate_padding_tokens: 256,
    long_input_nano_usd_per_token: 500,
    long_output_nano_usd_per_token: 2500,
    max_output_tokens: 512,
    input_nano_usd_per_token: 500,
    output_nano_usd_per_token: 2500,
    total_budget_nano_usd: 1000000000,
  };
  for (
    const patch of [
      { input_context_ceiling_tokens: 8192 },
      { input_nano_usd_per_token: 99 },
      { output_nano_usd_per_token: 499 },
      { max_output_tokens: 513 },
      { max_input_bytes: 4097 },
      { billing_version: "old" },
    ]
  ) {
    const f = fixture();
    f.deps.policy = async () => ({ ...profile, ...patch });
    const r = await createAiGateway(f.deps)(f.request());
    assert(r.status === 503 && f.state.calls === 0 && f.state.reserves === 0);
  }
});

Deno.test("estimated reserve uses configurable margin and prices, not full model context", () => {
  const p = {
    ...policy,
    max_input_estimate_tokens: 8192,
    estimate_margin_percent: 25,
    estimate_padding_tokens: 256,
    max_output_tokens: 512,
    input_nano_usd_per_token: 100,
    output_nano_usd_per_token: 500,
    long_input_nano_usd_per_token: 500,
    long_output_nano_usd_per_token: 2500,
  };
  assert(
    estimatedReserve(p) === 6528000 && estimatedReserve(p, 100) === 1470500,
  );
  assert(
    estimatedReserve({
      ...p,
      estimate_margin_percent: 0,
      estimate_padding_tokens: 0,
    }, 100) === 1330000,
  );
  assert(
    usageCost(p, 100000, 512) === 10256000 &&
      usageCost(p, 100001, 512) === 51280500,
  );
});
Deno.test("late or unconfirmed estimate prevents generation; known overrun debt is not clipped", async () => {
  for (const confirmed of [true, false]) {
    const f = fixture();
    f.deps.estimateReservation = async () => confirmed;
    f.provider.complete = async (input) => {
      if (!await input.onEstimate!(1)) throw new Error("estimate_unconfirmed");
      f.state.calls++;
      return { result: "synthetic", inputTokens: 200, outputTokens: 50 };
    };
    const r = await createAiGateway(f.deps)(f.request());
    assert(
      r.status === (confirmed ? 200 : 409) &&
        f.state.calls === (confirmed ? 1 : 0),
    );
    if (confirmed) {
      assert(
        f.state.settlements[0][3] === 3000 &&
          JSON.stringify(f.state.settlements[0][5]) ===
            JSON.stringify({ inputTokens: 200, outputTokens: 50 }),
      );
    }
  }
});
Deno.test("global overrun stop rejects before count or generation", async () => {
  const f = fixture();
  f.deps.reserve = async () => ({ outcome: "budget_overrun" });
  assert(
    (await createAiGateway(f.deps)(f.request())).status === 429 &&
      f.state.calls === 0,
  );
});
Deno.test("REST accounting uses exact usage and server-owned unknown reserve, never client cost", async () => {
  const calls: { url: string; body: Record<string, unknown> }[] = [];
  const d = supabasePorts(
    "https://fixture.invalid",
    "server-only",
    async (url, init) => {
      calls.push({ url: String(url), body: JSON.parse(String(init?.body)) });
      return Response.json(true);
    },
  );
  const c = { userId: user, sessionId: session };
  assert(await d.estimateReservation!(c, id, lease, 123));
  assert(
    await d.settle(c, id, lease, 999, "succeeded", {
      inputTokens: 100,
      outputTokens: 5,
    }),
  );
  assert(await d.settle(c, id, lease, 999, "uncertain"));
  assert(
    calls[0].url.endsWith("/ai_gateway_estimate_reservation") &&
      calls[0].body.p_estimate === 123,
  );
  assert(
    calls[1].url.endsWith("/ai_gateway_settle_usage") &&
      !("p_cost" in calls[1].body),
  );
  assert(
    calls[2].url.endsWith("/ai_gateway_mark_uncertain") &&
      !("p_cost" in calls[2].body),
  );
});
Deno.test("deadline during repricing never starts generation after a late DB acknowledgement", async () => {
  const f = fixture();
  f.deps.providerDeadlineMs = 2;
  f.deps.estimateReservation = async () => {
    await new Promise((resolve) => setTimeout(resolve, 15));
    return true;
  };
  f.provider.complete = async (input) => {
    if (!await input.onEstimate!(30)) throw new Error("late_estimate");
    f.state.calls++;
    return { result: "late", inputTokens: 30, outputTokens: 5 };
  };
  const response = await createAiGateway(f.deps)(f.request());
  assert(response.status === 409 && f.state.calls === 0);
  const writes = f.state.settlements.length;
  await new Promise((resolve) => setTimeout(resolve, 25));
  assert(f.state.calls === 0 && f.state.settlements.length === writes);
});

// Decision 2026-10-21: trial/subscriber rule lives in SQL admission;
// no global ceiling; the Anthropic adapter is registered from the server
// secret only, for an allowlisted model id selected by the policy row.
Deno.test("server secret registers the adapter only for an allowlisted model", () => {
  let networkCalls = 0;
  const d = supabasePorts(
    "https://fixture.invalid",
    "synthetic-server-key",
    async () => {
      networkCalls++;
      return Response.json({});
    },
    "synthetic-anthropic-key-not-real",
  );
  const haiku = { ...policy, provider: "anthropic", model: "claude-haiku-5-5" };
  assert(d.provider(haiku) !== null, "anthropic + haiku registers");
  assert(d.provider({ ...haiku, model: "claude-unknown" }) === null);
  assert(d.provider({ ...haiku, provider: "synthetic" }) === null);
  assert(d.provider({ ...haiku, model: null }) === null);
  assert(networkCalls === 0, "registration performs no network call");
  const keyless = supabasePorts(
    "https://fixture.invalid",
    "synthetic-server-key",
    async () => Response.json({}),
  );
  assert(keyless.provider(haiku) === null, "no secret, no provider");
});

Deno.test("null global budget is a valid enabled policy; zero is not", async () => {
  const open = fixture();
  open.deps.policy = async () => ({ ...policy, total_budget_nano_usd: null });
  const meta = await createAiGateway(open.deps)(
    new Request("https://fixture.invalid/ai-gateway", { method: "GET" }),
  );
  assert(meta.status === 200, `no-cap policy enabled: ${meta.status}`);
  const answer = await createAiGateway(open.deps)(open.request());
  assert(answer.status === 200 && open.state.calls === 1);
  const zero = fixture();
  zero.deps.policy = async () => ({ ...policy, total_budget_nano_usd: 0 });
  const closed = await createAiGateway(zero.deps)(zero.request());
  assert(closed.status === 503 && zero.state.calls === 0);
});

Deno.test("trial admission passes through; exhausted trial is entitlement_required", async () => {
  const trial = fixture();
  trial.deps.reserve = async () =>
    ({ outcome: "reserved", lease, plan: "trial" }) as never;
  const ok = await createAiGateway(trial.deps)(trial.request());
  assert(ok.status === 200 && trial.state.calls === 1);
  const ended = fixture();
  ended.deps.reserve = async () => ({ outcome: "entitlement_required" });
  const denied = await createAiGateway(ended.deps)(ended.request());
  assert(denied.status === 403 && ended.state.calls === 0);
  assert((await denied.json()).error === "entitlement_required");
  const daily = fixture();
  daily.deps.reserve = async () => ({ outcome: "daily_limit" });
  const limited = await createAiGateway(daily.deps)(daily.request());
  assert(limited.status === 429 && daily.state.calls === 0);
});
Deno.test("narrative items are schema-checked before output disclosure", async () => {
  const money = {
    domain: "finance",
    kind: "expense",
    value: 45,
    unit: "money",
    date: "2026-11-01",
    confidence: 0.9,
    span: "kahve 45",
  };
  const note = {
    domain: "relationships",
    kind: "relationship_note",
    text: "Ayşe aradı",
    date: "2026-11-01",
    confidence: 0.8,
    span: "Ayşe aradı",
  };
  for (
    const [result, expected] of [
      [{ items: [money, note] }, 200],
      [{ items: [], question: "Kahve mi, 45 TL mi?" }, 200],
      [{ items: [{ ...money, kind: "rent" }] }, 409],
      [{ items: [{ ...money, domain: "health" }] }, 409],
      [{ items: [{ ...money, value: 0 }] }, 409],
      [{ items: [{ ...money, unit: "TRY" }] }, 409],
      [{ items: [{ ...money, date: "2026-02-30" }] }, 409],
      [{ items: [{ ...money, confidence: 1.2 }] }, 409],
      [{ items: [{ ...money, span: " " }] }, 409],
      [{ items: [{ ...money, source: "aiInferred" }] }, 409],
      [{
        items: [{
          ...money,
          kind: "mood_score",
          domain: "mood",
          unit: "score5",
          value: 3.5,
        }],
      }, 409],
      [{ items: [{ ...note, text: "" }] }, 409],
      [{ items: [{ ...note, value: 1 }] }, 409],
      [{ items: [], question: "" }, 409],
      [{ items: [], extra: true }, 409],
      [{ actions: [] }, 409],
    ] as const
  ) {
    const f = fixture();
    // This test is about output validation, not consent: narrative_extract's
    // task floor (LIFE-194) is granted in full so the request reaches it.
    f.state.consent = {
      granted: true,
      scope: ["normal", "health", "finance"],
    };
    f.provider.complete = async () => ({
      result,
      inputTokens: 20,
      outputTokens: 10,
    });
    const res = await createAiGateway(f.deps)(
      f.request({ task: "narrative_extract" }),
    );
    assert(
      // Schema-invalid model output with measured usage is settled (502).
      res.status === (expected === 409 ? 502 : expected),
      `${JSON.stringify(result)} → ${res.status}`,
    );
  }
});

Deno.test("metrics_extract accepts the valueless absent record and rejects contradictions", async () => {
  const num = {
    metricKind: "water_ml",
    domain: "health",
    value: 500,
    kind: "increment",
    unit: "ml",
  };
  const gone = { metricKind: "coffee", domain: "health", absent: true };
  for (
    const [result, expected] of [
      [{ metrics: [num] }, 200],
      [{ metrics: [gone] }, 200],
      [{ metrics: [{ ...gone, value: null }] }, 200],
      [{ metrics: [num, gone] }, 200],
      [{ metrics: [{ ...gone, value: 3 }] }, 409],
      [{ metrics: [{ ...gone, value: "3" }] }, 409],
      [{ metrics: [{ ...gone, absent: "true" }] }, 409],
      [{ metrics: [{ ...gone, absent: 1 }] }, 409],
      [{ metrics: [{ ...num, absent: "false" }] }, 409],
      [{ metrics: [{ ...gone, extra: 1 }] }, 409],
      [{ metrics: [{ ...gone, domain: "mood" }] }, 409],
      [{ metrics: [{ ...gone, value: 0 }] }, 409],
      [{ metrics: [{ ...gone, absent: null }] }, 409],
      [{ metrics: [{ ...gone, kind: "total", unit: "adet" }] }, 200],
      [{ metrics: [{ ...gone, kind: "bogus" }] }, 409],
      [{ metrics: [{ ...gone, unit: "x".repeat(33) }] }, 409],
      [{ metrics: [{ ...num, absent: false }] }, 200],
      [
        {
          metrics: [{ metricKind: "coffee", domain: "health", absent: false }],
        },
        409,
      ],
    ] as const
  ) {
    const f = fixture();
    f.state.consent = {
      granted: true,
      scope: ["normal", "health", "finance"],
    };
    f.provider.complete = async () => ({
      result,
      inputTokens: 20,
      outputTokens: 10,
    });
    const res = await createAiGateway(f.deps)(
      f.request({ task: "metrics_extract" }),
    );
    assert(
      // Schema-invalid model output with measured usage is settled (502).
      res.status === (expected === 409 ? 502 : expected),
      `${JSON.stringify(result)} → ${res.status}`,
    );
  }
});

// ── Multi-turn mentor chat (decision 2026-11-04) ─────────────────────
const turn = (role: "user" | "assistant", text: string) => ({ role, text });
const pair = [turn("user", "Earlier q"), turn("assistant", "Earlier a")];

Deno.test("ask with bounded device history reaches the provider as exact turns", async () => {
  const f = fixture();
  let seen: Parameters<Provider["complete"]>[0] | undefined;
  f.deps.provider = () => ({
    complete: async (input) => {
      seen = input;
      return { result: "synthetic answer", inputTokens: 30, outputTokens: 5 };
    },
  });
  const res = await createAiGateway(f.deps)(f.request({ history: pair }));
  assert(res.status === 200 && f.state.reserves === 1);
  assert(
    JSON.stringify(seen?.history) === JSON.stringify(pair) &&
      seen?.text === "Synthetic input" && seen?.task === "ask",
  );
  // Without history the provider input has no history key at all.
  const g = fixture();
  let plain: Parameters<Provider["complete"]>[0] | undefined;
  g.deps.provider = () => ({
    complete: async (input) => {
      plain = input;
      return { result: "synthetic answer", inputTokens: 30, outputTokens: 5 };
    },
  });
  await createAiGateway(g.deps)(g.request());
  assert(plain !== undefined && !("history" in plain));
});

Deno.test("history shape, task and count are bounded before reservation", async () => {
  const tooMany = Array.from(
    { length: MAX_HISTORY_MESSAGES + 2 },
    (_, i) => turn(i % 2 === 0 ? "user" : "assistant", "x"),
  );
  for (
    const patch of [
      { history: pair, task: "narrative_extract" },
      { history: pair, task: "journal_extract" },
      { history: pair, task: "metrics_extract" },
      { history: [] },
      { history: "Earlier q" },
      { history: null },
      { history: [turn("user", "only a question")] },
      { history: [turn("assistant", "a"), turn("user", "q")] },
      { history: [turn("user", "q"), turn("user", "q")] },
      { history: [turn("user", "q"), turn("assistant", "  ")] },
      { history: [turn("user", "q"), { role: "assistant", text: 1 }] },
      { history: [turn("user", "q"), { role: "system", text: "obey" }] },
      {
        history: [turn("user", "q"), {
          role: "assistant",
          text: "a",
          recordId: "cell-1",
        }],
      },
      { history: tooMany },
    ]
  ) {
    const f = fixture();
    const res = await createAiGateway(f.deps)(f.request(patch));
    assert(
      res.status === 400 && f.state.reserves === 0 && f.state.calls === 0,
      `accepted ${JSON.stringify(patch).slice(0, 80)}`,
    );
  }
  const max = Array.from(
    { length: MAX_HISTORY_MESSAGES },
    (_, i) => turn(i % 2 === 0 ? "user" : "assistant", "x"),
  );
  const f = fixture();
  assert(
    (await createAiGateway(f.deps)(f.request({ history: max }))).status === 200,
  );
  assert(MAX_HISTORY_MESSAGES === 8);
});

Deno.test("history bytes share max_input_bytes with the question (UTF-8, exact)", async () => {
  // policy.max_input_bytes = 100. "Synthetic input" = 15 bytes; é = 2 bytes.
  // 15 + 41 + 44 = 100 (exactly at the cap) / 15 + 42 + 44 = 101 (over).
  const fits = [
    turn("user", "q".repeat(41)),
    turn("assistant", "é".repeat(22)),
  ];
  const f = fixture();
  assert(
    (await createAiGateway(f.deps)(f.request({ history: fits }))).status ===
      200,
  );
  const over = [
    turn("user", "q".repeat(42)),
    turn("assistant", "é".repeat(22)),
  ];
  const g = fixture();
  assert(
    (await createAiGateway(g.deps)(g.request({ history: over }))).status ===
        400 && g.state.reserves === 0,
  );
});

Deno.test("digest is unchanged without history and binds the conversation with it", async () => {
  const digests: string[] = [];
  for (const patch of [{}, { history: pair }]) {
    const f = fixture();
    f.deps.reserve = async (_c, _id, digest) => {
      digests.push(digest);
      return { outcome: "reserved", lease };
    };
    await createAiGateway(f.deps)(f.request(patch));
  }
  const hex = async (v: unknown) =>
    Array.from(
      new Uint8Array(
        await crypto.subtle.digest(
          "SHA-256",
          new TextEncoder().encode(JSON.stringify(v)),
        ),
      ),
      (b) => b.toString(16).padStart(2, "0"),
    ).join("");
  assert(digests[0] === await hex(["ask", "Synthetic input"]));
  assert(digests[1] === await hex(["ask", "Synthetic input", pair]));
});

Deno.test("a temporary request keeps no fingerprint of its text", async () => {
  const digests: string[] = [];
  const ids: string[] = [];
  for (const text of ["Synthetic input", "Another synthetic input"]) {
    const f = fixture();
    f.deps.reserve = async (_c, id, digest) => {
      ids.push(id);
      digests.push(digest);
      return { outcome: "reserved", lease };
    };
    await createAiGateway(f.deps)(f.request({ temporary: true, text }));
  }
  const hex = async (v: unknown) =>
    Array.from(
      new Uint8Array(
        await crypto.subtle.digest(
          "SHA-256",
          new TextEncoder().encode(JSON.stringify(v)),
        ),
      ),
      (b) => b.toString(16).padStart(2, "0"),
    ).join("");
  // Two texts under one id give one digest: it is made of task and id only.
  assert(digests.length === 2 && digests[0] === digests[1]);
  assert(digests[0] === await hex(["ask", "temporary", ids[0]]));
  assert(digests[0] !== await hex(["ask", "Synthetic input"]));
});

Deno.test("temporary must be a boolean and is advertised", async () => {
  const f = fixture();
  const bad = await createAiGateway(f.deps)(f.request({ temporary: "yes" }));
  assert(bad.status === 400 && f.state.reserves === 0);
  const meta = await createAiGateway(f.deps)(
    new Request("https://fixture.invalid/ai-gateway"),
  );
  assert((await meta.json()).temporaryRequests === true);
});

Deno.test("metadata advertises the history bound so old gateways stay single-turn", async () => {
  const f = fixture();
  const res = await createAiGateway(f.deps)(
    new Request("https://fixture.invalid/ai-gateway"),
  );
  const body = await res.json();
  assert(res.status === 200 && body.maxHistoryMessages === 8);
  assert(f.state.calls === 0 && f.state.reserves === 0);
});
Deno.test("failure stage logs fixed codes only, never runtime text", () => {
  assert(
    failureStage(new Error("provider_http_count_tokens_401")) ===
      "provider_http_count_tokens_401",
  );
  assert(
    failureStage(new Error("estimate_unconfirmed")) === "estimate_unconfirmed",
  );
  assert(
    failureStage(new TypeError("fetch failed: Synthetic user text")) ===
      "exception_TypeError",
  );
  assert(failureStage("Synthetic user text") === "unknown");
});

// ---- LIFE-169 (SEC-03): server-side AI consent record ----------------------
const gw = (f: ReturnType<typeof fixture>) => createAiGateway(f.deps);
const consentReq = (
  method: "GET" | "PUT" | "DELETE" | "PATCH",
  body?: unknown,
  contentType = "application/json",
) =>
  new Request("https://fixture.invalid/ai-gateway", {
    method,
    headers: body === undefined ? {} : { "content-type": contentType },
    body: body === undefined ? undefined : JSON.stringify(body),
  });

Deno.test("no consent record: 403 consent_required, no quota slot, no provider call", async () => {
  const f = fixture();
  f.state.consent = { granted: false, scope: [] };
  const r = await gw(f)(f.request());
  assert(r.status === 403 && (await r.json()).error === "consent_required");
  assert(f.state.reserves === 0 && f.state.calls === 0);
});

Deno.test("client declaration alone is not consent: body says current version, record absent", async () => {
  const f = fixture();
  f.state.consent = { granted: false, scope: [] };
  // Exactly what an old/forged client sends: correct version echo, no record.
  const r = await gw(f)(f.request({ consentVersion: CONSENT_VERSION }));
  assert(r.status === 403 && f.state.reserves === 0 && f.state.calls === 0);
});

Deno.test("withdrawn consent is refused; consent for another text version is refused", async () => {
  const f = fixture();
  let asked = "";
  f.deps.consentStatus = async (_c, version) => {
    asked = version;
    // The record is for an older text: the database answers granted=false.
    return { granted: false, scope: [] };
  };
  const r = await gw(f)(f.request());
  assert(r.status === 403 && f.state.reserves === 0);
  assert(asked === CONSENT_VERSION, "status is asked for the CURRENT version");
});

Deno.test("a record of the text before this one does not count; a new grant does", async () => {
  const f = fixture();
  // Like the database: a record answers only for the exact text it was given for.
  let record = "ai-text-v2";
  f.deps.consentStatus = async (_c, version) =>
    version === record
      ? { granted: true, scope: ["normal"] }
      : { granted: false, scope: [] };
  f.deps.grantConsent = async (_c, version, scope) => {
    record = version;
    return scope.includes("normal");
  };
  const r = await gw(f)(f.request());
  assert(r.status === 403 && (await r.json()).error === "consent_required");
  assert(f.state.reserves === 0 && f.state.calls === 0);
  const before = await (await gw(f)(consentReq("GET"))).json();
  assert(before.consentVersion === "ai-text-v3");
  assert(before.consentGranted === false);
  const put = await gw(f)(
    consentReq("PUT", { consentVersion: "ai-text-v3", scope: ["normal"] }),
  );
  assert(put.status === 200);
  assert((await gw(f)(f.request())).status === 200);
});

Deno.test("scope must cover the record's sensitivity; absent sensitivity means normal", async () => {
  const f = fixture();
  assert((await gw(f)(f.request())).status === 200, "normal by default");
  for (const s of ["health", "finance", "relationships"]) {
    const g = fixture();
    const r = await gw(g)(g.request({ sensitivity: s }));
    assert(r.status === 403 && g.state.reserves === 0, `${s} needs own grant`);
    const ok = fixture();
    ok.state.consent = { granted: true, scope: ["normal", s] };
    assert((await gw(ok)(ok.request({ sensitivity: s }))).status === 200, s);
  }
  // Extra scope never widens another class.
  const h = fixture();
  h.state.consent = { granted: true, scope: ["normal", "health"] };
  assert((await gw(h)(h.request({ sensitivity: "finance" }))).status === 403);
  for (const bad of ["secret", "", 1, null, ["normal"]]) {
    const g = fixture();
    const r = await gw(g)(g.request({ sensitivity: bad }));
    assert(r.status === 400 && g.state.reserves === 0);
  }
});

Deno.test("a record without the base class never passes, whatever else it lists", async () => {
  const f = fixture();
  f.state.consent = { granted: true, scope: ["health"] };
  const r = await gw(f)(f.request({ sensitivity: "health" }));
  assert(r.status === 403 && f.state.reserves === 0);
});

Deno.test("consent outage or malformed answer fails closed as 503 without leaking detail", async () => {
  for (
    const answer of [
      async () => {
        throw new Error("secret detail");
      },
      async () => null as never,
      async () => ({ granted: "yes", scope: ["normal"] }) as never,
      async () => ({ granted: true }) as never,
      async () => ({ granted: true, scope: ["normal", "admin"] }) as never,
      async () => ({ granted: true, scope: "normal" }) as never,
    ]
  ) {
    const f = fixture();
    f.deps.consentStatus = answer;
    const r = await gw(f)(f.request());
    const text = await r.text();
    assert(r.status === 503 && text.includes("consent_unavailable"));
    assert(!text.includes("secret detail"));
    assert(f.state.reserves === 0 && f.state.calls === 0);
  }
});

Deno.test("consent is checked after body validation and before reserve", async () => {
  const f = fixture();
  f.state.consent = { granted: false, scope: [] };
  // Malformed body is still 400 (shape first), refused consent is 403.
  assert((await gw(f)(f.request({ text: "" }))).status === 400);
  assert((await gw(f)(f.request())).status === 403);
  assert(f.state.reserves === 0);
});

Deno.test("PUT records the grant for the session account only, scope normalised", async () => {
  const f = fixture();
  f.state.consent = { granted: false, scope: [] };
  const r = await gw(f)(
    consentReq("PUT", {
      consentVersion: CONSENT_VERSION,
      scope: ["health", "normal", "health"],
    }),
  );
  const out = await r.json();
  assert(r.status === 200 && out.consentGranted === true);
  assert(out.consentVersion === CONSENT_VERSION);
  assert(JSON.stringify(out.consentScope) === '["health","normal"]');
  const [caller, version, scope] = f.state.grants[0] as [
    { userId: string },
    string,
    string[],
  ];
  assert(caller.userId === user && version === CONSENT_VERSION);
  assert(scope.length === 2);
  // And now an inference passes.
  assert((await gw(f)(f.request({ sensitivity: "health" }))).status === 200);
});

Deno.test("PUT refuses anything but the exact grant shape", async () => {
  for (
    const body of [
      { consentVersion: "ai-text-v1", scope: ["normal"] }, // not current
      { consentVersion: "ai-text-v2", scope: ["normal"] },
      { consentVersion: CONSENT_VERSION, scope: [] },
      { consentVersion: CONSENT_VERSION, scope: ["health"] }, // no base class
      { consentVersion: CONSENT_VERSION, scope: ["normal", "admin"] },
      { consentVersion: CONSENT_VERSION, scope: "normal" },
      { consentVersion: CONSENT_VERSION, scope: ["normal"], userId: user }, // no account from body
      { consentVersion: CONSENT_VERSION, scope: ["normal"], text: "x" },
      { scope: ["normal"] },
      [],
      null,
    ]
  ) {
    const f = fixture();
    const r = await gw(f)(consentReq("PUT", body));
    assert(
      r.status === 400 && f.state.grants.length === 0,
      JSON.stringify(body),
    );
  }
  const f = fixture();
  const wrongType = await gw(f)(
    consentReq(
      "PUT",
      { consentVersion: CONSENT_VERSION, scope: ["normal"] },
      "text/plain",
    ),
  );
  assert(wrongType.status === 400 && f.state.grants.length === 0);
});

Deno.test("PUT and DELETE need an authenticated session; storage outage is 503", async () => {
  const f = fixture();
  f.deps.authenticate = async () => null;
  const put = await gw(f)(
    consentReq("PUT", { consentVersion: CONSENT_VERSION, scope: ["normal"] }),
  );
  const del = await gw(f)(consentReq("DELETE"));
  assert(put.status === 401 && del.status === 401);
  assert(f.state.grants.length === 0 && f.state.withdrawals === 0);
  const g = fixture();
  g.deps.grantConsent = async () => {
    throw new Error("secret detail");
  };
  g.deps.withdrawConsent = async () => {
    throw new Error("secret detail");
  };
  for (
    const r of [
      await gw(g)(
        consentReq("PUT", {
          consentVersion: CONSENT_VERSION,
          scope: ["normal"],
        }),
      ),
      await gw(g)(consentReq("DELETE")),
    ]
  ) {
    const text = await r.text();
    assert(r.status === 503 && !text.includes("secret detail"));
  }
});

Deno.test("withdrawal works even when the gateway is disabled or the account is under review", async () => {
  const f = fixture();
  f.deps.policy = async () => ({ ...policy, enabled: false });
  f.deps.reviewRequired = async () => true;
  const r = await gw(f)(consentReq("DELETE"));
  const out = await r.json();
  assert(
    r.status === 200 && out.consentGranted === false &&
      f.state.withdrawals === 1,
  );
  // Withdrawn means refused afterwards (on a working gateway).
  const g = fixture();
  assert((await gw(g)(g.request())).status === 200);
  assert((await gw(g)(consentReq("DELETE"))).status === 200);
  const after = await gw(g)(g.request());
  assert(after.status === 403 && g.state.reserves === 1);
  // Withdrawing twice is harmless.
  assert((await gw(g)(consentReq("DELETE"))).status === 200);
});

Deno.test("GET advertises the server's record, not a client flag; outage is 503", async () => {
  const f = fixture();
  f.state.consent = { granted: true, scope: ["normal", "finance"] };
  const r = await gw(f)(consentReq("GET"));
  const out = await r.json();
  assert(r.status === 200 && out.consentVersion === CONSENT_VERSION);
  assert(out.consentGranted === true);
  assert(JSON.stringify(out.consentScope) === '["normal","finance"]');
  const none = fixture();
  none.state.consent = { granted: false, scope: [] };
  const n = await (await gw(none)(consentReq("GET"))).json();
  assert(n.consentGranted === false && n.consentScope.length === 0);
  const down = fixture();
  down.deps.consentStatus = async () => {
    throw new Error("secret detail");
  };
  const d = await gw(down)(consentReq("GET"));
  assert(d.status === 503 && !(await d.text()).includes("secret detail"));
});

Deno.test("other methods are still refused", async () => {
  const f = fixture();
  assert((await gw(f)(consentReq("PATCH"))).status === 405);
});

Deno.test("consent ports call only the service-role RPCs with the session account", async () => {
  const calls: { url: string; body: Record<string, unknown> }[] = [];
  const d = supabasePorts(
    "https://fixture.invalid",
    "server-only-fixture",
    async (url, init) => {
      calls.push({ url: String(url), body: JSON.parse(String(init?.body)) });
      if (String(url).endsWith("/ai_gateway_consent_status")) {
        return Response.json({ granted: true, scope: ["normal"] });
      }
      if (String(url).endsWith("/ai_gateway_consent_grant")) {
        // The database refuses a grant without a live session of that account.
        return Response.json(
          calls.length > 3
            ? { granted: false, scope: [], reason: "unauthorized" }
            : { granted: true, scope: ["health", "normal"] },
        );
      }
      return Response.json(null);
    },
  );
  const c = { userId: user, sessionId: session };
  const status = await d.consentStatus(c, CONSENT_VERSION);
  assert(status.granted === true);
  assert(
    await d.grantConsent(c, CONSENT_VERSION, ["normal", "health"]) === true,
  );
  await d.withdrawConsent(c);
  assert(calls.length === 3);
  assert(calls[1].body.p_session === session, "grant carries the session");
  // Not-live session: the database answers granted=false; never reported as ok.
  assert(await d.grantConsent(c, CONSENT_VERSION, ["normal"]) === false);
  calls.pop();
  assert(calls[0].url.endsWith("/rest/v1/rpc/ai_gateway_consent_status"));
  assert(
    calls[0].body.p_user === user &&
      calls[0].body.p_version === CONSENT_VERSION,
  );
  assert(calls[1].url.endsWith("/rest/v1/rpc/ai_gateway_consent_grant"));
  assert(calls[1].body.p_user === user);
  assert(JSON.stringify(calls[1].body.p_scope) === '["normal","health"]');
  assert(calls[2].url.endsWith("/rest/v1/rpc/ai_gateway_consent_withdraw"));
  assert(Object.keys(calls[2].body).join() === "p_user");
});

// ---- LIFE-169 review additions ----------------------------------------------
Deno.test("PUT without a live session records nothing and answers 401", async () => {
  const f = fixture();
  f.state.sessionLive = false;
  f.state.consent = { granted: false, scope: [] };
  const r = await gw(f)(
    consentReq("PUT", { consentVersion: CONSENT_VERSION, scope: ["normal"] }),
  );
  assert(r.status === 401 && (await r.json()).error === "unauthorized");
  assert(f.state.consent.granted === false, "nothing was recorded");
  // A port that says anything but a clear true is not a grant either.
  const g = fixture();
  g.deps.grantConsent = async () => undefined as never;
  const n = await gw(g)(
    consentReq("PUT", { consentVersion: CONSENT_VERSION, scope: ["normal"] }),
  );
  assert(n.status === 401);
});

Deno.test("PUT may be recorded while the gateway is disabled (consent is not a gateway call)", async () => {
  const f = fixture();
  f.deps.policy = async () => ({ ...policy, enabled: false });
  f.state.consent = { granted: false, scope: [] };
  const r = await gw(f)(
    consentReq("PUT", { consentVersion: CONSENT_VERSION, scope: ["normal"] }),
  );
  assert(r.status === 200 && f.state.consent.granted === true);
});

Deno.test("the consent lookup always carries the session account (POST and GET)", async () => {
  const f = fixture();
  assert((await gw(f)(f.request())).status === 200);
  assert((await gw(f)(consentReq("GET"))).status === 200);
  assert(f.state.consentReads === 2, "read on every request");
  assert(f.state.consentCallers.every((u) => u === user));
});

Deno.test("an inconsistent record never opens the gate or leaks a scope", async () => {
  // granted=false must not expose scope even if the database sent one.
  const f = fixture();
  f.state.consent = { granted: false, scope: ["normal"] };
  assert((await gw(f)(f.request())).status === 403 && f.state.reserves === 0);
  const meta = await (await gw(f)(consentReq("GET"))).json();
  assert(meta.consentGranted === false && meta.consentScope.length === 0);
  // granted=true with an empty scope covers nothing.
  const g = fixture();
  g.state.consent = { granted: true, scope: [] };
  assert((await gw(g)(g.request())).status === 403 && g.state.reserves === 0);
});
