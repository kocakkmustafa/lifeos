// YENİ-62: an unattributed RTDN (no owner id, or a non-UUID one that the
// handler turned into user_id = null) must not overwrite the owner of a row
// that was already bound to a user. Without an owner the owner column is left
// out of the update.
//
// YENI-74: with an owner, first verified owner wins (same rule as
// apple-asn-v2's writeSubscription, LIFE-170, and the redrive SQL):
//   1. INSERT ... ON CONFLICT DO NOTHING creates the row only if absent;
//   2. otherwise a conditional UPDATE whose WHERE matches only an unowned row
//      or one already owned by this same user. Zero rows → ownerConflict.
//
// LIFE-192 slice 3b: both steps run in one narrow RPC,
// public.store_subscription_write (migration 20261216800000), instead of a
// PostgREST upsert + update held by the service key. The row is sent
// unchanged; the RPC writes a key that is present (explicit null = NULL),
// keeps the stored value for an absent key (the one-time product row has no
// grace_period_expires_at) and treats user_id only by the rule above.

import type { SubscriptionRow } from "../_shared/types.ts";
import {
  readStoreWriteAnswer,
  type StoreDbError,
  type StoreSubscriptionWriteDb,
} from "../_shared/store_subscription_write.ts";

/** The small slice of the supabase-js client this module needs. */
export type SubscriptionsDb = StoreSubscriptionWriteDb;

/**
 * `ownerConflict`: the row is bound to another user and nothing was written
 * (only set when `row.user_id` is present). The database error is passed
 * through untouched, `code` included: callers (e.g. a 23503 foreign-key
 * mapping) match on it.
 */
export type WriteOutcome = { error: StoreDbError | null; ownerConflict?: true };

export async function writeSubscription(
  db: SubscriptionsDb,
  row: SubscriptionRow,
): Promise<WriteOutcome> {
  const out = await db.rpc("store_subscription_write", { p_row: row });
  const answer = readStoreWriteAnswer("google-rtdn", row, out);
  switch (answer.kind) {
    case "written":
      return { error: null };
    case "owner_conflict":
      return { error: null, ownerConflict: true };
    case "row_vanished":
      return { error: { message: "row_vanished" } };
    case "db_error":
      return { error: answer.error };
    default:
      return { error: { message: "unexpected answer from the write RPC" } };
  }
}
