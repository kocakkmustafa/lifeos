// LIFE-173: Edge Functions must be reproducible from the repository.
// - every remote import (functions and `_shared`) names an exact version: no
//   `@2`, no `@^1`, no `@latest`, no bare URL, no unpinned `?deps=`;
// - no import whose specifier cannot be read statically (template string,
//   variable, `import.meta.resolve`): it could not be pinned or locked;
// - every function directory has a deno.json;
// - every function has a deno.lock next to it, also one that imports nothing
//   remote yet (with --frozen its first remote import fails until it is locked);
// - every package in a lock has an integrity hash, and every remote import of the
//   function stands in its lock with that version and a package entry;
// - every function directory has an explicit `verify_jwt = true|false` entry in
//   supabase/config.toml, and config.toml names no function that does not exist.
// Needs read access:
//   deno test --allow-read=supabase/functions,supabase/config.toml supabase/functions/_shared/import_pin_test.ts
const functionsDir = new URL("../", import.meta.url);
const configToml = new URL("../../config.toml", import.meta.url);

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

// A version spec is any `@` that does not start a scope (`/@scope`, `npm:@scope`).
// Exact means semver `X.Y.Z` (optionally `v`-prefixed or with a pre-release).
const exactToken = /^v?\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?$/;
function isPinned(spec: string): boolean {
  const tokens = [...spec.matchAll(/(?<![/:])@([^/?#"'@]*)/g)].map((m) => m[1]);
  return tokens.length > 0 && tokens.every((t) => exactToken.test(t));
}

const remoteImport =
  /(?:\bfrom\s*|\bimport\s*\(?\s*)["']((?:https?:\/\/|npm:|jsr:)[^"']+)["']/g;
// `import(` with anything but a quote after it, and `import.meta.resolve(`.
const unreadableImport =
  /\bimport\s*\(\s*(?!["'\s])|\bimport\.meta\.resolve\s*\(/;

async function tsFiles(dir: URL): Promise<URL[]> {
  const out: URL[] = [];
  for await (const entry of Deno.readDir(dir)) {
    const child = new URL(entry.name + (entry.isDirectory ? "/" : ""), dir);
    if (entry.isDirectory) {
      if (entry.name !== "testdata") out.push(...await tsFiles(child));
    } else if (entry.name.endsWith(".ts")) out.push(child);
  }
  return out;
}

// Deployable functions: `_shared` is a library directory, not a function.
async function functionDirs(): Promise<string[]> {
  const names: string[] = [];
  for await (const entry of Deno.readDir(functionsDir)) {
    if (entry.isDirectory && !entry.name.startsWith("_")) {
      names.push(entry.name);
    }
  }
  return names.sort();
}

// Everything that is scanned for imports: the functions and `_shared`.
async function scannedDirs(): Promise<string[]> {
  const names = await functionDirs();
  try {
    await Deno.stat(new URL("_shared/", functionsDir));
    names.push("_shared");
  } catch { /* no shared directory */ }
  return names;
}

const exists = async (url: URL) => {
  try {
    await Deno.stat(url);
    return true;
  } catch {
    return false;
  }
};

const label = (dir: string, file: URL) =>
  `${dir}/${file.pathname.split("/").pop()}`;

Deno.test("every remote import in the Edge Functions names an exact version", async () => {
  const unpinned: string[] = [];
  const unreadable: string[] = [];
  let seen = 0;
  for (const name of await scannedDirs()) {
    for (const file of await tsFiles(new URL(`${name}/`, functionsDir))) {
      // This test file holds deliberately bad examples.
      if (file.pathname.endsWith("/import_pin_test.ts")) continue;
      const text = await Deno.readTextFile(file);
      for (const m of text.matchAll(remoteImport)) {
        seen++;
        if (!isPinned(m[1])) unpinned.push(`${label(name, file)}: ${m[1]}`);
      }
      if (unreadableImport.test(text)) unreadable.push(label(name, file));
    }
  }
  assert(
    seen > 0,
    "scanner found no remote import at all: the pattern is broken",
  );
  assert(unpinned.length === 0, `unpinned imports:\n${unpinned.join("\n")}`);
  assert(
    unreadable.length === 0,
    `imports with a specifier that cannot be read statically:\n${
      unreadable.join("\n")
    }`,
  );
});

// YENI-23: remote code comes only from a package registry (`npm:` / `jsr:`),
// whose lock entries carry an integrity hash per package version. A bare
// https URL (deno.land/x, esm.sh, ...) is a mutable host serving files.
export const registryImport = /^(npm|jsr):/;

Deno.test("YENI-23: every remote import in the Edge Functions is npm: or jsr:, never an https URL", async () => {
  const urlImports: string[] = [];
  let seen = 0;
  for (const name of await scannedDirs()) {
    for (const file of await tsFiles(new URL(`${name}/`, functionsDir))) {
      if (file.pathname.endsWith("/import_pin_test.ts")) continue;
      for (const m of (await Deno.readTextFile(file)).matchAll(remoteImport)) {
        seen++;
        if (!registryImport.test(m[1])) {
          urlImports.push(`${label(name, file)}: ${m[1]}`);
        }
      }
    }
  }
  assert(seen > 0, "scanner found no remote import at all");
  assert(
    urlImports.length === 0,
    `URL imports (move them to npm: or jsr:):\n${urlImports.join("\n")}`,
  );
});

Deno.test("YENI-23: the registry rule accepts npm:/jsr: and rejects URL hosts", () => {
  const spec = (s: string) => [...s.matchAll(remoteImport)][0][1];
  for (
    const ok of [
      `import * as j from "npm:jose@5.9.6";`,
      `import a from "jsr:@std/path@1.0.0";`,
    ]
  ) {
    assert(registryImport.test(spec(ok)), `must pass: ${ok}`);
  }
  for (
    const no of [
      `import * as j from "https://deno.land/x/jose@v5.9.6/index.ts";`,
      `import a from "https://esm.sh/pkg@1.2.3";`,
      `import a from "http://example.test/npm:x@1.0.0";`,
    ]
  ) {
    assert(!registryImport.test(spec(no)), `must be rejected: ${no}`);
  }
});

Deno.test("the scanner itself flags what it must and passes what it may", () => {
  const spec = (s: string) => [...s.matchAll(remoteImport)][0][1];
  const bad = (s: string, why: string) =>
    assert(!isPinned(spec(s)), `${why} must be rejected: ${s}`);
  const good = (s: string, why: string) =>
    assert(isPinned(spec(s)), `${why} must pass: ${s}`);

  bad(`import a from "https://esm.sh/@supabase/supabase-js@2";`, "@2");
  bad(`import a from "https://esm.sh/pkg@^1.2.3";`, "@^1.2.3");
  bad(`import a from "https://esm.sh/pkg@latest";`, "@latest");
  bad(`import a from "https://esm.sh/pkg";`, "no version at all");
  bad(
    `import a from "https://esm.sh/pkg@2/x@1.2.3";`,
    "unpinned first segment",
  );
  bad(`import a from "https://esm.sh/pkg@1.2.3?deps=react@18";`, "?deps=");
  bad(`import a from "npm:@supabase/supabase-js@2";`, "npm: range");
  bad(`import a from "jsr:@std/path";`, "jsr: without version");
  bad(`export { a } from "https://esm.sh/pkg@2";`, "export … from");
  bad(`await import("https://esm.sh/pkg@2");`, "dynamic literal import");
  bad(`import "https://esm.sh/pkg@2";`, "side-effect import");
  bad(
    `import {\n  a,\n  b,\n} from "https://esm.sh/pkg@2";`,
    "multi-line import",
  );

  good(
    `import a from "https://esm.sh/@supabase/supabase-js@2.45.4";`,
    "scoped",
  );
  good(
    `import * as j from "https://deno.land/x/jose@v5.9.6/index.ts";`,
    "deno.land",
  );
  good(`import a from "npm:@supabase/supabase-js@2.45.4";`, "npm: exact");
  good(`import a from "jsr:@std/path@1.0.0";`, "jsr: exact");
  good(
    `import a from "https://esm.sh/pkg@1.2.3?deps=react@18.2.0";`,
    "pinned deps",
  );

  assert(unreadableImport.test("await import(`https://x/${v}`)"), "template");
  assert(unreadableImport.test("await import(spec)"), "variable specifier");
  assert(
    unreadableImport.test("import.meta.resolve(x)"),
    "import.meta.resolve",
  );
  assert(
    !unreadableImport.test(`await import("./local.ts")`),
    "literal is fine",
  );
});

// Minimal reader for the one thing we need from config.toml:
// `[functions.<name>]` sections and their `verify_jwt = true|false` line.
export function verifyJwtByFunction(toml: string): Map<string, boolean | null> {
  const found = new Map<string, boolean | null>();
  let current: string | null = null;
  for (const raw of toml.split("\n")) {
    const line = raw.trim();
    const section = line.match(/^\[functions\.([A-Za-z0-9_-]+)\]$/);
    if (section) {
      current = section[1];
      if (!found.has(current)) found.set(current, null);
      continue;
    }
    if (line.startsWith("[")) {
      current = null;
      continue;
    }
    const value = line.match(/^verify_jwt\s*=\s*(true|false)\s*(?:#.*)?$/);
    if (current && value) found.set(current, value[1] === "true");
  }
  return found;
}

Deno.test("config.toml declares verify_jwt for exactly the function directories", async () => {
  const declared = verifyJwtByFunction(await Deno.readTextFile(configToml));
  const dirs = await functionDirs();
  const missing = dirs.filter((n) =>
    declared.get(n) === undefined || declared.get(n) === null
  );
  const stale = [...declared.keys()].filter((n) => !dirs.includes(n));
  assert(
    missing.length === 0,
    `no explicit verify_jwt in supabase/config.toml for: ${missing.join(", ")}`,
  );
  assert(
    stale.length === 0,
    `supabase/config.toml names functions that do not exist: ${
      stale.join(", ")
    }`,
  );
});

Deno.test("the verify_jwt reader reads a section, ignores others, and sees a missing value", () => {
  const toml = [
    "[auth]",
    "verify_jwt = false",
    "[functions.a]",
    "verify_jwt = true # why",
    "[functions.b]",
    "# no value here",
    "[functions.c]",
    "verify_jwt = false",
    "[storage]",
    "verify_jwt = true",
  ].join("\n");
  const got = verifyJwtByFunction(toml);
  assert(got.get("a") === true, "a is true");
  assert(got.get("b") === null, "b has no value");
  assert(got.get("c") === false, "c is false");
  assert(
    !got.has("auth") && !got.has("storage"),
    "other sections are not functions",
  );
});

type Lock = {
  version?: string;
  specifiers?: Record<string, string>;
  npm?: Record<string, { integrity?: string }>;
  jsr?: Record<string, { integrity?: string }>;
  remote?: Record<string, string>;
  redirects?: Record<string, string>;
};

// What is wrong with a lock, given the remote imports of its function.
export function lockProblems(lock: Lock, imports: Iterable<string>): string[] {
  const out: string[] = [];
  if (!lock.version) out.push("no version");
  for (const [name, entry] of Object.entries(lock.npm ?? {})) {
    if (!/^sha512-[A-Za-z0-9+/]{86}==$/.test(entry.integrity ?? "")) {
      out.push(`npm ${name}: no sha512 integrity`);
    }
  }
  for (const [name, entry] of Object.entries(lock.jsr ?? {})) {
    if (!/^[0-9a-f]{64}$/.test(entry.integrity ?? "")) {
      out.push(`jsr ${name}: no integrity`);
    }
  }
  if (lock.remote || lock.redirects) out.push("code from an https URL");
  for (const spec of new Set(imports)) {
    const version = spec.slice(spec.lastIndexOf("@") + 1);
    if (lock.specifiers?.[spec] !== version) out.push(`${spec} is not locked`);
    const [registry, name] = [spec.slice(0, 3), spec.slice(4)];
    const entries = registry === "npm" ? lock.npm : lock.jsr;
    // A peer choice may follow the version: "name@1.2.3_peer@4.5.6".
    if (
      !Object.keys(entries ?? {}).some((k) =>
        k === name || k.startsWith(`${name}_`)
      )
    ) out.push(`${spec} has no package entry`);
  }
  return out;
}

Deno.test("every function has a deno.lock with an integrity hash per package", async () => {
  const problems: string[] = [];
  let packages = 0;
  for (const name of await functionDirs()) {
    const dir = new URL(`${name}/`, functionsDir);
    let lock: Lock;
    try {
      lock = JSON.parse(await Deno.readTextFile(new URL("deno.lock", dir)));
    } catch {
      problems.push(`${name}: no readable deno.lock`);
      continue;
    }
    const config = JSON.parse(
      await Deno.readTextFile(new URL("deno.json", dir)),
    );
    if (config.lock !== "./deno.lock") {
      problems.push(`${name}: deno.json does not use the lock`);
    }
    const imports: string[] = [];
    for (const file of await tsFiles(dir)) {
      const text = await Deno.readTextFile(file);
      imports.push(...[...text.matchAll(remoteImport)].map((m) => m[1]));
    }
    packages += Object.keys(lock.npm ?? {}).length;
    problems.push(...lockProblems(lock, imports).map((p) => `${name}: ${p}`));
  }
  assert(packages > 0, "no locked package seen: the reader is broken");
  assert(problems.length === 0, problems.join("\n"));
});

Deno.test("the lock reader names a missing hash, a missing package and a URL", () => {
  const sha = `sha512-${"A".repeat(86)}==`;
  const spec = "npm:jose@5.9.6";
  const good: Lock = {
    version: "5",
    specifiers: { [spec]: "5.9.6" },
    npm: { "jose@5.9.6": { integrity: sha } },
  };
  assert(lockProblems(good, [spec]).length === 0, "a good lock");
  assert(lockProblems({ version: "5" }, []).length === 0, "nothing to lock");
  for (
    const bad of [
      { ...good, npm: { "jose@5.9.6": {} } },
      { ...good, npm: { "jose@5.9.6": { integrity: "sha1-x" } } },
      { ...good, npm: {} },
      { ...good, specifiers: {} },
      { ...good, specifiers: { [spec]: "5.9.7" } },
      { ...good, remote: { "https://esm.sh/x": "ab" } },
    ] as Lock[]
  ) assert(lockProblems(bad, [spec]).length === 1, JSON.stringify(bad));
});

Deno.test("every function has a deno.json; remote imports come with a deno.lock", async () => {
  const names = await functionDirs();
  assert(
    names.length >= 5,
    `expected the five functions, found ${names.join(",")}`,
  );
  let sharedRemote = false;
  if (await exists(new URL("_shared/", functionsDir))) {
    for (const file of await tsFiles(new URL("_shared/", functionsDir))) {
      if (file.pathname.endsWith("/import_pin_test.ts")) continue;
      if ((await Deno.readTextFile(file)).match(remoteImport)) {
        sharedRemote = true;
      }
    }
  }
  for (const name of names) {
    const dir = new URL(`${name}/`, functionsDir);
    assert(
      await exists(new URL("deno.json", dir)),
      `${name}: deno.json missing`,
    );
    let remote = sharedRemote;
    for (const file of await tsFiles(dir)) {
      if ((await Deno.readTextFile(file)).match(remoteImport)) remote = true;
    }
    if (remote) {
      assert(
        await exists(new URL("deno.lock", dir)),
        `${name}: imports remote code (itself or via _shared) but has no deno.lock`,
      );
    }
  }
});
