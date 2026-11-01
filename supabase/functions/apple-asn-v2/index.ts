// Apple App Store Server Notifications V2 webhook handler.
//
// Receives `signedPayload` JWS notifications from Apple, verifies the JWS
// signature chain against Apple's root, decodes the embedded payload, then
// upserts the resulting subscription row into `public.subscriptions`.
//
// Architecture:
//   1. Parse `{ signedPayload: <JWS> }` from the request body.
//   2. Decode header → extract x5c chain → verify trust against Apple Root CA.
//   3. Decode payload → extract `signedTransactionInfo` + `signedRenewalInfo`
//      (both JWS, both verified against the same chain).
//   4. Map notificationType → SubscriptionStatus.
//   5. Resolve user_id via appAccountToken (set by the Flutter client at
//      purchase time) and upsert the subscription row.
//
// Apple references:
//   - Notification body:    https://developer.apple.com/documentation/appstoreservernotifications/responsebodyv2
//   - JWS payload reference: https://developer.apple.com/documentation/appstoreservernotifications/jwsdecodedheader
//   - x5c chain validation:  https://developer.apple.com/documentation/appstoreservernotifications/verifying-the-signature-of-a-store-server-notification

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.45.4";
import * as jose from "https://deno.land/x/jose@v5.9.6/index.ts";
import * as x509 from "https://esm.sh/@peculiar/x509@1.12.3";

import {
  AppleJWSRenewalInfoDecodedPayload,
  AppleJWSTransactionDecodedPayload,
  AppleNotificationData,
  AppleNotificationSubtype,
  AppleNotificationType,
  AppleResponseBodyV2DecodedPayload,
  periodFromProductId,
  SubscriptionRow,
  SubscriptionStatus,
  tierFromProductId,
} from "../_shared/types.ts";

// ─── Apple Root CA G3 (PEM) ──────────────────────────────────────────────────
// Distributed by Apple at https://www.apple.com/certificateauthority/
// Embedded as a constant so the function has no runtime fetch dependency.
const APPLE_ROOT_CA_G3_PEM = `-----BEGIN CERTIFICATE-----
MIICQzCCAcmgAwIBAgIILcX8iNLFS5UwCgYIKoZIzj0EAwMwZzEbMBkGA1UEAwwS
QXBwbGUgUm9vdCBDQSAtIEczMSYwJAYDVQQLDB1BcHBsZSBDZXJ0aWZpY2F0aW9u
IEF1dGhvcml0eTETMBEGA1UECgwKQXBwbGUgSW5jLjELMAkGA1UEBhMCVVMwHhcN
MTQwNDMwMTgxOTA2WhcNMzkwNDMwMTgxOTA2WjBnMRswGQYDVQQDDBJBcHBsZSBS
b290IENBIC0gRzMxJjAkBgNVBAsMHUFwcGxlIENlcnRpZmljYXRpb24gQXV0aG9y
aXR5MRMwEQYDVQQKDApBcHBsZSBJbmMuMQswCQYDVQQGEwJVUzB2MBAGByqGSM49
AgEGBSuBBAAiA2IABJjpLz1AcqTtkyJygRMc3RCV8cWjTnHcFBbZDuWmBSp3ZHtf
TjjTuxxEtX/1H7YyYl3J6YRbTzBPEVoA/VhYDKX1DyxNB0cTddqXl5dvMVztK517
IDvYuVTZXpmkOlEKMaNCMEAwHQYDVR0OBBYEFLuw3qFYM4iapIqZ3r6966/ayySr
MA8GA1UdEwEB/wQFMAMBAf8wDgYDVR0PAQH/BAQDAgEGMAoGCCqGSM49BAMDA2gA
MGUCMQCD6cHEFl4aXTQY2e3v9GwOAEZLuN+yRhHFD/3meoyhpmvOwgPUnPWTxnS4
at+qIxUCMG1mihDK1A3UT82NQz60imOlM27jbdoXt2QfyFMm+YhidDkLF1vLUagM
6BgD56KyKA==
-----END CERTIFICATE-----`;

const APPLE_BUNDLE_ID = Deno.env.get("APPLE_BUNDLE_ID") ??
  "com.mustafakaankocak.lifeos";
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ??
  "";

