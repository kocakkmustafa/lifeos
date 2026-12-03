// LIFE-192: the authority table (authority.json) matches what the code does.
// Per function: the tables it touches and with which operations, the RPCs it
// calls, and whether it uses the Auth admin API. A new table, operation or RPC
// in the code, or a stale line in the table, fails this test, so a widening of
// what a function does with the service key cannot go unreviewed.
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
};

const OPS = "select|insert|upsert|update|delete";
// `.from("table")` followed (possibly on the next line) by a data operation.
const literalChain = new RegExp(
  `\\.from\\(\\s*["']([a-z_][a-z0-9_]*)["']\\s*\\)\\s*\\.(${OPS})\\(`,
  "g",
);
// Any `.from(` that is not a platform helper such as `Array.from(` or
// `Uint8Array.from(`; those are not table accesses.
const anyFrom = /(?<!Array|Object|Buffer)\.from\(/g;
const literalFrom = /\.from\(\s*["'][a-z_][a-z0-9_]*["']\s*\)/g;
const rpcCall = /\brpc\(\s*["']([a-z_][a-z0-9_]*)["']/g;
const authAdminUse = /\.auth\.admin\./;
const contractTable = /\btable:\s*["']([a-z_][a-z0-9_]*)["']/g;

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
  unrecognisedFrom: number;
};

export function scanSource(text: string, into: Scan): void {
  for (const m of text.matchAll(literalChain)) {
    const ops = into.tables.get(m[1]) ?? new Set<string>();
    ops.add(m[2]);
    into.tables.set(m[1], ops);
  }
  for (const m of text.matchAll(rpcCall)) into.rpc.add(m[1]);
  if (authAdminUse.test(text)) into.authAdmin = true;
  const all = [...text.matchAll(anyFrom)].length;
  const literal = [...text.matchAll(literalFrom)].length;
  const chained = [...text.matchAll(literalChain)].length;
  // `.from(<non-literal>)`: table names come from elsewhere (declared source).
  into.dynamicFrom += all - literal;
  // A literal `.from("x")` that no recognised operation follows: the scanner
  // would silently miss what it does, so it is reported instead.
  into.unrecognisedFrom += literal - chained;
}

async function scanFunction(name: string): Promise<Scan> {
  const scan: Scan = {
    tables: new Map(),
    rpc: new Set(),
    authAdmin: false,
    dynamicFrom: 0,
    unrecognisedFrom: 0,
  };
  for (const file of await productionFiles(new URL(`${name}/`, functionsDir))) {
    scanSource(await Deno.readTextFile(file), scan);
  }
  return scan;
}

const sorted = (xs: Iterable<string>) => [...xs].sort();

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
    const got = await scanFunction(name);
    if (got.unrecognisedFrom > 0) {
      problems.push(
        `${name}: ${got.unrecognisedFrom} .from("…") call(s) with no recognised operation after it; the scanner cannot see what they do`,
      );
    }

    // Tables whose names are in the code as literals.
    const declared = new Map(
      Object.entries(want.tables).map(([t, o]) => [t, new Set(o)]),
    );
    let dynamicTables = new Set<string>();
    if (got.dynamicFrom > 0) {
      if (!want.dynamicTablesFrom) {
        problems.push(
          `${name}: .from(<non-literal>) used but authority.json declares no dynamicTablesFrom`,
        );
      } else {
        const src = await Deno.readTextFile(
          new URL(`${name}/${want.dynamicTablesFrom}`, functionsDir),
        );
        dynamicTables = new Set(
          [...src.matchAll(contractTable)].map((m) => m[1]),
        );
        if (dynamicTables.size === 0) {
          problems.push(
            `${name}: no table names found in ${want.dynamicTablesFrom}`,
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
    // Every declared table must still be reached, by literal or by the declared source.
    for (const [t, ops] of declared) {
      const seenLiteral = got.tables.get(t);
      if (!seenLiteral && !dynamicTables.has(t)) {
        problems.push(
          `${name}: authority.json lists ${t} but the code no longer touches it`,
        );
        continue;
      }
      if (seenLiteral) {
        for (const op of ops) {
          const covered = seenLiteral.has(op) ||
            (dynamicTables.has(t) && (op === "delete" || op === "update"));
          if (!covered) {
            problems.push(
              `${name}: authority.json lists ${t} ${op} but the code does not do it`,
            );
          }
        }
      } else {
        for (const op of ops) {
          if (op !== "delete" && op !== "update") {
            problems.push(
              `${name}: ${t} comes from ${want.dynamicTablesFrom}, which only deletes/updates, not ${op}`,
            );
          }
        }
      }
    }
    // Dynamic tables must all be declared.
    for (const t of dynamicTables) {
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

Deno.test("the scanner reads chains, rpc calls and admin use, and reports what it cannot read", () => {
  const scan = (src: string): Scan => {
    const s: Scan = {
      tables: new Map(),
      rpc: new Set(),
      authAdmin: false,
      dynamicFrom: 0,
      unrecognisedFrom: 0,
    };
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
  assert(
    scan(`c.from(step.table).delete()`).dynamicFrom === 1,
    "dynamic table",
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
});
