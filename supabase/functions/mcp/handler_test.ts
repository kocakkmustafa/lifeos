import {
  CLOSED_AREAS,
  createMcpHandler,
  Dependencies,
  KIND_AREA,
  NEVER_SHARED,
  parseToken,
  RATE_LIMIT_PER_MINUTE,
  Resolved,
} from "./handler.ts";

function assert(c: unknown, m = "assertion failed"): asserts c {
  if (!c) throw new Error(m);
}

const tokenId = "0123456789abcdef0123456789abcdef";
const key = new Uint8Array(32).map((_, i) => (i * 7 + 3) % 256);
const keyB64Url = btoa(String.fromCharCode(...key)).replace(/\+/g, "-")
  .replace(/\//g, "_").replace(/=+$/, "");
const bearer = `Bearer lmcp_${tokenId}.${keyB64Url}`;

const snapshot = {
  version: 1,
  from: "2026-08-05",
  to: "2026-11-02",
  categories: ["education", "finance"],
  metrics: {
    reading: {
      category: "education",
      label: "Okuma",
      origin: "person",
      days: { "2026-11-01": 7, "2026-11-02": 6 },
    },
    spending: {
      category: "finance",
      label: "Harcama",
      origin: "person",
      days: { "2026-11-01": 85 },
    },
  },
  insights: [{ a: "reading", b: "spending", r: -0.6, n: 14, lagDays: 0 }],
};

async function seal(obj: unknown, id = tokenId, k = key) {
  const iv = crypto.getRandomValues(new Uint8Array(12));
  const ck = await crypto.subtle.importKey("raw", k, "AES-GCM", false, [
    "encrypt",
  ]);
  const ct = new Uint8Array(
    await crypto.subtle.encrypt(
      {
        name: "AES-GCM",
        iv,
        additionalData: new TextEncoder().encode(`lifeos-mcp|v1|${id}`),
        tagLength: 128,
      },
      ck,
      new TextEncoder().encode(JSON.stringify(obj)),
    ),
  );
  const b64 = (u: Uint8Array<ArrayBuffer>) => btoa(String.fromCharCode(...u));
  return { nonce: b64(iv), ciphertext: b64(ct) };
}

async function sha(u: Uint8Array<ArrayBuffer>) {
  const d = new Uint8Array(await crypto.subtle.digest("SHA-256", u));
  return Array.from(d, (b) => b.toString(16).padStart(2, "0")).join("");
}

async function fixture(
  over: Partial<Resolved> = {},
  store: Resolved | null = null,
  recheck?: Dependencies["recheck"],
) {
  const logs: unknown[][] = [];
  const env = await seal(snapshot);
  const row: Resolved = store ?? {
    keySha256: await sha(key),
    categories: ["education", "finance"],
    nonce: env.nonce,
    ciphertext: env.ciphertext,
    recentCalls: 0,
    ...over,
  };
  const deps: Dependencies = {
    resolve: (id) => Promise.resolve(id === tokenId ? row : null),
    recheck: recheck ??
      ((id) => Promise.resolve(id === tokenId ? row.categories : null)),
    log: (...a) => {
      logs.push(a);
      return Promise.resolve();
    },
  };
  return { handler: createMcpHandler(deps), logs };
}

const call = (body: unknown, auth = bearer) =>
  new Request("https://x/functions/v1/mcp", {
    method: "POST",
    headers: { authorization: auth, "content-type": "application/json" },
    body: JSON.stringify(body),
  });

const tool = (name: string, args: unknown = {}) => ({
  jsonrpc: "2.0",
  id: 1,
  method: "tools/call",
  params: { name, arguments: args },
});

Deno.test("token biçimi sıkı ayrıştırılır", () => {
  assert(parseToken(bearer)?.tokenId === tokenId);
  assert(parseToken("Bearer lmcp_abc.def") === null);
  assert(parseToken(`${bearer}x`) === null);
  assert(parseToken(null) === null);
});

Deno.test("yanlış anahtar, bilinmeyen ya da iptal edilmiş token 401", async () => {
  const { handler, logs } = await fixture();
  const wrong = new Uint8Array(32).fill(9);
  const wrongB64 = btoa(String.fromCharCode(...wrong)).replace(/\+/g, "-")
    .replace(/\//g, "_").replace(/=+$/, "");
  assert(
    (await handler(
      call(tool("list_categories"), `Bearer lmcp_${tokenId}.${wrongB64}`),
    )).status === 401,
  );
  assert(
    (await handler(
      call(
        tool("list_categories"),
        `Bearer lmcp_${"f".repeat(32)}.${keyB64Url}`,
      ),
    )).status === 401,
  );
  assert(
    (await handler(call(tool("list_categories"), "Bearer abc"))).status === 401,
  );
  assert(
    logs.length === 0,
    "unauthenticated calls are not logged against a token",
  );
});

Deno.test("initialize ve tools/list: yalnız okuma araçları", async () => {
  const { handler } = await fixture();
  const init = await (await handler(
    call({ jsonrpc: "2.0", id: 1, method: "initialize", params: {} }),
  )).json();
  assert(init.result.capabilities.tools);
  const list =
    await (await handler(call({ jsonrpc: "2.0", id: 2, method: "tools/list" })))
      .json();
  const names = list.result.tools.map((t: { name: string }) => t.name);
  assert(
    JSON.stringify(names) ===
      JSON.stringify(["list_categories", "get_daily_metrics", "get_insights"]),
  );
  assert(!names.some((n: string) => /write|delete|create|update|add/.test(n)));
});

Deno.test("kapsam veritabanından: daralan kategori zarfta olsa da okunmaz", async () => {
  const { handler, logs } = await fixture({ categories: ["education"] });
  const ok = await (await handler(
    call(tool("get_daily_metrics", { category: "education" })),
  )).json();
  assert(ok.result.structuredContent.rows.length === 2);
  const denied = await (await handler(
    call(tool("get_daily_metrics", { category: "finance" })),
  )).json();
  assert(denied.error?.code === -32602);
  const ins = await (await handler(call(tool("get_insights")))).json();
  assert(
    ins.result.structuredContent.insights.length === 0,
    "insight touching finance hidden",
  );
  const cats = await (await handler(call(tool("list_categories")))).json();
  assert(
    JSON.stringify(
      cats.result.structuredContent.categories.map((c: { category: string }) =>
        c.category
      ),
    ) === '["education"]',
  );
  assert(JSON.stringify(logs.map((l) => l[4])) === '["ok","denied","ok","ok"]');
  // Günlükte içerik yok: yalnız token, araç, kategori, sayı, sonuç.
  assert(logs.every((l) => l.length === 5 && typeof l[3] === "number"));
});

Deno.test("tarih aralığı ve metrik süzgeci", async () => {
  const { handler } = await fixture();
  const r = await (await handler(call(tool("get_daily_metrics", {
    category: "education",
    metric: "reading",
    from: "2026-11-02",
    to: "2026-11-02",
  })))).json();
  assert(
    JSON.stringify(r.result.structuredContent.rows) ===
      JSON.stringify([{
        metric: "reading",
        label: "Okuma",
        date: "2026-11-02",
        value: 6,
      }]),
  );
});

Deno.test("başka tokenın zarfı açılmaz (AAD)", async () => {
  const other = await seal(snapshot, "f".repeat(32));
  const { handler, logs } = await fixture({
    nonce: other.nonce,
    ciphertext: other.ciphertext,
  });
  const r = await (await handler(call(tool("list_categories")))).json();
  assert(r.error?.code === -32603);
  assert(logs.at(-1)?.[4] === "error");
});

Deno.test("hız sınırı dakikada 30", async () => {
  const { handler, logs } = await fixture({
    recentCalls: RATE_LIMIT_PER_MINUTE,
  });
  const res = await handler(call(tool("list_categories")));
  assert(res.status === 429);
  assert(logs.at(-1)?.[4] === "rate_limited");
});

Deno.test("POST dışı ve bozuk JSON", async () => {
  const { handler } = await fixture();
  assert(
    (await handler(
      new Request("https://x", {
        method: "GET",
        headers: { authorization: bearer },
      }),
    )).status === 405,
  );
  const bad = await handler(
    new Request("https://x", {
      method: "POST",
      headers: { authorization: bearer },
      body: "{",
    }),
  );
  assert((await bad.json()).error.code === -32700);
});

Deno.test("Dart istemcisinin mühürlediği zarf sunucuda açılır (birlikte çalışma)", async () => {
  // testdata/dart_envelope.json: McpEnvelope.seal ile üretildi; anahtar
  // yalnız test sabiti (gerçek sır değil).
  const f = JSON.parse(
    await Deno.readTextFile(
      new URL("./testdata/dart_envelope.json", import.meta.url),
    ),
  );
  const deps: Dependencies = {
    resolve: () =>
      Promise.resolve({
        keySha256: f.keySha256,
        categories: ["education"],
        nonce: f.nonce,
        ciphertext: f.ciphertext,
        recentCalls: 0,
      }),
    recheck: () => Promise.resolve(["education"]),
    log: () => Promise.resolve(),
  };
  const res = await createMcpHandler(deps)(
    call(
      tool("get_daily_metrics", { category: "education" }),
      `Bearer ${f.token}`,
    ),
  );
  const body = await res.json();
  assert(res.status === 200, `status ${res.status}`);
  assert(
    JSON.stringify(body.result.structuredContent.rows) ===
      JSON.stringify([{
        metric: "reading",
        label: "Okuma",
        date: "2026-11-01",
        value: 7,
      }]),
  );
});

// ── L2-169: what happens while a call is on its way ─────────────────────────

/** A store where the access is taken back, or narrowed, right after the
 * request was resolved: the state the answer meets is [after]. */
async function inFlight(
  after: string[] | null | Error,
  granted = ["education", "finance"],
) {
  const env = await seal(snapshot);
  const row: Resolved = {
    keySha256: await sha(key),
    categories: granted,
    nonce: env.nonce,
    ciphertext: env.ciphertext,
    recentCalls: 0,
  };
  const logs: unknown[][] = [];
  const asked: string[] = [];
  let resolved = false;
  const deps: Dependencies = {
    resolve: (id) => {
      resolved = true;
      return Promise.resolve(id === tokenId ? row : null);
    },
    recheck: (id) => {
      asked.push(id);
      assert(resolved, "asked again only after the request was resolved");
      return after instanceof Error
        ? Promise.reject(after)
        : Promise.resolve(id === tokenId ? after : null);
    },
    log: (...a) => {
      logs.push(a);
      return Promise.resolve();
    },
  };
  return { handler: createMcpHandler(deps), logs, asked };
}

const leaks = (text: string) => /Okuma|Harcama|reading|spending/.test(text);

Deno.test("revoked while the call was on its way: refused, nothing leaves", async () => {
  for (
    const [name, args] of [
      ["list_categories", {}],
      ["get_daily_metrics", { category: "education" }],
      ["get_insights", {}],
    ] as const
  ) {
    const { handler, logs, asked } = await inFlight(null);
    const res = await handler(call(tool(name, args)));
    const text = await res.text();
    assert(res.status === 401, `${name}: ${res.status} ${text}`);
    assert(text === '{"error":"unauthorized"}', text);
    assert(!leaks(text), text);
    assert(asked.length === 1 && asked[0] === tokenId);
    assert(
      JSON.stringify(logs) ===
        JSON.stringify([[tokenId, name, null, 0, "denied"]]),
      JSON.stringify(logs),
    );
  }
});

Deno.test("narrowed while the call was on its way: only what is left is answered", async () => {
  const { handler } = await inFlight(["finance"]);
  const closed = await handler(
    call(tool("get_daily_metrics", { category: "education" })),
  );
  const closedText = await closed.text();
  assert(closed.status === 403 && !leaks(closedText), closedText);

  const list = await handler(call(tool("list_categories")));
  const body = await list.json();
  assert(list.status === 200);
  assert(
    JSON.stringify(body.result.structuredContent.categories) ===
      JSON.stringify([{
        category: "finance",
        metrics: [{ metric: "spending", label: "Harcama" }],
      }]),
    JSON.stringify(body),
  );
  // An insight that needs the closed area is gone with it.
  const insights = await (await handler(call(tool("get_insights")))).json();
  assert(insights.result.structuredContent.insights.length === 0);
});

Deno.test("the second look never widens the access", async () => {
  // Granted: education. The copy holds finance too; the second look names it.
  const { handler } = await inFlight(["education", "finance"], ["education"]);
  const res = await handler(
    call(tool("get_daily_metrics", { category: "finance" })),
  );
  const text = await res.text();
  assert(res.status === 403 && !leaks(text), `${res.status} ${text}`);
  const list = await (await handler(call(tool("list_categories")))).json();
  assert(
    !/Harcama|spending/.test(JSON.stringify(list)),
    JSON.stringify(list),
  );
});

Deno.test("the second look fails: no answer, the caller may try again", async () => {
  const { handler, logs } = await inFlight(new Error("database_unavailable"));
  const res = await handler(
    call(tool("get_daily_metrics", { category: "education" })),
  );
  const text = await res.text();
  assert(res.status === 503 && !leaks(text), `${res.status} ${text}`);
  assert(
    JSON.stringify(logs) ===
      JSON.stringify([[tokenId, "get_daily_metrics", null, 0, "error"]]),
    JSON.stringify(logs),
  );
});

Deno.test("methods that carry no data do not ask again", async () => {
  const { handler, asked } = await inFlight(null);
  for (const method of ["initialize", "ping", "tools/list"]) {
    const res = await handler(
      call({ jsonrpc: "2.0", id: 1, method, params: {} }),
    );
    assert(res.status === 200, method);
  }
  assert(asked.length === 0);
});

// ── L2-175: only the person's own values, and no answer without its log line ─

Deno.test("a metric that is not marked as the person's own never leaves", async () => {
  const day = { "2026-11-01": 7777 };
  const metric = (origin?: unknown) => ({
    category: "education",
    label: "Secret",
    ...(origin === undefined ? {} : { origin }),
    days: day,
  });
  const env = await seal({
    ...snapshot,
    metrics: {
      ...snapshot.metrics,
      unmarked: metric(),
      imported: metric("import"),
      fetched: metric(true),
      // Marked, but filed under another area than its own, or of no area.
      sleep: metric("person"),
      screen_time: metric("person"),
      some_kind: metric("person"),
      // Marked, but of a kind that never leaves.
      ...Object.fromEntries(
        [...NEVER_SHARED].map((k) => [k, metric("person")]),
      ),
    },
    insights: [
      ...snapshot.insights,
      ...["unmarked", "imported", "fetched", "sleep", ...NEVER_SHARED].map((
        k,
      ) => ({
        a: "reading",
        b: k,
        r: 0.7777,
        n: 9,
        lagDays: 0,
      })),
    ],
  });
  const { handler } = await fixture(env);
  const seen: string[] = [];
  for (
    const [name, args] of [
      ["list_categories", {}],
      ["get_daily_metrics", { category: "education" }],
      ["get_daily_metrics", { category: "education", metric: "unmarked" }],
      ["get_daily_metrics", { category: "education", metric: "steps" }],
      ["get_insights", {}],
    ] as const
  ) {
    const res = await handler(call(tool(name, args)));
    assert(res.status === 200);
    seen.push(await res.text());
  }
  const all = seen.join("\n");
  assert(/Okuma/.test(all), "the person's own metric still goes");
  assert(!/7777|Secret|unmarked|imported|fetched/.test(all), all);
  for (const k of NEVER_SHARED) assert(!all.includes(k), k);
  assert(NEVER_SHARED.has("cycle_phase") && NEVER_SHARED.has("steps"));
});

/** The order of the calls of one data answer; [log] and [recheck] may fail or
 * change what they say from call to call. */
async function ordered(over: {
  log?: () => Promise<void>;
  rechecks?: (string[] | null | Error)[];
}) {
  const env = await seal(snapshot);
  const steps: string[] = [];
  const logs: unknown[][] = [];
  const rechecks = [...(over.rechecks ?? [])];
  const handler = createMcpHandler({
    resolve: async () => ({
      keySha256: await sha(key),
      categories: ["education", "finance"],
      nonce: env.nonce,
      ciphertext: env.ciphertext,
      recentCalls: 0,
    }),
    recheck: () => {
      steps.push("recheck");
      const next = rechecks.length === 0
        ? ["education", "finance"]
        : rechecks.shift() as string[] | null | Error;
      return next instanceof Error
        ? Promise.reject(next)
        : Promise.resolve(next);
    },
    log: (...a) => {
      steps.push(`log ${a[4]}`);
      logs.push(a);
      return a[4] === "ok" && over.log ? over.log() : Promise.resolve();
    },
  });
  const res = await handler(
    call(tool("get_daily_metrics", { category: "education" })),
  );
  return { status: res.status, text: await res.text(), steps, logs };
}

Deno.test("the log line is written before the data leaves, and the access asked last", async () => {
  const r = await ordered({});
  assert(r.status === 200 && leaks(r.text), r.text);
  assert(
    JSON.stringify(r.steps) === '["recheck","log ok","recheck"]',
    JSON.stringify(r.steps),
  );
  assert(
    JSON.stringify(r.logs) ===
      JSON.stringify([[tokenId, "get_daily_metrics", "education", 2, "ok"]]),
  );
});

Deno.test("no log line, no answer", async () => {
  const r = await ordered({ log: () => Promise.reject(new Error("down")) });
  assert(r.status === 503 && !leaks(r.text), `${r.status} ${r.text}`);
});

Deno.test("ended, narrowed or unknown while the log line was written: no data", async () => {
  const whole = ["education", "finance"];
  for (
    const [last, status, outcome] of [
      [null, 401, "denied"],
      [["finance"], 503, "error"],
      [new Error("down"), 503, null],
    ] as const
  ) {
    const r = await ordered({
      rechecks: [whole, last as string[] | null | Error],
    });
    assert(r.status === status && !leaks(r.text), `${r.status} ${r.text}`);
    if (outcome) assert(r.logs.at(-1)?.[4] === outcome);
  }
});

Deno.test("a closed area is not given out, whatever the access and the copy say", async () => {
  const env = await seal({
    ...snapshot,
    metrics: {
      ...snapshot.metrics,
      sleep: {
        category: "health",
        label: "Secret",
        origin: "person",
        days: { "2026-11-01": 7777 },
      },
    },
  });
  const all = ["health", "education", "finance"];
  const handler = createMcpHandler({
    resolve: async () => ({
      keySha256: await sha(key),
      categories: all,
      recentCalls: 0,
      ...env,
    }),
    recheck: () => Promise.resolve(all),
    log: () => Promise.resolve(),
  });
  const listed = await (await handler(call(tool("list_categories", {}))))
    .text();
  assert(/Okuma/.test(listed) && !/health|Secret|sleep/.test(listed), listed);
  const asked = await handler(
    call(tool("get_daily_metrics", { category: "health" })),
  );
  assert(asked.status === 403 && !/7777/.test(await asked.text()));
});

Deno.test("the lists are the app's own", async () => {
  const dart = await Deno.readTextFile(
    new URL(
      "../../../lib/features/brain/domain/mcp_access.dart",
      import.meta.url,
    ),
  );
  const block = (name: string) => {
    const m = new RegExp(`${name} = \\{([^}]*)\\}`).exec(dart);
    assert(m, name);
    return m[1];
  };
  const names = (t: string) => [...t.matchAll(/'([a-z_]+)'/g)].map((m) => m[1]);
  const same = (a: Iterable<string>, b: Iterable<string>) =>
    JSON.stringify([...a].sort()) === JSON.stringify([...b].sort());
  assert(same(NEVER_SHARED, [
    ...names(block("kMcpNeverShared")),
    ...names(block("kMcpPlatformOnlyKinds")),
  ]));
  const areas = [
    ...block("kMcpKindArea").matchAll(/'([a-z_]+)': McpCategory\.([a-z]+)/g),
  ].map((m) => [m[1], m[2]]);
  assert(areas.length > KIND_AREA.size);
  assert(same(
    areas.filter(([, a]) => !CLOSED_AREAS.has(a)).map((x) => x.join()),
    [...KIND_AREA].map((x) => x.join()),
  ));
  assert(/kMcpHealthOpen = false/.test(dart) && same(CLOSED_AREAS, ["health"]));
});
