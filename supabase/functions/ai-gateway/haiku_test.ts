import { createHaikuProvider, HAIKU_MODEL } from "./haiku.ts";
import type { Provider } from "./handler.ts";
function assert(x: unknown): asserts x {
  if (!x) throw new Error("assertion");
}
const input = {
  task: "ask" as const,
  text: "Synthetic question",
  model: HAIKU_MODEL,
  maxOutputTokens: 50,
  thinking: "disabled" as const,
  signal: new AbortController().signal,
};
const output = {
  model: HAIKU_MODEL,
  stop_reason: "end_turn",
  content: [{ type: "text", text: "Synthetic answer" }],
  usage: { input_tokens: 100, output_tokens: 5 },
};
function fixture(response = output, count = 100, status = 200) {
  const calls: { url: string; body: Record<string, unknown> }[] = [];
  const fetcher: typeof fetch = async (url, init) => {
    assert(
      init?.redirect === "error" &&
        new Headers(init.headers).get("x-api-key") === "synthetic-secret",
    );
    calls.push({ url: String(url), body: JSON.parse(String(init.body)) });
    return Response.json(
      String(url).endsWith("/count_tokens")
        ? { input_tokens: count }
        : response,
      { status },
    );
  };
  const provider = createHaikuProvider({
    apiKey: "synthetic-secret",
    maxInputTokens: 200,
    verifiedInputBound: () => 200,
    fetcher,
  });
  return { provider, calls };
}
async function denies(p: Provider, i = input) {
  let denied = false;
  try {
    await p.complete(i);
  } catch {
    denied = true;
  }
  assert(denied);
}
Deno.test("Haiku selected model: count then exactly one generation, thinking disabled and output capped", async () => {
  const f = fixture();
  const out = await f.provider.complete(input);
  assert(
    f.calls.length === 2 && out.inputTokens === 100 &&
      out.result === "Synthetic answer",
  );
  const b = f.calls[1].body;
  assert(
    b.model === HAIKU_MODEL && b.max_tokens === 50 &&
      (b.thinking as { type: string }).type === "disabled",
  );
  assert((b.output_config as { effort: string }).effort === "low");
  assert(
    !("tools" in b) && !("temperature" in b) && !("cache_control" in b) &&
      !("metadata" in b),
  );
  assert(
    JSON.stringify(f.calls[0].body.messages) === JSON.stringify(b.messages),
  );
});
Deno.test("Haiku preflight oversized/errors and caller model/cap/abort stop without paid generation or retry", async () => {
  for (const f of [fixture(output, 201), fixture(output, 100, 429)]) {
    await denies(f.provider);
    assert(f.calls.length === 1);
  }
  const f = fixture();
  await denies(f.provider, { ...input, model: "unselected" });
  await denies(f.provider, { ...input, maxOutputTokens: 513 });
  const aborted = new AbortController();
  aborted.abort();
  await denies(f.provider, { ...input, signal: aborted.signal });
  assert(f.calls.length === 0);
});
Deno.test("Haiku unexpected model, thinking/tool content, truncation, cache and over-cap usage rejected", async () => {
  for (
    const patch of [
      { model: "other" },
      { stop_reason: "max_tokens" },
      { content: [{ type: "thinking", text: "hidden" }] },
      { usage: { input_tokens: 201, output_tokens: 5 } },
      { usage: { input_tokens: 100, output_tokens: 51 } },
      {
        usage: {
          input_tokens: 100,
          output_tokens: 5,
          cache_creation_input_tokens: 1,
        },
      },
    ]
  ) {
    const f = fixture({ ...output, ...patch } as typeof output);
    await denies(f.provider);
    assert(f.calls.length === 2);
  }
  const f = fixture({
    ...output,
    content: [{ type: "text", text: '{"metrics":[]}' }],
  });
  assert(
    JSON.stringify(
      (await f.provider.complete({ ...input, task: "metrics_extract" })).result,
    ) === '{"metrics":[]}',
  );
});
