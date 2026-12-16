import { authAgeSeconds, MAX_AUTH_AGE_SECONDS } from "./auth_age.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

function b64url(s: string): string {
  return btoa(s).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

/** An unsigned test JWT; only the payload is read by authAgeSeconds. */
export function jwtWith(payload: unknown): string {
  return `${b64url('{"alg":"HS256","typ":"JWT"}')}.${
    b64url(JSON.stringify(payload))
  }.c2ln`;
}

const NOW_S = 1_800_000_000;
const NOW_MS = NOW_S * 1000;

Deno.test("the limit is 10 minutes", () => {
  assert(MAX_AUTH_AGE_SECONDS === 600, `limit ${MAX_AUTH_AGE_SECONDS}`);
});

Deno.test("age is now minus the amr timestamp, in whole seconds", () => {
  const jwt = jwtWith({
    sub: "u",
    iat: NOW_S - 5,
    amr: [{ method: "password", timestamp: NOW_S - 599 }],
  });
  assert(authAgeSeconds(jwt, NOW_MS) === 599, "599");
  assert(authAgeSeconds(jwt, NOW_MS + 999) === 599, "floors milliseconds");
});

Deno.test("iat is ignored: a refreshed token keeps the old sign-in age", () => {
  const jwt = jwtWith({
    iat: NOW_S,
    amr: [{ method: "otp", timestamp: NOW_S - 3600 }],
  });
  assert(authAgeSeconds(jwt, NOW_MS) === 3600, "3600");
});

Deno.test("several amr entries: the most recent one counts", () => {
  const jwt = jwtWith({
    amr: [
      { method: "password", timestamp: NOW_S - 5000 },
      { method: "oauth", timestamp: NOW_S - 30 },
      { method: "otp", timestamp: NOW_S - 900 },
    ],
  });
  assert(authAgeSeconds(jwt, NOW_MS) === 30, "30");
});

Deno.test("a timestamp in the future (clock skew) counts as fresh (age 0)", () => {
  const jwt = jwtWith({
    amr: [{ method: "password", timestamp: NOW_S + 120 }],
  });
  assert(authAgeSeconds(jwt, NOW_MS) === 0, "0");
});

Deno.test("missing, empty or unreadable amr → null (fail closed)", () => {
  const cases: Array<[string, string]> = [
    ["no amr", jwtWith({ sub: "u", iat: NOW_S })],
    ["empty amr", jwtWith({ amr: [] })],
    ["amr not an array", jwtWith({ amr: "password" })],
    ["amr strings", jwtWith({ amr: ["pwd"] })],
    [
      "timestamp string",
      jwtWith({ amr: [{ method: "password", timestamp: "1" }] }),
    ],
    [
      "timestamp NaN-ish",
      jwtWith({ amr: [{ method: "password", timestamp: null }] }),
    ],
    ["payload not an object", jwtWith(42)],
    ["payload null", jwtWith(null)],
    ["two parts", "a.b"],
    ["four parts", "a.b.c.d"],
    ["payload not base64", "a.!!!.c"],
    ["payload not JSON", `a.${b64url("not json")}.c`],
    ["empty", ""],
  ];
  for (const [name, jwt] of cases) {
    assert(authAgeSeconds(jwt, NOW_MS) === null, name);
  }
});

Deno.test("malformed entries are skipped when a valid one exists", () => {
  const jwt = jwtWith({
    amr: [{ method: "x" }, { method: "password", timestamp: NOW_S - 10 }],
  });
  assert(authAgeSeconds(jwt, NOW_MS) === 10, "10");
});

Deno.test("padding-free base64url with - and _ decodes", () => {
  // A payload whose JSON produces '-' / '_' in base64url.
  const jwt = jwtWith({
    note: "ÿþ>>>???",
    amr: [{ method: "password", timestamp: NOW_S - 1 }],
  });
  assert(authAgeSeconds(jwt, NOW_MS) === 1, "1");
});
