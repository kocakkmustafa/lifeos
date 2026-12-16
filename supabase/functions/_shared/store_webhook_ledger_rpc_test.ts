// LIFE-192: the store webhook ledger (public.webhook_events) is reached through
// four narrow SECURITY DEFINER RPCs
// (supabase/migrations/20261216100000_store_webhook_ledger_rpc.sql), not table
// DML. The SQL cannot be executed here, so this test keeps the two Edge
// Functions and the migration from drifting apart: no `.from("webhook_events")`
// is left in either index.ts, every ledger `rpc("...")` name is a function the
// migration creates, and the privilege shape lines are present.
// Needs read access:
//   deno test --allow-read=supabase/functions,supabase/migrations/20261216100000_store_webhook_ledger_rpc.sql supabase/functions/_shared/store_webhook_ledger_rpc_test.ts
const migrationUrl = new URL(
  "../../migrations/20261216100000_store_webhook_ledger_rpc.sql",
  import.meta.url,
);
const indexFiles = ["apple-asn-v2/index.ts", "google-rtdn/index.ts"];

const rpcNames = [
  "webhook_event_insert",
  "webhook_event_outcome",
  "webhook_event_release",
  "webhook_event_settle",
];

const signatures: Record<string, string> = {
  webhook_event_insert:
    "(p_store text, p_event_id text, p_user_id uuid, p_original_transaction_id text, p_notification_type text, p_outcome text, p_environment text, p_detail jsonb, p_redrive_payload jsonb) returns void",
  webhook_event_outcome: "(p_store text, p_event_id text) returns text",
  webhook_event_release: "(p_store text, p_event_id text) returns void",
  webhook_event_settle:
    "(p_store text, p_event_id text, p_outcome text) returns void",
};

const argTypes: Record<string, string> = {
  webhook_event_insert:
    "text, text, uuid, text, text, text, text, jsonb, jsonb",
  webhook_event_outcome: "text, text",
  webhook_event_release: "text, text",
  webhook_event_settle: "text, text, text",
};

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

/** SQL with `--` line comments removed and whitespace collapsed. */
export function normalizeSql(sql: string): string {
  return sql.split("\n").map((l) => l.replace(/--.*$/, "")).join("\n")
    .replace(/\s+/g, " ").trim();
}

/** Same for TypeScript: comments out, so prose cannot satisfy or fail a scan. */
function stripTsComments(src: string): string {
  return src.replace(/\/\*[\s\S]*?\*\//g, "").replace(
    /(^|[^:])\/\/.*$/gm,
    "$1",
  );
}

