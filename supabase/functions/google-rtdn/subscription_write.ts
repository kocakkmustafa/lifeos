// YENİ-62: an unattributed RTDN (no owner id, or a non-UUID one that the
// handler turned into user_id = null) must not overwrite the owner of a row
// that was already bound to a user. With an owner the write stays a plain
// upsert (unchanged); without one the owner column is left out of the update.
//
// Not shared with apple-asn-v2's writeSubscription: Apple rejects a different
// owner (owner_conflict) while Google keeps today's overwrite, and that file is
// being changed by open PRs (#570/#574).

import type { SubscriptionRow } from "../_shared/types.ts";

const ON_CONFLICT = "store,original_transaction_id";

// The database error is passed through untouched, `code` included: callers
// (e.g. a 23503 foreign-key mapping) match on it.
type DbError = { message: string; code?: string };

type WriteResult = {
  error: DbError | null;
  data?: Array<{ original_transaction_id: string }> | null;
};

type Selectable = PromiseLike<WriteResult> & {
  select(columns: string): PromiseLike<WriteResult>;
};

/** The small slice of the supabase-js client this module needs. */
export type SubscriptionsDb = {
  from(table: "subscriptions"): {
    upsert(
      row: SubscriptionRow,
      options: { onConflict: string; ignoreDuplicates?: boolean },
    ): Selectable;
    update(patch: Partial<SubscriptionRow>): {
      eq(column: string, value: string): {
        eq(column: string, value: string): Selectable;
      };
    };
  };
};

export async function writeSubscription(
  db: SubscriptionsDb,
  row: SubscriptionRow,
): Promise<{ error: DbError | null }> {
  if (row.user_id) {
    const { error } = await db.from("subscriptions")
      .upsert(row, { onConflict: ON_CONFLICT });
    return { error };
  }

  const inserted = await db.from("subscriptions")
    .upsert(row, { onConflict: ON_CONFLICT, ignoreDuplicates: true })
    .select("original_transaction_id");
  if (inserted.error) return { error: inserted.error };

  if (inserted.data && inserted.data.length > 0) return { error: null };

  const { user_id: _owner, ...rest } = row;
  const updated = await db.from("subscriptions")
    .update(rest)
    .eq("store", row.store)
    .eq("original_transaction_id", row.original_transaction_id)
    .select("original_transaction_id");
  if (updated.error) return { error: updated.error };
  if (updated.data && updated.data.length > 0) return { error: null };
  return { error: { message: "row_vanished" } };
}
