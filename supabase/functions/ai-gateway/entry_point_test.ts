// L2-110: the entry point itself, started the way the platform starts it: closed
// (503) while a value is missing, and with all of them it goes on to its own
// checks.
import { completeEnv, expectAnswers } from "../_shared/entry_point_check.ts";
import { LEGACY_KEY_NAME } from "../_shared/service_key.ts";

Deno.test("ai-gateway: closed without its environment", () =>
  expectAnswers({}, () => import("./index.ts?empty"), {
    main: { path: "/ai-gateway", status: 503 },
  }));

Deno.test("ai-gateway: a complete environment opens it to its own checks", () =>
  expectAnswers(
    completeEnv("ai-gateway"),
    () => import("./index.ts?complete"),
    {
      main: { path: "/ai-gateway", status: 401 },
    },
  ));

Deno.test("ai-gateway: a blank service key keeps it closed", () =>
  expectAnswers(
    { ...completeEnv("ai-gateway"), [LEGACY_KEY_NAME]: "  " },
    () => import("./index.ts?blank"),
    {
      main: { path: "/ai-gateway", status: 503 },
    },
  ));