// ─── HTTP entry point ────────────────────────────────────────────────────────

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== "POST") {
    return new Response("Method Not Allowed", { status: 405 });
  }

  let signedPayload: string;
  try {
    const body = await req.json() as { signedPayload?: string };
    if (!body.signedPayload || typeof body.signedPayload !== "string") {
      return jsonResponse({ error: "missing_signed_payload" }, 400);
    }
    signedPayload = body.signedPayload;
  } catch (_err) {
    return jsonResponse({ error: "invalid_json" }, 400);
  }

  // 1. Verify + decode the outer notification JWS.
  let payload: AppleResponseBodyV2DecodedPayload;
  try {
    payload = await verifyAppleJws<AppleResponseBodyV2DecodedPayload>(
      signedPayload,
    );
  } catch (err) {
    console.error("apple-asn-v2: JWS verification failed", err);
    return jsonResponse({ error: "invalid_signature" }, 400);
  }

  // Bundle ID guard — reject notifications targeting another app.
  if (
    payload.data?.bundleId && payload.data.bundleId !== APPLE_BUNDLE_ID
  ) {
    console.warn(
      `apple-asn-v2: rejecting bundleId mismatch (got=${payload.data.bundleId}, expected=${APPLE_BUNDLE_ID})`,
    );
    return jsonResponse({ error: "bundle_id_mismatch" }, 400);
  }

  // 2. Verify + decode the embedded transaction / renewal info JWS.
  const data = payload.data;
  let transactionInfo: AppleJWSTransactionDecodedPayload | null = null;
  let renewalInfo: AppleJWSRenewalInfoDecodedPayload | null = null;

  if (data?.signedTransactionInfo) {
    try {
      transactionInfo = await verifyAppleJws<
        AppleJWSTransactionDecodedPayload
      >(data.signedTransactionInfo);
    } catch (err) {
      console.error("apple-asn-v2: signedTransactionInfo verify failed", err);
    }
  }
  if (data?.signedRenewalInfo) {
    try {
      renewalInfo = await verifyAppleJws<AppleJWSRenewalInfoDecodedPayload>(
        data.signedRenewalInfo,
      );
    } catch (err) {
      console.error("apple-asn-v2: signedRenewalInfo verify failed", err);
    }
  }

  // TEST notifications carry no transaction; acknowledge with 200 so Apple
  // doesn't keep retrying.
  if (payload.notificationType === "TEST") {
    console.log("apple-asn-v2: TEST notification received");
    return jsonResponse({ ok: true, notificationType: "TEST" }, 200);
  }

  if (!transactionInfo) {
    // Unknown / unsupported notification — still return 200 so Apple stops
    // retrying. We log so the founder can investigate.
    console.warn(
      `apple-asn-v2: no transaction info for notificationType=${payload.notificationType}`,
    );
    return jsonResponse(
      { ok: true, skipped: true, reason: "no_transaction_info" },
      200,
    );
  }

  // 3. Map the notification onto a canonical subscription row.
  const row = buildSubscriptionRow({
    payload,
    data,
    transactionInfo,
    renewalInfo,
  });

  // 4. Upsert.
  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false },
  });

  // Replay gate. A duplicate is acknowledged with 200 without reprocessing —
  // Apple stops retrying, and the ledger already records what the first
  // delivery did.
  const seen = await recordWebhookEvent(payload.notificationUUID, {
    userId: row.user_id,
    originalTransactionId: row.original_transaction_id,
    notificationType: payload.notificationType,
    // "received", not "applied". The upsert has not run yet, and recording
    // success before doing the work made the ledger claim an entitlement had
    // landed when it had not. Updated to the real outcome below.
    outcome: "received",
    detail: { subtype: payload.subtype ?? null, status: row.status },
  });
  if (seen === "duplicate") {
    console.log(
      `apple-asn-v2: duplicate notificationUUID=${payload.notificationUUID}, acknowledged without reprocessing`,
    );
    return jsonResponse(
      { ok: true, duplicate: true, notificationType: payload.notificationType },
      200,
    );
  }

  // An unattributable purchase is logged loudly rather than accepted quietly.
  // subscriptions.user_id is nullable and the store sends no account token
  // when the buyer was signed out, but reconcileFromServer matches on user_id
  // — so a NULL row can never reach the person who paid. Surfaced in
  // public.v_unattributed_purchases.
  if (!row.user_id) {
    console.warn(
      `apple-asn-v2: UNATTRIBUTED purchase — no appAccountToken on otid=${row.original_transaction_id}. The buyer cannot receive this entitlement until it is back-filled.`,
    );
  }

  const { error } = await supabase
    .from("subscriptions")
    .upsert(row, { onConflict: "store,original_transaction_id" });

  if (error) {
    console.error("apple-asn-v2: supabase upsert failed", error);
    // Give Apple its retry back.
    //
    // The replay gate above inserted this notificationUUID BEFORE the upsert,
    // so Apple's next delivery of the same notification would hit the gate,
    // be called a duplicate and get a 200 — the store would stop retrying an
    // event that never applied. That inverted the premise this whole
    // mechanism rests on ("the store's retry covers the next few minutes").
    // Removing the gate row restores it; the upsert is idempotent, so a
    // concurrent redelivery is harmless.
    await deleteWebhookEvent(payload.notificationUUID);
    // Recorded so a store retrying into a permanent failure leaves a trace to
    // act on rather than only a log line that scrolls away.
    await recordWebhookEvent(`${payload.notificationUUID}:error`, {
      userId: row.user_id,
      originalTransactionId: row.original_transaction_id,
      notificationType: payload.notificationType,
      outcome: "error",
      detail: { message: error.message },
      // Apple's own retry covers the next few minutes; this covers what
      // happens after its window closes, which is when a paying subscriber
      // would otherwise silently lose a renewal.
      redrivePayload: row as unknown as Record<string, unknown>,
    });
    return jsonResponse({ error: "db_upsert_failed" }, 500);
  }

  // Now it really did apply.
  await markWebhookOutcome(
    payload.notificationUUID,
    row.user_id ? "applied" : "unattributed",
  );

  return jsonResponse(
    {
      ok: true,
      notificationType: payload.notificationType,
      subtype: payload.subtype ?? null,
      originalTransactionId: transactionInfo.originalTransactionId,
    },
    200,
  );
});

