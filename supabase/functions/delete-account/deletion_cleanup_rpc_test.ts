// LIFE-192: the delete-account cleanup runs inside one SECURITY DEFINER RPC
// (supabase/migrations/20261214010000_delete_account_cleanup_rpc.sql, replaced
// by later migrations that redefine it, e.g. 20261216000000 for YENI-72). The
// SQL cannot be executed here, so this test is the guard that keeps the
// function's LATEST definition and cleanupSteps (deletion_contract.ts) from
// drifting apart: every label has exactly one `when` branch holding exactly
// the statement its step implies, there is no extra branch, and the privilege
// shape lines are present. A redefining migration may only redefine the
// function (no statement that changes rows when it is applied).
// Needs read access to the migrations directory:
//   deno test --allow-read=supabase/migrations ...
import { cleanupSteps } from "./deletion_contract.ts";

const migrationsDir = new URL("../../migrations/", import.meta.url);

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const squash = (s: string) => s.replace(/\s+/g, " ").trim();

/** SQL with `--` line comments removed and whitespace collapsed. */
export function normalizeSql(sql: string): string {
  return squash(sql.split("\n").map((l) => l.replace(/--.*$/, "")).join("\n"));
}

const definesCleanup =
  /\bcreate (or replace )?function public\.delete_account_cleanup_step\(/;

/** Every migration that (re)defines the cleanup RPC, in apply order. */
export async function cleanupMigrations(): Promise<
  { name: string; sql: string }[]
> {
  const out: { name: string; sql: string }[] = [];
  for await (const entry of Deno.readDir(migrationsDir)) {
    if (!entry.isFile || !entry.name.endsWith(".sql")) continue;
    const sql = await Deno.readTextFile(new URL(entry.name, migrationsDir));
    if (definesCleanup.test(normalizeSql(sql))) {
      out.push({ name: entry.name, sql });
    }
  }
  return out.sort((a, b) => (a.name < b.name ? -1 : a.name > b.name ? 1 : 0));
}

async function latestCleanupSql(): Promise<string> {
  const all = await cleanupMigrations();
  assert(all.length > 0, "no migration defines delete_account_cleanup_step");
  return all[all.length - 1].sql;
}

/** The `when '<label>' then <statements>` branches of the cleanup `case`. */
export function branches(sql: string): Map<string, string[]> {
  const norm = normalizeSql(sql);
  const body = /\bcase p_step (.*?) end case;/.exec(norm)?.[1] ?? "";
  const out = new Map<string, string[]>();
  for (
    const m of body.matchAll(/when '([^']*)' then (.*?)(?= when '| else |$)/g)
  ) {
    const list = out.get(m[1]) ?? [];
    list.push(m[2].trim());
    out.set(m[1], list);
  }
  return out;
}

export function expectedStatement(
  step: (typeof cleanupSteps)[number],
): string {
  if ("statement" in step) return step.statement;
  return "nullify" in step
    ? `update public.${step.table} set ${step.column} = null where ${step.column} = p_user;`
    : `delete from public.${step.table} where ${step.column} = p_user;`;
}

/**
 * What is left of a migration once the function body ($$...$$) is cut out,
 * split into top-level statements.
 */
export function topLevelStatements(sql: string): string[] {
  const norm = normalizeSql(sql).replace(/\$\$.*?\$\$/g, () => "$$BODY$$");
  return norm.split(";").map((s) => s.trim()).filter((s) => s.length > 0);
}

Deno.test("the cleanup RPC has exactly one branch per cleanupSteps label, with the step's statement", async () => {
  const found = branches(await latestCleanupSql());
  const labels = cleanupSteps.map((s) => s.label);
  assert(
    JSON.stringify([...found.keys()].sort()) ===
      JSON.stringify([...labels].sort()),
    `SQL branches ${[...found.keys()].sort()} vs cleanupSteps ${
      [...labels].sort()
    }`,
  );
  for (const step of cleanupSteps) {
    const bodies = found.get(step.label) ?? [];
    assert(bodies.length === 1, `${step.label}: ${bodies.length} branches`);
    assert(
      bodies[0] === expectedStatement(step),
      `${step.label}: SQL has "${bodies[0]}", expected "${
        expectedStatement(step)
      }"`,
    );
  }
});

Deno.test("the cleanup RPC is a pinned-path definer, closed to clients, with errors for bad input", async () => {
  const sql = await latestCleanupSql();
  const norm = normalizeSql(sql);
  const need = [
    "function public.delete_account_cleanup_step(p_user uuid, p_step text) returns void language plpgsql security definer set search_path = ''",
    "revoke all on function public.delete_account_cleanup_step(uuid, text) from public, anon, authenticated;",
    "grant execute on function public.delete_account_cleanup_step(uuid, text) to service_role;",
    "if p_user is null then raise exception 'delete_account_cleanup_step: user is required' using errcode = '22023';",
    "else raise exception 'delete_account_cleanup_step: unknown step' using errcode = '22023';",
  ];
  for (const fragment of need) {
    assert(norm.includes(fragment), `migration lacks: ${fragment}`);
  }
  // The whole body equals the expected skeleton: nothing may sit outside the
  // branches (an unconditional statement before or after the `case`).
  const body = /\bas \$\$ (.*?) \$\$;/.exec(norm)?.[1] ?? "";
  assert(body.length > 0, "function body not found");
  const expectedBody = [
    "begin if p_user is null then raise exception 'delete_account_cleanup_step: user is required' using errcode = '22023'; end if;",
    "case p_step",
    ...cleanupSteps.map((s) =>
      `when '${s.label}' then ${expectedStatement(s)}`
    ),
    "else raise exception 'delete_account_cleanup_step: unknown step' using errcode = '22023';",
    "end case; end;",
  ].join(" ");
  assert(
    body === expectedBody,
    `function body differs from the expected skeleton:\n${body}\nvs\n${expectedBody}`,
  );
  assert(!/\bexecute\b/i.test(body), "no dynamic SQL (execute) in the body");
  assert(
    !/grant execute[^;]*\bto\b[^;]*\b(anon|authenticated|public)\b/.test(norm),
    "no client grant",
  );
});

