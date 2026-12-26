import {
  createMcpHandler,
  Dependencies,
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

async function sha(u: Uint8Array<ArrayBuffer>) {
  const d = new Uint8Array(await crypto.subtle.digest("SHA-256", u));
  return Array.from(d, (b) => b.toString(16).padStart(2, "0")).join("");
}

// Fake database: counts every call; never touches network.
async function fixture(now?: () => number) {
  const state = { resolves: 0, logs: [] as unknown[][] };
  const row: Resolved = {
    keySha256: await sha(key),
    categories: ["health"],
    nonce: "AAAA",
    ciphertext: "AAAA", // not decryptable; irrelevant for non-tool methods
    recentCalls: 0,
  };
  const deps: Dependencies = {
    resolve: (id) => {
      state.resolves++;
      return Promise.resolve(id === tokenId ? row : null);
    },
    recheck: (id) => Promise.resolve(id === tokenId ? row.categories : null),
    log: (...a) => {
      state.logs.push(a);
      return Promise.resolve();
    },
  };
  return { handler: createMcpHandler(deps, now), state };
}

const post = (method: string, auth: string | null = bearer) =>
  new Request("https://x/functions/v1/mcp", {
    method: "POST",
    headers: auth === null ? {} : { authorization: auth },
    body: JSON.stringify({ jsonrpc: "2.0", id: 1, method }),
  });

Deno.test("kimliksiz ya da bozuk kimlikli istekte DB hiç çağrılmaz", async () => {
  const { handler, state } = await fixture();
  const bad = [
    null,
    "",
    "Bearer",
    "Bearer abc",
    "Basic xyz",
    `Bearer lmcp_${tokenId}`,
    `Bearer lmcp_${tokenId}.short`,
    `Bearer lmcp_${"g".repeat(32)}.${keyB64Url}`,
    `${bearer}x`,
    `bearer lmcp_${tokenId}.${keyB64Url}`,
  ];
  for (const a of bad) {
    const res = await handler(post("tools/list", a));
    assert(res.status === 401, `status ${res.status} for ${a}`);
  }
  assert(state.resolves === 0, "resolve calls: 0");
  assert(state.logs.length === 0, "log calls: 0");
});

Deno.test("hız sınırı tablosu: her yöntem sayılır ve 429 alır", async () => {
  const methods = [
    "initialize",
    "notifications/initialized",
    "ping",
    "tools/list",
    "tools/call",
    "bilinmeyen/yontem",
  ];
  for (const m of methods) {
    const t = 1_000_000;
    const { handler } = await fixture(() => t);
    // Fill the window with 'ping', then the method under test must be refused.
    for (let i = 0; i < RATE_LIMIT_PER_MINUTE; i++) {
      const r = await handler(post("ping"));
      assert(r.status === 200, `warm-up ${i} ${r.status}`);
    }
    const res = await handler(post(m));
    assert(res.status === 429, `${m}: ${res.status}`);
  }
});

Deno.test("pencere kayar: bir dakika sonra yeniden izin verilir", async () => {
  let t = 5_000;
  const { handler } = await fixture(() => t);
  for (let i = 0; i < RATE_LIMIT_PER_MINUTE; i++) await handler(post("ping"));
  assert((await handler(post("ping"))).status === 429);
  t += 60_001;
  assert((await handler(post("ping"))).status === 200);
});

Deno.test("eşzamanlı patlama: 50 paralel istekte tam sınır kadarı geçer", async () => {
  const { handler } = await fixture();
  const res = await Promise.all(
    Array.from({ length: 50 }, () => handler(post("tools/list"))),
  );
  const ok = res.filter((r) => r.status === 200).length;
  const limited = res.filter((r) => r.status === 429).length;
  assert(ok === RATE_LIMIT_PER_MINUTE, `ok=${ok}`);
  assert(limited === 50 - RATE_LIMIT_PER_MINUTE, `429=${limited}`);
});

Deno.test("veritabanı sayacı da sınırı uygular (başka örnekte yapılan çağrılar)", async () => {
  const deps: Dependencies = {
    resolve: async () => ({
      keySha256: await sha(key),
      categories: [],
      nonce: "",
      ciphertext: "",
      recentCalls: RATE_LIMIT_PER_MINUTE,
    }),
    recheck: () => Promise.resolve([]),
    log: () => Promise.resolve(),
  };
  const res = await createMcpHandler(deps)(post("initialize"));
  assert(res.status === 429);
});

Deno.test("gövde null/sayı/dize/dizi: 500 değil, -32600", async () => {
  const { handler } = await fixture();
  for (const body of ["null", "5", '"x"', "[]", "true"]) {
    const res = await handler(
      new Request("https://x/functions/v1/mcp", {
        method: "POST",
        headers: { authorization: bearer },
        body,
      }),
    );
    const j = await res.json();
    assert(res.status === 200, `${body}: ${res.status}`);
    assert(j.error?.code === -32600, `${body}: ${JSON.stringify(j)}`);
  }
});

Deno.test("log RPC düşse de yanıt korunur (tools/call ve diğer yöntemler)", async () => {
  const deps: Dependencies = {
    resolve: async () => ({
      keySha256: await sha(key),
      categories: ["health"],
      nonce: "AAAA",
      ciphertext: "AAAA",
      recentCalls: 0,
    }),
    recheck: () => Promise.resolve(["health"]),
    log: () => Promise.reject(new Error("timeout")),
  };
  const handler = createMcpHandler(deps);
  const call = await handler(
    new Request("https://x", {
      method: "POST",
      headers: { authorization: bearer },
      body: JSON.stringify({
        jsonrpc: "2.0",
        id: 7,
        method: "tools/call",
        params: { name: "list_categories" },
      }),
    }),
  );
  assert(call.status === 200, `tools/call ${call.status}`);
  assert((await call.json()).error?.code === -32603);
  assert((await handler(post("ping"))).status === 200);
});

Deno.test("429 günlüğü pencere başına bir kez yazılır", async () => {
  const { handler, state } = await fixture(() => 9_000);
  for (let i = 0; i < RATE_LIMIT_PER_MINUTE + 10; i++) {
    await handler(post("ping"));
  }
  const limited = state.logs.filter((l) => l[4] === "rate_limited").length;
  assert(limited === 1, `rate_limited rows=${limited}`);
});
