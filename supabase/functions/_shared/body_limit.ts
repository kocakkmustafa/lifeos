// Request-body size cap shared by the Edge Functions (YENI-6).
//
// The cap is enforced on the STREAM, not only on Content-Length: a chunked
// request or a dishonest Content-Length cannot get past it. Reading stops as
// soon as the limit is crossed, so an oversize body is never buffered whole.

export class BodyTooLargeError extends Error {
  constructor() {
    super("body_too_large");
  }
}

/**
 * Reads the request body as UTF-8 text, throwing {@link BodyTooLargeError}
 * once more than `maxBytes` have arrived. A request without a body yields "".
 * Invalid UTF-8 throws a TypeError (callers treat it as a malformed body).
 */
export async function readLimitedText(
  req: Request,
  maxBytes: number,
): Promise<string> {
  const declared = Number(req.headers.get("content-length"));
  if (Number.isFinite(declared) && declared > maxBytes) {
    throw new BodyTooLargeError();
  }
  const reader = req.body?.getReader();
  if (!reader) return "";
  const chunks: Uint8Array[] = [];
  let bytes = 0;
  try {
    while (true) {
      const part = await reader.read();
      if (part.done) break;
      bytes += part.value.byteLength;
      if (bytes > maxBytes) throw new BodyTooLargeError();
      chunks.push(part.value);
    }
  } finally {
    await reader.cancel().catch(() => {});
  }
  const all = new Uint8Array(bytes);
  let at = 0;
  for (const c of chunks) {
    all.set(c, at);
    at += c.length;
  }
  return new TextDecoder("utf-8", { fatal: true }).decode(all);
}

/** 413 response body used by every function that applies the cap. */
export function tooLargeResponse(
  extraHeaders: Record<string, string> = {},
): Response {
  return new Response(JSON.stringify({ error: "payload_too_large" }), {
    status: 413,
    headers: { "content-type": "application/json", ...extraHeaders },
  });
}
