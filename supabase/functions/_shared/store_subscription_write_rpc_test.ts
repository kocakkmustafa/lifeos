// LIFE-192 slice 3b: apple-asn-v2 and google-rtdn write a subscriptions row
// through one narrow SECURITY DEFINER RPC
// (supabase/migrations/20261216800000_store_subscription_write.sql). The SQL
// cannot run here (supabase/tests/store_subscription_write_contract.sql runs
// it against a local stack), so this test keeps the migration's shape pinned.
// Needs read access:
//   deno test --allow-read=supabase/functions,supabase/migrations/20261216800000_store_subscription_write.sql supabase/functions/_shared/store_subscription_write_rpc_test.ts
const migrationUrl = new URL(
  "../../migrations/20261216800000_store_subscription_write.sql",
  import.meta.url,
);

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

/** SQL with `--` line comments removed and whitespace collapsed. */
function normalizeSql(sql: string): string {
  return sql.split("\n").map((l) => l.replace(/--.*$/, "")).join("\n")
    .replace(/\s+/g, " ").trim();
}

/** The columns the function may write, besides user_id (owner rule). */
const KEPT_UNLESS_PRESENT = [
  "product_id",
  "tier",
  "period",
  "status",
  "latest_transaction_id",
  "environment",
  "expires_at",
  "grace_period_expires_at",
  "auto_renew",
  "last_notification_type",
  "last_notification_subtype",
  "last_notification_at",
  "store_event_at",
  "raw_payload",
];

Deno.test("the write RPC is a pinned-path definer, closed to clients, 22023 for a non-object or an unknown key", async () => {
  const norm = normalizeSql(await Deno.readTextFile(migrationUrl));
  const need = [
    "create function public.store_subscription_write(p_row jsonb) returns text language plpgsql security definer set search_path = ''",
    "revoke all on function public.store_subscription_write(jsonb) from public, anon, authenticated;",
    "grant execute on function public.store_subscription_write(jsonb) to service_role;",
    "if p_row is null or jsonb_typeof(p_row) <> 'object' or exists ( select 1 from jsonb_object_keys(p_row) as k(key) where k.key not in ('user_id', 'store', 'product_id', 'tier', 'period', 'status', 'original_transaction_id', 'latest_transaction_id', 'environment', 'expires_at', 'grace_period_expires_at', 'auto_renew', 'last_notification_type', 'last_notification_subtype', 'last_notification_at', 'store_event_at', 'raw_payload') ) then",
    "using errcode = '22023';",
    "r := jsonb_populate_record(null::public.subscriptions, p_row);",
  ];
  for (const fragment of need) {
    assert(norm.includes(fragment), `migration lacks: ${fragment}`);
  }
  const created = [
    ...norm.matchAll(/create (?:or replace )?function (\S+?)\(/g),
  ].map((m) => m[1]);
  assert(
    created.join() === "public.store_subscription_write",
    `migration creates ${created}, expected only public.store_subscription_write`,
  );
  assert(
    !/grant execute[^;]*\bto\b[^;]*\b(anon|authenticated|public)\b/.test(norm),
    "no client grant",
  );
  assert(
    !/\b(delete|truncate|merge)\b/i.test(norm),
    "unexpected data statement in the write migration",
  );
  assert(
    (norm.match(/\binsert into\b/gi) ?? []).length === 1,
    "exactly one INSERT",
  );
  assert(
    (norm.match(/\bupdate public\./gi) ?? []).length === 1,
    "exactly one UPDATE",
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
        /on function public\.store_subscription_write\(jsonb\)/g,
        "",
      ),
    ),
    "privileges change only on the write function",
  );
});

