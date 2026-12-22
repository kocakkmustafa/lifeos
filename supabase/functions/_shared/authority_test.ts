// LIFE-192: the authority table (authority.json) matches what the code does.
// Per function: the tables it touches and with which operations, the RPCs it
// calls, and whether it uses the Auth admin API. A new table, operation or RPC
// in the code, or a stale line in the table, fails this test, so a widening of
// what a function does with the service key cannot go unreviewed.
//
// This is a best-effort source scan for the call forms it knows
// (`.from("t").op(`, `.from(<value>).op(` against a declared source,
// `rpc("name"`, `.auth.admin.`); no function uses `.from(<value>)` now. It
// reads comments out, accepts type arguments (`.from<Row>(`) and breaks across
// lines. It reports, instead of passing silently, every form it cannot read:
// a `.from(` or `rpc(` with no recognisable shape, a raw `/rest/v1/` (other than
// `/rest/v1/rpc/`) or `/auth/v1/admin` path. It cannot see a call that is built
// some other way (a client stored in a variable and called through an alias, an
// import of someone else's helper, code outside the scanned files). Such a
// change is for the reviewer; this test is not a proof of absence.
// Needs read access:
//   deno test --allow-read=supabase/functions supabase/functions/_shared/authority_test.ts
const functionsDir = new URL("../", import.meta.url);

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

type Authority = {
  tables: Record<string, string[]>;
  rpc: string[];
  authAdmin: boolean;
  dynamicTablesFrom?: string;
  wideKeyReason?: string;
};

const OPS = "select|insert|upsert|update|delete";
const TYPE_ARGS = "(?:<[^>()]*>)?";
// `.from("table")` followed (possibly on the next line) by a data operation.
const literalChain = new RegExp(
  `\\.from${TYPE_ARGS}\\(\\s*["']([a-z_][a-z0-9_]*)["']\\s*\\)\\s*\\.(${OPS})\\(`,
  "g",
);
// Any `.from(` that is not a platform helper such as `Array.from(` or
// `Uint8Array.from(`; those are not table accesses.
const anyFrom = new RegExp(
  `(?<!Array|Object|Buffer)\\.from${TYPE_ARGS}\\(`,
  "g",
);
const literalFrom = new RegExp(
  `\\.from${TYPE_ARGS}\\(\\s*["'][a-z_][a-z0-9_]*["']\\s*\\)`,
  "g",
);
// `.from(<value>).op(` where the value has no parenthesis inside.
const dynamicChain = new RegExp(
  `\\.from${TYPE_ARGS}\\(\\s*[^"'\\s)][^()]*\\)\\s*\\.(${OPS})\\(`,
  "g",
);
const rpcLiteral = new RegExp(
  `\\brpc${TYPE_ARGS}\\(\\s*["']([a-z_][a-z0-9_]*)["']`,
  "g",
);
const rpcAny = new RegExp(`\\brpc${TYPE_ARGS}\\(`, "g");
const authAdminUse =
  /\bauth\s*\.\s*admin\b|\{[^}]*\badmin\b[^}]*\}\s*=\s*[\w.]*\bauth\b/;
// Raw HTTP to the REST or Auth admin API: only `/rest/v1/rpc/` is read.
const rawPath = /\/rest\/v1\/(?!rpc\/)|\/auth\/v1\/admin/g;

// Production source: not a test file, any of the script extensions.
const sourceFile = /\.(ts|tsx|mts|js|mjs)$/;
const testFile = /_test\.(ts|tsx|mts|js|mjs)$/;
// Helpers that exist only to drive the LOCAL stack from tests (documented in
// README "Local stack probe"); they use the secret key against 127.0.0.1 only.
const localTestSupport = new Set(["local_stack.ts"]);

