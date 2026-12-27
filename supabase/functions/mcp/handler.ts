// K6-A salt-okunur MCP uç noktası (tasarım §11). Düz metin diske, loga ya
// da veritabanına yazılmaz; zarf yalnız istek anında bellekte açılır.
// Protokol: MCP Streamable HTTP, tek JSON yanıt (SSE yok), JSON-RPC 2.0.
import { resourceMetadataUrl } from "./discovery.ts";

export type Resolved = {
  keySha256: string;
  categories: string[];
  nonce: string;
  ciphertext: string;
  recentCalls: number;
};

export type Dependencies = {
  /** L2-167: the target this function answers for; named in every refusal so a
   * client finds the discovery data (RFC 9728). */
  resource?: string;
  resolve(tokenId: string): Promise<Resolved | null>;
  /** L2-169: asked again right before an answer leaves; the areas the access
   * has at that moment, null once it is closed (revoked, time over, consent
   * withdrawn, client disabled). A failure refuses the answer. */
  recheck(tokenId: string): Promise<string[] | null>;
  log(
    tokenId: string,
    tool: string,
    category: string | null,
    itemCount: number,
    outcome: "ok" | "denied" | "rate_limited" | "error",
  ): Promise<void>;
};

export const RATE_LIMIT_PER_MINUTE = 30;
export const PROTOCOL_VERSION = "2025-06-18";
const MAX_BODY_BYTES = 16 * 1024;

type Snapshot = {
  version: number;
  from: string;
  to: string;
  metrics: Record<
    string,
    {
      category: string;
      label: string;
      /** L2-175: "person" when every value was given by the person. */
      origin?: string;
      days: Record<string, number>;
    }
  >;
  insights: { a: string; b: string; r: number; n: number; lagDays: number }[];
};

const TOOLS = [
  {
    name: "list_categories",
    description:
      "Categories this connection may read, with the metrics recorded in each (last 90 days).",
    inputSchema: {
      type: "object",
      properties: {},
      additionalProperties: false,
    },
  },
  {
    name: "get_daily_metrics",
    description:
      "Daily values the user confirmed, for one category (optionally one metric and a YYYY-MM-DD range).",
    inputSchema: {
      type: "object",
      properties: {
        category: { type: "string" },
        metric: { type: "string" },
        from: { type: "string", pattern: "^\\d{4}-\\d{2}-\\d{2}$" },
        to: { type: "string", pattern: "^\\d{4}-\\d{2}-\\d{2}$" },
      },
      required: ["category"],
      additionalProperties: false,
    },
  },
  {
    name: "get_insights",
    description:
      "Correlations between the user's metrics (r, n, lag in days). A pattern is not a cause.",
    inputSchema: {
      type: "object",
      properties: { category: { type: "string" } },
      additionalProperties: false,
    },
  },
] as const;

// The caller chooses the tool name, so only a name of ours goes into the log.
const loggedTool = (name: string) =>
  TOOLS.some((t) => t.name === name) ? name : "(unknown)";

const enc = new TextEncoder();

export function parseToken(
  header: string | null,
): { tokenId: string; key: Uint8Array<ArrayBuffer> } | null {
  const m = /^Bearer lmcp_([0-9a-f]{32})\.([A-Za-z0-9_-]{43})$/.exec(
    header ?? "",
  );
  if (!m) return null;
  try {
    const b64 = m[2].replace(/-/g, "+").replace(/_/g, "/") + "=";
    const key = Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
    return key.length === 32 ? { tokenId: m[1], key } : null;
  } catch {
    return null;
  }
}

async function sha256Hex(bytes: Uint8Array<ArrayBuffer>): Promise<string> {
  const d = new Uint8Array(await crypto.subtle.digest("SHA-256", bytes));
  return Array.from(d, (b) => b.toString(16).padStart(2, "0")).join("");
}

function sameHex(a: string, b: string): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

const b64bytes = (s: string) =>
  Uint8Array.from(atob(s), (c) => c.charCodeAt(0));

