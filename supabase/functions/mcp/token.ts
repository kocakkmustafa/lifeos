// L2-166: POST <function url>/token, the token endpoint of the code grant
// (OAuth 2.1, public client, PKCE with S256). The app makes the code and the key
// of the snapshot; the server keeps the digest of the code and the key sealed
// with it, so only this exchange can open the key, and nothing here is stored.
// No refresh token, no client secret, no other grant.
import { json, readLimitedBody } from "./handler.ts";

export type Redeemed = {
  tokenId: string;
  wrappedKey: string;
  categories: string[];
  expiresIn: number;
};

export type TokenDependencies = {
  resource: string;
  redeem(
    codeSha256: string,
    clientId: string,
    redirectUri: string,
    codeChallenge: string,
  ): Promise<Redeemed | null>;
};

const MAX_BODY_BYTES = 4 * 1024;
const enc = new TextEncoder();

export function isTokenPath(req: Request): boolean {
  return new URL(req.url).pathname.endsWith("/token");
}

const digest = async (text: string) =>
  new Uint8Array(await crypto.subtle.digest("SHA-256", enc.encode(text)));
const hex = (bytes: Uint8Array) =>
  Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("");
const base64Url = (bytes: Uint8Array) =>
  btoa(String.fromCharCode(...bytes)).replace(/\+/g, "-").replace(/\//g, "_")
    .replace(/=+$/, "");

/** AES-256-GCM: nonce (12) + key (32) + tag (16), sealed by the app with the code. */
async function openKey(
  code: string,
  tokenId: string,
  wrapped: string,
): Promise<Uint8Array> {
  const bytes = Uint8Array.from(atob(wrapped), (c) => c.charCodeAt(0));
  const seal = await crypto.subtle.importKey(
    "raw",
    await digest(`lifeos-mcp-code|v1|${code}`),
    "AES-GCM",
    false,
    ["decrypt"],
  );
  return new Uint8Array(
    await crypto.subtle.decrypt(
      {
        name: "AES-GCM",
        iv: bytes.slice(0, 12),
        additionalData: enc.encode(`lifeos-mcp-code|v1|${tokenId}`),
        tagLength: 128,
      },
      seal,
      bytes.slice(12),
    ),
  );
}

// L2-167: a limit for calls at /token, per instance and before the body is
// read: each caller address, and all callers together. Not per client id: one
// client id is shared by every person who uses that client. A code is 43
// random characters, so the limit is not what keeps it from being guessed; it
// keeps a flood away from the database. An address a caller sends itself can
// only spread its calls over more windows; the overall limit still holds.
export const TOKEN_CALLS_PER_ADDRESS_PER_MINUTE = 60;
export const TOKEN_CALLS_PER_MINUTE = 600;
const WINDOW_MS = 60_000;

export function createTokenHandler(
  deps: TokenDependencies,
  now: () => number = Date.now,
) {
  const refuse = (error: string, status = 400) => json({ error }, status);
  const windows = new Map<string, number[]>();
  // Reserved synchronously, so parallel calls cannot all pass one check.
  const take = (key: string, limit: number): boolean => {
    const t = now();
    const live = (windows.get(key) ?? []).filter((x) => t - x < WINDOW_MS);
    if (live.length >= limit) {
      windows.set(key, live);
      return false;
    }
    live.push(t);
    windows.set(key, live);
    if (windows.size > 1000) {
      for (const [k, v] of windows) {
        if (v.every((x) => t - x >= WINDOW_MS)) windows.delete(k);
      }
    }
    return true;
  };
  const slowDown = () =>
    json({ error: "temporarily_unavailable" }, 429, { "Retry-After": "60" });
  return async (req: Request): Promise<Response> => {
    if (req.method !== "POST") return new Response(null, { status: 405 });
    const address =
      (req.headers.get("x-forwarded-for") ?? "").split(",")[0].trim()
        .slice(0, 64) || "?";
    // The address first: a call over its own limit takes nothing from the
    // limit of all callers.
    if (
      !take(`a:${address}`, TOKEN_CALLS_PER_ADDRESS_PER_MINUTE) ||
      !take("*", TOKEN_CALLS_PER_MINUTE)
    ) {
      await req.body?.cancel();
      return slowDown();
    }
    const type = req.headers.get("content-type") ?? "";
    if (!/^application\/x-www-form-urlencoded\s*(;|$)/i.test(type)) {
      await req.body?.cancel();
      return refuse("invalid_request");
    }
    const raw = await readLimitedBody(req, MAX_BODY_BYTES);
    if (raw === null) return refuse("invalid_request", 413);
    const form = new URLSearchParams(raw);
    // A name sent twice is no answer to which one counts.
    const one = (name: string) => {
      const all = form.getAll(name);
      return all.length === 1 ? all[0] : "";
    };
    if (!one("grant_type")) return refuse("invalid_request");
    if (one("grant_type") !== "authorization_code") {
      return refuse("unsupported_grant_type");
    }
    const code = one("code");
    const verifier = one("code_verifier");
    const clientId = one("client_id");
    const redirectUri = one("redirect_uri");
    const resource = one("resource");
    if (
      !code || !clientId || !redirectUri || !resource ||
      !/^[A-Za-z0-9._~-]{43,128}$/.test(verifier)
    ) return refuse("invalid_request");
    if (resource !== deps.resource) return refuse("invalid_target");
    // Everything below is one answer: which part was wrong is not told.
    // What no row can hold is not sent to the database, which would log it.
    if (
      !/^[A-Za-z0-9_-]{43}$/.test(code) ||
      !/^[A-Za-z0-9._-]{3,64}$/.test(clientId) ||
      !/^[\x21-\x7e]{1,500}$/.test(redirectUri)
    ) return refuse("invalid_grant");
    let granted: Redeemed | null;
    try {
      granted = await deps.redeem(
        hex(await digest(code)),
        clientId,
        redirectUri,
        base64Url(await digest(verifier)),
      );
    } catch {
      return refuse("temporarily_unavailable", 503);
    }
    if (!granted) return refuse("invalid_grant");
    let key: Uint8Array;
    try {
      key = await openKey(code, granted.tokenId, granted.wrappedKey);
    } catch {
      return refuse("invalid_grant");
    }
    return json({
      access_token: `lmcp_${granted.tokenId}.${base64Url(key)}`,
      token_type: "Bearer",
      expires_in: granted.expiresIn,
      scope: granted.categories.map((c) => `read:${c}`).join(" "),
    });
  };
}
