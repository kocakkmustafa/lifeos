import { acceptanceCases } from "./acceptance_cases.ts";
import { createHaikuProvider, HAIKU_BILLING, HAIKU_MODEL } from "./haiku.ts";
import { CONSENT_VERSION, createAiGateway } from "./handler.ts";
import type { Dependencies, Policy } from "./handler.ts";
function assert(x: unknown): asserts x {
  if (!x) throw new Error("synthetic acceptance failed");
}
for (const [i, c] of acceptanceCases.entries()) {
  Deno.test(`Turkish fixture protocol: ${c.name}`, async () => {
    const id = crypto.randomUUID(),
      version = crypto.randomUUID(),
      lease = crypto.randomUUID();
    const policy: Policy = {
      enabled: true,
      version,
      provider: "anthropic",
      model: HAIKU_MODEL,
      billing_version: HAIKU_BILLING,
      daily_requests: 20,
      requests_per_minute: 2,
      concurrent_requests: 1,
      global_concurrent_requests: 1,
      max_input_bytes: 4096,
      max_input_estimate_tokens: 8192,
      input_context_ceiling_tokens: 1048576,
      estimate_margin_percent: 25,
      estimate_padding_tokens: 256,
      long_input_nano_usd_per_token: 500,
      long_output_nano_usd_per_token: 2500,
      max_output_tokens: 512,
      max_output_bytes: 8192,
      input_nano_usd_per_token: 100,
      output_nano_usd_per_token: 500,
      total_budget_nano_usd: 1000000000,
    };
    let messages = 0, counts = 0, billed = -1;
    const provider = createHaikuProvider({
      apiKey: "synthetic-never-real",
      maxInputEstimateTokens: 8192,

      fetcher: async (url, init) => {
        const body = JSON.parse(String(init?.body));
        assert(
          body.model === HAIKU_MODEL && body.messages[0].content === c.text,
        );
        assert(
          body.thinking.type === "disabled" && !("tools" in body) &&
            !("images" in body),
        );
        if (String(url).endsWith("/count_tokens")) {
          counts++;
          return Response.json({ input_tokens: 20 });
        }
        messages++;
        assert(
          body.max_tokens === 512 && body.output_config.effort === "low" &&
            body.service_tier === "standard_only",
        );
        return Response.json({
          type: "message",
          role: "assistant",
          id: `msg_Synthetic${String(i).padStart(8, "0")}`,
          model: HAIKU_MODEL,
          stop_reason: "end_turn",
          content: [{
            type: "text",
            text: typeof c.expected === "string"
              ? c.expected
              : JSON.stringify(c.expected),
          }],
          usage: { input_tokens: 700 + i, output_tokens: 80 + i },
        }, {
          headers: {
            "request-id": `req_Synthetic${String(i).padStart(8, "0")}`,
          },
        });
      },
    });
    const deps: Dependencies = {
      authenticate: async () => ({
        userId: "10000000-0000-4000-8000-000000000001",
        sessionId: "20000000-0000-4000-8000-000000000001",
      }),
      policy: async () => policy,
      provider: () => provider,
      // Authorized test identity with a full recorded consent (LIFE-169); the
      // extraction tasks' floor (LIFE-194) is health + finance.
      consentStatus: async () => ({
        granted: true,
        scope: ["normal", "health", "finance"],
      }),
      grantConsent: async () => true,
      withdrawConsent: async () => {},
      reserve: async () => ({ outcome: "reserved", lease }),
      estimateReservation: async () => true,
      settle: async (_, r, l, cost, state) => {
        assert(r === id && l === lease && state === "succeeded");
        billed = cost;
        return true;
      },
    };
    const r = await createAiGateway(deps)(
      new Request("https://fixture.invalid", {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify({
          id,
          task: c.task,
          text: c.text,
          consentVersion: CONSENT_VERSION,
          policyVersion: version,
        }),
      }),
    );
    assert(r.status === 200 && counts === 1 && messages === 1);
    assert(
      JSON.stringify((await r.json()).result) === JSON.stringify(c.expected),
    );
    assert(billed === (700 + i) * 100 + (80 + i) * 500); // Actual usage, never count estimate=20.
  });
}