export async function openSnapshot(
  r: Resolved,
  key: Uint8Array<ArrayBuffer>,
  tokenId: string,
): Promise<Snapshot> {
  const k = await crypto.subtle.importKey("raw", key, "AES-GCM", false, [
    "decrypt",
  ]);
  const clear = await crypto.subtle.decrypt(
    {
      name: "AES-GCM",
      iv: b64bytes(r.nonce),
      additionalData: enc.encode(`lifeos-mcp|v1|${tokenId}`),
      tagLength: 128,
    },
    k,
    b64bytes(r.ciphertext),
  );
  return JSON.parse(new TextDecoder().decode(clear));
}

export const json = (
  body: unknown,
  status = 200,
  more: Record<string, string> = {},
) =>
  new Response(JSON.stringify(body), {
    status,
    headers: {
      "Content-Type": "application/json",
      "Cache-Control": "no-store",
      ...more,
    },
  });

// L2-166: every refused token gets this one answer, whatever was wrong with it.
// L2-167: the same for all, with the address of the discovery data.
const challenge = (resource?: string) =>
  resource === undefined
    ? "Bearer"
    : `Bearer resource_metadata="${resourceMetadataUrl(resource)}"`;

const rpcError = (id: unknown, code: number, message: string, status = 200) =>
  json({ jsonrpc: "2.0", id: id ?? null, error: { code, message } }, status);

// L2-175: kinds that never leave, whatever a copy says: the cycle phase, and
// what only a health platform can measure. The same lists as the app's
// (kMcpNeverShared, kMcpPlatformOnlyKinds in mcp_access.dart).
export const NEVER_SHARED: ReadonlySet<string> = new Set([
  "cycle_phase",
  "steps",
  "heart_rate",
  "resting_heart_rate",
  "hrv",
  "blood_oxygen",
  "active_energy",
]);

// L2-175: areas that are closed for outside apps whatever an access says, and
// the one area each kind belongs to (the app's kMcpKindArea without the closed
// area). A kind that is not here, or that a copy files under another area, is
// not given out.
export const CLOSED_AREAS: ReadonlySet<string> = new Set(["health"]);
export const KIND_AREA: ReadonlyMap<string, string> = new Map([
  ["spending", "finance"],
  ["reading", "education"],
  ["screen_time", "life"],
]);

function inScope(snap: Snapshot, categories: string[]) {
  return Object.entries(snap.metrics).filter(([kind, m]) =>
    categories.includes(m.category) && m.origin === "person" &&
    KIND_AREA.get(kind) === m.category && !CLOSED_AREAS.has(m.category) &&
    !NEVER_SHARED.has(kind)
  );
}

function runTool(
  name: string,
  args: Record<string, unknown>,
  snap: Snapshot,
  categories: string[],
): { result: unknown; category: string | null; count: number } | null {
  const scoped = inScope(snap, categories);
  if (name === "list_categories") {
    const out = categories.map((c) => ({
      category: c,
      metrics: scoped.filter(([, m]) => m.category === c).map(([k, m]) => ({
        metric: k,
        label: m.label,
      })),
    }));
    return {
      result: { from: snap.from, to: snap.to, categories: out },
      category: null,
      count: out.length,
    };
  }
  if (name === "get_daily_metrics") {
    const category = args.category;
    if (typeof category !== "string" || !categories.includes(category)) {
      return null;
    }
    const from = typeof args.from === "string" ? args.from : snap.from;
    const to = typeof args.to === "string" ? args.to : snap.to;
    const rows = scoped
      .filter(([k, m]) =>
        m.category === category && (args.metric == null || args.metric === k)
      )
      .flatMap(([k, m]) =>
        Object.entries(m.days)
          .filter(([d]) => d >= from && d <= to)
          .map(([date, value]) => ({ metric: k, label: m.label, date, value }))
      );
    return { result: { rows }, category, count: rows.length };
  }
  if (name === "get_insights") {
    const category = typeof args.category === "string" ? args.category : null;
    if (category !== null && !categories.includes(category)) return null;
    const allowed = new Map(scoped.map(([k, m]) => [k, m.category]));
    const rows = snap.insights.filter((i) =>
      allowed.has(i.a) && allowed.has(i.b) &&
      (category === null || allowed.get(i.a) === category ||
        allowed.get(i.b) === category)
    );
    return {
      result: { insights: rows, note: "A pattern is not a cause." },
      category,
      count: rows.length,
    };
  }
  return null;
}