// The meaning of today's PostgREST pair: insert-if-absent, then a key that is
// present is written and an absent key keeps the stored value; user_id only
// by the first-owner rule (never by the key rule: an owner-less write must not
// clear the owner, YENI-62).
Deno.test("the write RPC inserts if absent, then updates only the given keys, user_id by the first-owner rule", async () => {
  const norm = normalizeSql(await Deno.readTextFile(migrationUrl));
  assert(
    norm.includes("on conflict (store, original_transaction_id) do nothing;"),
    "insert must be ON CONFLICT (store, original_transaction_id) DO NOTHING",
  );
  assert(
    norm.includes(
      "case when p_row ? 'auto_renew' then r.auto_renew else true end",
    ),
    "an absent auto_renew must insert the column default (true)",
  );
  for (const col of KEPT_UNLESS_PRESENT) {
    assert(
      norm.includes(
        `${col} = case when p_row ? '${col}' then r.${col} else s.${col} end`,
      ),
      `update of ${col} must keep the stored value when the key is absent`,
    );
  }
  const sets = norm.slice(
    norm.indexOf("update public.subscriptions s set"),
    norm.indexOf(" where s.store = r.store"),
  );
  const assigned = [...sets.matchAll(/(?:set|,) (\w+) = /g)].map((m) => m[1])
    .sort();
  assert(
    assigned.join() === ["user_id", ...KEPT_UNLESS_PRESENT].sort().join(),
    `update assigns {${assigned}}`,
  );
  assert(
    norm.includes("user_id = coalesce(r.user_id, s.user_id),"),
    "user_id is written only when an owner is given",
  );
  assert(
    !norm.includes("p_row ? 'user_id'"),
    "user_id must not follow the present-key rule",
  );
  assert(
    norm.includes(
      "where s.store = r.store and s.original_transaction_id = r.original_transaction_id and (r.user_id is null or s.user_id is null or s.user_id = r.user_id);",
    ),
    "update matches only an unowned row or the same owner when an owner is given",
  );
  assert(
    norm.includes(
      "return case when r.user_id is not null then 'owner_conflict' else 'row_vanished' end;",
    ),
    "0 rows: owner_conflict with an owner, row_vanished without",
  );
  assert(
    !/\bexception when\b/i.test(norm),
    "no EXCEPTION block (SQLSTATE passes through)",
  );
});

// ─── Callers (slice 3b, functions) ──────────────────────────────────────────

/** Comments out, so prose cannot satisfy or fail a scan. */
function stripTsComments(src: string): string {
  return src.replace(/\/\*[\s\S]*?\*\//g, "").replace(
    /(^|[^:])\/\/.*$/gm,
    "$1",
  );
}

async function productionCode(dir: string): Promise<string> {
  let all = "";
  for await (const e of Deno.readDir(new URL(`../${dir}/`, import.meta.url))) {
    if (e.isFile && e.name.endsWith(".ts") && !e.name.endsWith("_test.ts")) {
      all += stripTsComments(
        await Deno.readTextFile(
          new URL(`../${dir}/${e.name}`, import.meta.url),
        ),
      );
    }
  }
  return all;
}

const CALLERS = {
  "apple-asn-v2": "apple-asn-v2/subscription_write.ts",
  "google-rtdn": "google-rtdn/subscription_write.ts",
};

Deno.test("apple-asn-v2 and google-rtdn no longer touch public.subscriptions with table calls", async () => {
  for (const dir of Object.keys(CALLERS)) {
    const src = await productionCode(dir);
    assert(
      !/\.from\s*(?:<[^>]*>)?\(\s*["']subscriptions["']/.test(src),
      `${dir} still calls .from("subscriptions")`,
    );
  }
});

// PostgREST resolves an RPC by its argument NAMES (slice-1 review P2): a
// misspelt key is PGRST202 at run time and every write fails closed (500).
Deno.test("each function calls store_subscription_write once, with { p_row: row } only", async () => {
  for (const [dir, file] of Object.entries(CALLERS)) {
    const all = await productionCode(dir);
    const calls = [
      ...all.matchAll(
        /\.rpc\s*(?:<[^>]*>)?\(\s*["']store_subscription_write["']\s*,\s*\{([^}]*)\}/g,
      ),
    ];
    assert(
      calls.length === 1,
      `${dir}: ${calls.length} write calls, expected 1`,
    );
    assert(
      calls[0][1].replace(/\s+/g, "") === "p_row:row",
      `${dir} passes {${calls[0][1]}}, expected { p_row: row }`,
    );
    const own = stripTsComments(
      await Deno.readTextFile(new URL(`../${file}`, import.meta.url)),
    );
    assert(
      own.includes('rpc("store_subscription_write"'),
      `${file} must hold the call`,
    );
    assert(
      own.includes("readStoreWriteAnswer("),
      `${file} must read the answer with readStoreWriteAnswer`,
    );
  }
});
