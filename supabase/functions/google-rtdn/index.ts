// Google Play Real-Time Developer Notifications (RTDN) webhook handler.
//
// Receives Pub/Sub push messages containing base64-encoded
// DeveloperNotification payloads. For subscription notifications, we then
// call the Google Play Developer API v3 to fetch the authoritative
// SubscriptionPurchaseV2 record (state, expiry, renewal status, account
// linkage) — Pub/Sub messages alone don't carry enough information.
//
// Architecture:
//   1. Parse Pub/Sub envelope: `{ message: { data, messageId }, subscription }`
//   2. Base64-decode `message.data` → DeveloperNotification JSON.
//   3. If subscriptionNotification: mint a service-account JWT, exchange
//      for an OAuth2 access token, fetch SubscriptionPurchaseV2 from
//      `androidpublisher.googleapis.com/v3/...`.
//   4. Combine notification-type + V2 state into canonical SubscriptionStatus.
//   5. Resolve user_id via `externalAccountIdentifiers.obfuscatedExternalAccountId`
//      (set by the Flutter client at purchase time) and upsert.
//
// References:
//   - RTDN payload:    https://developer.android.com/google/play/billing/rtdn-reference
//   - Subscriptions:   https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.subscriptionsv2/get
//   - Service auth:    https://developers.google.com/identity/protocols/oauth2/service-account

import { createClient } from "https://esm.sh/@supabase/supabase-js@2.45.4";
import * as jose from "https://deno.land/x/jose@v5.9.6/index.ts";

import {
  GoogleDeveloperNotification,
  GoogleOneTimeProductNotification,
  GooglePlaySubscriptionPurchaseV2,
  GoogleServiceAccountKey,
  GoogleSubscriptionNotification,
  GoogleSubscriptionNotificationType,
  GoogleSubscriptionState,
  periodFromProductId,
  SubscriptionRow,
  SubscriptionStatus,
  tierFromProductId,
} from "../_shared/types.ts";

const GOOGLE_PLAY_PACKAGE_NAME = Deno.env.get("GOOGLE_PLAY_PACKAGE_NAME") ??
  "com.mustafakaankocak.lifeos";
const GOOGLE_PLAY_SERVICE_ACCOUNT_KEY = Deno.env.get(
  "GOOGLE_PLAY_SERVICE_ACCOUNT_KEY",
) ?? "";
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ??
  "";

const ANDROIDPUBLISHER_SCOPE =
  "https://www.googleapis.com/auth/androidpublisher";

// ─── HTTP entry point ────────────────────────────────────────────────────────

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== "POST") {
    return new Response("Method Not Allowed", { status: 405 });
  }

  let envelope: PubSubEnvelope;
  try {
    envelope = await req.json();
  } catch (_err) {
    return jsonResponse({ error: "invalid_json" }, 400);
  }

  const messageData = envelope.message?.data;
  if (!messageData) {
    return jsonResponse({ error: "missing_message_data" }, 400);
  }

  // Pub/Sub push delivers the payload as base64; decode + parse.
  let notification: GoogleDeveloperNotification;
  try {
    const json = atob(messageData);
    notification = JSON.parse(json);
  } catch (err) {
    console.error("google-rtdn: failed to decode message.data", err);
    // Pub/Sub will retry on non-2xx, so we acknowledge bad messages with 200
    // to avoid an infinite retry loop on corrupted payloads.
    return jsonResponse({ ok: false, reason: "decode_failed" }, 200);
  }

  // Package guard — reject notifications targeting another app.
  if (notification.packageName !== GOOGLE_PLAY_PACKAGE_NAME) {
    console.warn(
      `google-rtdn: package mismatch (got=${notification.packageName}, expected=${GOOGLE_PLAY_PACKAGE_NAME})`,
    );
    return jsonResponse({ ok: false, reason: "package_mismatch" }, 200);
  }

  // RTDN ships several notification flavors — we only act on subscriptions
  // and one-time products. Test pings and voided-purchase notifications are
  // logged and acknowledged.
  if (notification.testNotification) {
    console.log("google-rtdn: TEST notification received");
    return jsonResponse({ ok: true, kind: "test" }, 200);
  }

  if (notification.subscriptionNotification) {
    return await handleSubscription(notification.subscriptionNotification);
  }

  if (notification.oneTimeProductNotification) {
    return await handleOneTimeProduct(notification.oneTimeProductNotification);
  }

  if (notification.voidedPurchaseNotification) {
    console.log(
      "google-rtdn: voidedPurchaseNotification received",
      notification.voidedPurchaseNotification,
    );
    return jsonResponse({ ok: true, kind: "voided" }, 200);
  }

  return jsonResponse({ ok: true, kind: "unknown" }, 200);
});

