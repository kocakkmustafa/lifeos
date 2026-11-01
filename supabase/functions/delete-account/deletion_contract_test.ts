import {
  cleanupSteps,
  deleteDataThenAuth,
  prepareOwnedDeletionIntent,
} from "./deletion_contract.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

Deno.test("household cleanup severs consumed invitation before auth deletion", () => {
  const consumer = cleanupSteps[0];
  assert(consumer.table === "household_invitations", "consumer table");
  assert(consumer.column === "consumed_by", "consumer FK column");
  assert(
    "nullify" in consumer && consumer.nullify,
    "preserve another household's invitation",
  );
  const inviter = cleanupSteps[1];
  assert(inviter.table === "household_invitations", "inviter table");
  assert(inviter.column === "invited_by", "inviter FK column");
  assert(
    cleanupSteps.find((step) => step.label === "owned-household")?.column ===
      "owner_id",
    "owned household column",
  );
  assert(
    cleanupSteps.findIndex((step) => step.label === "tracker-entries") <
      cleanupSteps.findIndex((step) => step.label === "trackers"),
    "tracker children first",
  );
});

Deno.test("cleanup error retains auth user so a later request can retry", async () => {
  let authDeletes = 0;
  let failCleanup = true;
  const deleteTable = async (table: string) => ({
    error: table === "trackers" && failCleanup
      ? { code: "23503", message: "cleanup failed" }
      : null,
  });
  const deleteAuth = async () => {
    authDeletes++;
    return { error: null };
  };

  const first = await deleteDataThenAuth(
    ["profiles", "trackers"],
    deleteTable,
    deleteAuth,
  );
  assert(!first.completed && first.stage === "data", "cleanup must fail");
  assert(authDeletes === 0, "auth user must remain for retry");

  failCleanup = false;
  const retry = await deleteDataThenAuth(
    ["profiles", "trackers"],
    deleteTable,
    deleteAuth,
  );
  assert(retry.completed, "retry must complete after cleanup succeeds");
  assert(
    Number(authDeletes) === 1,
    "auth user must be deleted only on success",
  );
});

Deno.test("missing relation and schema-cache miss both retain the auth user", async () => {
  let authDeletes = 0;
  const deleteAuth = async () => {
    authDeletes++;
    return { error: null };
  };
  for (const code of ["42P01", "PGRST205"]) {
    const outcome = await deleteDataThenAuth(
      ["required_table"],
      async () => ({ error: { code } }),
      deleteAuth,
    );
    assert(
      !outcome.completed && outcome.stage === "data",
      `${code} cannot prove remote erasure`,
    );
  }
  assert(authDeletes === 0, "auth user retained on provider schema drift");
});

Deno.test("undefined column does not masquerade as an absent table", async () => {
  let authDeletes = 0;
  const outcome = await deleteDataThenAuth(
    ["wrong_column"],
    async () => ({ error: { code: "42703" } }),
    async () => {
      authDeletes++;
      return { error: null };
    },
  );
  assert(
    !outcome.completed && outcome.stage === "data",
    "bad schema blocks deletion",
  );
  assert(authDeletes === 0, "auth user retained on wrong column");
});

Deno.test("auth failure is not reported as completed deletion", async () => {
  for (
    const error of [
      { status: 500, message: "auth unavailable" },
      { status: 500, message: "database relation not found" },
      { status: 403, message: "user not found" },
      { status: 404, message: "user not found" },
    ]
  ) {
    const outcome = await deleteDataThenAuth(
      ["profiles"],
      async () => ({ error: null }),
      async () => ({ error }),
    );
    assert(
      !outcome.completed && outcome.stage === "auth",
      "any auth error is unconfirmed",
    );
  }
});

Deno.test("another user's completed or incomplete key cannot replay", async () => {
  for (const completedAt of [null, "2026-09-23T00:00:00Z"]) {
    let inserts = 0;
    const intent = await prepareOwnedDeletionIntent(
      "caller",
      async () => ({
        data: {
          user_id: "other-user",
          completed_at: completedAt,
          tables_processed: 11,
          warnings: [],
        },
        error: null,
      }),
      async () => {
        inserts++;
        return { error: null };
      },
    );
    assert(intent.kind === "conflict", "foreign receipt must be rejected");
    assert(inserts === 0, "foreign receipt must not be changed");
  }
});

Deno.test("unique-key race re-reads owner before deletion", async () => {
  let reads = 0;
  const intent = await prepareOwnedDeletionIntent(
    "caller",
    async () => {
      reads++;
      return {
        data: reads === 1 ? null : {
          user_id: "other-user",
          completed_at: null,
          tables_processed: null,
          warnings: [],
        },
        error: null,
      };
    },
    async () => ({ error: { code: "23505" } }),
  );
  assert(intent.kind === "conflict", "raced foreign key must be rejected");
  assert(reads === 2, "uniqueness race requires a second owner read");
});

Deno.test("a living authenticated owner must recheck cleanup despite a historical completed key", async () => {
  const owned = await prepareOwnedDeletionIntent(
    "caller",
    async () => ({
      data: {
        user_id: "caller",
        completed_at: "2026-09-23T00:00:00Z",
        tables_processed: 11,
        warnings: [],
      },
      error: null,
    }),
    async () => ({ error: null }),
  );
  assert(
    owned.kind === "ready",
    "historical receipt cannot prove current erasure",
  );

  const failedRead = await prepareOwnedDeletionIntent(
    "caller",
    async () => ({ data: null, error: { code: "42501" } }),
    async () => ({ error: null }),
  );
  assert(failedRead.kind === "error", "lookup failure must block deletion");
});
