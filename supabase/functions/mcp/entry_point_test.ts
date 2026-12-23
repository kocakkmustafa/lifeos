// L2-110: the entry point itself, started the way the platform starts it: closed
// (503) while a value is missing, and with all of them it goes on to its own
// checks.
import {
  completeEnv,
  expectAnswers,
  expectCounted,
} from "../_shared/entry_point_check.ts";
import { LEGACY_KEY_NAME } from "../_shared/service_key.ts";

Deno.test("mcp: closed without its environment", () =>
  expectAnswers({}, () => import("./index.ts?empty"), {
    main: { path: "/mcp", status: 503 },
  }));

Deno.test("mcp: a complete environment opens it to its own checks", () =>
  expectAnswers(
    completeEnv("mcp"),
    () => import("./index.ts?complete"),
    { main: { path: "/mcp", status: 401 } },
    true,
  ));

Deno.test("mcp: a blank service key keeps it closed", () =>
  expectAnswers(
    { ...completeEnv("mcp"), [LEGACY_KEY_NAME]: "  " },
    () => import("./index.ts?blank"),
    {
      main: { path: "/mcp", status: 503 },
    },
  ));

Deno.test("mcp: a caller it turns away is counted", () =>
  expectCounted("mcp", () => import("./index.ts?counted"), {
    main: { path: "/mcp", status: 401 },
  }));

// L2-223: the stop switch answers before the caller is looked at.
Deno.test("mcp: stopped by the switch, before the caller is looked at", () =>
  expectAnswers(
    completeEnv("mcp"),
    () => import("./index.ts?stopped"),
    { main: { path: "/mcp", status: 503, error: "service_paused" } },
    false,
  ));

Deno.test("mcp: a switch that cannot be read counts as stopped", () =>
  expectAnswers(
    completeEnv("mcp"),
    () => import("./index.ts?unreadable"),
    { main: { path: "/mcp", status: 503, error: "service_paused" } },
    "unreadable",
  ));