// Per table, the operations a cleanup-contract source implies: every step
// object with a `table:` is a delete, unless it carries `nullify: true`, which
// the function turns into an update.
export function contractOperations(src: string): Map<string, Set<string>> {
  const out = new Map<string, Set<string>>();
  for (const m of stripComments(src).matchAll(/\{[^{}]*\}/g)) {
    const t = /\btable:\s*["']([a-z_][a-z0-9_]*)["']/.exec(m[0]);
    if (!t) continue;
    const op = /\bnullify:\s*true\b/.test(m[0]) ? "update" : "delete";
    const ops = out.get(t[1]) ?? new Set<string>();
    ops.add(op);
    out.set(t[1], ops);
  }
  return out;
}

// Blank out comments, keep string contents (so `"https://x"` and `"/*"` stay).
export function stripComments(src: string): string {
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

async function productionFiles(dir: URL, skipSupport = false): Promise<URL[]> {
  const out: URL[] = [];
  for await (const entry of Deno.readDir(dir)) {
    const child = new URL(entry.name + (entry.isDirectory ? "/" : ""), dir);
    if (entry.isDirectory) {
      if (entry.name !== "testdata") {
        out.push(...await productionFiles(child, skipSupport));
      }
    } else if (
      sourceFile.test(entry.name) && !testFile.test(entry.name) &&
      !(skipSupport && localTestSupport.has(entry.name))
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

export type Scan = {
  tables: Map<string, Set<string>>;
  rpc: Set<string>;
  authAdmin: boolean;
  dynamicFrom: number;
  dynamicOps: Set<string>;
  unrecognisedFrom: number;
  unrecognisedRpc: number;
  rawPaths: number;
};

export function newScan(): Scan {
  return {
    tables: new Map(),
    rpc: new Set(),
    authAdmin: false,
    dynamicFrom: 0,
    dynamicOps: new Set(),
    unrecognisedFrom: 0,
    unrecognisedRpc: 0,
    rawPaths: 0,
  };
}

export function scanSource(source: string, into: Scan): void {
  const text = stripComments(source);
  for (const m of text.matchAll(literalChain)) {
    const ops = into.tables.get(m[1]) ?? new Set<string>();
    ops.add(m[2]);
    into.tables.set(m[1], ops);
  }
  for (const m of text.matchAll(rpcLiteral)) into.rpc.add(m[1]);
  into.unrecognisedRpc += [...text.matchAll(rpcAny)].length -
    [...text.matchAll(rpcLiteral)].length;
  if (authAdminUse.test(text)) into.authAdmin = true;
  into.rawPaths += [...text.matchAll(rawPath)].length;
  const all = [...text.matchAll(anyFrom)].length;
  const literal = [...text.matchAll(literalFrom)].length;
  const chained = [...text.matchAll(literalChain)].length;
  const dynamic = [...text.matchAll(dynamicChain)];
  for (const m of dynamic) into.dynamicOps.add(m[1]);
  // `.from(<value>)`: table names come from elsewhere (declared source).
  into.dynamicFrom += dynamic.length;
  // A `.from(…)` that neither shape above explains: the scanner would silently
  // miss what it does, so it is reported instead.
  into.unrecognisedFrom += (literal - chained) +
    (all - literal - dynamic.length);
}

async function scanDir(name: string, skipSupport = false): Promise<Scan> {
  const scan = newScan();
  for (
    const file of await productionFiles(
      new URL(`${name}/`, functionsDir),
      skipSupport,
    )
  ) {
    scanSource(await Deno.readTextFile(file), scan);
  }
  return scan;
}

const sorted = (xs: Iterable<string>) => [...xs].sort();

// Reasons a scan cannot be trusted for a directory (not drift: blind spots).
function blindSpots(name: string, got: Scan): string[] {
  const out: string[] = [];
  if (got.unrecognisedFrom > 0) {
    out.push(
      `${name}: ${got.unrecognisedFrom} .from(…) call(s) of a shape the scanner cannot read`,
    );
  }
  if (got.unrecognisedRpc > 0) {
    out.push(
      `${name}: ${got.unrecognisedRpc} rpc(…) call(s) whose name is not a literal`,
    );
  }
  if (got.rawPaths > 0) {
    out.push(
      `${name}: ${got.rawPaths} raw /rest/v1/ (not rpc) or /auth/v1/admin path(s) the scanner cannot attribute`,
    );
  }
  return out;
}

Deno.test("authority.json lists exactly the function directories", async () => {
  const table: Record<string, Authority> = JSON.parse(
    await Deno.readTextFile(new URL("authority.json", import.meta.url)),
  );
  delete (table as Record<string, unknown>)._comment;
  const dirs = await functionDirs();
  assert(
    JSON.stringify(sorted(Object.keys(table))) === JSON.stringify(dirs),
    `authority.json: ${sorted(Object.keys(table))} vs directories: ${dirs}`,
  );
});

Deno.test("each function has a written reason for the service key, and none is a copy", async () => {
  const table: Record<string, Authority> = JSON.parse(
    await Deno.readTextFile(new URL("authority.json", import.meta.url)),
  );
  delete (table as Record<string, unknown>)._comment;
  const reasons = Object.entries(table).map(([name, row]) => {
    const why = row.wideKeyReason?.trim() ?? "";
    assert(why.length >= 60, `${name}: no reason for the service key`);
    return why;
  });
  assert(reasons.length >= 5 && new Set(reasons).size === reasons.length);
});

Deno.test("what each function does with the service key equals the authority table", async () => {
  const table: Record<string, Authority> = JSON.parse(
    await Deno.readTextFile(new URL("authority.json", import.meta.url)),
  );
  delete (table as Record<string, unknown>)._comment;
  const problems: string[] = [];
  let sawTable = false;
  for (const name of await functionDirs()) {
    const want = table[name];
    if (!want) {
      problems.push(`${name}: missing from authority.json`);
      continue;
    }
    const got = await scanDir(name);
    problems.push(...blindSpots(name, got));

    // Tables whose names are in the code as literals.
    const declared = new Map(
      Object.entries(want.tables).map(([t, o]) => [t, new Set(o)]),
    );
    // Tables reached through `.from(<value>)`: the declared source says which
    // tables, and which operation each step performs (a step with
    // `nullify: true` updates, every other step deletes).
    let dynamicByTable = new Map<string, Set<string>>();
    if (got.dynamicFrom > 0) {
      if (!want.dynamicTablesFrom) {
        problems.push(
          `${name}: .from(<non-literal>) used but authority.json declares no dynamicTablesFrom`,
        );
      } else {
        const src = await Deno.readTextFile(
          new URL(`${name}/${want.dynamicTablesFrom}`, functionsDir),
        );
        dynamicByTable = contractOperations(src);
        if (dynamicByTable.size === 0) {
          problems.push(
            `${name}: no table steps found in ${want.dynamicTablesFrom}`,
          );
        }
        // The operations the code performs through `.from(<value>)` are
        // exactly the ones the steps imply (no insert, no select, nothing
        // missing).
        const implied = sorted(
          new Set([...dynamicByTable.values()].flatMap((s) => [...s])),
        ).join();
        if (implied !== sorted(got.dynamicOps).join()) {
          problems.push(
            `${name}: ${want.dynamicTablesFrom} steps imply ${implied} but the code does ${
              sorted(got.dynamicOps).join()
            } through .from(<non-literal>)`,
          );
        }
      }
    }
    for (const [t, ops] of got.tables) {
      sawTable = true;
      const w = declared.get(t);
      if (!w) {
        problems.push(
          `${name}: touches table ${t} (${sorted(ops)}) not in authority.json`,
        );
        continue;
      }
      for (const op of ops) {
        if (!w.has(op)) {
          problems.push(`${name}: ${t} now uses ${op}, not in authority.json`);
        }
      }
    }
    // Every declared table must still be reached, and with exactly the
    // operations listed: literal calls plus the declared source's steps.
    for (const [t, ops] of declared) {
      const actual = new Set([
        ...(got.tables.get(t) ?? []),
        ...(dynamicByTable.get(t) ?? []),
      ]);
      if (actual.size === 0) {
        problems.push(
          `${name}: authority.json lists ${t} but the code no longer touches it`,
        );
        continue;
      }
      for (const op of ops) {
        if (!actual.has(op)) {
          problems.push(
            `${name}: authority.json lists ${t} ${op} but the code does not do it`,
          );
        }
      }
      for (const op of dynamicByTable.get(t) ?? []) {
        if (!ops.has(op)) {
          problems.push(
            `${name}: ${want.dynamicTablesFrom} makes ${t} ${op}, not in authority.json`,
          );
        }
      }
    }
    // Dynamic tables must all be declared.
    for (const t of dynamicByTable.keys()) {
      if (!declared.has(t)) {
        problems.push(
          `${name}: ${want.dynamicTablesFrom} names table ${t} not in authority.json`,
        );
      }
    }

    if (JSON.stringify(sorted(got.rpc)) !== JSON.stringify(sorted(want.rpc))) {
      problems.push(
        `${name}: rpc in code ${sorted(got.rpc)} vs authority.json ${
          sorted(want.rpc)
        }`,
      );
    }
    if (got.authAdmin !== want.authAdmin) {
      problems.push(
        `${name}: authAdmin in code ${got.authAdmin} vs authority.json ${want.authAdmin}`,
      );
    }
  }
  assert(sawTable, "scanner saw no table call at all: the pattern is broken");
  assert(problems.length === 0, `authority drift:\n${problems.join("\n")}`);
});

Deno.test("_shared helpers make no table, rpc or admin calls of their own", async () => {
  const got = await scanDir("_shared", true);
  const problems = blindSpots("_shared", got);
  if (got.tables.size > 0) {
    problems.push(`_shared: table calls ${sorted(got.tables.keys())}`);
  }
  if (got.rpc.size > 0) problems.push(`_shared: rpc ${sorted(got.rpc)}`);
  if (got.authAdmin) problems.push("_shared: Auth admin use");
  if (got.dynamicFrom > 0) problems.push("_shared: .from(<value>) call");
  assert(
    problems.length === 0,
    `a shared helper acts on the database with the service key; list it per function instead:\n${
      problems.join("\n")
    }`,
  );
});

Deno.test("the scanner reads chains, rpc calls and admin use, and reports what it cannot read", () => {
  const scan = (src: string): Scan => {
    const s = newScan();
    scanSource(src, s);
    return s;
  };
  const a = scan(
    `sb\n  .from("t_one")\n  .upsert(row);\nsb.from("t_one").delete().eq("a", 1);`,
  );
  assert(
    sorted(a.tables.get("t_one")!).join() === "delete,upsert",
    "multi-line chain and second op",
  );
  assert(
    a.unrecognisedFrom === 0 && a.dynamicFrom === 0,
    "nothing unrecognised",
  );
  const b = scan(`await rpc("fn_a", {}); await rpc(\n "fn_b", {});`);
  assert(sorted(b.rpc).join() === "fn_a,fn_b", "rpc names incl. next-line");
  assert(scan(`c.auth.admin.deleteUser(id)`).authAdmin, "auth admin");
  const d = scan(`c.from(step.table).delete().eq("a", 1)`);
  assert(
    d.dynamicFrom === 1 && d.unrecognisedFrom === 0 &&
      sorted(d.dynamicOps).join() === "delete",
    "dynamic table with its operation",
  );
  assert(
    scan(`c.from("t_two").rpcLike(1)`).unrecognisedFrom === 1,
    "unrecognised op is reported",
  );
  assert(
    scan(`const rpc = async (name: string) => 1;`).rpc.size === 0,
    "a definition is not a call",
  );
  const helpers = scan(`Array.from(x); Uint8Array.from(y); Object.from(z)`);
  assert(
    helpers.dynamicFrom === 0 && helpers.unrecognisedFrom === 0,
    "platform .from helpers are not table accesses",
  );

  // Forms an earlier version missed (reviewer findings on PR 371).
  const typed = scan(
    `sb.from<Row>("t_typed").delete(); c.rpc<unknown>("fn_t")`,
  );
  assert(
    typed.tables.get("t_typed")?.has("delete") === true &&
      typed.rpc.has("fn_t"),
    "type arguments: .from<Row>( and rpc<T>(",
  );
  assert(
    scan(`c.auth\n  .admin\n  .deleteUser(id)`).authAdmin,
    "auth and admin on separate lines",
  );
  assert(
    scan(`const { admin } = c.auth; admin.deleteUser(id);`).authAdmin,
    "admin taken out of auth by destructuring",
  );
  assert(
    scan("const admin = c.auth.admin;").authAdmin,
    "admin stored in a variable",
  );
  assert(
    scan(`rpc(\`admin_\${op}\`)`).unrecognisedRpc === 1 &&
      scan(`rpc(name, {})`).unrecognisedRpc === 1,
    "a computed rpc name is reported",
  );
  assert(
    scan(`fetcher(new URL("/rest/v1/user_profiles", base), {})`).rawPaths ===
        1 &&
      scan(`fetch(x + "/auth/v1/admin/users")`).rawPaths === 1,
    "raw REST or Auth admin path is reported",
  );
  assert(
    scan(
      `new URL(\`/rest/v1/rpc/\${name}\`, base); new URL("/auth/v1/user", base)`,
    )
      .rawPaths === 0,
    "the rpc path and the user check are the known transport",
  );
  const commented = scan(
    `// c.from("ghost").delete()\n/* c.rpc("ghost_fn") */ const u = "https://x.test/a";`,
  );
  assert(
    commented.tables.size === 0 && commented.rpc.size === 0,
    "comments are not code",
  );
  assert(
    scan(`const s = "a // b"; sb.from("t_str").delete();`).tables.has("t_str"),
    "// inside a string does not hide the rest of the line",
  );
  assert(
    scan(`const g = "/rest/*"; sb.from("t_glob").delete();`).tables.has(
      "t_glob",
    ),
    "/* inside a string does not open a comment",
  );

  // The cleanup contract decides the operation per table (bot review finding).
  const ops = contractOperations(
    `export const steps = [
      { label: "a", table: "t_a", column: "c", nullify: true },
      { label: "b", table: "t_a", column: "d" },
      { label: "c", table: "t_c", column: "c" },
      // { label: "x", table: "t_comment", column: "c" },
    ];
    export type Step = { table: string };`,
  );
  assert(
    sorted(ops.get("t_a") ?? []).join() === "delete,update" &&
      sorted(ops.get("t_c") ?? []).join() === "delete" &&
      !ops.has("t_comment") && ops.size === 2,
    "operations per table come from nullify; comments and types are ignored",
  );
});
