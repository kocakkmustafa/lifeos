// LIFE-196: supabase/config.toml is the single source for the local stack.
// It is tracked (LIFE-173) and holds verify_jwt per function; a second copy
// (the old config.template.toml) drifted and had no [functions.*] blocks, so a
// stack built from it answered the webhook functions with 401.
// Needs read access:
//   deno test --allow-read=supabase/functions,supabase/config.toml,supabase/local supabase/functions/_shared/local_stack_config_test.ts
const localDir = new URL("../../local/", import.meta.url);

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

async function exists(url: URL): Promise<boolean> {
  try {
    await Deno.stat(url);
    return true;
  } catch (e) {
    if (e instanceof Deno.errors.NotFound) return false;
    throw e;
  }
}

Deno.test("the local stack has no second config file beside supabase/config.toml", async () => {
  const extra: string[] = [];
  for await (const entry of Deno.readDir(localDir)) {
    if (entry.isFile && entry.name.endsWith(".toml")) extra.push(entry.name);
  }
  assert(
    extra.length === 0,
    `supabase/local holds config copies: ${extra.join(", ")}`,
  );
  assert(
    !(await exists(new URL("config.template.toml", localDir))),
    "config.template.toml is back",
  );
});

Deno.test("the local stack script and README treat config.toml as tracked, not generated", async () => {
  const script = await Deno.readTextFile(
    new URL("lifeos-local-stack.sh", localDir),
  );
  const readme = await Deno.readTextFile(new URL("README.md", localDir));
  for (const [name, text] of [["script", script], ["README", readme]]) {
    assert(!/config\.template/.test(text), `${name} still names the template`);
    assert(
      !/config\.toml[^\n]*gitignore|gitignore[^\n]*config\.toml/.test(text),
      `${name} still says config.toml is git-ignored`,
    );
  }
  // The script must never create or overwrite the tracked file.
  assert(
    !/(?:cp|mv|tee|>)\s[^\n]*supabase\/config\.toml/.test(script),
    "script writes supabase/config.toml",
  );
  assert(/check_config/.test(script), "script checks the config before start");
});
