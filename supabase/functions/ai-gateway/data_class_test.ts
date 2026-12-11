// YENI-12: the server's own reading of the text can only raise the classes a
// request needs; a lower client declaration does not lower it. Out-of-contract
// tasks are refused before consent, quota or provider.
//   deno test --frozen --no-prompt --config supabase/functions/ai-gateway/deno.json supabase/functions/ai-gateway/data_class_test.ts
import { detectClasses } from "./data_class.ts";
import {
  CONSENT_VERSION,
  createAiGateway,
  Dependencies,
  Policy,
  requiredClasses,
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
  max_input_bytes: 200,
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

function fixture(scope: string[]) {
  const state = { calls: 0, reserves: 0, consentReads: 0 };
  const deps: Dependencies = {
    authenticate: () => Promise.resolve({ userId: user, sessionId: session }),
    policy: () => Promise.resolve({ ...policy }),
    provider: () => ({
      complete: () => {
        state.calls++;
        return Promise.resolve({
          result: "synthetic answer",
          inputTokens: 30,
          outputTokens: 5,
        });
      },
    }),
    consentStatus: () => {
      state.consentReads++;
      return Promise.resolve({ granted: true, scope: [...scope] });
    },
    grantConsent: () => Promise.resolve(true),
    withdrawConsent: () => Promise.resolve(),
    reserve: () => {
      state.reserves++;
      return Promise.resolve({ outcome: "reserved", lease });
    },
    settle: () => Promise.resolve(true),
  };
  const request = (patch: Record<string, unknown>) =>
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
  return { deps, state, request };
}

async function post(scope: string[], patch: Record<string, unknown>) {
  const f = fixture(scope);
  const res = await createAiGateway(f.deps)(f.request(patch));
  await res.body?.cancel();
  return { status: res.status, state: f.state };
}

Deno.test("detectClasses reads health and finance, and only those", () => {
  assert(detectClasses(["bugün 2200 kalori yedim"]).join() === "health");
  assert(detectClasses(["Maaş ve fatura için bütçe"]).join() === "finance");
  assert(
    detectClasses(["my salary and my sleep"]).join() === "health,finance",
  );
  assert(detectClasses(["what should I cook tonight?"]).length === 0);
});

Deno.test("a lower declaration is raised: ask about health, declared normal, needs health", async () => {
  const lowered = await post(["normal"], {
    text: "uyku düzenim neden kötü?",
    sensitivity: "normal",
  });
  assert(lowered.status === 403, `status ${lowered.status}`);
  assert(lowered.state.reserves === 0 && lowered.state.calls === 0, "cost");
  const absent = await post(["normal"], { text: "uyku düzenim neden kötü?" });
  assert(absent.status === 403, "absent declaration");
  const granted = await post(["normal", "health"], {
    text: "uyku düzenim neden kötü?",
    sensitivity: "normal",
  });
  assert(granted.status !== 403 && granted.state.reserves === 1, "granted");
});

Deno.test("a mixed health+finance narrative keeps the floor: one grant is not enough", async () => {
  const text = "maaşım düştü, uyku düzenim bozuldu";
  for (const declared of ["normal", "health", "finance"]) {
    for (const scope of [["normal", "health"], ["normal", "finance"]]) {
      const r = await post(scope, { text, sensitivity: declared });
      assert(r.status === 403 && r.state.reserves === 0, `${declared}`);
    }
  }
  const both = await post(["normal", "health", "finance"], { text });
  assert(both.status !== 403 && both.state.reserves === 1, "both grants");
});

Deno.test("history turns are read too, not only the question", async () => {
  const r = await post(["normal"], {
    text: "peki ne yapmalıyım?",
    history: [
      { role: "user", text: "borçlarım arttı" },
      { role: "assistant", text: "anladım" },
    ],
  });
  assert(r.status === 403 && r.state.reserves === 0, `status ${r.status}`);
});

Deno.test("the detection never lowers: the task floor and declaration still apply", () => {
  const needs = requiredClasses("journal_extract", "relationships", []);
  assert(
    [...needs].sort().join() === "finance,health,normal,relationships",
    needs.join(),
  );
  const raised = requiredClasses("ask", "normal", ["health"]);
  assert([...raised].sort().join() === "health,normal", raised.join());
});

Deno.test("an out-of-contract task is refused before consent, quota or provider", async () => {
  for (const task of ["summarize", "", "ASK", null, 7]) {
    const r = await post(["normal", "health", "finance"], { task });
    assert(r.status === 400, `${String(task)} -> ${r.status}`);
    assert(
      r.state.consentReads === 0 && r.state.reserves === 0 &&
        r.state.calls === 0,
      `${String(task)} touched a dependency`,
    );
  }
});

Deno.test("a narrow in-contract task with plain text passes under the base grant", async () => {
  const r = await post(["normal"], { text: "what should I cook tonight?" });
  assert(r.status !== 403 && r.state.reserves === 1, `status ${r.status}`);
});
