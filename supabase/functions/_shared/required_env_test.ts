// L2-110: a function with an incomplete environment stays closed, and no
// function reads a request body except through the size cap.
// Needs read access: deno test --allow-read=supabase/functions
import {
  closedWhenIncomplete,
  missingEnv,
  REQUIRED_ENV,
} from "./required_env.ts";
import { completeEnv } from "./entry_point_check.ts";
import { type FunctionName, LEGACY_KEY_NAME } from "./service_key.ts";

const functionsDir = new URL("../", import.meta.url);

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const envOf = (values: Record<string, string>) => ({
  get: (name: string): string | undefined => values[name],
});

type AnyRoute = Parameters<typeof missingEnv>[1];
const cases = Object.entries(REQUIRED_ENV).flatMap(([fn, routes]) =>
  Object.entries(routes).map(([route, names]) => ({
    fn: fn as FunctionName,
    route: route as AnyRoute,
    names: names as readonly string[],
  }))
);

Deno.test("each missing or blank value closes its route, and only names are logged", async () => {
  const realError = console.error;
  const logged: string[] = [];
  console.error = (...parts: unknown[]) => logged.push(parts.join(" "));
  try {
    for (const { fn, route, names } of cases) {
      const full = completeEnv(fn);
      const open = () => new Response("open");
      assert(
        closedWhenIncomplete(fn, route, open, envOf(full)) === open,
        `${fn} ${route}: complete, but not open`,
      );
      for (const name of [...names, LEGACY_KEY_NAME]) {
        for (const value of [undefined, "", "  "]) {
          const env = { ...full };
          if (value === undefined) delete env[name];
          else env[name] = value;
          assert(missingEnv(fn, route, envOf(env)).join() === name, name);
          const res = await closedWhenIncomplete(fn, route, open, envOf(env))(
            new Request("https://local.invalid/"),
          );
          assert(res.status === 503, `${fn} ${route}: open without ${name}`);
          assert(
            await res.text() === '{"error":"unavailable"}',
            "the answer must not name what is missing",
          );
        }
      }
    }
  } finally {
    console.error = realError;
  }
  assert(logged.length > 0 && !logged.join().includes("synthetic"));
});

Deno.test("delete-account opens with either kind of publishable key, and with neither it is closed", () => {
  const missing = (values: Record<string, string>) => {
    const env = completeEnv("delete-account");
    delete env.SUPABASE_ANON_KEY;
    return missingEnv("delete-account", "main", envOf({ ...env, ...values }))
      .join();
  };
  const dict = (value: string) => ({
    SUPABASE_PUBLISHABLE_KEYS: JSON.stringify({ default: value }),
  });
  assert(missing({}) === "SUPABASE_ANON_KEY", "neither");
  assert(missing({ SUPABASE_ANON_KEY: "synthetic" }) === "", "the old name");
  assert(missing(dict("sb_publishable_synthetic")) === "", "the new name");
  assert(
    missing(dict("synthetic")) === "SUPABASE_ANON_KEY",
    "an entry of another form does not count",
  );
});

async function sources(fn: string): Promise<{ name: string; text: string }[]> {
  const out: { name: string; text: string }[] = [];
  const dir = new URL(`${fn}/`, functionsDir);
  for await (const entry of Deno.readDir(dir)) {
    if (entry.name.endsWith(".ts") && !entry.name.endsWith("_test.ts")) {
      out.push({
        name: `${fn}/${entry.name}`,
        text: await Deno.readTextFile(new URL(entry.name, dir)),
      });
    }
  }
  return out;
}

Deno.test("REQUIRED_ENV has every function, and each required name is read by its code without a default", async () => {
  const dirs: string[] = [];
  for await (const entry of Deno.readDir(functionsDir)) {
    if (entry.isDirectory && !entry.name.startsWith("_")) dirs.push(entry.name);
  }
  assert(
    dirs.sort().join() === Object.keys(REQUIRED_ENV).sort().join(),
    `functions: ${dirs}`,
  );
  for (const { fn, names } of cases) {
    const code = (await sources(fn)).map((s) => s.text).join("\n");
    const gates = [...code.matchAll(/\bclosedWhenIncomplete\(\s*"([^"]+)"/g)];
    assert(
      gates.length > 0 && gates.every((gate) => gate[1] === fn),
      `${fn} asks for the environment of ${gates.map((gate) => gate[1])}`,
    );
    for (const name of names) {
      const reads = [
        ...code.matchAll(
          new RegExp(
            `Deno\\.env\\.get\\(\\s*"${name}",?\\s*\\)(\\s*(?:\\?\\?|\\|\\|)\\s*(\\S+?)[;,\\s)])?`,
            "g",
          ),
        ),
      ];
      assert(reads.length > 0, `${fn} does not read ${name}`);
      for (const read of reads) {
        assert(
          read[2] === undefined || read[2] === '""',
          `${fn}: ${name} has the default ${read[2]}`,
        );
      }
    }
  }
});

// What would take a whole body into memory before its size is known.
const wholeBody =
  /\bnew\s+(?:Request|Response)\s*\(\s*(?:req|request)\s*[,)]|\{[^{}]*\bbody\b[^{}]*\}\s*=\s*(?:req|request)\b|\b(?:req|request)\s*(?:\.clone\(\)\s*)?\.\s*(?:(?:json|text|arrayBuffer|bytes|blob|formData)\s*\(|body\b(?!\s*\?\.\s*(?:getReader|cancel)\())/;

Deno.test("no function reads a request body except through a capped reader", async () => {
  for (const fn of Object.keys(REQUIRED_ENV)) {
    const files = await sources(fn);
    for (const { name, text } of files) {
      assert(!wholeBody.test(text), `${name} reads a whole request body`);
    }
    assert(
      files.some(({ text }) => /\breadLimited(?:Text|Body)\(/.test(text)),
      `${fn} has no capped reader`,
    );
  }
  assert(
    wholeBody.test("await req.json()") &&
      wholeBody.test("request.clone().text()") &&
      wholeBody.test("await new Response(req.body).text()") &&
      wholeBody.test("await new Request(req).text()") &&
      wholeBody.test("const { body } = req;") &&
      !wholeBody.test("await req.body?.cancel()") &&
      !wholeBody.test("await res.json()"),
    "the pattern itself",
  );
});

Deno.test("functions/README.md names per route exactly what the route needs", async () => {
  const readme = await Deno.readTextFile(new URL("README.md", functionsDir));
  // Set by the platform for every function, or said above the table.
  const given = ["SUPABASE_URL"];
  for (const { fn, route, names } of cases) {
    const label = route === "verify" ? `${fn}/verify` : fn;
    const row = readme.split("\n").find((line) =>
      line.startsWith(`| \`${label}\` |`) && line.split("|").length === 4
    );
    assert(row, `no row for ${label}`);
    // What stands after "nothing" is not a condition for the start.
    const need = row.split("|")[2].split("nothing")[0];
    const listed = [...need.matchAll(/`([A-Z][A-Z0-9_]+)`/g)].map((m) => m[1]);
    const wanted = names.filter((n) => !given.includes(n));
    assert(
      listed.sort().join() === [...wanted].sort().join(),
      `${label}: README lists ${listed}, the code needs ${wanted}`,
    );
  }
});