// LIFE-192: the body cap is enforced while reading, never after buffering it all.
// Returns null as soon as more than `max` bytes have arrived (the rest is not
// read), so a chunked body or a dishonest Content-Length cannot grow memory.
export async function readLimitedBody(
  req: Request,
  max: number,
): Promise<string | null> {
  const reader = req.body?.getReader();
  if (!reader) return "";
  const chunks: Uint8Array[] = [];
  let bytes = 0;
  try {
    while (true) {
      const part = await reader.read();
      if (part.done) break;
      bytes += part.value.byteLength;
      if (bytes > max) return null;
      chunks.push(part.value);
    }
  } finally {
    await reader.cancel();
  }
  const all = new Uint8Array(bytes);
  let at = 0;
  for (const c of chunks) {
    all.set(c, at);
    at += c.length;
  }
  return new TextDecoder().decode(all);
}

const WINDOW_MS = 60_000;

export function createMcpHandler(
  deps: Dependencies,
  now: () => number = Date.now,
) {
  // YENI-8: per-token in-process window. The database counter (recentCalls)
  // only moves after a log write, so parallel requests that resolved together
  // would all see the same value; this window is reserved synchronously.
  const windows = new Map<string, number[]>();
  const reserve = (tokenId: string, dbCount: number): boolean => {
    const t = now();
    const live = (windows.get(tokenId) ?? []).filter((x) => t - x < WINDOW_MS);
    if (Math.max(dbCount, live.length) >= RATE_LIMIT_PER_MINUTE) {
      windows.set(tokenId, live);
      return false;
    }
    live.push(t);
    windows.set(tokenId, live);
    if (windows.size > 1000) {
      for (const [k, v] of windows) {
        if (v.every((x) => t - x >= WINDOW_MS)) windows.delete(k);
      }
    }
    return true;
  };
  const limitLogged = new Map<string, number>();
  // For lines about calls that give no data: a failing log RPC (timeout
  // included) never drops the request.
  const safeLog = async (...a: Parameters<Dependencies["log"]>) => {
    try {
      await deps.log(...a);
    } catch {
      console.error("mcp: log write failed");
    }
  };
  return async (req: Request): Promise<Response> => {
    if (req.method !== "POST") return new Response(null, { status: 405 });
    const unauthorized = () =>
      json({ error: "unauthorized" }, 401, {
        "WWW-Authenticate": challenge(deps.resource),
      });
    const token = parseToken(req.headers.get("authorization"));
    if (!token) return unauthorized();

    // A declared length over the cap is refused before any lookup and without
    // reading the body. The streaming read below covers the other cases.
    const declared = req.headers.get("content-length");
    if (declared !== null && /^\d+$/.test(declared)) {
      if (Number(declared) > MAX_BODY_BYTES) {
        await req.body?.cancel();
        return rpcError(null, -32600, "request too large", 413);
      }
    }

    let resolved: Resolved | null;
    try {
      resolved = await deps.resolve(token.tokenId);
    } catch {
      return json({ error: "unavailable" }, 503);
    }
    if (
      !resolved || !sameHex(await sha256Hex(token.key), resolved.keySha256)
    ) {
      return unauthorized();
    }

    // Rate limit applies to every method, before the body is read.
    if (!reserve(token.tokenId, resolved.recentCalls)) {
      await req.body?.cancel();
      // One rate_limited row per token per window: a flood must not turn into
      // a flood of database writes.
      const t = now();
      if (t - (limitLogged.get(token.tokenId) ?? -Infinity) >= WINDOW_MS) {
        limitLogged.set(token.tokenId, t);
        await safeLog(token.tokenId, "(any)", null, 0, "rate_limited");
      }
      return rpcError(null, -32000, "rate limited", 429);
    }

    const raw = await readLimitedBody(req, MAX_BODY_BYTES);
    if (raw === null) return rpcError(null, -32600, "request too large", 413);
    let parsed: unknown;
    try {
      parsed = JSON.parse(raw);
    } catch {
      return rpcError(null, -32700, "parse error");
    }
    if (
      parsed === null || typeof parsed !== "object" || Array.isArray(parsed)
    ) {
      return rpcError(null, -32600, "invalid request");
    }
    const msg = parsed as {
      id?: unknown;
      method?: string;
      params?: Record<string, unknown>;
    };
    const id = msg.id;
    // Non-tool methods are logged too so the database counter sees them.
    if (
      typeof msg.method === "string" &&
      ["initialize", "notifications/initialized", "ping", "tools/list"]
        .includes(msg.method)
    ) {
      await safeLog(token.tokenId, msg.method, null, 0, "ok");
    }
    switch (msg.method) {
      case "initialize":
        return json({
          jsonrpc: "2.0",
          id,
          result: {
            protocolVersion: PROTOCOL_VERSION,
            capabilities: { tools: {} },
            serverInfo: { name: "lifeos-mcp", version: "1" },
            instructions:
              "Read-only access to the user's own LifeOS records. Do not give medical or financial advice.",
          },
        });
      case "notifications/initialized":
        return new Response(null, { status: 202 });
      case "ping":
        return json({ jsonrpc: "2.0", id, result: {} });
      case "tools/list":
        return json({ jsonrpc: "2.0", id, result: { tools: TOOLS } });
      case "tools/call": {
        const asked = msg.params?.name;
        const name = typeof asked === "string" ? asked : "";
        const args = (msg.params?.arguments ?? {}) as Record<string, unknown>;
        let snap: Snapshot;
        try {
          snap = await openSnapshot(resolved, token.key, token.tokenId);
        } catch {
          await safeLog(token.tokenId, loggedTool(name), null, 0, "error");
          return rpcError(id, -32603, "snapshot unavailable");
        }
        // L2-169: the access may have been taken back or narrowed while this
        // call was on its way. Asked once more here, the answer is built only
        // from the areas it still has; a closed access gets the same refusal
        // as an unknown token, and nothing of the copy leaves.
        let still: string[] | null;
        try {
          still = await deps.recheck(token.tokenId);
        } catch {
          await safeLog(token.tokenId, loggedTool(name), null, 0, "error");
          return json({ error: "unavailable" }, 503);
        }
        if (still === null) {
          await safeLog(token.tokenId, loggedTool(name), null, 0, "denied");
          return unauthorized();
        }
        const scope = resolved.categories.filter((c) =>
          still.includes(c) && !CLOSED_AREAS.has(c)
        );
        const out = runTool(name, args, snap, scope);
        if (!out) {
          await safeLog(token.tokenId, loggedTool(name), null, 0, "denied");
          return json(
            {
              jsonrpc: "2.0",
              id: id ?? null,
              error: {
                code: -32602,
                message: "unknown tool or category out of scope",
              },
            },
            403,
            { "WWW-Authenticate": 'Bearer error="insufficient_scope"' },
          );
        }
        // L2-175: no data leaves without its line in the person's access log:
        // written first, and when it cannot be written there is no answer.
        // The access may have ended while it was written, so it is asked a
        // last time; nothing waits between that and the answer.
        let last: string[] | null;
        try {
          await deps.log(token.tokenId, name, out.category, out.count, "ok");
          last = await deps.recheck(token.tokenId);
        } catch {
          console.error("mcp: no answer without a log line and a last check");
          return json({ error: "unavailable" }, 503);
        }
        if (last === null) {
          await safeLog(token.tokenId, name, null, 0, "denied");
          return unauthorized();
        }
        if (scope.some((c) => !last.includes(c))) {
          // Narrowed in between: the caller asks again and gets what is left.
          await safeLog(token.tokenId, name, null, 0, "error");
          return json({ error: "unavailable" }, 503);
        }
        return json({
          jsonrpc: "2.0",
          id,
          result: {
            content: [{ type: "text", text: JSON.stringify(out.result) }],
            structuredContent: out.result,
          },
        });
      }
      default:
        return rpcError(id, -32601, "method not found");
    }
  };
}
