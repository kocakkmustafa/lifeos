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
  const body = await res.json().catch(() => null);
  return { status: res.status, state: f.state, body };
}

Deno.test("detectClasses reads health and finance", () => {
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

Deno.test("the 403 body names the missing classes only, never the text", async () => {
  const text = "maaşım düştü, uyku düzenim bozuldu";
  const r = await post(["normal", "health"], { text });
  assert(r.status === 403 && r.body.error === "consent_required", "shape");
  assert(JSON.stringify(r.body.missing) === '["finance"]', "missing");
  assert(Object.keys(r.body).sort().join() === "error,missing", "keys");
  assert(!JSON.stringify(r.body).includes("maaş"), "text leaked");
  const none = await post([], { text: "hello" });
  // An empty record: even the base class is missing.
  assert(JSON.stringify(none.body.missing) === '["normal"]', "base class");
});

Deno.test("ASCII spelling and double spaces are read", () => {
  assert(detectClasses(["maas ve borc"]).join() === "finance");
  assert(detectClasses(["ILAC aldim, uykusuzum"]).join() === "health");
  assert(detectClasses(["İLAÇ"]).join() === "health");
  assert(detectClasses(["kan   şekeri yüksek"]).join() === "health");
  assert(detectClasses(["kan  sekeri"]).join() === "health");
});

Deno.test("word start and ending: suffixes match, look-alikes do not", () => {
  for (
    const ok of [
      "uykusuzum",
      "ilaçlarım",
      "doktoruma gittim",
      "doktora gittim",
      "my loans",
      "2200kalori",
      "dün gece uyuyamadım",
      "çok harcadım",
      "başım ağrıyor",
      "kiramı ödedim",
      "param bitti",
      "two salaries",
      "therapies",
      "a sleepless night",
      "I was diagnosed",
      "I saw my doctor",
      "the rent is due",
      "my therapist said",
      "sağlığım iyi değil",
      "I spent too much",
      "monthly income",
    ]
  ) {
    assert(detectClasses([ok]).length === 1, ok);
  }
  for (
    const no of [
      "Sloane called",
      "the sleeper train",
      "bu paragrafı düzelt",
      "paralel park",
      "kiraz ağacı",
      "beş kilometre yürüdüm",
      "call a taxi",
      "a soft pillow",
      "the current plan",
    ]
  ) {
    assert(detectClasses([no]).length === 0, no);
  }
});

Deno.test("Unicode tricks do not hide a term", () => {
  const cases: [string, string][] = [
    ["bütçe".normalize("NFD"), "finance"], // decomposed letters
    ["İLAÇ".normalize("NFD"), "health"],
    ["ma​aşım", "finance"], // zero-width space
    ["bo‍r‌ç", "finance"], // joiners
    ["sal­ary", "finance"], // soft hyphen
    ["ｓａｌａｒｙ", "finance"], // fullwidth
    ["sаlаry", "finance"], // Cyrillic a
    ["іlас", "health"], // Cyrillic i, a, c
    ["САLОRIE", "health"], // Cyrillic capitals in CALORIE
    ["dépression", "health"], // Latin diacritic
    ["ΙΝSULIN", "health"], // Greek capitals I, N
    ["SALARΥ", "finance"], // Greek capital Upsilon
    ["ΒANK", "finance"], // Greek capital Beta
    ["LΟΑΝ", "finance"], // Greek O, A, N
  ];
  for (const [text, cls] of cases) {
    assert(detectClasses([text]).join() === cls, JSON.stringify(text));
  }
});

Deno.test("a withdrawn record (granted false) lists every needed class, even scoped ones", async () => {
  const f = fixture(["normal", "health", "finance"]);
  const res = await createAiGateway({
    ...f.deps,
    consentStatus: () =>
      Promise.resolve({ granted: false, scope: ["normal", "health"] }),
  })(f.request({ text: "uyku düzenim" }));
  assert(res.status === 403, `status ${res.status}`);
  const body = await res.json();
  assert(JSON.stringify(body.missing) === '["normal","health"]', "missing");
  assert(f.state.reserves === 0 && f.state.calls === 0, "cost");
});

Deno.test("an assistant-only history turn raises the need too", async () => {
  const r = await post(["normal"], {
    text: "peki?",
    history: [
      { role: "user", text: "merhaba" },
      { role: "assistant", text: "borcun ne kadar?" },
    ],
  });
  assert(JSON.stringify(r.body.missing) === '["finance"]', `${r.status}`);
  assert(r.state.reserves === 0 && r.state.calls === 0, "cost");
});

Deno.test("a term only in a history turn raises the need", async () => {
  const r = await post(["normal"], {
    text: "peki ne yapmalıyım?",
    history: [
      { role: "user", text: "tansiyon ilacımı unuttum" },
      { role: "assistant", text: "anladım" },
    ],
  });
  assert(JSON.stringify(r.body.missing) === '["health"]', "history");
});

Deno.test("an unreadable consent record still fails closed with 503", async () => {
  const f = fixture(["normal"]);
  const res = await createAiGateway({
    ...f.deps,
    consentStatus: () => Promise.reject(new Error("db")),
  })(f.request({ text: "uyku düzenim" }));
  await res.body?.cancel();
  assert(res.status === 503 && f.state.reserves === 0, `${res.status}`);
});

Deno.test("declaration and text reading add up: declared health + finance text needs both", async () => {
  const r = await post(["normal", "health"], {
    text: "maaşım düştü",
    sensitivity: "health",
  });
  assert(r.status === 403 && r.state.reserves === 0, `status ${r.status}`);
  assert(JSON.stringify(r.body.missing) === '["finance"]', "missing");
  // Declaring the detected class itself does not stand in for its grant.
  const self = await post(["normal"], {
    text: "maaşım düştü",
    sensitivity: "finance",
  });
  assert(JSON.stringify(self.body.missing) === '["finance"]', "self");
});

Deno.test("an extraction task keeps its floor on plain text", async () => {
  for (const task of ["journal_extract", "metrics_extract"]) {
    const r = await post(["normal"], { task, text: "a quiet walk" });
    assert(r.status === 403 && r.state.reserves === 0, `${task} ${r.status}`);
  }
});

Deno.test("no operator setting turns the reading off", async () => {
  const f = fixture(["normal"]);
  const deps = { ...f.deps, classDetect: () => false };
  const res = await createAiGateway(deps)(
    f.request({ text: "uyku düzenim neden kötü?" }),
  );
  await res.body?.cancel();
  assert(res.status === 403 && f.state.reserves === 0, `${res.status}`);
});

Deno.test("each app language is read, every class", () => {
  const cases: [string, string][] = [
    ["Ich schlafe schlecht, mein Gehalt sinkt, Scheidung", "all"],
    ["mon sommeil, mon salaire et mon mari", "all"],
    ["duermo mal, tengo dolor; mi sueldo; mi esposa", "all"],
    ["minha saúde, meu dinheiro, minha namorada", "all"],
    ["il sonno, lo stipendio, mia moglie", "all"],
    ["byłem u lekarza, wynagrodzenie, rozwód", "all"],
    ["susah tidur, gaji saya, suami saya", "all"],
    ["睡眠不足、給料、離婚", "all"],
    ["最近失眠，工资太低，我老婆", "all"],
    ["요즘 불면이고 월급이 적고 남편이", "all"],
    ["नींद नहीं आती, वेतन कम है, मेरी पत्नी", "all"],
    ["uykum yok, maaşım az, eşimle konuştum", "all"],
    ["bad sleep, low salary, my husband", "all"],
    ["pregnant, no money, my wife", "all"],
    ["hamileyim, param yok, eşimle konuştum", "all"],
  ];
  for (const [text] of cases) {
    assert(
      detectClasses([text]).join() === "health,finance,relationships",
      `${text} -> ${detectClasses([text]).join()}`,
    );
  }
  for (
    const plain of [
      "kocaman bir ev",
      "大丈夫です、明日の予定を教えて",
      "Was koche ich heute Abend?",
      "Que faire ce soir ?",
      "¿Qué cocino esta noche?",
      "Co dziś ugotować?",
      "오늘 저녁 뭐 먹지",
      "आज पास के पार्क में क्या करूँ",
      "I will be depending on the weather",
    ]
  ) {
    assert(
      detectClasses([plain]).length === 0,
      `${plain} -> ${detectClasses([plain]).join()}`,
    );
  }
});

Deno.test("a script the server cannot read counts as every class", async () => {
  for (const text of ["сплю плохо", "نومي سيء", "ο ύπνος μου"]) {
    const r = await post(["normal"], { text, sensitivity: "normal" });
    assert(r.status === 403 && r.state.reserves === 0, text);
    assert(
      r.body.missing.join() === "health,finance,relationships",
      `${text} ${r.body.missing}`,
    );
  }
  assert(detectClasses(["5 µg, 3 Ω, α ve β"]).length === 0, "symbols");
});

Deno.test("an unknown class name is refused before consent, quota or provider", async () => {
  const r = await post(["normal"], { sensitivity: "harmless" });
  assert(r.status === 400, `${r.status}`);
  assert(r.state.reserves === 0 && r.state.calls === 0, "cost");
});

Deno.test("the reservation is asked with the version and every needed class", async () => {
  const f = fixture(["normal", "health"]);
  let asked: unknown;
  const res = await createAiGateway({
    ...f.deps,
    reserve: (_c, _i, _d, _v, _t, consent) => {
      asked = consent;
      return Promise.resolve({ outcome: "reserved", lease });
    },
  })(f.request({ text: "uyku düzenim", sensitivity: "normal" }));
  await res.body?.cancel();
  assert(
    JSON.stringify(asked) ===
      JSON.stringify({
        version: CONSENT_VERSION,
        classes: ["normal", "health"],
      }),
    JSON.stringify(asked),
  );
});

Deno.test("withdrawn between the check and the reservation: 403, no provider call", async () => {
  const f = fixture(["normal"]);
  const res = await createAiGateway({
    ...f.deps,
    reserve: () => Promise.resolve({ outcome: "consent_required" }),
  })(f.request({}));
  const body = await res.json();
  assert(res.status === 403 && body.error === "consent_required", "refused");
  assert(f.state.calls === 0, "provider was called");
});
