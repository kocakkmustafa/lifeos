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

// ─── Pub/Sub push OIDC authentication ────────────────────────────────────────
// The Pub/Sub push subscription is configured to attach an OIDC identity token
// (Authorization: Bearer <jwt>) minted for a dedicated push service account.
// We verify it FAIL-CLOSED: unsigned/forged/foreign callers are rejected with
// 401 so a public POST can never inject a subscription row.
//
//   * RTDN_PUSH_AUDIENCE      — the audience the token must carry. Set this to
//                               the full function URL configured on the push
//                               subscription (recommended) or any agreed value.
//   * RTDN_PUSH_SA_EMAIL      — the push service-account email; the token's
//                               `email` claim must equal this.
//   * RTDN_REQUIRE_OIDC       — "false" disables enforcement (NOT recommended;
//                               only for a transitional window). Defaults to
//                               enforced when an audience/SA is configured.
const RTDN_PUSH_AUDIENCE = Deno.env.get("RTDN_PUSH_AUDIENCE") ?? "";
const RTDN_PUSH_SA_EMAIL = Deno.env.get("RTDN_PUSH_SA_EMAIL") ?? "";
const RTDN_REQUIRE_OIDC =
  (Deno.env.get("RTDN_REQUIRE_OIDC") ?? "true").toLowerCase() !== "false";

const GOOGLE_OIDC_ISSUERS = [
  "https://accounts.google.com",
  "accounts.google.com",
];
const GOOGLE_OIDC_JWKS = jose.createRemoteJWKSet(
  new URL("https://www.googleapis.com/oauth2/v3/certs"),
);

const ANDROIDPUBLISHER_SCOPE =
  "https://www.googleapis.com/auth/androidpublisher";

/**
 * Verify the Pub/Sub push OIDC token on the request. FAIL-CLOSED:
 *   - missing/malformed Authorization header → reject
 *   - bad signature / wrong issuer → reject (jose throws)
 *   - audience mismatch (when configured) → reject
 *   - email claim ≠ configured push SA (when configured) → reject
 *
 * Returns null on success, or an error string on rejection. When enforcement
 * is explicitly disabled AND no audience/SA is configured, returns null
 * (transitional escape hatch — logged by the caller).
 */
async function verifyPushOidc(req: Request): Promise<string | null> {
  const enforcement = RTDN_REQUIRE_OIDC ||
    RTDN_PUSH_AUDIENCE !== "" || RTDN_PUSH_SA_EMAIL !== "";
  if (!enforcement) {
    console.warn("google-rtdn: OIDC enforcement disabled (transitional)");
    return null;
  }

  const authHeader = req.headers.get("Authorization") ??
    req.headers.get("authorization");
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return "missing_oidc_token";
  }
  const token = authHeader.slice("Bearer ".length).trim();
  if (!token) return "empty_oidc_token";

  let claims: jose.JWTPayload;
  try {
    const verifyOpts: jose.JWTVerifyOptions = {
      issuer: GOOGLE_OIDC_ISSUERS,
    };
    if (RTDN_PUSH_AUDIENCE) verifyOpts.audience = RTDN_PUSH_AUDIENCE;
    const result = await jose.jwtVerify(token, GOOGLE_OIDC_JWKS, verifyOpts);
    claims = result.payload;
  } catch (_err) {
    return "oidc_verify_failed";
  }

  // Enforce the push service-account identity when configured.
  if (RTDN_PUSH_SA_EMAIL) {
    const email = claims["email"];
    const emailVerified = claims["email_verified"];
    if (email !== RTDN_PUSH_SA_EMAIL || emailVerified !== true) {
      return "oidc_email_mismatch";
    }
  }

  return null;
}

