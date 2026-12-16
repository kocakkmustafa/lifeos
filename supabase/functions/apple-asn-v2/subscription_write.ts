// First-owner-wins write (LIFE-170), in one narrow RPC since LIFE-192 slice 3b:
// public.store_subscription_write (migration 20261216800000) replaces the
// PostgREST pair this function used to send with the service key:
//   1. INSERT ... ON CONFLICT DO NOTHING creates the row only if absent;
//   2. otherwise a conditional UPDATE. With an owner in the row its WHERE
//      matches only an unowned row or one already owned by that same user, so
//      a different owner matches zero rows (→ owner_conflict). Without an
//      owner the `user_id` column is not part of the update at all.
// The row is sent unchanged (key-for-key what the upsert/update sent); a key
// that is present is written, an absent key keeps the stored value.

import { writeFailure, type WriteResult } from "./handler.ts";
import type { SubscriptionRow } from "../_shared/types.ts";
import {
  readStoreWriteAnswer,
  type StoreSubscriptionWriteDb,
} from "../_shared/store_subscription_write.ts";

export async function writeSubscription(
  db: StoreSubscriptionWriteDb,
  row: SubscriptionRow,
): Promise<WriteResult> {
  const out = await db.rpc("store_subscription_write", { p_row: row });
  const answer = readStoreWriteAnswer("apple-asn-v2", row, out);
  switch (answer.kind) {
    case "written":
      return { kind: "written" };
    case "owner_conflict":
      return { kind: "owner_conflict" };
    case "row_vanished":
      return { kind: "error", message: "row_vanished" };
    case "db_error":
      // 23503 (owner deleted from auth) → fk_owner_missing, as before.
      return writeFailure(answer.error);
    default:
      return { kind: "error", message: "unexpected answer from the write RPC" };
  }
}