Deno.test("YENI-72: a migration that redefines the cleanup RPC changes no rows when applied", async () => {
  const all = await cleanupMigrations();
  assert(all.length >= 2, "the YENI-72 redefinition is present");
  // Only the function definition and its ACL may sit at top level. Any
  // update/delete/insert/truncate/alter/drop there would act on existing
  // rows (or schema) the moment the migration is applied; the historical
  // rows of earlier deletions are a separate, founder-gated decision.
  const allowed = [
    /^create or replace function public\.delete_account_cleanup_step\(p_user uuid, p_step text\) returns void language plpgsql security definer set search_path = '' as \$\$BODY\$\$$/,
    /^revoke all on function public\.delete_account_cleanup_step\(uuid, text\) from public, anon, authenticated$/,
    /^grant execute on function public\.delete_account_cleanup_step\(uuid, text\) to service_role$/,
    /^comment on function public\.delete_account_cleanup_step\(uuid, text\) is '[^']*'$/,
  ];
  for (const { name, sql } of all.slice(1)) {
    for (const stmt of topLevelStatements(sql)) {
      assert(
        allowed.some((re) => re.test(stmt)),
        `${name}: top-level statement other than the function definition: ${stmt}`,
      );
    }
  }
});

Deno.test("YENI-72: the ledger step only touches the deleted user's rows and every payload field", () => {
  const step = cleanupSteps.find((s) => s.label === "webhook-ledger-identity");
  assert(step && "statement" in step, "webhook-ledger-identity step exists");
  // Before auth deletion: it must run while webhook_events.user_id still
  // names the user, i.e. it is a data step (all data steps precede auth).
  const parts = step.statement.split("; ").map((s) => s.replace(/;$/, ""));
  assert(parts.length === 3, "three statements");
  for (const p of parts) {
    assert(
      p.startsWith("update public.webhook_events set "),
      `only updates the ledger: ${p}`,
    );
    assert(
      / where user_id = p_user( and |$)/.test(p),
      `scoped to p_user: ${p}`,
    );
    assert(!/\bdelete\b/.test(p), `never deletes ledger rows: ${p}`);
  }
  assert(
    parts[0].includes(
      "detail = regexp_replace(detail::text, p_user::text, '[deleted-user]', 'gi')::jsonb",
    ) &&
      parts[0].includes(
        "redrive_payload = regexp_replace(redrive_payload::text, p_user::text, '[deleted-user]', 'gi')::jsonb",
      ),
    "both stored payloads are redacted, case-insensitively",
  );
  assert(
    parts[0].includes(
      "redrive_last_error = regexp_replace(redrive_last_error, p_user::text, '[deleted-user]', 'gi')",
    ),
    "the last redrive error text is redacted too",
  );
  assert(
    parts[2] ===
      "update public.webhook_events set outcome = 'dead_letter', redrive_last_error = 'account deleted' where user_id = p_user and outcome = 'error' and redrive_payload is not null",
    `a queued failed write of the deleted user is given up, not replayed ownerless: ${
      parts[2]
    }`,
  );
  assert(
    parts[1].includes(
      "jsonb_set(redrive_payload, '{user_id}', 'null'::jsonb, false)",
    ) &&
      parts[1].includes("jsonb_typeof(redrive_payload) = 'object'"),
    "redrive user_id becomes JSON null only where the payload is an object",
  );
});

Deno.test("topLevelStatements sees a data statement next to the function", () => {
  const sql =
    "create or replace function f() returns void as $$ begin delete from t; end; $$; update public.webhook_events set detail = null;";
  const stmts = topLevelStatements(sql);
  assert(stmts.length === 2, `two top-level statements: ${stmts}`);
  assert(stmts[1].startsWith("update public.webhook_events"), stmts[1]);
});

Deno.test("the branch reader sees a removed, renamed or doubled step", () => {
  const sql = (inner: string) =>
    `begin case p_step ${inner} else raise exception 'x'; end case; end;`;
  const base =
    "when 'a' then delete from public.t where user_id = p_user; when 'b' then delete from public.u where user_id = p_user;";
  assert(branches(sql(base)).size === 2, "two branches read");
  assert(
    !branches(sql(base.replace("when 'b'", "when 'c'"))).has("b"),
    "rename is visible",
  );
  assert(
    branches(
      sql(base + " when 'a' then delete from public.t where user_id = p_user;"),
    )
      .get("a")!.length === 2,
    "a doubled branch is visible",
  );
});
