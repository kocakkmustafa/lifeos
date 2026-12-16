// Apple App Store Server Notifications V2 webhook (entry point).
//
// Receives `signedPayload` JWS notifications from Apple, verifies the JWS
// chain against Apple's root (verify.ts), and hands the decoded notification
// to the processing boundary (handler.ts), which maps it onto a row in
// `public.subscriptions`. This file only wires the Supabase ports.
//
// Apple references:
//   - Notification body:  https://developer.apple.com/documentation/appstoreservernotifications/responsebodyv2
//   - Verifying the JWS:  https://developer.apple.com/documentation/appstoreservernotifications/verifying-the-signature-of-a-store-server-notification

import { createClient } from "npm:@supabase/supabase-js@2.45.4";

import {
  createAppleHandler,
  insertLedgerRow,
  isTerminalOutcome,
  parseAllowedEnvironments,
  type WebhookFields,
  writeFailure,
  type WriteResult,
} from "./handler.ts";
import { serviceKeyFor } from "../_shared/service_key.ts";
import type { SubscriptionRow } from "../_shared/types.ts";
import { verifyAppleJws } from "./verify.ts";
import { isVerifyPath, sessionUserFrom } from "../_shared/user_auth.ts";
import {
  fetchAppleSubscriptionStatus,
  fetchAppleTransactionInfo,
} from "./app_store_api.ts";
import {
  createAppleVerifyHandler,
  type ExistingAppleRow,
} from "./purchase_verify.ts";

const APPLE_BUNDLE_ID = Deno.env.get("APPLE_BUNDLE_ID") ??
  "com.mustafakaankocak.lifeos";
// Comma-separated. DEFAULT IS PRODUCTION ONLY: an unset or unreadable value
// never admits Sandbox. TestFlight / App Review purchases are Sandbox, so a
// deployment that needs them sets "Production,Sandbox" explicitly.
const APPLE_ALLOWED_ENVIRONMENTS = parseAllowedEnvironments(
  Deno.env.get("APPLE_ALLOWED_ENVIRONMENTS"),
);
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const SUPABASE_SERVICE_ROLE_KEY = serviceKeyFor("apple-asn-v2");

function client() {
  return createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false },
  });
}

async function findExisting(originalTransactionId: string) {
  // LIFE-192 slice 2: one read-only RPC (migration 20261216400000), not a
  // table SELECT. The webhook reads user_id and store_event_at; /verify also
  // answers with status, tier, period, product_id, expires_at. The RPC also
  // returns last_notification_*, which this caller ignores.
  const { data, error } = await client()
    .rpc("store_subscription_lookup", {
      p_store: "apple",
      p_otid: originalTransactionId,
    })
    .maybeSingle<NonNullable<ExistingAppleRow>>();
  // Fail closed: if ownership cannot be read, do not write.
  if (error) {
    if ((error as { code?: string }).code === "PGRST202") {
      console.error(
        "apple-asn-v2: lookup RPC missing (PGRST202): apply migration 20261216400000_store_subscription_lookup first",
      );
    }
    throw new Error(`existing_lookup_failed: ${error.message}`);
  }
  return data;
}

const webhook = createAppleHandler({
  bundleId: APPLE_BUNDLE_ID,
  allowedEnvironments: APPLE_ALLOWED_ENVIRONMENTS,
  verifyJws: (jws) => verifyAppleJws(jws),
  findExisting,
  writeSubscription,
  recordEvent: recordWebhookEvent,
  releaseEvent: deleteWebhookEvent,
  settleEvent: markWebhookOutcome,
});

// LIFE-182: `<function url>/verify` is the signed-in user's purchase check. The
// platform keeps verify_jwt=false (the webhook has no Supabase JWT), so this
// route demands the user's session JWT in code (_shared/user_auth.ts).
const appleApiCredentials = () => ({
  keyId: Deno.env.get("APPLE_IAP_KEY_ID") ?? "",
  issuerId: Deno.env.get("APPLE_IAP_ISSUER_ID") ?? "",
  privateKeyPem: Deno.env.get("APPLE_IAP_PRIVATE_KEY") ?? "",
  bundleId: APPLE_BUNDLE_ID,
});

const verifyPurchase = createAppleVerifyHandler({
  bundleId: APPLE_BUNDLE_ID,
  allowedEnvironments: APPLE_ALLOWED_ENVIRONMENTS,
  getUser: async (jwt) => {
    return sessionUserFrom(await client().auth.getUser(jwt));
  },
  fetchStatus: (transactionId) =>
    fetchAppleSubscriptionStatus(
      transactionId,
      appleApiCredentials(),
      APPLE_ALLOWED_ENVIRONMENTS,
    ),
  fetchTransactionInfo: (transactionId, environment) =>
    fetchAppleTransactionInfo(
      transactionId,
      environment,
      appleApiCredentials(),
    ),
  verifyJws: (jws) => verifyAppleJws(jws),
  findExisting,
  writeSubscription,
  bindOwner,
});

Deno.serve((req) => isVerifyPath(req) ? verifyPurchase(req) : webhook(req));

/**
 * First-owner-wins write in statements that are each atomic in Postgres
 * (LIFE-170), instead of a read followed by an upsert that could overwrite
 * `user_id` when two deliveries race:
 *   1. INSERT ... ON CONFLICT DO NOTHING — creates the row only if absent.
 *   2. Otherwise a conditional UPDATE. With an owner in the row, its WHERE
 *      matches only an unowned row or one already owned by that same user, so
 *      a different owner matches zero rows (→ owner_conflict). Without an
 *      owner the `user_id` column is not part of the update at all.
 * `row.user_id` is UUID-validated by the handler, so the filter value is safe.
 */
