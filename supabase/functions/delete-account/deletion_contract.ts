type DeleteError = { code?: string; message?: string; status?: number };
type DeleteResult = { error: DeleteError | null };

export const cleanupSteps = [
  // consumed_by has an auth.users FK without ON DELETE CASCADE. Keep the
  // other household's consumed invitation and only sever this user's link.
  {
    label: "invitation-consumer",
    table: "household_invitations",
    column: "consumed_by",
    nullify: true,
  },
  {
    label: "invitation-inviter",
    table: "household_invitations",
    column: "invited_by",
  },
  {
    label: "household-membership",
    table: "household_members",
    column: "user_id",
  },
  { label: "owned-household", table: "households", column: "owner_id" },
  { label: "tracker-entries", table: "tracker_entries", column: "user_id" },
  { label: "trackers", table: "trackers", column: "user_id" },
  { label: "profile", table: "user_profiles", column: "user_id" },
  { label: "weekly-insights", table: "weekly_insights", column: "user_id" },
  { label: "ai-memory", table: "ai_memory_facts", column: "user_id" },
  { label: "subscriptions", table: "subscriptions", column: "user_id" },
  { label: "device-health-kit", table: "device_health_kit", column: "user_id" },
] as const;

export type DeletionReceipt = {
  user_id: string;
  completed_at: string | null;
  tables_processed: number | null;
  warnings: unknown;
};
type ReadReceiptResult = {
  data: DeletionReceipt | null;
  error: DeleteError | null;
};
export type IntentOutcome =
  | { kind: "ready" }
  | { kind: "conflict" }
  | { kind: "error" };

/**
 * Called only after getUser proves this user currently exists. Bind every
 * lookup/race to that owner. A completed receipt is historical: a restored
 * auth user or backfilled data must go through cleanup again before success.
 */
export async function prepareOwnedDeletionIntent(
  userId: string,
  read: () => Promise<ReadReceiptResult>,
  insert: () => Promise<DeleteResult>,
): Promise<IntentOutcome> {
  const first = await read();
  if (first.error) return { kind: "error" };
  let receipt = first.data;
  if (!receipt) {
    const inserted = await insert();
    if (inserted.error && inserted.error.code !== "23505") {
      return { kind: "error" };
    }
    if (inserted.error?.code === "23505") {
      // A concurrent caller owns the unique key until a fresh read proves
      // otherwise. Never continue on a uniqueness error alone.
      const raced = await read();
      if (raced.error || !raced.data) return { kind: "error" };
      receipt = raced.data;
    }
  }
  if (receipt && receipt.user_id !== userId) return { kind: "conflict" };
  return { kind: "ready" };
}

export type DeletionOutcome =
  | { completed: true; tablesProcessed: number }
  | { completed: false; stage: "data"; failedTables: string[] }
  | { completed: false; stage: "auth" };

/** Keep the auth user (and a usable retry session) if any data cleanup fails. */
export async function deleteDataThenAuth(
  tables: readonly string[],
  deleteTable: (table: string) => Promise<DeleteResult>,
  deleteAuth: () => Promise<DeleteResult>,
): Promise<DeletionOutcome> {
  const failedTables: string[] = [];
  for (const table of tables) {
    const { error } = await deleteTable(table);
    // Every step names a table required by this app's migrations. A missing
    // relation (42P01) means provider schema drift; a PostgREST cache miss
    // (PGRST205) may hide an existing table. Neither proves complete erasure.
    if (error) {
      failedTables.push(table);
    }
  }
  if (failedTables.length > 0) {
    return { completed: false, stage: "data", failedTables };
  }

  const { error } = await deleteAuth();
  if (error) {
    // Do not infer a deleted user from an HTTP status or free-text message.
    // A provider/route/database failure can contain "not found" too.
    return { completed: false, stage: "auth" };
  }
  return { completed: true, tablesProcessed: tables.length };
}
