// L2-223: the stop switch in front of a function. Open only on a plain `true`;
// every other answer, an error or a hang is "stopped", and a stopped request
// never reaches the handler.
//   deno test supabase/functions/_shared/service_stop_test.ts
import {
  ASK_TIMEOUT_MS,
  openFromResponse,
  PAUSED_RETRY_AFTER_SECONDS,
  pausedResponse,
  stoppable,
  type StopPart,
} from "./service_stop.ts";
import { serviceOpen as aiServiceOpen } from "../ai-gateway/transport.ts";
import { serviceOpen as mcpServiceOpen } from "../mcp/transport.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

function counting() {
  const seen: Request[] = [];
  const handler = (req: Request) => {
    seen.push(req);
    return new Response("handled", { status: 200 });
  };
  return { seen, handler };
}

const post = () =>
  new Request("https://local.invalid/x", { method: "POST", body: "{}" });

async function expectPaused(res: Response) {
  assert(res.status === 503, `status ${res.status}`);
  assert(
    res.headers.get("retry-after") === String(PAUSED_RETRY_AFTER_SECONDS),
    "retry-after",
  );
  assert(res.headers.get("cache-control") === "no-store", "cache-control");
  const body = await res.json();
  assert(body.error === "service_paused", JSON.stringify(body));
  assert(Object.keys(body).length === 1, "nothing else in the body");
}

Deno.test("open: the handler answers, the part asked is the one named", async () => {
  const { seen, handler } = counting();
  const asked: StopPart[] = [];
  const res = await stoppable("ai", handler, (p) => {
    asked.push(p);
    return Promise.resolve(true);
  })(post());
  assert(res.status === 200 && seen.length === 1);
  assert(asked.join() === "ai");
});

for (
  const [name, answer] of [
    ["false", () => Promise.resolve(false)],
    ["an error", () => Promise.reject(new Error("down"))],
    ["a non-boolean", () => Promise.resolve("true" as unknown as boolean)],
  ] as const
) {
  Deno.test(`${name} is stopped and the handler is never called`, async () => {
    const { seen, handler } = counting();
    await expectPaused(await stoppable("external", handler, answer)(post()));
    assert(seen.length === 0, "handler reached");
  });
}

Deno.test("asked again for every request: a turn counts at once", async () => {
  const { seen, handler } = counting();
  let open = true;
  const wrapped = stoppable("ai", handler, () => Promise.resolve(open));
  assert((await wrapped(post())).status === 200);
  open = false;
  await expectPaused(await wrapped(post()));
  open = true;
  assert((await wrapped(post())).status === 200);
  assert(seen.length === 2);
});

Deno.test("a request named in passes is not asked about", async () => {
  const { seen, handler } = counting();
  let asked = 0;
  const wrapped = stoppable(
    "ai",
    handler,
    () => {
      asked++;
      return Promise.resolve(false);
    },
    (req) => req.method === "DELETE",
  );
  const del = new Request("https://local.invalid/x", { method: "DELETE" });
  assert((await wrapped(del)).status === 200);
  await expectPaused(await wrapped(post()));
  assert(seen.length === 1 && asked === 1);
});

Deno.test("the answer of the database: only a JSON true opens", async () => {
  assert(await openFromResponse(Response.json(true)));
  assert(!await openFromResponse(Response.json(false)));
  assert(!await openFromResponse(Response.json(null)));
  assert(!await openFromResponse(Response.json("true")));
  assert(!await openFromResponse(new Response("not json")));
  assert(!await openFromResponse(new Response("true", { status: 500 })));
  assert(!await openFromResponse(new Response(null, { status: 204 })));
});

for (
  const [fn, port] of [
    ["ai-gateway", aiServiceOpen],
    ["mcp", mcpServiceOpen],
  ] as const
) {
  Deno.test(`${fn}: asks service_open with its part and the service key, with a time limit`, async () => {
    const calls: { url: string; init?: RequestInit }[] = [];
    const fetcher = ((input: URL | string, init?: RequestInit) => {
      calls.push({ url: String(input), init });
      return Promise.resolve(Response.json(true));
    }) as typeof fetch;
    const ask = port("https://project.invalid", "sb_secret_synthetic", fetcher);
    assert(await ask("external") === true);
    assert(calls.length === 1);
    assert(
      calls[0].url === "https://project.invalid/rest/v1/rpc/service_open",
      calls[0].url,
    );
    assert(calls[0].init?.body === '{"p_scope":"external"}');
    assert(calls[0].init?.signal instanceof AbortSignal, "time limit");
    const headers = new Headers(calls[0].init?.headers);
    assert(headers.get("apikey") === "sb_secret_synthetic");
  });

  Deno.test(`${fn}: a database that hangs counts as stopped within the limit`, async () => {
    const fetcher = ((_: URL | string, init?: RequestInit) =>
      new Promise<Response>((_, reject) => {
        init?.signal?.addEventListener("abort", () =>
          reject(new Error("aborted")));
      })) as typeof fetch;
    const { seen, handler } = counting();
    const started = Date.now();
    await expectPaused(
      await stoppable(
        "ai",
        handler,
        port("https://project.invalid", "sb_secret_synthetic", fetcher),
      )(post()),
    );
    assert(seen.length === 0);
    assert(Date.now() - started < ASK_TIMEOUT_MS + 1500, "took too long");
  });
}

Deno.test("the stopped answer is the same every time", async () => {
  await expectPaused(pausedResponse());
});