// ─── Subscription notification handler ───────────────────────────────────────

async function handleSubscription(
  n: GoogleSubscriptionNotification,
): Promise<Response> {
  let purchase: GooglePlaySubscriptionPurchaseV2 | null = null;
  try {
    const accessToken = await getGoogleAccessToken();
    purchase = await fetchSubscriptionPurchaseV2(
      accessToken,
      GOOGLE_PLAY_PACKAGE_NAME,
      n.purchaseToken,
    );
  } catch (err) {
    console.error(
      "google-rtdn: failed to fetch SubscriptionPurchaseV2",
      err,
    );
    // We still upsert what we know from the notification — better partial
    // state than dropping the event entirely. Pub/Sub won't retry on 2xx.
  }

  const row = buildSubscriptionRow(n, purchase);

  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false },
  });

  const { error } = await supabase
    .from("subscriptions")
    .upsert(row, { onConflict: "store,original_transaction_id" });

  if (error) {
    console.error("google-rtdn: supabase upsert failed", error);
    return jsonResponse({ error: "db_upsert_failed" }, 500);
  }

  return jsonResponse(
    { ok: true, notificationType: n.notificationType, productId: row.product_id },
    200,
  );
}

// ─── One-time product (lifetime SKU) handler ─────────────────────────────────

async function handleOneTimeProduct(
  n: GoogleOneTimeProductNotification,
): Promise<Response> {
  // The lifetime SKU (`com.mustafakaankocak.lifeos.pro.lifetime`) is registered
  // as a one-time product on Play Console. We record the purchase with no
  // expiry; revocation is the only way to lose it (handled below by status).
  //
  // We do NOT call the Play Developer API here — the notification carries
  // enough information for a single non-consumable purchase. If the founder
  // later needs richer state (e.g., refunds), wire in
  // `purchases.products.get` mirroring the subscription path.

  const status: SubscriptionStatus = n.notificationType === 2
    ? "cancelled" // ONE_TIME_PRODUCT_CANCELED (refund issued)
    : "active"; // ONE_TIME_PRODUCT_PURCHASED

  const row: SubscriptionRow = {
    user_id: null,
    store: "google",
    product_id: n.sku,
    tier: tierFromProductId(n.sku),
    period: periodFromProductId(n.sku),
    status,
    original_transaction_id: n.purchaseToken,
    latest_transaction_id: n.purchaseToken,
    environment: null,
    expires_at: null, // lifetime — no expiry
    auto_renew: false,
    last_notification_type: `ONE_TIME_${n.notificationType}`,
    last_notification_subtype: null,
    last_notification_at: new Date().toISOString(),
    raw_payload: { notification: n },
  };

  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false },
  });
  const { error } = await supabase
    .from("subscriptions")
    .upsert(row, { onConflict: "store,original_transaction_id" });
  if (error) {
    console.error("google-rtdn: one-time upsert failed", error);
    return jsonResponse({ error: "db_upsert_failed" }, 500);
  }
  return jsonResponse({ ok: true, kind: "one_time", sku: n.sku }, 200);
}

// ─── Notification → row mapping ──────────────────────────────────────────────

