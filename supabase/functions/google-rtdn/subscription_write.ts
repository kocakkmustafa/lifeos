// YENİ-62: an unattributed RTDN (no owner id, or a non-UUID one that the
// handler turned into user_id = null) must not overwrite the owner of a row
// that was already bound to a user. Without an owner the owner column is left
// out of the update.
//
// YENI-74: with an owner, first verified owner wins (same rule as
// apple-asn-v2's writeSubscription, LIFE-170, and the redrive SQL), in
// statements that are each atomic in Postgres:
//   1. INSERT ... ON CONFLICT DO NOTHING creates the row only if absent;
//   2. otherwise a conditional UPDATE whose WHERE matches only an unowned row
//      or one already owned by this same user. Zero rows → ownerConflict.
// The caller (handler.ts) must have UUID-validated `row.user_id`, so the
// filter value is safe.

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

type Filterable = Selectable & {
  or(filter: string): Selectable;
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
        eq(column: string, value: string): Filterable;
      };
    };
  };
};

/**
 * `ownerConflict`: the row is bound to another user and nothing was written
 * (only set when `row.user_id` is present).
 */
export type WriteOutcome = { error: DbError | null; ownerConflict?: true };

export async function writeSubscription(
  db: SubscriptionsDb,
  row: SubscriptionRow,
): Promise<WriteOutcome> {
  const inserted = await db.from("subscriptions")
    .upsert(row, { onConflict: ON_CONFLICT, ignoreDuplicates: true })
    .select("original_transaction_id");
  if (inserted.error) return { error: inserted.error };

  if (inserted.data && inserted.data.length > 0) return { error: null };

  const { user_id: owner, ...rest } = row;
  let q: Selectable = db.from("subscriptions")
    .update(owner ? row : rest)
    .eq("store", row.store)
    .eq("original_transaction_id", row.original_transaction_id);
  if (owner) {
    q = (q as Filterable).or(`user_id.is.null,user_id.eq.${owner}`);
  }
  const updated = await q.select("original_transaction_id");
  if (updated.error) return { error: updated.error };
  if (updated.data && updated.data.length > 0) return { error: null };
  return owner
    ? { error: null, ownerConflict: true }
    : { error: { message: "row_vanished" } };
}