// ─── HTTP entry point ────────────────────────────────────────────────────────

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method !== "POST") {
    return new Response("Method Not Allowed", { status: 405 });
  }

  // Authenticate the Pub/Sub push caller via OIDC BEFORE doing any work.
  // Fail-closed: an unauthenticated request can never reach the upsert path.
  const oidcError = await verifyPushOidc(req);
  if (oidcError) {
    console.warn(`google-rtdn: OIDC rejected (${oidcError})`);
    return jsonResponse({ error: "unauthorized" }, 401);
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

  // Replay protection (be-10): Pub/Sub guarantees at-least-once delivery and
  // may redeliver the same messageId. Record it once; a duplicate is acked
  // with 200 without re-processing (idempotent). Best-effort — if the dedup
  // store is unavailable we still process (the upsert itself is idempotent on
  // (store, original_transaction_id)).
  const messageId = envelope.message?.messageId;
  if (messageId) {
    const seen = await recordWebhookEvent("google", messageId);
    if (seen === "duplicate") {
      return jsonResponse({ ok: true, reason: "duplicate" }, 200);
    }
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

  // The STORE's own event time, not our receipt time. A retried notification
  // arrives later than the original it replays, so `new Date()` orders these
  // exactly backwards — see 20260820100000_subscriptions_reject_stale_notifications.
  const storeEventAt = notification.eventTimeMillis
    ? new Date(Number(notification.eventTimeMillis)).toISOString()
    : null;

  if (notification.subscriptionNotification) {
    return await handleSubscription(
      notification.subscriptionNotification,
      storeEventAt,
      messageId ?? null,
    );
  }

  if (notification.oneTimeProductNotification) {
    return await handleOneTimeProduct(
      notification.oneTimeProductNotification,
      storeEventAt,
      messageId ?? null,
    );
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
  storeEventAt: string | null,
  // The Pub/Sub messageId whose replay-gate row was inserted BEFORE this ran.
  // Threaded in so the failure path can remove it and give Pub/Sub back the
  // retry the 500 is asking for.
  gateEventId: string | null,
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
    // FAIL-CLOSED: without the authoritative SubscriptionPurchaseV2 we cannot
    // trust the notification type alone to grant entitlement (the old fallback
    // defaulted to `active`, letting a forged/replayed event mint a paid row).
    // Return 500 so Pub/Sub retries later when the API is reachable again —
    // we never upsert an unverified `active` state.
    return jsonResponse({ error: "purchase_verification_failed" }, 500);
  }

  if (!purchase) {
    return jsonResponse({ error: "purchase_verification_failed" }, 500);
  }

  const row = buildSubscriptionRow(n, purchase, storeEventAt);

  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false },
  });

  // An unattributable purchase is logged loudly rather than accepted quietly.
  // subscriptions.user_id is nullable and Play sends no
  // obfuscatedExternalAccountId when the buyer was signed out, but
  // reconcileFromServer matches on user_id — so a NULL row can never reach the
  // person who paid. Surfaced in public.v_unattributed_purchases.
  if (!row.user_id) {
    console.warn(
      `google-rtdn: UNATTRIBUTED purchase — no obfuscatedExternalAccountId on otid=${row.original_transaction_id}. The buyer cannot receive this entitlement until it is back-filled.`,
    );
  }

  const { error } = await supabase
    .from("subscriptions")
    .upsert(row, { onConflict: "store,original_transaction_id" });

  if (error) {
    console.error("google-rtdn: supabase upsert failed", error);
    // Give Pub/Sub its retry back. The replay gate above recorded this
    // messageId BEFORE the upsert, so the redelivery this 500 is asking for
    // would hit the gate, be called a duplicate and get a 200 — the retry
    // would silently do nothing. Removing the gate row restores it; the
    // upsert is idempotent, so a concurrent redelivery is harmless.
    if (gateEventId) await deleteWebhookEvent("google", gateEventId);
    // Recorded so a store retrying into a permanent failure leaves a trace to
    // act on rather than only a log line that scrolls away.
    await recordWebhookEvent("google", `${n.purchaseToken}:error`, {
      userId: row.user_id,
      originalTransactionId: row.original_transaction_id,
      notificationType: String(n.notificationType),
      outcome: "error",
      // Google's own retry covers the next few minutes; this covers what
      // happens after its window closes.
      redrivePayload: row as unknown as Record<string, unknown>,
      detail: { message: error.message },
    });
    return jsonResponse({ error: "db_upsert_failed" }, 500);
  }

  // Lineage for the successful path: which event produced which entitlement,
  // and who it was attributed to.
  await recordWebhookEvent("google", `${n.purchaseToken}:applied:${storeEventAt ?? "na"}`, {
    userId: row.user_id,
    originalTransactionId: row.original_transaction_id,
    notificationType: String(n.notificationType),
    outcome: row.user_id ? "applied" : "unattributed",
    detail: { status: row.status, productId: row.product_id },
  });

  return jsonResponse(
    { ok: true, notificationType: n.notificationType, productId: row.product_id },
    200,
  );
}

// ─── One-time product (lifetime SKU) handler ─────────────────────────────────