function buildSubscriptionRow(
  n: GoogleSubscriptionNotification,
  purchase: GooglePlaySubscriptionPurchaseV2 | null,
): SubscriptionRow {
  const productId = purchase?.lineItems?.[0]?.productId ?? n.subscriptionId;
  const expiryTimeIso = purchase?.lineItems?.[0]?.expiryTime ?? null;
  const autoRenew =
    purchase?.lineItems?.[0]?.autoRenewingPlan?.autoRenewEnabled ?? true;

  // Prefer the authoritative state from the V2 API; fall back to mapping
  // the notification type when the API call failed.
  const status: SubscriptionStatus = purchase?.subscriptionState
    ? mapGoogleState(purchase.subscriptionState)
    : mapGoogleNotificationType(n.notificationType);

  // obfuscatedExternalAccountId is the user-supplied opaque ID we set on the
  // Flutter client at purchase time — when the client sets it to the
  // Supabase auth.users.id, this becomes our linkage.
  const userId =
    purchase?.externalAccountIdentifiers?.obfuscatedExternalAccountId ??
      purchase?.externalAccountIdentifiers?.externalAccountId ?? null;

  return {
    user_id: userId,
    store: "google",
    product_id: productId,
    tier: tierFromProductId(productId),
    period: periodFromProductId(productId),
    status,
    original_transaction_id: n.purchaseToken,
    latest_transaction_id: purchase?.latestOrderId ?? n.purchaseToken,
    environment: purchase?.testPurchase ? "Sandbox" : "Production",
    expires_at: expiryTimeIso,
    grace_period_expires_at: null,
    auto_renew: autoRenew,
    last_notification_type: notificationTypeLabel(n.notificationType),
    last_notification_subtype: null,
    last_notification_at: new Date().toISOString(),
    raw_payload: { notification: n, purchase },
  };
}

function mapGoogleNotificationType(
  type: GoogleSubscriptionNotificationType,
): SubscriptionStatus {
  switch (type) {
    case 1: // SUBSCRIPTION_RECOVERED
    case 2: // SUBSCRIPTION_RENEWED
    case 4: // SUBSCRIPTION_PURCHASED
    case 7: // SUBSCRIPTION_RESTARTED
    case 8: // SUBSCRIPTION_PRICE_CHANGE_CONFIRMED
      return "active";
    case 3: // SUBSCRIPTION_CANCELED — user cancelled; entitled until expiry
      return "cancelled";
    case 5: // SUBSCRIPTION_ON_HOLD
      return "on_hold";
    case 6: // SUBSCRIPTION_IN_GRACE_PERIOD
      return "in_grace_period";
    case 10: // SUBSCRIPTION_PAUSED
    case 11: // SUBSCRIPTION_PAUSE_SCHEDULE_CHANGED
      return "paused";
    case 12: // SUBSCRIPTION_REVOKED
      return "revoked";
    case 13: // SUBSCRIPTION_EXPIRED
      return "expired";
    case 9: // SUBSCRIPTION_DEFERRED — kept entitled, expiry shifts
      return "active";
    case 20: // SUBSCRIPTION_PENDING_PURCHASE_CANCELED
      return "cancelled";
    default:
      return "active";
  }
}

function mapGoogleState(state: GoogleSubscriptionState): SubscriptionStatus {
  switch (state) {
    case "SUBSCRIPTION_STATE_ACTIVE":
      return "active";
    case "SUBSCRIPTION_STATE_CANCELED":
      return "cancelled";
    case "SUBSCRIPTION_STATE_IN_GRACE_PERIOD":
      return "in_grace_period";
    case "SUBSCRIPTION_STATE_ON_HOLD":
      return "on_hold";
    case "SUBSCRIPTION_STATE_PAUSED":
      return "paused";
    case "SUBSCRIPTION_STATE_EXPIRED":
      return "expired";
    case "SUBSCRIPTION_STATE_PENDING":
      return "active";
    default:
      return "active";
  }
}

function notificationTypeLabel(type: number): string {
  const map: Record<number, string> = {
    1: "SUBSCRIPTION_RECOVERED",
    2: "SUBSCRIPTION_RENEWED",
    3: "SUBSCRIPTION_CANCELED",
    4: "SUBSCRIPTION_PURCHASED",
    5: "SUBSCRIPTION_ON_HOLD",
    6: "SUBSCRIPTION_IN_GRACE_PERIOD",
    7: "SUBSCRIPTION_RESTARTED",
    8: "SUBSCRIPTION_PRICE_CHANGE_CONFIRMED",
    9: "SUBSCRIPTION_DEFERRED",
    10: "SUBSCRIPTION_PAUSED",
    11: "SUBSCRIPTION_PAUSE_SCHEDULE_CHANGED",
    12: "SUBSCRIPTION_REVOKED",
    13: "SUBSCRIPTION_EXPIRED",
    20: "SUBSCRIPTION_PENDING_PURCHASE_CANCELED",
  };
  return map[type] ?? `UNKNOWN_${type}`;
}

