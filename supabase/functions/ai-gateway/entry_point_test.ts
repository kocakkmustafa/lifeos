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
    true,
  ));

Deno.test("ai-gateway: a blank service key keeps it closed", () =>
  expectAnswers(
    { ...completeEnv("ai-gateway"), [LEGACY_KEY_NAME]: "  " },
    () => import("./index.ts?blank"),
    {
      main: { path: "/ai-gateway", status: 503 },
    },
  ));

// L2-223: the stop switch answers before the caller is looked at.
Deno.test("ai-gateway: stopped by the switch, before the caller is looked at", () =>
  expectAnswers(
    completeEnv("ai-gateway"),
    () => import("./index.ts?stopped"),
    { main: { path: "/ai-gateway", status: 503, error: "service_paused" } },
    false,
  ));

Deno.test("ai-gateway: a switch that cannot be read counts as stopped", () =>
  expectAnswers(
    completeEnv("ai-gateway"),
    () => import("./index.ts?unreadable"),
    { main: { path: "/ai-gateway", status: 503, error: "service_paused" } },
    "unreadable",
  ));

// L2-223: giving and taking back consent pass a stopped switch; they reach no
// model. Without a session both end at the caller check (401), not at 503.
Deno.test("ai-gateway: consent routes pass the stopped switch", () =>
  expectAnswers(
    completeEnv("ai-gateway"),
    () => import("./index.ts?consent"),
    {
      give: { path: "/ai-gateway", status: 401, method: "PUT" },
      take: { path: "/ai-gateway", status: 401, method: "DELETE" },
      ask: {
        path: "/ai-gateway",
        status: 503,
        method: "GET",
        error: "service_paused",
      },
    },
    false,
  ));
