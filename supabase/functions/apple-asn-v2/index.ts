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

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.45.4";

import {
  type AppleEnvironment,
  createAppleHandler,
  type WebhookFields,
} from "./handler.ts";
import { verifyAppleJws } from "./verify.ts";

const APPLE_BUNDLE_ID = Deno.env.get("APPLE_BUNDLE_ID") ??
  "com.mustafakaankocak.lifeos";
// Comma-separated. Default accepts both because TestFlight and App Review
// purchases are Sandbox; set to "Production" once that is no longer needed.
const APPLE_ALLOWED_ENVIRONMENTS = (Deno.env.get("APPLE_ALLOWED_ENVIRONMENTS") ??
  "Production,Sandbox").split(",").map((s) => s.trim()).filter((s) =>
    s === "Production" || s === "Sandbox"
  ) as AppleEnvironment[];
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ??
  "";

function client() {
  return createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false },
  });
}

Deno.serve(createAppleHandler({
  bundleId: APPLE_BUNDLE_ID,
  allowedEnvironments: APPLE_ALLOWED_ENVIRONMENTS,
  verifyJws: (jws) => verifyAppleJws(jws),
  findExisting: async (originalTransactionId) => {
    const { data, error } = await client().from("subscriptions")
      .select("user_id, store_event_at")
      .eq("store", "apple").eq("original_transaction_id", originalTransactionId)
      .maybeSingle();
    // Fail closed: if ownership cannot be read, do not write.
    if (error) throw new Error(`existing_lookup_failed: ${error.message}`);
    return data;
  },
  upsertSubscription: async (row) => {
    const { error } = await client().from("subscriptions")
      .upsert(row, { onConflict: "store,original_transaction_id" });
    return { error };
  },
  recordEvent: recordWebhookEvent,
  releaseEvent: deleteWebhookEvent,
  settleEvent: markWebhookOutcome,
}));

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
    const { error } = await client().from("webhook_events").insert({
      store: "apple",
      event_id: eventId,
      user_id: fields.userId ?? null,
      original_transaction_id: fields.originalTransactionId ?? null,
      notification_type: fields.notificationType ?? null,
      outcome: fields.outcome,
      detail: fields.detail ?? null,
      redrive_payload: fields.redrivePayload ?? null,
    });
    if (!error) return "new";
    // 23505 = unique_violation → Apple is retrying one we already handled.
    if ((error as { code?: string }).code === "23505") return "duplicate";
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
    await client().from("webhook_events").delete()
      .eq("store", "apple").eq("event_id", eventId);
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
    await client().from("webhook_events").update({ outcome })
      .eq("store", "apple").eq("event_id", eventId);
  } catch (err) {
    console.warn("apple-asn-v2: could not settle webhook outcome", err);
  }
}