// ─── Google Play Developer API ───────────────────────────────────────────────

/**
 * Mint an OAuth2 access token for the Google Play Developer API using the
 * service account JWT bearer flow.
 *
 * We sign a JWT with the service-account RSA private key, then POST it to
 * Google's token endpoint in exchange for an access token (cached for an
 * hour).
 *
 * Token caching: the function instance might handle multiple notifications
 * in a short window, so we cache the token in module scope and reuse it
 * until 60s before expiry.
 */
let cachedToken: { token: string; expiresAt: number } | null = null;

async function getGoogleAccessToken(): Promise<string> {
  if (cachedToken && cachedToken.expiresAt > Date.now() + 60_000) {
    return cachedToken.token;
  }

  const key = decodeServiceAccountKey(GOOGLE_PLAY_SERVICE_ACCOUNT_KEY);

  const now = Math.floor(Date.now() / 1000);
  const claims = {
    iss: key.client_email,
    scope: ANDROIDPUBLISHER_SCOPE,
    aud: key.token_uri,
    exp: now + 3600,
    iat: now,
  };

  // The private key is delivered as a PKCS#8 PEM in the service account JSON.
  const privateKey = await jose.importPKCS8(key.private_key, "RS256");
  const jwt = await new jose.SignJWT(claims)
    .setProtectedHeader({ alg: "RS256", typ: "JWT", kid: key.private_key_id })
    .sign(privateKey);

  const res = await fetch(key.token_uri, {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({
      grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
      assertion: jwt,
    }),
  });

  if (!res.ok) {
    const text = await res.text();
    throw new Error(`google_token_exchange_failed: ${res.status} ${text}`);
  }

  const body = await res.json() as { access_token: string; expires_in: number };
  cachedToken = {
    token: body.access_token,
    expiresAt: Date.now() + body.expires_in * 1000,
  };
  return cachedToken.token;
}

/**
 * Decode the service-account key — accepts either raw JSON or
 * base64-encoded JSON (the latter is convenient for setting in
 * `supabase secrets set`).
 */
function decodeServiceAccountKey(raw: string): GoogleServiceAccountKey {
  if (!raw) throw new Error("missing_service_account_key");
  const trimmed = raw.trim();
  let jsonText: string;
  if (trimmed.startsWith("{")) {
    jsonText = trimmed;
  } else {
    // base64 decode
    try {
      jsonText = atob(trimmed);
    } catch (_err) {
      throw new Error("service_account_key_not_json_or_base64");
    }
  }
  const parsed = JSON.parse(jsonText) as GoogleServiceAccountKey;
  if (!parsed.private_key || !parsed.client_email || !parsed.token_uri) {
    throw new Error("service_account_key_missing_fields");
  }
  return parsed;
}

/** GET /androidpublisher/v3/applications/{pkg}/purchases/subscriptionsv2/tokens/{purchaseToken} */
async function fetchSubscriptionPurchaseV2(
  accessToken: string,
  packageName: string,
  purchaseToken: string,
): Promise<GooglePlaySubscriptionPurchaseV2> {
  const url =
    `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${
      encodeURIComponent(packageName)
    }/purchases/subscriptionsv2/tokens/${encodeURIComponent(purchaseToken)}`;

  const res = await fetch(url, {
    headers: { authorization: `Bearer ${accessToken}` },
  });

  if (!res.ok) {
    const text = await res.text();
    throw new Error(`google_play_api_failed: ${res.status} ${text}`);
  }

  return await res.json() as GooglePlaySubscriptionPurchaseV2;
}

// ─── Helpers ────────────────────────────────────────────────────────────────

interface PubSubEnvelope {
  message?: {
    data: string;
    messageId?: string;
    publishTime?: string;
    attributes?: Record<string, string>;
  };
  subscription?: string;
}

function jsonResponse(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });
}
