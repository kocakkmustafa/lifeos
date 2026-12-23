// LIFE-192 slice 3a: apple-asn-v2 /verify (and google-rtdn /verify, L2-181)
// binds the owner of an unowned row
// through one narrow SECURITY DEFINER RPC
// (supabase/migrations/20261216700000_store_subscription_bind_owner.sql), not a
// `.from("subscriptions").update({ user_id })` chain. The SQL cannot run here,
// so this test keeps the caller and the migration from drifting apart.
// Needs read access:
//   deno test --allow-read=supabase/functions,supabase/migrations/20261216700000_store_subscription_bind_owner.sql supabase/functions/_shared/store_subscription_bind_owner_rpc_test.ts
const migrationUrl = new URL(
  "../../migrations/20261216700000_store_subscription_bind_owner.sql",
  import.meta.url,
);
const CALLERS = [
  ["apple-asn-v2/index.ts", "apple"],
  ["google-rtdn/index.ts", "google"],
] as const;

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

/** SQL with `--` line comments removed and whitespace collapsed. */
function normalizeSql(sql: string): string {
  return sql.split("\n").map((l) => l.replace(/--.*$/, "")).join("\n")
    .replace(/\s+/g, " ").trim();
}

/** Comments out, so prose cannot satisfy or fail a scan. */
function stripTsComments(src: string): string {
  return src.replace(/\/\*[\s\S]*?\*\//g, "").replace(
    /(^|[^:])\/\/.*$/gm,
    "$1",
  );
}

async function code(f: string): Promise<string> {
  return stripTsComments(
    await Deno.readTextFile(new URL(`../${f}`, import.meta.url)),
  );
}

for (const [CALLER, STORE] of CALLERS) {
  Deno.test(`${CALLER} no longer writes user_id through .update({ user_id })`, async () => {
    assert(
      !/\.update\s*\(\s*\{\s*user_id\s*:/.test(await code(CALLER)),
      `${CALLER} still binds the owner with .update({ user_id: ... })`,
    );
  });

  // PostgREST resolves an RPC by its argument NAMES (slice-1 review P2): a
  // misspelt key is PGRST202 at run time and /verify fails closed (500).
  Deno.test(`${CALLER} calls store_subscription_bind_owner once, store ${STORE}, with the migration's parameter names`, async () => {
    const calls = [
      ...(await code(CALLER)).matchAll(
        /\.rpc\s*(?:<[^>]*>)?\(\s*["']store_subscription_bind_owner["']\s*,\s*\{([^}]*)\}/g,
      ),
    ];
    assert(calls.length === 1, `${calls.length} bind calls, expected 1`);
    const body = calls[0][1];
    const keys = [...body.matchAll(/\b(\w+)\s*:/g)].map((k) => k[1]).sort();
    assert(
      keys.join(",") === "p_otid,p_store,p_user",
      `${CALLER} passes {${keys}}, migration expects {p_otid,p_store,p_user}`,
    );
    assert(
      body.match(/p_store\s*:\s*["'](\w+)["']/)?.[1] === STORE,
      `must bind store '${STORE}'`,
    );
  });

  // Review P3: only a boolean answer is a verdict; anything else must throw
  // (a 500 the store retries), never become a 403 owner_conflict.
  Deno.test(`${CALLER} maps true → bound, false → owner_conflict and throws otherwise`, async () => {
    const src = await code(CALLER);
    assert(/data\s*===\s*true/.test(src), "true must map to bound");
    assert(/data\s*===\s*false/.test(src), "false must map to owner_conflict");
    assert(
      /owner_bind_failed: unexpected answer/.test(src),
      "a non-boolean answer must throw owner_bind_failed",
    );
  });
}

Deno.test("the bind RPC is a pinned-path definer, closed to clients, one UPDATE of user_id, 22023 for bad input", async () => {
  const norm = normalizeSql(await Deno.readTextFile(migrationUrl));
  const need = [
    "create function public.store_subscription_bind_owner(p_store text, p_otid text, p_user uuid) returns boolean language plpgsql security definer set search_path = ''",
    "revoke all on function public.store_subscription_bind_owner(text, text, uuid) from public, anon, authenticated;",
    "grant execute on function public.store_subscription_bind_owner(text, text, uuid) to service_role;",
    "if coalesce(p_store, '') not in ('apple', 'google') or coalesce(p_otid, '') = '' or p_user is null then",
    "using errcode = '22023';",
    "update public.subscriptions s set user_id = p_user where s.store = p_store and s.original_transaction_id = p_otid and (s.user_id is null or s.user_id = p_user);",
    "return found;",
  ];
  for (const fragment of need) {
    assert(norm.includes(fragment), `migration lacks: ${fragment}`);
  }
  const created = [
    ...norm.matchAll(/create (?:or replace )?function (\S+?)\(/g),
  ].map((m) => m[1]);
  assert(
    created.join() === "public.store_subscription_bind_owner",
    `migration creates ${created}, expected only public.store_subscription_bind_owner`,
  );
  assert(
    !/grant execute[^;]*\bto\b[^;]*\b(anon|authenticated|public)\b/.test(norm),
    "no client grant",
  );
  // Exactly one data statement (the bind UPDATE); no insert/delete/truncate.
  assert(
    !/\b(insert|delete|truncate|merge)\b/i.test(norm),
    "unexpected data statement in the bind migration",
  );
  assert(
    (norm.match(/\bupdate\b/gi) ?? []).length === 1,
    "exactly one UPDATE (the bind)",
  );
  assert(
    !/\bexecute\s+(format|'|\w+\s*;)/i.test(
      norm.replace(/grant execute|revoke all/gi, ""),
    ),
    "no dynamic SQL",
  );
  assert(
    !/\b(alter|drop|create)\s+(table|policy|view|trigger|index)\b/i.test(norm),
    "no table, policy, view, trigger or index change",
  );
  assert(
    !/(grant|revoke)[^;]*\bon (table )?public\.\w+/.test(
      norm.replace(
        /on function public\.store_subscription_bind_owner\(text, text, uuid\)/g,
        "",
      ),
    ),
    "privileges change only on the bind function",
  );
});
