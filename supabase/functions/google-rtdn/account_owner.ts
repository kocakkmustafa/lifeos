// YENI-68: the single owner read for a Google Play subscription purchase,
// shared by the RTDN webhook (handler.ts) and the /verify route
// (purchase_verify.ts), so both attribute a purchase to the same account.
//
// The app sets only `applicationUserName` = Supabase auth.users.id, which Play
// returns as `obfuscatedExternalAccountId`. `externalAccountId` is not set by
// this app and is never read: /verify would refuse a purchase that carries
// only that field, so the webhook must not attribute it either.
import type { GooglePlaySubscriptionPurchaseV2 } from "../_shared/types.ts";

// A non-UUID owner would hit Postgres 22P02 on the user_id column; it is
// treated as no owner.
const UUID_RE =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

/** Lower-cased owner UUID from obfuscatedExternalAccountId, or null. */
export function googlePurchaseOwner(
  purchase: GooglePlaySubscriptionPurchaseV2 | null | undefined,
): string | null {
  const raw = purchase?.externalAccountIdentifiers
    ?.obfuscatedExternalAccountId;
  return typeof raw === "string" && UUID_RE.test(raw)
    ? raw.toLowerCase()
    : null;
}

/**
 * L2-181: true only when Play holds NO account id for the purchase (bought
 * signed out, or before the app sent one). An id that is present but is not a
 * user id is not "unlinked": it names something, just not an account we know.
 */
export function googlePurchaseUnlinked(
  purchase: GooglePlaySubscriptionPurchaseV2,
): boolean {
  const ids = purchase.externalAccountIdentifiers;
  return !ids?.obfuscatedExternalAccountId && !ids?.externalAccountId;
}