// ─── Notification → row mapping ──────────────────────────────────────────────

interface BuildRowArgs {
  payload: AppleResponseBodyV2DecodedPayload;
  data?: AppleNotificationData;
  transactionInfo: AppleJWSTransactionDecodedPayload;
  renewalInfo: AppleJWSRenewalInfoDecodedPayload | null;
}

/// Best available store-side event time for ordering retried notifications.
function appleSignedDate(
  payload: { signedDate?: number },
  transactionInfo: { signedDate?: number },
): string | null {
  const ms = payload.signedDate ?? transactionInfo.signedDate;
  return typeof ms === "number" ? new Date(ms).toISOString() : null;
}

/**
 * Records this notification in the shared webhook_events ledger.
 *
 * Two jobs in one write, both required by roadmap §9 P0-05:
 *   - DEDUP. Apple retries a notification until it is acknowledged, and this
 *     function had no ledger at all — google-rtdn has recorded its Pub/Sub
 *     messageId since be-10, apple-asn-v2 referenced the table zero times.
 *     Every ASN carries a notificationUUID, which is exactly this key.
 *   - LINEAGE. Records which event produced which entitlement, whether it
 *     applied, and who it was attributed to — so an entitlement can be traced
 *     back to the receipt that created it, and an unattributable purchase is
 *     counted instead of silently accumulating.
 *
 * Best-effort by design: a ledger that is unavailable must not stop a
 * legitimate entitlement being written, so a failure here returns "unknown"
 * and the caller proceeds. The upsert is idempotent and now ordering-guarded,
 * so reprocessing is safe.
 */
async function recordWebhookEvent(
  eventId: string,
  fields: {
    userId?: string | null;
    originalTransactionId?: string | null;
    notificationType?: string | null;
    outcome: string;
    detail?: Record<string, unknown> | null;
    /**
     * The subscriptions row this event was trying to write. Saved ONLY on a
     * failure, so redrive_failed_subscription_writes has something to replay.
     * Recording that a write failed without recording what it was writing is
     * visibility, not recovery — the state the P0-05 review found.
     */
    redrivePayload?: Record<string, unknown> | null;
  },
): Promise<"new" | "duplicate" | "unknown"> {
  try {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
      auth: { persistSession: false },
    });
    const { error } = await supabase.from("webhook_events").insert({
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

/**
 * Removes a replay-gate row so the store's own retry can reprocess the
 * notification. Called only when the write it was gating failed.
 */
async function deleteWebhookEvent(eventId: string): Promise<void> {
  try {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
      auth: { persistSession: false },
    });
    await supabase.from("webhook_events").delete()
      .eq("store", "apple").eq("event_id", eventId);
  } catch (err) {
    // Best effort. Failing here costs Apple's retry, not correctness: the
    // re-drive still holds the payload.
    console.warn("apple-asn-v2: could not clear replay gate", err);
  }
}

