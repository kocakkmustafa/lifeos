// L2-110: the entry point itself, started the way the platform starts it: closed
// (503) while a value is missing, and with all of them it goes on to its own
// checks.
import {
  completeEnv,
  expectAnswers,
  expectCounted,
} from "../_shared/entry_point_check.ts";

Deno.test("google-rtdn: both routes closed without their environment", () =>
  expectAnswers({}, () => import("./index.ts?empty"), {
    webhook: { path: "/google-rtdn", status: 503 },
    verify: { path: "/google-rtdn/verify", status: 503 },
  }));

Deno.test("google-rtdn: the values of one route do not open the other", () =>
  expectAnswers(
    completeEnv("google-rtdn", "verify"),
    () => import("./index.ts?half"),
    {
      webhook: { path: "/google-rtdn", status: 503 },
      verify: { path: "/google-rtdn/verify", status: 401 },
    },
  ));

Deno.test("google-rtdn: a complete environment opens both to their own checks", () =>
  expectAnswers(
    completeEnv("google-rtdn"),
    () => import("./index.ts?complete"),
    {
      webhook: { path: "/google-rtdn", status: 401 },
      verify: { path: "/google-rtdn/verify", status: 401 },
    },
  ));

Deno.test("google-rtdn: a caller it turns away is counted", () =>
  expectCounted("google-rtdn", () => import("./index.ts?counted"), {
    verify: { path: "/google-rtdn/verify", status: 401 },
  }));
