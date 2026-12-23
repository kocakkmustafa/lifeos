// L2-110: the entry point itself, started the way the platform starts it: closed
// (503) while a value is missing, and with all of them it goes on to its own
// checks.
import {
  completeEnv,
  expectAnswers,
  expectCounted,
} from "../_shared/entry_point_check.ts";

Deno.test("apple-asn-v2: both routes closed without their environment", () =>
  expectAnswers({}, () => import("./index.ts?empty"), {
    webhook: { path: "/apple-asn-v2", status: 503 },
    verify: { path: "/apple-asn-v2/verify", status: 503 },
  }));

Deno.test("apple-asn-v2: the values of one route do not open the other", () =>
  expectAnswers(
    completeEnv("apple-asn-v2", "webhook"),
    () => import("./index.ts?half"),
    {
      webhook: { path: "/apple-asn-v2", status: 400 },
      verify: { path: "/apple-asn-v2/verify", status: 503 },
    },
  ));

Deno.test("apple-asn-v2: a complete environment opens both to their own checks", () =>
  expectAnswers(
    completeEnv("apple-asn-v2"),
    () => import("./index.ts?complete"),
    {
      webhook: { path: "/apple-asn-v2", status: 400 },
      verify: { path: "/apple-asn-v2/verify", status: 401 },
    },
  ));

Deno.test("apple-asn-v2: a caller it turns away is counted", () =>
  expectCounted("apple-asn-v2", () => import("./index.ts?counted"), {
    verify: { path: "/apple-asn-v2/verify", status: 401 },
  }));
