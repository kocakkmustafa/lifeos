// LIFE-192: per-function named secret key (service_key.ts) and the architecture
// rules around it.
// - no function source reads the legacy key directly (only service_key.ts);
// - every function calls serviceKeyFor with exactly its own directory name;
// - authority.json `secretKeyName` is present, unique and equals the mapping
//   table in service_key.ts;
// - unit: the function's own `sb_secret_` entry wins; everything else falls
//   back to the legacy key (the `default` entry and other functions' entries
//   are never used).
// The scan reads source text: it cannot see a key read through an alias, a
// computed variable name or code outside supabase/functions, nor code that
// reads `Deno.env.toObject()` or `SUPABASE_SECRET_KEYS` itself and picks
// another entry.
// Needs read access:
//   deno test --allow-read=supabase/functions supabase/functions/_shared/service_key_test.ts
import { SECRET_KEY_NAMES, serviceKeyFor } from "./service_key.ts";
import type { FunctionName } from "./service_key.ts";

// Blank out comments, keep string contents (same rule as authority_test.ts;
// not imported from there, because importing a test file would run its tests
// a second time).
function stripComments(src: string): string {
  let out = "";
  let i = 0;
  while (i < src.length) {
    const c = src[i];
    const n = src[i + 1];
    if (c === "/" && n === "/") {
      while (i < src.length && src[i] !== "\n") i++;
      continue;
    }
    if (c === "/" && n === "*") {
      const end = src.indexOf("*/", i + 2);
      i = end < 0 ? src.length : end + 2;
      out += " ";
      continue;
    }
    if (c === '"' || c === "'" || c === "`") {
      out += c;
      i++;
      while (i < src.length && src[i] !== c) {
        if (src[i] === "\\" && i + 1 < src.length) {
          out += src[i];
          i++;
        }
        out += src[i];
        i++;
      }
      if (i < src.length) {
        out += src[i];
        i++;
      }
      continue;
    }
    out += c;
    i++;
  }
  return out;
}

const functionsDir = new URL("../", import.meta.url);

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const LEGACY = "legacy-key-value";
const OWN = "sb_secret_own_value";
const OTHER = "sb_secret_other_value";
const DEFAULT = "sb_secret_default_value";

function env(vars: Record<string, string | undefined>) {
  return { get: (n: string) => vars[n] };
}

async function productionFiles(dir: URL): Promise<URL[]> {
  const out: URL[] = [];
  for await (const entry of Deno.readDir(dir)) {
    const child = new URL(entry.name + (entry.isDirectory ? "/" : ""), dir);
    if (entry.isDirectory) {
      if (entry.name !== "testdata") out.push(...await productionFiles(child));
    } else if (
      /\.(ts|tsx|mts|js|mjs)$/.test(entry.name) &&
      !/_test\.(ts|tsx|mts|js|mjs)$/.test(entry.name)
    ) out.push(child);
  }
  return out;
}

async function functionDirs(): Promise<string[]> {
  const names: string[] = [];
  for await (const entry of Deno.readDir(functionsDir)) {
    if (entry.isDirectory && !entry.name.startsWith("_")) {
      names.push(entry.name);
    }
  }
  return names.sort();
}

const isServiceKeyModule = (u: URL) =>
  u.pathname.endsWith("/_shared/service_key.ts");

Deno.test("only _shared/service_key.ts reads SUPABASE_SERVICE_ROLE_KEY", async () => {
  const offenders: string[] = [];
  let scanned = 0;
  for (const file of await productionFiles(functionsDir)) {
    if (isServiceKeyModule(file)) continue;
    scanned++;
    // The name as a string literal is a read (a variable that merely carries
    // the name, such as a const in an index.ts, is not).
    if (
      /["'`]SUPABASE_SERVICE_ROLE_KEY["'`]/.test(
        stripComments(await Deno.readTextFile(file)),
      )
    ) offenders.push(file.pathname.split("/functions/")[1]);
  }
  assert(scanned > 10, "scanner saw too few files: broken");
  assert(
    offenders.length === 0,
    `reads the legacy key directly, use serviceKeyFor: ${offenders.join(", ")}`,
  );
});

