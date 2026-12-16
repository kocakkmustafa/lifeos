// LIFE-192 slice 2: the two store webhooks read a subscriptions row through
// one narrow SECURITY DEFINER RPC
// (supabase/migrations/20261216400000_store_subscription_lookup.sql), not a
// `.from("subscriptions").select(...)` chain. The SQL cannot run here, so this
// test keeps the two Edge Functions and the migration from drifting apart.
// Needs read access:
//   deno test --allow-read=supabase/functions,supabase/migrations/20261216400000_store_subscription_lookup.sql supabase/functions/_shared/store_subscription_lookup_rpc_test.ts
const migrationUrl = new URL(
  "../../migrations/20261216400000_store_subscription_lookup.sql",
  import.meta.url,
);
const callers: Record<string, string> = {
  "apple-asn-v2/index.ts": "apple",
  "google-rtdn/index.ts": "google",
};

const RESULT_COLUMNS =
  "user_id uuid, store_event_at timestamptz, last_notification_at timestamptz, last_notification_type text, status text, tier text, period text, product_id text, expires_at timestamptz";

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

Deno.test("neither index.ts reads subscriptions through .from().select()", async () => {
  for (const f of Object.keys(callers)) {
    assert(
      !/\.from\s*(<[^>]*>)?\(\s*["'`]subscriptions["'`]\s*\)\s*\.select\s*\(/
        .test(await code(f)),
      `${f} still reads .from("subscriptions").select(...)`,
    );
  }
});

// PostgREST resolves an RPC by its argument NAMES (slice-1 review P2): a
// misspelt key is PGRST202 at run time and the lookup fails closed (500).
Deno.test("each index.ts calls store_subscription_lookup once with its own store and the migration's parameter names", async () => {
  for (const [f, store] of Object.entries(callers)) {
    const calls = [
      ...(await code(f)).matchAll(
        /\.rpc\s*(?:<[^>]*>)?\(\s*["']store_subscription_lookup["']\s*,\s*\{([^}]*)\}/g,
      ),
    ];
    assert(
      calls.length === 1,
      `${f}: ${calls.length} lookup calls, expected 1`,
    );
    const body = calls[0][1];
    const keys = [...body.matchAll(/\b(\w+)\s*:/g)].map((k) => k[1]).sort();
    assert(
      keys.join(",") === "p_otid,p_store",
      `${f} passes {${keys}}, migration expects {p_otid,p_store}`,
    );
    assert(
      new RegExp(`p_store\\s*:\\s*["']${store}["']`).test(body),
      `${f} must look up store '${store}'`,
    );
  }
});

Deno.test("the lookup RPC is a stable pinned-path definer, closed to clients, with 22023 for bad input", async () => {
  const norm = normalizeSql(await Deno.readTextFile(migrationUrl));
  const need = [
    `create function public.store_subscription_lookup(p_store text, p_otid text) returns table (${RESULT_COLUMNS}) language plpgsql stable security definer set search_path = ''`,
    "revoke all on function public.store_subscription_lookup(text, text) from public, anon, authenticated;",
    "grant execute on function public.store_subscription_lookup(text, text) to service_role;",
    "if coalesce(p_store, '') not in ('apple', 'google') or coalesce(p_otid, '') = '' then",
    "using errcode = '22023';",
    "return query select s.user_id, s.store_event_at, s.last_notification_at, s.last_notification_type, s.status, s.tier, s.period, s.product_id, s.expires_at from public.subscriptions s where s.store = p_store and s.original_transaction_id = p_otid;",
  ];
  for (const fragment of need) {
    assert(norm.includes(fragment), `migration lacks: ${fragment}`);
  }
  const created = [
    ...norm.matchAll(/create (?:or replace )?function (\S+?)\(/g),
  ]
    .map((m) => m[1]);
  assert(
    created.join() === "public.store_subscription_lookup",
    `migration creates ${created}, expected only public.store_subscription_lookup`,
  );
  assert(
    !/grant execute[^;]*\bto\b[^;]*\b(anon|authenticated|public)\b/.test(norm),
    "no client grant",
  );
  // Read only: no data statement anywhere, no dynamic SQL, no table,
  // policy or privilege change outside the one function's EXECUTE.
  assert(
    !/\b(insert|update|delete|truncate|merge)\b/i.test(norm),
    "data statement in a read-only lookup migration",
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
        /on function public\.store_subscription_lookup\(text, text\)/g,
        "",
      ),
    ),
    "privileges change only on the lookup function",
  );
});
