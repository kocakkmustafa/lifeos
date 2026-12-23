// L2-181: only a literal true from public.store_account_gone may ever move a
// purchase. The SQL runs in supabase/tests/store_account_gone_contract.sql;
// this test reads the answer and keeps the callers and the migration equal.
import { readAccountGone } from "./store_account_gone.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

Deno.test("account gone: true and false are answers, everything else throws", () => {
  assert(readAccountGone("t", { data: true, error: null }) === true);
  assert(readAccountGone("t", { data: false, error: null }) === false);
  const unclear = [
    ...[null, undefined, "true", 1, [true], {}].map((data) => ({
      data,
      error: null,
    })),
    // An error wins over whatever came with it.
    { data: true, error: { message: "someone@example.test", code: "55000" } },
    { data: true, error: { message: "missing", code: "PGRST202" } },
    { data: null, error: { message: "offline" } },
  ];
  for (const out of unclear) {
    let thrown = "";
    try {
      readAccountGone("t", out);
    } catch (e) {
      thrown = (e as Error).message;
    }
    assert(thrown.startsWith("account_lookup_failed"), JSON.stringify(out));
    assert(!thrown.includes("@"), "the database message stays out");
  }
});

Deno.test("account gone: both callers name the migration's parameters", async () => {
  const sql = await Deno.readTextFile(
    new URL(
      "../../migrations/20261223180000_store_account_gone.sql",
      import.meta.url,
    ),
  );
  assert(
    sql.includes("store_account_gone(p_user uuid, p_witness uuid)"),
    "signature",
  );
  assert(
    /revoke all on function public\.store_account_gone\(uuid, uuid\) from public, anon, authenticated;/
      .test(sql),
    "closed to clients",
  );
  for (const caller of ["apple-asn-v2", "google-rtdn"]) {
    const src = await Deno.readTextFile(
      new URL(`../${caller}/index.ts`, import.meta.url),
    );
    const calls = [
      ...src.matchAll(/\.rpc\(\s*"store_account_gone",\s*\{([^}]*)\}/g),
    ];
    assert(calls.length === 1, `${caller}: ${calls.length} calls`);
    assert(
      /p_user: accountId,\s*p_witness: witness,/.test(calls[0][1]),
      `${caller}: ${calls[0][1]}`,
    );
  }
});
