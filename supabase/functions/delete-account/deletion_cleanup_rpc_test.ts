// LIFE-192: the delete-account cleanup runs inside one SECURITY DEFINER RPC
// (supabase/migrations/20261214010000_delete_account_cleanup_rpc.sql). The SQL
// cannot be executed here, so this test is the guard that keeps the function
// and cleanupSteps (deletion_contract.ts) from drifting apart: every label has
// exactly one `when` branch holding exactly the statement its step implies,
// there is no extra branch, and the privilege shape lines are present.
// Needs read access to the one migration file:
//   deno test --allow-read=supabase/migrations/20261214010000_delete_account_cleanup_rpc.sql ...
import { cleanupSteps } from "./deletion_contract.ts";

const migrationUrl = new URL(
  "../../migrations/20261214010000_delete_account_cleanup_rpc.sql",
  import.meta.url,
);

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const squash = (s: string) => s.replace(/\s+/g, " ").trim();

/** SQL with `--` line comments removed and whitespace collapsed. */
export function normalizeSql(sql: string): string {
  return squash(sql.split("\n").map((l) => l.replace(/--.*$/, "")).join("\n"));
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
  return "nullify" in step
    ? `update public.${step.table} set ${step.column} = null where ${step.column} = p_user;`
    : `delete from public.${step.table} where ${step.column} = p_user;`;
}

Deno.test("the cleanup RPC has exactly one branch per cleanupSteps label, with the step's statement", async () => {
  const found = branches(await Deno.readTextFile(migrationUrl));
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
  const sql = await Deno.readTextFile(migrationUrl);
  const norm = normalizeSql(sql);
  const need = [
    "create function public.delete_account_cleanup_step(p_user uuid, p_step text) returns void language plpgsql security definer set search_path = ''",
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
