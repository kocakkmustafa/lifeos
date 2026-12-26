// LIFE-192: the 16 KiB body cap is enforced without reading the body past the
// cap, before and independent of buffering it. Declared length, chunked and a
// dishonest Content-Length are all covered.
import { createMcpHandler, Dependencies, Resolved } from "./handler.ts";

function assert(c: unknown, m = "assertion failed"): asserts c {
  if (!c) throw new Error(m);
}

const MAX = 16 * 1024;
const tokenId = "0123456789abcdef0123456789abcdef";
const key = new Uint8Array(32).map((_, i) => (i * 7 + 3) % 256);
const keyB64Url = btoa(String.fromCharCode(...key)).replace(/\+/g, "-")
  .replace(/\//g, "_").replace(/=+$/, "");
const bearer = `Bearer lmcp_${tokenId}.${keyB64Url}`;

async function keySha() {
  const d = new Uint8Array(await crypto.subtle.digest("SHA-256", key));
  return Array.from(d, (b) => b.toString(16).padStart(2, "0")).join("");
}

async function fixture() {
  const state = { resolves: 0 };
  const row: Resolved = {
    keySha256: await keySha(),
    categories: ["health"],
    nonce: "",
    ciphertext: "",
    recentCalls: 0,
  };
  const deps: Dependencies = {
    resolve: (id) => {
      state.resolves++;
      return Promise.resolve(id === tokenId ? row : null);
    },
    recheck: (id) => Promise.resolve(id === tokenId ? row.categories : null),
    log: () => Promise.resolve(),
  };
  return { handler: createMcpHandler(deps), state };
}

// Valid JSON-RPC ping padded to exactly `bytes` bytes (ASCII, so chars = bytes).
function pingOfSize(bytes: number): string {
  const head = `{"jsonrpc":"2.0","id":1,"method":"ping","pad":"`;
  const tail = `"}`;
  return head + "x".repeat(bytes - head.length - tail.length) + tail;
}

function post(body: BodyInit | null, headers: Record<string, string> = {}) {
  return new Request("https://x/functions/v1/mcp", {
    method: "POST",
    headers: { authorization: bearer, ...headers },
    body,
  });
}

// A request body that records how many chunks were pulled from it.
function countingStream(chunkBytes: number, chunks: number) {
  const state = { pulled: 0 };
  const stream = new ReadableStream<Uint8Array>({
    pull(controller) {
      if (state.pulled >= chunks) return controller.close();
      state.pulled++;
      controller.enqueue(new Uint8Array(chunkBytes).fill(0x20));
    },
  }, { highWaterMark: 0 });
  return { state, stream };
}

Deno.test("exactly the cap is accepted, one byte more is 413", async () => {
  const { handler } = await fixture();
  const ok = await handler(post(pingOfSize(MAX)));
  assert(ok.status === 200, `at the cap: ${ok.status}`);
  const big = await handler(post(pingOfSize(MAX + 1)));
  assert(big.status === 413, `cap+1: ${big.status}`);
  assert((await big.json()).error.message === "request too large");
});

Deno.test("declared Content-Length over the cap: 413 before lookup, body never read", async () => {
  const { handler, state } = await fixture();
  const body = countingStream(1024, 100);
  const res = await handler(
    new Request("https://x/functions/v1/mcp", {
      method: "POST",
      headers: { authorization: bearer, "content-length": String(MAX + 1) },
      body: body.stream,
      // @ts-ignore: required by fetch for a streamed request body
      duplex: "half",
    }),
  );
  assert(res.status === 413, `status ${res.status}`);
  assert(body.state.pulled === 0, `body was read: ${body.state.pulled} chunks`);
  assert(state.resolves === 0, "no database lookup for an oversized request");
});

Deno.test("chunked body over the cap: 413 and the read stops near the cap", async () => {
  const { handler } = await fixture();
  const body = countingStream(1024, 100); // 100 KiB offered, no Content-Length
  const res = await handler(
    new Request("https://x/functions/v1/mcp", {
      method: "POST",
      headers: { authorization: bearer },
      body: body.stream,
      // @ts-ignore: required by fetch for a streamed request body
      duplex: "half",
    }),
  );
  assert(res.status === 413, `status ${res.status}`);
  // 16 KiB fits; the 17th chunk crosses the cap. Anything near 100 means the
  // handler buffered the whole body first.
  assert(body.state.pulled <= 20, `read ${body.state.pulled} of 100 chunks`);
});

Deno.test("dishonest small Content-Length cannot smuggle a large body", async () => {
  const { handler } = await fixture();
  const body = countingStream(1024, 100);
  const res = await handler(
    new Request("https://x/functions/v1/mcp", {
      method: "POST",
      headers: { authorization: bearer, "content-length": "10" },
      body: body.stream,
      // @ts-ignore: required by fetch for a streamed request body
      duplex: "half",
    }),
  );
  assert(res.status === 413, `status ${res.status}`);
  assert(body.state.pulled <= 20, `read ${body.state.pulled} of 100 chunks`);
});

Deno.test("a declared length exactly at the cap is accepted", async () => {
  const { handler } = await fixture();
  const res = await handler(
    post(pingOfSize(MAX), { "content-length": String(MAX) }),
  );
  assert(res.status === 200, `status ${res.status}`);
});

Deno.test("a well-formed but unknown token with an oversized declared length is 413, no lookup", async () => {
  const { handler, state } = await fixture();
  const res = await handler(
    post("{}", {
      authorization: `Bearer lmcp_${"f".repeat(32)}.${keyB64Url}`,
      "content-length": String(MAX + 1),
    }),
  );
  assert(res.status === 413, `status ${res.status}`);
  assert(state.resolves === 0, "size is checked before any lookup");
});

Deno.test("an unreadable Content-Length is ignored; the stream cap still applies", async () => {
  const { handler } = await fixture();
  const res = await handler(
    post(pingOfSize(MAX + 1), { "content-length": "not-a-number" }),
  );
  assert(res.status === 413, `status ${res.status}`);
});

Deno.test("a malformed token is still 401, whatever the declared length", async () => {
  const { handler, state } = await fixture();
  const res = await handler(
    new Request("https://x/functions/v1/mcp", {
      method: "POST",
      headers: {
        authorization: "Bearer not-a-token",
        "content-length": String(MAX + 1),
      },
      body: "{}",
    }),
  );
  assert(res.status === 401, `status ${res.status}`);
  assert(state.resolves === 0);
});
