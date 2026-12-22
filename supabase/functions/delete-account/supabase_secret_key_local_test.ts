// LIFE-192: `supabase-js@2.45.4` (the version pinned by apple-asn-v2, google-rtdn
// and delete-account) with a new-style `sb_secret_` key against the LOCAL
// Supabase stack. Skipped unless the local-stack names are granted
// (functions/README.md, "Local stack probe"):
//   deno test --frozen --no-prompt --allow-net=127.0.0.1:3110 \
//     --allow-env=LIFEOS_LOCAL_API_URL,LIFEOS_LOCAL_SECRET_KEY,LIFEOS_LOCAL_PUBLISHABLE_KEY \
//     --config supabase/functions/delete-account/deno.json supabase/functions/delete-account/supabase_secret_key_local_test.ts
// What it proves is the LOCAL gateway's behaviour; the hosted platform is not
// exercised here (never connected to).
import { createClient } from "npm:@supabase/supabase-js@2.45.4";
import {
  createProbeUser,
  deleteProbeUser,
  readLocalStack,
} from "../_shared/local_stack.ts";

const stack = readLocalStack();

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

// Records what the library puts on the wire: header names, and only whether the
// Authorization value carries the key (never the value).
type Seen = { path: string; headers: string[]; bearerIsKey: boolean };

function recordingFetch(key: string, seen: Seen[]): typeof fetch {
  return (input, init) => {
    const headers = new Headers(init?.headers);
    seen.push({
      path: new URL(String(input)).pathname,
      headers: [...headers.keys()].sort(),
      bearerIsKey: headers.get("authorization") === `Bearer ${key}`,
    });
    return fetch(input, init);
  };
}

Deno.test({
  name:
    "supabase-js 2.45.4 with sb_secret_: REST read of a service-only table works (delete-account receipt shape)",
  ignore: stack === null,
  async fn() {
    const seen: Seen[] = [];
    const admin = createClient(stack!.url, stack!.secretKey, {
      auth: { persistSession: false },
      global: { fetch: recordingFetch(stack!.secretKey, seen) },
    });
    const { error } = await admin.from("account_deletion_receipts")
      .select("idempotency_key").limit(1);
    assert(!error, `secret key read failed: ${error?.code} ${error?.message}`);
    console.log(
      `REST request headers sent by supabase-js 2.45.4: ${
        seen[0].headers.join(",")
      }; Authorization carries the sb_secret_ key: ${seen[0].bearerIsKey}`,
    );

    // Control: the publishable key does not see that table, so the read above
    // really carried service privileges.
    const publishable = createClient(stack!.url, stack!.publishableKey, {
      auth: { persistSession: false },
    });
    const denied = await publishable.from("account_deletion_receipts")
      .select("idempotency_key").limit(1);
    // Exactly "permission denied for table" (42501): an empty result or any
    // other error would also pass a looser check for the wrong reason.
    assert(
      denied.error?.code === "42501",
      `publishable key was not refused with 42501: ${
        denied.error
          ? `${denied.error.code} ${denied.error.message}`
          : "no error"
      }`,
    );
    console.log(
      `control (publishable key) on account_deletion_receipts: ${denied.error.code} ${denied.error.message}`,
    );
  },
});

Deno.test({
  name:
    "supabase-js 2.45.4 with sb_secret_: auth admin deleteUser works (delete-account shape)",
  ignore: stack === null,
  async fn() {
    const user = await createProbeUser(stack!);
    let removed = false;
    try {
      const seen: Seen[] = [];
      // delete-account builds its admin client without options.
      const admin = createClient(stack!.url, stack!.secretKey, {
        global: { fetch: recordingFetch(stack!.secretKey, seen) },
      });
      const { error } = await admin.auth.admin.deleteUser(user.id);
      assert(!error, `deleteUser failed: ${error?.status} ${error?.message}`);
      removed = true;
      console.log(
        `auth admin request headers sent by supabase-js 2.45.4: ${
          seen[0].headers.join(",")
        }; Authorization carries the sb_secret_ key: ${seen[0].bearerIsKey}`,
      );
      const after = await admin.auth.admin.getUserById(user.id);
      assert(after.error !== null || !after.data.user, "user still present");
    } finally {
      if (!removed) await deleteProbeUser(stack!, user.id);
    }
  },
});

Deno.test({
  name: "control: the publishable key cannot use auth admin",
  ignore: stack === null,
  async fn() {
    const publishable = createClient(stack!.url, stack!.publishableKey, {
      auth: { persistSession: false },
    });
    const { error } = await publishable.auth.admin.listUsers({ perPage: 1 });
    assert(error !== null, "publishable key listed users");
    // An auth refusal (401/403), not a network or server fault.
    assert(
      error.status === 401 || error.status === 403,
      `unexpected status for the publishable key: ${error.status}`,
    );
  },
});
