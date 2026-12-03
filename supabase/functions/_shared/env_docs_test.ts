// LIFE-192: the environment names in the documents are the names the code reads.
// - every `Deno.env.get("NAME")` in a function is listed in functions/README.md;
// - every key-like environment name written in docs/AI_GATEWAY.md is read by code.
// Needs read access:
//   deno test --allow-read=supabase/functions,supabase/config.toml,docs/AI_GATEWAY.md supabase/functions/_shared/env_docs_test.ts
const functionsDir = new URL("../", import.meta.url);
const readme = new URL("../README.md", import.meta.url);
const gatewayDoc = new URL("../../../docs/AI_GATEWAY.md", import.meta.url);

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const envRead = /Deno\.env\.get\(\s*["']([A-Z][A-Z0-9_]*)["']\s*\)/g;
// A backticked ALL_CAPS_WITH_UNDERSCORES token that names a key or secret.
const keyLike = /`([A-Z][A-Z0-9]*(?:_[A-Z0-9]+)+)`/g;

async function productionFiles(dir: URL): Promise<URL[]> {
  const out: URL[] = [];
  for await (const entry of Deno.readDir(dir)) {
    const child = new URL(entry.name + (entry.isDirectory ? "/" : ""), dir);
    if (entry.isDirectory) {
      if (entry.name !== "testdata") out.push(...await productionFiles(child));
    } else if (
      entry.name.endsWith(".ts") && !entry.name.endsWith("_test.ts")
    ) out.push(child);
  }
  return out;
}

async function codeEnvNames(): Promise<Set<string>> {
  const names = new Set<string>();
  for (const file of await productionFiles(functionsDir)) {
    for (const m of (await Deno.readTextFile(file)).matchAll(envRead)) {
      names.add(m[1]);
    }
  }
  return names;
}

Deno.test("every environment name the code reads is listed in functions/README.md", async () => {
  const names = await codeEnvNames();
  assert(names.size >= 8, `scanner found only ${names.size} names: broken`);
  const text = await Deno.readTextFile(readme);
  const missing = [...names].filter((n) => !text.includes(`\`${n}\``));
  assert(
    missing.length === 0,
    `read by code but missing from supabase/functions/README.md: ${
      missing.join(", ")
    }`,
  );
});

Deno.test("every key-like environment name in docs/AI_GATEWAY.md is read by code", async () => {
  const names = await codeEnvNames();
  const doc = await Deno.readTextFile(gatewayDoc);
  const unknown = new Set<string>();
  let seen = 0;
  for (const m of doc.matchAll(keyLike)) {
    if (!/KEY|SECRET|TOKEN/.test(m[1])) continue;
    seen++;
    if (!names.has(m[1])) unknown.add(m[1]);
  }
  assert(seen > 0, "no key-like name found in the document: scanner broken");
  assert(
    unknown.size === 0,
    `named in docs/AI_GATEWAY.md but read by no code: ${
      [...unknown].join(", ")
    }`,
  );
});

Deno.test("the scanner reads names the way the code writes them", () => {
  const sample =
    `const a = Deno.env.get("FOO_BAR") ?? ""; Deno.env.get( 'BAZ_1' )`;
  assert(
    [...sample.matchAll(envRead)].map((m) => m[1]).join() === "FOO_BAR,BAZ_1",
    "env pattern",
  );
  assert(
    [..."use `ANTHROPIC_API_KEY` and `plain`".matchAll(keyLike)].length === 1,
    "key-like pattern",
  );
});
