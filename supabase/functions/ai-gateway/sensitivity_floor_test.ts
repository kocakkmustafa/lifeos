// LIFE-194 (joint decision 25427fe, KARAR 2 = B): the privacy classes a request
// needs are derived by the server from the task type; the client's `sensitivity`
// declaration can only raise them, never lower them. The table of what each task
// needs is written out here by hand (independent of TASK_FLOOR), so a change to
// the floor in the code has to change this table too.
//   deno test --frozen --no-prompt --config supabase/functions/ai-gateway/deno.json supabase/functions/ai-gateway/sensitivity_floor_test.ts
import {
  CONSENT_SCOPES,
  CONSENT_VERSION,
  createAiGateway,
  Dependencies,
  Policy,
  requiredClasses,
  Task,
  TASK_FLOOR,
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

function fixture(scope: string[]) {
  const state = { calls: 0, reserves: 0 };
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
    consentStatus: () => Promise.resolve({ granted: true, scope: [...scope] }),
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
        text: "Synthetic input",
        consentVersion: CONSENT_VERSION,
        policyVersion: policy.version,
        ...patch,
      }),
    });
  return { deps, state, request };
}

const TASKS: Task[] = [
  "journal_extract",
  "metrics_extract",
  "ask",
  "narrative_extract",
];
// "absent" = the request carries no `sensitivity` key at all.
const DECLARED = ["absent", "normal", "health", "finance", "relationships"];
const SCOPES: Record<string, string[]> = {
  // HF has no base class: the database forbids such a record, the gateway must
  // still refuse it for every task (it reads `normal` itself, not the DB).
  HF: ["health", "finance"],
  N: ["normal"],
  NH: ["normal", "health"],
  NF: ["normal", "finance"],
  NHF: ["normal", "health", "finance"],
  ALL: ["normal", "health", "finance", "relationships"],
};

// What each task needs, by hand: [task][declared] -> classes the record must hold.
const EXTRACTION = ["normal", "health", "finance"];
const NEEDS: Record<string, Record<string, string[]>> = {
  journal_extract: {
    absent: EXTRACTION,
    normal: EXTRACTION,
    health: EXTRACTION,
    finance: EXTRACTION,
    relationships: [...EXTRACTION, "relationships"],
  },
  metrics_extract: {
    absent: EXTRACTION,
    normal: EXTRACTION,
    health: EXTRACTION,
    finance: EXTRACTION,
    relationships: [...EXTRACTION, "relationships"],
  },
  ask: {
    absent: ["normal"],
    normal: ["normal"],
    health: ["normal", "health"],
    finance: ["normal", "finance"],
    relationships: ["normal", "relationships"],
  },
  // Its prompt extracts expense/income, sleep/calories/workout and
  // relationship_note (haiku.ts), so it needs the same floor as the other
  // extractions. `relationships` is not in the floor: a declaration adds it.
  narrative_extract: {
    absent: EXTRACTION,
    normal: EXTRACTION,
    health: EXTRACTION,
    finance: EXTRACTION,
    relationships: [...EXTRACTION, "relationships"],
  },
};

async function post(scope: string[], task: Task, declared: string) {
  const f = fixture(scope);
  const patch: Record<string, unknown> = { task };
  if (declared !== "absent") patch.sensitivity = declared;
  const res = await createAiGateway(f.deps)(f.request(patch));
  return { res, state: f.state };
}

Deno.test("task × declaration × record scope: the server's floor decides, a refusal costs nothing", async () => {
  let refused = 0;
  let allowed = 0;
  for (const task of TASKS) {
    for (const declared of DECLARED) {
      for (const [name, scope] of Object.entries(SCOPES)) {
        const covered = NEEDS[task][declared].every((c) => scope.includes(c));
        const { res, state } = await post(scope, task, declared);
        const label = `${task} declared=${declared} scope=${name}`;
        if (covered) {
          allowed++;
          assert(
            res.status !== 403 && state.reserves === 1,
            `${label}: should pass consent, got ${res.status}`,
          );
          await res.body?.cancel();
        } else {
          refused++;
          const body = await res.json();
          assert(
            res.status === 403 && body.error === "consent_required",
            `${label}: should be 403 consent_required, got ${res.status}`,
          );
          assert(
            state.reserves === 0 && state.calls === 0,
            `${label}: a refused request must use no quota and no provider`,
          );
        }
      }
    }
  }
  // Both outcomes are exercised many times: the matrix is not vacuous
  // (4 tasks x 5 declarations x 6 record scopes = 120 cells).
  assert(refused >= 60 && allowed >= 40, `matrix ${refused}/${allowed}`);
});

Deno.test("a record without the base class refuses every task and declaration, whatever else it holds", async () => {
  for (const task of TASKS) {
    for (const declared of DECLARED) {
      const { res, state } = await post(SCOPES.HF, task, declared);
      assert(res.status === 403, `${task} ${declared}`);
      assert(state.reserves === 0 && state.calls === 0, `${task} ${declared}`);
      await res.body?.cancel();
    }
  }
});

Deno.test("the extraction tasks with a normal-only record are refused, declared normal or not", async () => {
  for (
    const task of [
      "journal_extract",
      "metrics_extract",
      "narrative_extract",
    ] as Task[]
  ) {
    for (const declared of ["absent", "normal"]) {
      const { res, state } = await post(SCOPES.N, task, declared);
      assert(res.status === 403, `${task} ${declared}`);
      assert(state.reserves === 0 && state.calls === 0, `${task} ${declared}`);
      await res.body?.cancel();
    }
  }
});

Deno.test("a declaration cannot lower the floor: declaring normal on an extraction needs health and finance too", async () => {
  // health granted, finance not: declared `normal` (the lowest) still refused.
  const { res } = await post(SCOPES.NH, "journal_extract", "normal");
  assert(res.status === 403);
  await res.body?.cancel();
  const ok = await post(SCOPES.NHF, "journal_extract", "normal");
  assert(ok.res.status !== 403 && ok.state.reserves === 1);
  await ok.res.body?.cancel();
});

Deno.test("a declaration still raises the need: extraction declared relationships also needs relationships", async () => {
  const { res } = await post(SCOPES.NHF, "metrics_extract", "relationships");
  assert(res.status === 403);
  await res.body?.cancel();
  const ok = await post(SCOPES.ALL, "metrics_extract", "relationships");
  assert(ok.res.status !== 403 && ok.state.reserves === 1);
  await ok.res.body?.cancel();
});

Deno.test("ask keeps the base class: unchanged for existing clients", async () => {
  const { res, state } = await post(SCOPES.N, "ask", "absent");
  assert(res.status !== 403 && state.reserves === 1, "ask");
  await res.body?.cancel();
});

Deno.test("the floor table names every task, uses only real classes, and never lists normal", () => {
  assert(
    JSON.stringify(Object.keys(TASK_FLOOR).sort()) ===
      JSON.stringify([...TASKS].sort()),
    "TASK_FLOOR must name exactly the gateway's tasks",
  );
  for (const [task, classes] of Object.entries(TASK_FLOOR)) {
    for (const c of classes) {
      assert(
        (CONSENT_SCOPES as readonly string[]).includes(c) && c !== "normal",
        `${task}: ${c}`,
      );
    }
  }
  // The code's required set equals the hand table for every pair.
  for (const task of TASKS) {
    for (const declared of CONSENT_SCOPES) {
      assert(
        JSON.stringify([...requiredClasses(task, declared)].sort()) ===
          JSON.stringify([...NEEDS[task][declared]].sort()),
        `${task} ${declared}`,
      );
    }
  }
});