async function writeSubscription(
  row: SubscriptionRow,
): Promise<WriteResult> {
  const db = client();
  const inserted = await db.from("subscriptions")
    .upsert(row, {
      onConflict: "store,original_transaction_id",
      ignoreDuplicates: true,
    })
    .select("original_transaction_id");
  if (inserted.error) return writeFailure(inserted.error);
  if (inserted.data && inserted.data.length > 0) return { kind: "written" };

  const { user_id: owner, ...rest } = row;
  let q = db.from("subscriptions")
    .update(owner ? row : rest)
    .eq("store", row.store)
    .eq("original_transaction_id", row.original_transaction_id);
  if (owner) q = q.or(`user_id.is.null,user_id.eq.${owner}`);
  const updated = await q.select("original_transaction_id");
  if (updated.error) return writeFailure(updated.error);
  if (updated.data && updated.data.length > 0) return { kind: "written" };
  return owner ? { kind: "owner_conflict" } : {
    kind: "error",
    message: "row_vanished",
  };
}

/**
 * /verify on an UNOWNED row that holds newer store information: bind the
 * owner and nothing else. LIFE-192 slice 3a: one narrow RPC (migration
 * 20261216700000), whose single UPDATE matches only an unowned row or one
 * already owned by this same user (another account that won a race matches
 * zero rows → false → owner_conflict). Only `true`/`false` are verdicts; any
 * other answer throws (500, the client retries), never a 403.
 */
async function bindOwner(
  originalTransactionId: string,
  userId: string,
): Promise<"bound" | "owner_conflict"> {
  const { data, error } = await client().rpc("store_subscription_bind_owner", {
    p_store: "apple",
    p_otid: originalTransactionId,
    p_user: userId,
  });
  if (error) {
    if ((error as { code?: string }).code === "PGRST202") {
      console.error(
        "apple-asn-v2: bind RPC missing (PGRST202): apply migration 20261216700000_store_subscription_bind_owner first",
      );
    }
    throw new Error(`owner_bind_failed: ${error.message}`);
  }
  if (data === true) return "bound";
  if (data === false) return "owner_conflict";
  throw new Error("owner_bind_failed: unexpected answer from the bind RPC");
}

/**
 * Records this notification in the shared webhook_events ledger: DEDUP by
 * notificationUUID and LINEAGE (which event produced which entitlement).
 * Best-effort: an unavailable ledger returns "unknown" and the caller
 * proceeds; the upsert is idempotent and ordering-guarded.
 */
async function recordWebhookEvent(
  eventId: string,
  fields: WebhookFields,
): Promise<"new" | "duplicate" | "unknown"> {
  try {
    const db = client();
    // webhook_events.user_id is an FK too: a deleted owner is re-written NULL.
    const { error } = await insertLedgerRow(
      (r) =>
        db.rpc("webhook_event_insert", {
          p_store: r.store,
          p_event_id: r.event_id,
          p_user_id: r.user_id,
          p_original_transaction_id: r.original_transaction_id,
          p_notification_type: r.notification_type,
          p_outcome: r.outcome,
          p_environment: null,
          p_detail: r.detail,
          p_redrive_payload: r.redrive_payload,
        }),
      {
        store: "apple",
        event_id: eventId,
        user_id: fields.userId ?? null,
        original_transaction_id: fields.originalTransactionId ?? null,
        notification_type: fields.notificationType ?? null,
        outcome: fields.outcome,
        detail: fields.detail ?? null,
        redrive_payload: fields.redrivePayload ?? null,
      },
    );
    if (!error) return "new";
    // 23505 = unique_violation → Apple is retrying a notification we have a
    // gate row for. It is a duplicate ONLY if that delivery reached a final
    // outcome; a row still "received"/"error" (crash, failed cleanup) proves
    // nothing was applied, so the redelivery is processed again (the write is
    // idempotent). If the outcome cannot be read, process rather than drop.
    if ((error as { code?: string }).code === "23505") {
      const { data: prior, error: readError } = await client()
        .rpc("webhook_event_outcome", {
          p_store: "apple",
          p_event_id: eventId,
        });
      if (readError) return "unknown";
      return isTerminalOutcome(prior as string | null)
        ? "duplicate"
        : "unknown";
    }
    // PGRST202: the ledger RPC does not exist, i.e. this function was
    // deployed before its migration (LIFE-192; H1 order: migration first).
    if ((error as { code?: string }).code === "PGRST202") {
      console.error(
        "apple-asn-v2: ledger RPC missing (PGRST202): apply migration 20261216100000_store_webhook_ledger_rpc first",
      );
    }
    console.warn("apple-asn-v2: webhook_events insert warning", error.message);
    return "unknown";
  } catch (err) {
    console.warn("apple-asn-v2: webhook_events store unavailable", err);
    return "unknown";
  }
}

/** Removes a replay-gate row so the store's retry can reprocess. */
async function deleteWebhookEvent(eventId: string): Promise<void> {
  try {
    await client().rpc("webhook_event_release", {
      p_store: "apple",
      p_event_id: eventId,
    });
  } catch (err) {
    console.warn("apple-asn-v2: could not clear replay gate", err);
  }
}

/** Settles a "received" gate row to its real outcome. */
async function markWebhookOutcome(
  eventId: string,
  outcome: string,
): Promise<void> {
  try {
    await client().rpc("webhook_event_settle", {
      p_store: "apple",
      p_event_id: eventId,
      p_outcome: outcome,
    });
  } catch (err) {
    console.warn("apple-asn-v2: could not settle webhook outcome", err);
  }
}