Deno.test("neither index.ts reads or writes webhook_events through .from()", async () => {
  for (const f of indexFiles) {
    const code = stripTsComments(
      await Deno.readTextFile(new URL(`../${f}`, import.meta.url)),
    );
    assert(
      !/\.from\s*(<[^>]*>)?\(\s*["'`]webhook_events["'`]/.test(code),
      `${f} still calls .from("webhook_events")`,
    );
  }
});

Deno.test("every ledger rpc name in the two index.ts files is a function the migration creates", async () => {
  const sql = normalizeSql(await Deno.readTextFile(migrationUrl));
  const created = [...sql.matchAll(/create function public\.(\w+)\(/g)]
    .map((m) => m[1]).sort();
  assert(
    JSON.stringify(created) === JSON.stringify([...rpcNames].sort()),
    `migration creates ${created}, expected ${[...rpcNames].sort()}`,
  );
  const used = new Set<string>();
  for (const f of indexFiles) {
    const code = stripTsComments(
      await Deno.readTextFile(new URL(`../${f}`, import.meta.url)),
    );
    const names = [
      ...code.matchAll(/\.rpc\s*(?:<[^>]*>)?\(\s*["']([a-z_0-9]+)["']/g),
    ]
      .map((m) => m[1]).filter((n) => n.startsWith("webhook_event_"));
    assert(names.length > 0, `${f} calls no webhook_event_* rpc`);
    for (const n of names) {
      assert(created.includes(n), `${f} calls ${n}, migration lacks it`);
      used.add(n);
    }
  }
  assert(
    JSON.stringify([...used].sort()) === JSON.stringify([...rpcNames].sort()),
    `index.ts files use ${[...used].sort()}, expected ${[...rpcNames].sort()}`,
  );
});

// Review P2: PostgREST resolves an RPC by its argument NAMES; a misspelt key
// is PGRST202 at run time and the ledger silently goes "unknown".
Deno.test("every ledger rpc call passes exactly the migration's parameter names", async () => {
  const expected: Record<string, string> = {};
  for (const name of rpcNames) {
    expected[name] = [...signatures[name].matchAll(/(p_\w+) \w+/g)]
      .map((m) => m[1]).sort().join(",");
  }
  let calls = 0;
  for (const f of indexFiles) {
    const code = stripTsComments(
      await Deno.readTextFile(new URL(`../${f}`, import.meta.url)),
    );
    for (
      const m of code.matchAll(
        /\.rpc\s*(?:<[^>]*>)?\(\s*["'](webhook_event_\w+)["']\s*(?:,\s*\{([^}]*)\})?/g,
      )
    ) {
      calls++;
      const keys = [...(m[2] ?? "").matchAll(/\b(\w+)\s*:/g)]
        .map((k) => k[1]).sort().join(",");
      assert(
        keys === expected[m[1]],
        `${f} ${m[1]} passes {${keys}}, migration expects {${expected[m[1]]}}`,
      );
    }
  }
  assert(calls === 8, `expected 8 ledger rpc calls, found ${calls}`);
});

Deno.test("the ledger RPCs are pinned-path definers, closed to clients, with 22023 for bad input", async () => {
  const sql = await Deno.readTextFile(migrationUrl);
  const norm = normalizeSql(sql);
  for (const name of rpcNames) {
    const need = [
      `create function public.${name}${
        signatures[name]
      } language plpgsql security definer set search_path = ''`,
      `revoke all on function public.${name}(${
        argTypes[name]
      }) from public, anon, authenticated;`,
      `grant execute on function public.${name}(${
        argTypes[name]
      }) to service_role;`,
    ];
    for (const fragment of need) {
      assert(norm.includes(fragment), `migration lacks: ${fragment}`);
    }
  }
  assert(
    (norm.match(/p_store not in \('apple', 'google'\)/g) ?? []).length === 4,
    "each function must check p_store in ('apple','google')",
  );
  assert(
    (norm.match(/using errcode = '22023'/g) ?? []).length >= 4,
    "22023 for bad input in every function",
  );
  assert(
    !/\bexecute\b[^;]*\bformat\b|\bexecute '/i.test(
      norm.replace(/grant execute|EXECUTE on/gi, ""),
    ),
    "no dynamic SQL",
  );
  assert(
    !/grant execute[^;]*\bto\b[^;]*\b(anon|authenticated|public)\b/.test(norm),
    "no client grant",
  );
  assert(
    !/\b(insert|update|delete)\b[^;]*\bpublic\.(subscriptions|households)\b/
      .test(norm),
    "ledger migration touches only webhook_events",
  );
  // No data statement outside the function bodies, no table grant change.
  const outside = norm.replace(/as \$\$ .*? \$\$;/g, "");
  assert(
    !/\b(insert|update|delete)\b/i.test(outside),
    "data statement outside a function body",
  );
  assert(
    !/(grant|revoke)[^;]*\bon (table )?public\.webhook_events\b/.test(norm),
    "table privileges must not change in this slice",
  );
});

Deno.test("the bodies are the literal PostgREST statements", async () => {
  const norm = normalizeSql(await Deno.readTextFile(migrationUrl));
  const need = [
    "insert into public.webhook_events (store, event_id, user_id, original_transaction_id, notification_type, outcome, environment, detail, redrive_payload) values (p_store, p_event_id, p_user_id, p_original_transaction_id, p_notification_type, p_outcome, p_environment, p_detail, p_redrive_payload);",
    "select outcome into v_outcome from public.webhook_events where store = p_store and event_id = p_event_id;",
    "delete from public.webhook_events where store = p_store and event_id = p_event_id;",
    "update public.webhook_events set outcome = p_outcome where store = p_store and event_id = p_event_id;",
  ];
  for (const fragment of need) {
    assert(norm.includes(fragment), `migration lacks: ${fragment}`);
  }
});