async function handleOneTimeProduct(
  n: GoogleOneTimeProductNotification,
  storeEventAt: string | null,
  // See handleSubscription: the replay gate for this messageId was inserted
  // before dispatch, so the failure path has to remove it or Pub/Sub's retry
  // is silently discarded.
  gateEventId: string | null,
): Promise<Response> {
  // The lifetime SKU (`com.mustafakaankocak.lifeos.pro.lifetime`) is registered
  // as a one-time product on Play Console. We record the purchase with no
  // expiry; revocation is the only way to lose it (handled below by status).
  //
  // We do NOT call the Play Developer API here — the notification carries
  // enough information for a single non-consumable purchase. If the founder
  // later needs richer state (e.g., refunds), wire in
  // `purchases.products.get` mirroring the subscription path.

  // "refunded", not "cancelled". ONE_TIME_PRODUCT_CANCELED means a refund was
  // issued, and a lifetime purchase has no expiry — so mapping it to
  // "cancelled" put it through the entitled-until-expiry branch of
  // decideFromServerRow, which reads a null expiry as inconclusive and leaves
  // the entitlement alone. A refunded lifetime buyer kept Pro forever.
  // "refunded" is already terminal.
  const status: SubscriptionStatus = n.notificationType === 2
    ? "refunded" // ONE_TIME_PRODUCT_CANCELED (refund issued)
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
    store_event_at: storeEventAt,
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
    // Both recovery paths, which this handler had neither of — for the
    // lifetime SKU, the highest-value item in the catalogue. Without the gate
    // delete Pub/Sub's retry hits the replay gate and gets a 200; without the
    // payload the re-drive has nothing to replay. The 500 below was asking for
    // a retry that could never arrive.
    if (gateEventId) await deleteWebhookEvent("google", gateEventId);
    await recordWebhookEvent("google", `${n.purchaseToken}:error`, {
      userId: row.user_id,
      originalTransactionId: row.original_transaction_id,
      notificationType: `ONE_TIME_${n.notificationType}`,
      outcome: "error",
      redrivePayload: row as unknown as Record<string, unknown>,
      detail: { message: error.message },
    });
    return jsonResponse({ error: "db_upsert_failed" }, 500);
  }
  return jsonResponse({ ok: true, kind: "one_time", sku: n.sku }, 200);
}

// ─── Notification → row mapping ──────────────────────────────────────────────

function buildSubscriptionRow(
  n: GoogleSubscriptionNotification,
  purchase: GooglePlaySubscriptionPurchaseV2 | null,
  storeEventAt: string | null,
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
    store_event_at: storeEventAt,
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

/**
 * Record a webhook event id for replay protection. Returns:
 *   - "new"        → first time we see this id (proceed)
 *   - "duplicate"  → already processed (caller should ack & skip)
 *   - "unknown"    → dedup store unavailable (caller proceeds; upsert is
 *                    idempotent anyway)
 *
 * Relies on the `public.webhook_events` table (unique on store+event_id).
 */
async function recordWebhookEvent(
  store: string,
  eventId: string,
  // Lineage, same shape as apple-asn-v2's. Optional here because the dedup
  // gate runs BEFORE the purchase is fetched from Play, so the buyer is not
  // known yet at that call site — the outcome is recorded on the second call,
  // after the row is built.
  fields?: {
    userId?: string | null;
    originalTransactionId?: string | null;
    notificationType?: string | null;
    outcome?: string | null;
    detail?: Record<string, unknown> | null;
    /**
     * The subscriptions row this event was trying to write. Saved ONLY on a
     * failure, so redrive_failed_subscription_writes has something to replay.
     * Recording that a write failed without recording what it was writing is
     * visibility, not recovery.
     */
    redrivePayload?: Record<string, unknown> | null;
  },
): Promise<"new" | "duplicate" | "unknown"> {
  try {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
      auth: { persistSession: false },
    });
    const { error } = await supabase.from("webhook_events").insert({
      store,
      event_id: eventId,
      user_id: fields?.userId ?? null,
      original_transaction_id: fields?.originalTransactionId ?? null,
      notification_type: fields?.notificationType ?? null,
      outcome: fields?.outcome ?? null,
      detail: fields?.detail ?? null,
      redrive_payload: fields?.redrivePayload ?? null,
    });
    if (!error) return "new";
    // 23505 = unique_violation → already seen.
    if ((error as { code?: string }).code === "23505") return "duplicate";
    console.warn("google-rtdn: webhook_events insert warning", error.message);
    return "unknown";
  } catch (err) {
    console.warn("google-rtdn: webhook_events store unavailable", err);
    return "unknown";
  }
}

/**
 * Removes a replay-gate row so the store's own retry can reprocess the
 * notification. Called only when the write it was gating failed.
 */
async function deleteWebhookEvent(
  store: string,
  eventId: string,
): Promise<void> {
  try {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
      auth: { persistSession: false },
    });
    await supabase.from("webhook_events").delete()
      .eq("store", store).eq("event_id", eventId);
  } catch (err) {
    // Best effort. Failing here costs the store's retry, not correctness: the
    // re-drive still holds the payload.
    console.warn("google-rtdn: could not clear replay gate", err);
  }
}

function jsonResponse(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });
}
