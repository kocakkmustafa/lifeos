import {
  createMcpHandler,
  Dependencies,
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
  categories: ["finance", "health"],
  metrics: {
    sleep: {
      category: "health",
      label: "Uyku",
      days: { "2026-11-01": 7, "2026-11-02": 6 },
    },
    expense: {
      category: "finance",
      label: "Harcama",
      days: { "2026-11-01": 85 },
    },
  },
  insights: [{ a: "sleep", b: "expense", r: -0.6, n: 14, lagDays: 0 }],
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
) {
  const logs: unknown[][] = [];
  const env = await seal(snapshot);
  const row: Resolved = store ?? {
    keySha256: await sha(key),
    categories: ["health", "finance"],
    nonce: env.nonce,
    ciphertext: env.ciphertext,
    recentCalls: 0,
    ...over,
  };
  const deps: Dependencies = {
    resolve: (id) => Promise.resolve(id === tokenId ? row : null),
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
  const { handler, logs } = await fixture({ categories: ["health"] });
  const ok = await (await handler(
    call(tool("get_daily_metrics", { category: "health" })),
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
    ) === '["health"]',
  );
  assert(JSON.stringify(logs.map((l) => l[4])) === '["ok","denied","ok","ok"]');
  // Günlükte içerik yok: yalnız token, araç, kategori, sayı, sonuç.
  assert(logs.every((l) => l.length === 5 && typeof l[3] === "number"));
});

Deno.test("tarih aralığı ve metrik süzgeci", async () => {
  const { handler } = await fixture();
  const r = await (await handler(call(tool("get_daily_metrics", {
    category: "health",
    metric: "sleep",
    from: "2026-11-02",
    to: "2026-11-02",
  })))).json();
  assert(
    JSON.stringify(r.result.structuredContent.rows) ===
      JSON.stringify([{
        metric: "sleep",
        label: "Uyku",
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
        categories: ["health"],
        nonce: f.nonce,
        ciphertext: f.ciphertext,
        recentCalls: 0,
      }),
    log: () => Promise.resolve(),
  };
  const res = await createMcpHandler(deps)(
    call(
      tool("get_daily_metrics", { category: "health" }),
      `Bearer ${f.token}`,
    ),
  );
  const body = await res.json();
  assert(res.status === 200, `status ${res.status}`);
  assert(
    JSON.stringify(body.result.structuredContent.rows) ===
      JSON.stringify([{
        metric: "sleep",
        label: "Uyku",
        date: "2026-11-01",
        value: 7,
      }]),
  );
});
