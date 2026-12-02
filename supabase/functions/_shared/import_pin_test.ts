// LIFE-173: Edge Functions must be reproducible from the repository.
// - every remote import names an exact version (no `@2`, no `@^1`, no bare URL);
// - every function directory has a deno.json;
// - a function that imports anything remote has a deno.lock next to it.
// Needs read access: deno test --allow-read=supabase/functions supabase/functions/_shared/import_pin_test.ts
const functionsDir = new URL("../", import.meta.url);

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

// Exact semver after an `@` (esm.sh, npm:, jsr:) or a `/x/name@vX.Y.Z` (deno.land).
const exactVersion = /@v?\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?(?=[/?#"']|$)/;
const remoteImport =
  /(?:\bfrom\s*|\bimport\s*\(?\s*)["']((?:https?:\/\/|npm:|jsr:)[^"']+)["']/g;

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

async function functionDirs(): Promise<string[]> {
  const names: string[] = [];
  for await (const entry of Deno.readDir(functionsDir)) {
    // `_shared` is a library directory, not a deployable function.
    if (entry.isDirectory && !entry.name.startsWith("_")) {
      names.push(entry.name);
    }
  }
  return names.sort();
}

const exists = async (url: URL) => {
  try {
    await Deno.stat(url);
    return true;
  } catch {
    return false;
  }
};

Deno.test("every remote import in the Edge Functions names an exact version", async () => {
  const unpinned: string[] = [];
  let seen = 0;
  for (const name of await functionDirs()) {
    for (const file of await tsFiles(new URL(`${name}/`, functionsDir))) {
      const text = await Deno.readTextFile(file);
      for (const m of text.matchAll(remoteImport)) {
        seen++;
        if (!exactVersion.test(m[1])) {
          unpinned.push(`${name}/${file.pathname.split("/").pop()}: ${m[1]}`);
        }
      }
    }
  }
  assert(
    seen > 0,
    "scanner found no remote import at all: the pattern is broken",
  );
  assert(unpinned.length === 0, `unpinned imports:\n${unpinned.join("\n")}`);
});

Deno.test("the scanner itself flags an unpinned import", () => {
  const bad = `import { a } from "https://esm.sh/@supabase/supabase-js@2";`;
  const range = `import { a } from "https://esm.sh/pkg@^1.2.3";`;
  const good =
    `import { a } from "https://esm.sh/@supabase/supabase-js@2.45.4";`;
  const denoLand =
    `import * as j from "https://deno.land/x/jose@v5.9.6/index.ts";`;
  const url = (s: string) => [...s.matchAll(remoteImport)][0][1];
  assert(!exactVersion.test(url(bad)), "@2 must be rejected");
  assert(!exactVersion.test(url(range)), "@^1.2.3 must be rejected");
  assert(exactVersion.test(url(good)), "@2.45.4 must pass");
  assert(exactVersion.test(url(denoLand)), "deno.land/x/jose@v5.9.6 must pass");
});

Deno.test("every function has a deno.json; remote imports come with a deno.lock", async () => {
  const names = await functionDirs();
  assert(
    names.length >= 5,
    `expected the five functions, found ${names.join(",")}`,
  );
  for (const name of names) {
    const dir = new URL(`${name}/`, functionsDir);
    assert(
      await exists(new URL("deno.json", dir)),
      `${name}: deno.json missing`,
    );
    let remote = false;
    for (const file of await tsFiles(dir)) {
      if ((await Deno.readTextFile(file)).match(remoteImport)) remote = true;
    }
    if (remote) {
      assert(
        await exists(new URL("deno.lock", dir)),
        `${name}: imports remote code but has no deno.lock`,
      );
    }
  }
});
