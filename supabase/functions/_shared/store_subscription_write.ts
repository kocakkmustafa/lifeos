// LIFE-192 slice 3b: the answer of public.store_subscription_write
// (migration 20261216800000), read the same way by apple-asn-v2 and
// google-rtdn. Each function makes the `.rpc("store_subscription_write", ...)`
// call in its own code (so the authority scan sees it); this module only reads
// the answer.
//
// The RPC is the SQL twin of the PostgREST pair it replaces (insert if absent;
// else the keys present in the row are written, absent keys keep the stored
// value; user_id only by the first-owner rule). The row is sent unchanged:
// key-for-key what the old upsert/update sent.

import type { SubscriptionRow } from "./types.ts";

/** The database error, `code` included (handlers map 23503). */
export type StoreDbError = { message: string; code?: string };

/**
 * The slice of the supabase-js client the write needs. A type only: this
 * module makes no call (authority_test.ts: _shared acts on no database).
 */
export type StoreSubscriptionWriteDb = {
  rpc: (
    fn: "store_subscription_write",
    args: { p_row: SubscriptionRow },
  ) => PromiseLike<{ data: unknown; error: StoreDbError | null }>;
};

export type StoreWriteAnswer =
  | { kind: "written" }
  | { kind: "owner_conflict" }
  | { kind: "row_vanished" }
  | { kind: "db_error"; error: StoreDbError }
  | { kind: "unexpected" };

/**
 * Only an answer that fits the row is a verdict: `owner_conflict` only when
 * the row carries an owner, `row_vanished` only when it does not (as the old
 * code decided from `row.user_id`). Anything else is `unexpected` (the caller
 * fails the write; the store retries), never a silent success.
 */
export function readStoreWriteAnswer(
  caller: string,
  row: SubscriptionRow,
  out: { data: unknown; error: StoreDbError | null },
): StoreWriteAnswer {
  if (out.error) {
    if (out.error.code === "PGRST202") {
      console.error(
        `${caller}: write RPC missing (PGRST202): apply migration 20261216800000_store_subscription_write first`,
      );
    }
    return { kind: "db_error", error: out.error };
  }
  if (out.data === "written") return { kind: "written" };
  if (out.data === "owner_conflict" && row.user_id) {
    return { kind: "owner_conflict" };
  }
  if (out.data === "row_vanished" && !row.user_id) {
    return { kind: "row_vanished" };
  }
  return { kind: "unexpected" };
}