/** Settles a "received" gate row to its real outcome after the write. */
async function markWebhookOutcome(
  eventId: string,
  outcome: string,
): Promise<void> {
  try {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
      auth: { persistSession: false },
    });
    await supabase.from("webhook_events").update({ outcome })
      .eq("store", "apple").eq("event_id", eventId);
  } catch (err) {
    console.warn("apple-asn-v2: could not settle webhook outcome", err);
  }
}

function buildSubscriptionRow(args: BuildRowArgs): SubscriptionRow {
  const { payload, data, transactionInfo, renewalInfo } = args;

  const status = mapAppleStatus(payload.notificationType, payload.subtype);
  const productId = transactionInfo.productId;

  // appAccountToken is a client-supplied UUID — when the Flutter client sets
  // it equal to `auth.users.id` at purchase time, this becomes our linkage.
  const userId = transactionInfo.appAccountToken ??
    renewalInfo?.appAccountToken ?? null;

  return {
    user_id: userId,
    store: "apple",
    product_id: productId,
    tier: tierFromProductId(productId),
    period: periodFromProductId(productId),
    status,
    original_transaction_id: transactionInfo.originalTransactionId,
    latest_transaction_id: transactionInfo.transactionId,
    environment: data?.environment ?? transactionInfo.environment ?? null,
    expires_at: transactionInfo.expiresDate
      ? new Date(transactionInfo.expiresDate).toISOString()
      : null,
    grace_period_expires_at: renewalInfo?.gracePeriodExpiresDate
      ? new Date(renewalInfo.gracePeriodExpiresDate).toISOString()
      : null,
    auto_renew: renewalInfo?.autoRenewStatus === 1,
    last_notification_type: payload.notificationType,
    last_notification_subtype: payload.subtype ?? null,
    last_notification_at: new Date().toISOString(),
    // The STORE's own signing time, not our receipt time. Apple retries a
    // notification until acknowledged, and the retry reaches us LATER than the
    // original it replays — so `new Date()` orders retries exactly backwards.
    // Falls back to the transaction's signedDate, then to null (a null never
    // blocks an update; see the trigger in
    // 20260820100000_subscriptions_reject_stale_notifications).
    store_event_at: appleSignedDate(payload, transactionInfo),
    raw_payload: {
      notificationUUID: payload.notificationUUID,
      transactionInfo,
      renewalInfo,
    },
  };
}

/**
 * Project the Apple (notificationType, subtype) pair onto our canonical
 * SubscriptionStatus union. The mapping follows the lifecycle described at:
 * https://developer.apple.com/documentation/appstoreservernotifications/notificationtype
 */
function mapAppleStatus(
  type: AppleNotificationType,
  subtype: AppleNotificationSubtype | undefined,
): SubscriptionStatus {
  switch (type) {
    case "SUBSCRIBED":
      return "active";
    case "DID_RENEW":
      return "active";
    case "DID_FAIL_TO_RENEW":
      // Subtype GRACE_PERIOD → still entitled; otherwise final retry-window
      // failure (Apple will follow up with EXPIRED).
      return subtype === "GRACE_PERIOD" ? "in_grace_period" : "expired";
    case "EXPIRED":
      return "expired";
    case "GRACE_PERIOD_EXPIRED":
      return "expired";
    case "REFUND":
      return "refunded";
    case "REFUND_REVERSED":
      return "active";
    case "REVOKE":
      return "revoked";
    case "DID_CHANGE_RENEWAL_STATUS":
      // Disabling auto-renew leaves the user entitled until expiry, so we
      // keep them active and rely on `auto_renew=false` to differentiate.
      return "active";
    case "DID_CHANGE_RENEWAL_PREF":
      return "active";
    case "PRICE_INCREASE":
    case "OFFER_REDEEMED":
    case "RENEWAL_EXTENDED":
    case "RENEWAL_EXTENSION":
      return "active";
    case "REFUND_DECLINED":
      return "active";
    default:
      return "active";
  }
}

