import {
  authAgeSeconds,
  bearerToken,
  MAX_AUTH_AGE_SECONDS,
  MAX_CLOCK_SKEW_SECONDS,
  sessionFor,
  SIGN_IN_METHODS,
} from "./auth_age.ts";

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

Deno.test("L2-121: only a real sign-in counts, not a refresh, a second factor or an address change", () => {
  for (
    const method of [
      "token_refresh",
      "anonymous",
      "totp",
      "mfa/phone",
      "mfa/webauthn",
      "email_change",
      "invite",
      "Password",
      "",
      null,
      7,
      undefined,
    ]
  ) {
    const alone = jwtWith({ amr: [{ method, timestamp: NOW_S - 5 }] });
    assert(authAgeSeconds(alone, NOW_MS) === null, `alone: ${method}`);
    const beside = jwtWith({
      amr: [
        { method: "password", timestamp: NOW_S - 4000 },
        { method, timestamp: NOW_S - 5 },
      ],
    });
    assert(authAgeSeconds(beside, NOW_MS) === 4000, `beside: ${method}`);
  }
  for (const method of SIGN_IN_METHODS) {
    const jwt = jwtWith({ amr: [{ method, timestamp: NOW_S - 5 }] });
    assert(authAgeSeconds(jwt, NOW_MS) === 5, `counts: ${method}`);
  }
});

Deno.test("L2-121: the recovery guard in the database uses the same methods and limits", async () => {
  // The newest migration that defines the guard is the one in force.
  const dir = "supabase/migrations";
  const defines = "function public.sync_recovery_wrappers_guard()\nreturns";
  let newest = "";
  let guard = "";
  for await (const { name } of Deno.readDir(dir)) {
    if (!name.endsWith(".sql") || name < newest) continue;
    const sql = await Deno.readTextFile(dir + "/" + name);
    if (!sql.includes(defines)) continue;
    newest = name;
    guard = sql.slice(sql.indexOf(defines));
  }
  const list = /->> 'method'\) in \(([^)]*)\)/.exec(guard);
  assert(list !== null, "method list found in " + newest);
  const methods = [...list[1].matchAll(/'([^']+)'/g)].map((m) => m[1]);
  assert(methods.join() === SIGN_IN_METHODS.join(), methods.join());
  assert(guard.includes(`> ${MAX_AUTH_AGE_SECONDS} then`), "same limit");
  assert(
    guard.includes(`::numeric + ${MAX_CLOCK_SKEW_SECONDS}\n`),
    "same skew",
  );
});

Deno.test("L2-121: a sign-in more than 300 s ahead of the server's clock does not count", () => {
  const at = (timestamp: number) =>
    authAgeSeconds(
      jwtWith({ amr: [{ method: "password", timestamp }] }),
      NOW_MS,
    );
  assert(at(NOW_S + 300) === 0, "300 s ahead");
  assert(at(NOW_S + 301) === null, "301 s ahead");
  // Milliseconds in place of seconds must not make a token fresh for ever.
  assert(at(NOW_MS) === null, "milliseconds");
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

Deno.test("bearerToken: exactly one token after 'Bearer '", () => {
  assert(bearerToken("Bearer abc.def.ghi") === "abc.def.ghi", "plain");
  for (
    const bad of [
      "Bearer  abc.def.ghi",
      "Bearer abc.def.ghi extra",
      "Bearer a.b.c,d.e.f",
      "Bearer ",
      "bearer abc.def.ghi",
      "abc.def.ghi",
      "Bearer abc.def.ghi\n",
    ]
  ) {
    assert(bearerToken(bad) === null, JSON.stringify(bad));
  }
});

Deno.test("sessionFor: age from the header's JWT, anonymous flag from the user record", () => {
  const stale = jwtWith({
    amr: [{ method: "password", timestamp: NOW_S - 601 }],
  });
  const s = sessionFor(`Bearer ${stale}`, { id: "u1" }, NOW_MS);
  assert(s.userId === "u1", "user id");
  assert(s.authAgeSeconds === 601, `age ${s.authAgeSeconds}`);
  assert(s.isAnonymous === false, "missing flag is not anonymous");
  const anon = sessionFor(
    `Bearer ${stale}`,
    { id: "u2", is_anonymous: true },
    NOW_MS,
  );
  assert(anon.isAnonymous === true, "anonymous from the user record");
  // An anonymous amr claim alone never exempts: only the user record does.
  const claim = jwtWith({
    is_anonymous: true,
    amr: [{ method: "anonymous", timestamp: NOW_S - 601 }],
  });
  const linked = sessionFor(
    `Bearer ${claim}`,
    { id: "u3", is_anonymous: false },
    NOW_MS,
  );
  assert(linked.isAnonymous === false, "claim does not exempt");
  assert(linked.authAgeSeconds === null, "and is no sign-in either");
});

Deno.test("sessionFor: a malformed header gives an unreadable age (fail closed)", () => {
  const fresh = jwtWith({ amr: [{ method: "password", timestamp: NOW_S }] });
  const s = sessionFor(`Bearer  ${fresh}`, { id: "u" }, NOW_MS);
  assert(s.authAgeSeconds === null, `age ${s.authAgeSeconds}`);
});