Deno.test("each function calls serviceKeyFor with exactly its own directory name", async () => {
  const problems: string[] = [];
  const call = /\bserviceKeyFor\s*\(\s*(?:(["'])([^"']*)\1)?/g;
  for (const dir of await functionDirs()) {
    let own = 0;
    for (
      const file of await productionFiles(new URL(`${dir}/`, functionsDir))
    ) {
      const text = stripComments(await Deno.readTextFile(file));
      for (const m of text.matchAll(call)) {
        if (m[2] === dir) own++;
        else {
          problems.push(
            `${dir}: serviceKeyFor called with ${
              m[2] === undefined ? "a non-literal" : `"${m[2]}"`
            }`,
          );
        }
      }
    }
    if (own === 0) problems.push(`${dir}: never calls serviceKeyFor("${dir}")`);
  }
  // `_shared` helpers must not pick a key for anyone.
  for (const file of await productionFiles(new URL("_shared/", functionsDir))) {
    if (isServiceKeyModule(file)) continue;
    if (/\bserviceKeyFor\s*\(/.test(await Deno.readTextFile(file))) {
      problems.push(`_shared/${file.pathname.split("/").pop()}: calls it`);
    }
  }
  assert(problems.length === 0, problems.join("\n"));
});

Deno.test("authority.json secretKeyName is present, unique and equals the mapping table", async () => {
  const table: Record<string, { secretKeyName?: string }> = JSON.parse(
    await Deno.readTextFile(new URL("authority.json", import.meta.url)),
  );
  delete (table as Record<string, unknown>)._comment;
  const dirs = await functionDirs();
  const mapKeys = Object.keys(SECRET_KEY_NAMES).sort();
  assert(
    JSON.stringify(mapKeys) === JSON.stringify(dirs),
    `service_key.ts maps ${mapKeys} vs directories ${dirs}`,
  );
  const seen = new Set<string>();
  for (const dir of dirs) {
    const name = table[dir]?.secretKeyName;
    assert(
      typeof name === "string" && /^[a-z][a-z0-9_]*$/.test(name),
      `${dir}: secretKeyName missing or malformed`,
    );
    assert(name !== "default", `${dir}: secretKeyName must not be "default"`);
    assert(!seen.has(name), `${dir}: secretKeyName ${name} is not unique`);
    seen.add(name);
    assert(
      name === SECRET_KEY_NAMES[dir as FunctionName],
      `${dir}: authority.json says ${name}, service_key.ts says ${
        SECRET_KEY_NAMES[dir as FunctionName]
      }`,
    );
  }
});

Deno.test("serviceKeyFor: the function's own sb_secret_ entry wins", () => {
  const dict = JSON.stringify({
    apple_asn_v2: OWN,
    google_rtdn: OTHER,
    default: DEFAULT,
  });
  const e = env({
    SUPABASE_SECRET_KEYS: dict,
    SUPABASE_SERVICE_ROLE_KEY: LEGACY,
  });
  assert(serviceKeyFor("apple-asn-v2", e) === OWN, "own entry");
  assert(
    serviceKeyFor("google-rtdn", e) === OTHER,
    "its own entry, not apple's",
  );
});

Deno.test("serviceKeyFor: only default or another function's entry falls back to the legacy key", () => {
  const e = env({
    SUPABASE_SECRET_KEYS: JSON.stringify({ default: DEFAULT, mcp: OTHER }),
    SUPABASE_SERVICE_ROLE_KEY: LEGACY,
  });
  assert(serviceKeyFor("apple-asn-v2", e) === LEGACY, "default is never used");
  assert(serviceKeyFor("ai-gateway", e) === LEGACY, "foreign entry not used");
  assert(serviceKeyFor("mcp", e) === OTHER, "mcp keeps its own");
  assert(
    serviceKeyFor(
      "mcp",
      env({
        SUPABASE_SECRET_KEYS: "{}",
        SUPABASE_SERVICE_ROLE_KEY: LEGACY,
      }),
    ) === LEGACY,
    "empty dictionary",
  );
});

Deno.test("serviceKeyFor: prototype names and nested entries are not entries", () => {
  // JSON.parse makes `__proto__` an own property, not the prototype; an entry
  // nested there, or named like an Object.prototype member, must not be read.
  for (
    const raw of [
      `{"__proto__":{"mcp":"${OWN}"}}`,
      `{"constructor":"${OWN}","toString":"${OWN}","hasOwnProperty":"${OWN}"}`,
      `{"nested":{"mcp":"${OWN}"}}`,
    ]
  ) {
    const e = env({
      SUPABASE_SECRET_KEYS: raw,
      SUPABASE_SERVICE_ROLE_KEY: LEGACY,
    });
    for (const fn of Object.keys(SECRET_KEY_NAMES) as FunctionName[]) {
      assert(serviceKeyFor(fn, e) === LEGACY, `${fn} with ${raw}`);
    }
  }
});

Deno.test("serviceKeyFor: broken input falls back to the legacy key", () => {
  for (
    const bad of [
      "{not json",
      "",
      "null",
      "[]",
      '"sb_secret_x"',
      "42",
      JSON.stringify({ delete_account: 7 }),
      JSON.stringify({ delete_account: null }),
      JSON.stringify({ delete_account: { v: OWN } }),
    ]
  ) {
    const e = env({
      SUPABASE_SECRET_KEYS: bad,
      SUPABASE_SERVICE_ROLE_KEY: LEGACY,
    });
    assert(serviceKeyFor("delete-account", e) === LEGACY, `input ${bad}`);
  }
  assert(
    serviceKeyFor(
      "delete-account",
      env({ SUPABASE_SERVICE_ROLE_KEY: LEGACY }),
    ) === LEGACY,
    "variable absent",
  );
  assert(serviceKeyFor("delete-account", env({})) === "", "nothing set");
});

Deno.test("serviceKeyFor: a value that is not sb_secret_ falls back to the legacy key", () => {
  for (
    const v of [
      "eyJhbGciOi.legacy.jwt",
      "sb_publishable_abc",
      "",
      "SB_SECRET_x",
    ]
  ) {
    const e = env({
      SUPABASE_SECRET_KEYS: JSON.stringify({ google_rtdn: v }),
      SUPABASE_SERVICE_ROLE_KEY: LEGACY,
    });
    assert(serviceKeyFor("google-rtdn", e) === LEGACY, `value ${v}`);
  }
});