// ─── Apple JWS verification ──────────────────────────────────────────────────
//
// Apple signs notifications with an ECDSA leaf certificate; the JWS header
// `x5c` carries the full chain: [leaf, intermediate, Apple Root CA G3]. The
// trust contract here is FAIL-CLOSED and validates the WHOLE chain:
//
//   1. x5c MUST be exactly [leaf, intermediate, root] (length === 3).
//   2. The root (x5c[2]) MUST match Apple's embedded Root CA G3 byte-for-byte
//      (trust-anchor pinning).
//   3. Each certificate's signature MUST verify against its issuer's public
//      key:  leaf ⟵ intermediate ⟵ root.  (root is self-signed → verified
//      against the pinned anchor's own key.)
//   4. Every certificate MUST be within its notBefore/notAfter validity window.
//   5. Only THEN do we trust the leaf public key to verify the JWS signature.
//
// `jose` ships no chain validator, so we use `@peculiar/x509` to parse each
// certificate, enforce validity windows, and verify every signature link.
// Any failure throws → the caller returns 400 / does not upsert (fail-closed).

async function verifyAppleJws<T>(jws: string): Promise<T> {
  // Decode protected header to extract x5c.
  const protectedHeader = jose.decodeProtectedHeader(jws);
  const x5c = protectedHeader.x5c;
  if (!Array.isArray(x5c) || x5c.length === 0) {
    throw new Error("jws_missing_x5c");
  }

  // (1) Apple always sends a 3-element chain [leaf, intermediate, root].
  // Reject anything else outright — a shorter/longer chain is never valid.
  if (x5c.length !== 3) {
    throw new Error("jws_unexpected_chain_length");
  }

  // (2) Trust anchor pinning: the last cert in the chain MUST match Apple's
  // embedded Root CA G3 byte-for-byte (modulo PEM whitespace). This binds the
  // whole chain to a key we control — a forged self-signed root cannot match.
  const rootB64 = stripPem(APPLE_ROOT_CA_G3_PEM).replace(/\s+/g, "");
  if (x5c[x5c.length - 1].replace(/\s+/g, "") !== rootB64) {
    throw new Error("jws_root_mismatch");
  }

  // Parse all three certificates (peculiar accepts base64 DER directly).
  let leaf: x509.X509Certificate;
  let intermediate: x509.X509Certificate;
  let root: x509.X509Certificate;
  try {
    leaf = new x509.X509Certificate(x5c[0].replace(/\s+/g, ""));
    intermediate = new x509.X509Certificate(x5c[1].replace(/\s+/g, ""));
    root = new x509.X509Certificate(x5c[2].replace(/\s+/g, ""));
  } catch (_e) {
    throw new Error("jws_cert_parse_failed");
  }

  // (4) Validity window — reject expired / not-yet-valid certs.
  const now = new Date();
  for (const c of [leaf, intermediate, root]) {
    if (now < c.notBefore || now > c.notAfter) {
      throw new Error("jws_cert_expired");
    }
  }

  // (3) Chain signature verification: leaf ⟵ intermediate ⟵ root, and root
  // self-signature against the pinned anchor (step 2 already guarantees this
  // cert is byte-identical to Apple Root CA G3).
  const leafOk = await leaf.verify({
    publicKey: intermediate.publicKey,
    signatureOnly: true,
  });
  if (!leafOk) throw new Error("jws_leaf_not_signed_by_intermediate");

  const interOk = await intermediate.verify({
    publicKey: root.publicKey,
    signatureOnly: true,
  });
  if (!interOk) throw new Error("jws_intermediate_not_signed_by_root");

  const rootOk = await root.verify({
    publicKey: root.publicKey,
    signatureOnly: true,
  });
  if (!rootOk) throw new Error("jws_root_self_signature_invalid");

  // (5) Only now trust the leaf public key to verify the JWS signature.
  const leafPem = base64ToPem(x5c[0]);
  const publicKey = await jose.importX509(leafPem, "ES256");

  const { payload } = await jose.jwtVerify(jws, publicKey, {
    algorithms: ["ES256"],
  });

  return payload as unknown as T;
}

/** Strip PEM header/footer/newlines, leaving the base64 body. */
function stripPem(pem: string): string {
  return pem
    .replace(/-----BEGIN [^-]+-----/, "")
    .replace(/-----END [^-]+-----/, "")
    .replace(/\s+/g, "");
}

/** Wrap a base64 cert blob into a PEM block for `jose.importX509`. */
function base64ToPem(b64: string): string {
  const compact = b64.replace(/\s+/g, "");
  const chunks = compact.match(/.{1,64}/g) ?? [compact];
  return `-----BEGIN CERTIFICATE-----\n${
    chunks.join("\n")
  }\n-----END CERTIFICATE-----`;
}

// ─── Helpers ────────────────────────────────────────────────────────────────

function jsonResponse(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });
}
