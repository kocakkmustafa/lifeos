// publishable_key.ts: which key a function sends with a caller's own JWT.
//   deno test supabase/functions/_shared/publishable_key_test.ts
import { publishableKeyOr } from "./publishable_key.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const LEGACY = "legacy-key-value";
const OWN = "sb_publishable_own_value";
const DEFAULT = "sb_publishable_default_value";

const env = (dict?: unknown) => ({
  get: (name: string) =>
    name !== "SUPABASE_PUBLISHABLE_KEYS" || dict === undefined
      ? undefined
      : typeof dict === "string"
      ? dict
      : JSON.stringify(dict),
});
const keyFrom = (dict?: unknown, legacy: string | undefined = LEGACY) =>
  publishableKeyOr("delete-account", legacy, env(dict));

Deno.test("publishableKeyOr: only the old name set gives the old key", () => {
  assert(keyFrom() === LEGACY);
  assert(publishableKeyOr("delete-account", undefined, env()) === "");
});

Deno.test("publishableKeyOr: the function's own entry, then default, then the old key", () => {
  assert(keyFrom({ default: DEFAULT, delete_account: OWN }) === OWN, "own");
  assert(keyFrom({ default: DEFAULT, mcp: OWN }) === DEFAULT, "default");
  assert(
    keyFrom({ default: DEFAULT, delete_account: "other" }) === DEFAULT,
    "an own entry of another form is passed over",
  );
  assert(keyFrom({ mcp: OWN }) === LEGACY, "another function's entry");
  assert(
    publishableKeyOr("delete-account", undefined, env({ default: DEFAULT })) ===
      DEFAULT,
    "works without the old name",
  );
});

Deno.test("publishableKeyOr: anything that is no publishable key falls back to the old key", () => {
  for (
    const dict of [
      "",
      "{not json",
      "null",
      "[]",
      "42",
      `"${DEFAULT}"`,
      `{"__proto__":{"default":"${DEFAULT}"}}`,
      {},
      { default: null },
      { default: 7 },
      { default: { api_key: DEFAULT } },
      { default: "" },
      { default: "eyJhbGciOi.legacy.jwt" },
      { default: "sb_secret_value" },
      { default: "SB_PUBLISHABLE_x" },
    ]
  ) {
    assert(keyFrom(dict) === LEGACY, `input ${JSON.stringify(dict)}`);
  }
});
