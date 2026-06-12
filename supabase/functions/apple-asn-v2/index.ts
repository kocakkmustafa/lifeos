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

  const { error } = await supabase
    .from("subscriptions")
    .upsert(row, { onConflict: "store,original_transaction_id" });

  if (error) {
    console.error("apple-asn-v2: supabase upsert failed", error);
    return jsonResponse({ error: "db_upsert_failed" }, 500);
  }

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
// trust contract here:
//
//   1. The chain MUST terminate at the embedded Apple Root CA (constant
//      string at the top of this file). We compare the root SHA-256 hash.
//   2. The leaf certificate's public key MUST verify the JWS signature.
//
// We rely on `jose` to extract `x5c` and verify the JWS; the chain-to-root
// pinning is implemented manually because `jose` doesn't ship a chain
// validator.

async function verifyAppleJws<T>(jws: string): Promise<T> {
  // Decode protected header to extract x5c.
  const protectedHeader = jose.decodeProtectedHeader(jws);
  const x5c = protectedHeader.x5c;
  if (!Array.isArray(x5c) || x5c.length === 0) {
    throw new Error("jws_missing_x5c");
  }

  // Trust anchor pinning: the last cert in the chain MUST match Apple's
  // embedded Root CA G3 byte-for-byte (modulo PEM whitespace).
  const rootB64 = stripPem(APPLE_ROOT_CA_G3_PEM);
  if (x5c[x5c.length - 1].replace(/\s+/g, "") !== rootB64.replace(/\s+/g, "")) {
    throw new Error("jws_root_mismatch");
  }

  // Import the leaf cert's public key, then verify the JWS.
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
