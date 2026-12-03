// LIFE-192: settings for the real-call probes that run against the LOCAL Supabase
// stack only (LIFE-013, API on 127.0.0.1:3110). Never a hosted project.
//
// The probes are skipped unless all three names below are provided to the test
// run (see functions/README.md, "Local stack probe"). The values come from
// `supabase status -o env` (PUBLISHABLE_KEY, SECRET_KEY, API_URL) of the local
// stack: disposable local keys. Key values are never printed or logged.
const NAMES = [
  "LIFEOS_LOCAL_API_URL",
  "LIFEOS_LOCAL_SECRET_KEY",
  "LIFEOS_LOCAL_PUBLISHABLE_KEY",
] as const;

export type LocalStack = {
  url: string;
  secretKey: string;
  publishableKey: string;
};

// True only when the run was granted read access to all three names. Checked
// first so a plain `deno test --no-prompt` skips instead of failing.
export function localStackGranted(): boolean {
  return NAMES.every((name) =>
    Deno.permissions.querySync({ name: "env", variable: name }).state ===
      "granted"
  );
}

// Returns null (probe skipped) when the names are not granted or are empty.
// Throws, so a probe can never run against the wrong target or the wrong key:
// - the URL must be plain http on 127.0.0.1 or localhost;
// - the keys must have the new shapes (`sb_secret_`, `sb_publishable_`), so a
//   legacy JWT can never make a probe pass for the wrong reason.
export function readLocalStack(): LocalStack | null {
  if (!localStackGranted()) return null;
  const url = Deno.env.get("LIFEOS_LOCAL_API_URL") ?? "";
  const secretKey = Deno.env.get("LIFEOS_LOCAL_SECRET_KEY") ?? "";
  const publishableKey = Deno.env.get("LIFEOS_LOCAL_PUBLISHABLE_KEY") ?? "";
  if (!url || !secretKey || !publishableKey) return null;
  const parsed = new URL(url);
  if (
    parsed.protocol !== "http:" ||
    !["127.0.0.1", "localhost"].includes(parsed.hostname)
  ) {
    throw new Error("LIFEOS_LOCAL_API_URL is not a local stack: refusing");
  }
  if (!secretKey.startsWith("sb_secret_")) {
    throw new Error("LIFEOS_LOCAL_SECRET_KEY is not an sb_secret_ key");
  }
  if (!publishableKey.startsWith("sb_publishable_")) {
    throw new Error(
      "LIFEOS_LOCAL_PUBLISHABLE_KEY is not an sb_publishable_ key",
    );
  }
  return { url: parsed.origin, secretKey, publishableKey };
}

// A disposable account on the local stack, created and removed with the secret
// key (apikey header only: the shape the production code uses).
export type ProbeUser = { id: string; accessToken: string };

export async function createProbeUser(stack: LocalStack): Promise<ProbeUser> {
  const email = `probe-${crypto.randomUUID()}@example.invalid`;
  const password = `${crypto.randomUUID()}Aa1!`;
  const created = await fetch(`${stack.url}/auth/v1/admin/users`, {
    method: "POST",
    headers: { apikey: stack.secretKey, "Content-Type": "application/json" },
    body: JSON.stringify({ email, password, email_confirm: true }),
  });
  if (!created.ok) {
    await created.body?.cancel();
    throw new Error(`probe user not created (${created.status})`);
  }
  const user = await created.json();
  const signedIn = await fetch(
    `${stack.url}/auth/v1/token?grant_type=password`,
    {
      method: "POST",
      headers: {
        apikey: stack.publishableKey,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({ email, password }),
    },
  );
  if (!signedIn.ok) {
    await signedIn.body?.cancel();
    await deleteProbeUser(stack, user.id);
    throw new Error(`probe user could not sign in (${signedIn.status})`);
  }
  let session: { access_token?: unknown };
  try {
    session = await signedIn.json();
  } catch (error) {
    await deleteProbeUser(stack, user.id);
    throw error;
  }
  if (typeof session.access_token !== "string") {
    await deleteProbeUser(stack, user.id);
    throw new Error("probe user signed in without an access token");
  }
  return { id: user.id, accessToken: session.access_token };
}

export async function deleteProbeUser(
  stack: LocalStack,
  id: string,
): Promise<void> {
  const res = await fetch(`${stack.url}/auth/v1/admin/users/${id}`, {
    method: "DELETE",
    headers: { apikey: stack.secretKey },
  });
  await res.body?.cancel();
  // Not thrown (this runs in `finally`, where it would hide the real failure),
  // but never silent: a left-over account on the local stack is visible.
  if (!res.ok && res.status !== 404) {
    console.warn(
      `probe user ${id} was not removed from the local stack (${res.status})`,
    );
  }
}
