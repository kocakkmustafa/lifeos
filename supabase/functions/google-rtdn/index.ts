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

import { createClient } from "npm:@supabase/supabase-js@2.45.4";
import * as jose from "npm:jose@5.9.6";

import { closedWhenIncomplete } from "../_shared/required_env.ts";
import { countingRefusals } from "../_shared/refused_calls.ts";
import { serviceKeyFor } from "../_shared/service_key.ts";
import type {
  GooglePlayProductPurchase,
  GoogleServiceAccountKey,
} from "../_shared/types.ts";
import {
  createRtdnHandler,
  insertLedgerRow,
  parseGoogleAllowedEnvironments,
  upsertErrorFromWrite,
} from "./handler.ts";
import { createPushOidcVerifier } from "./oidc.ts";
import {
  type SubscriptionsDb,
  writeSubscription,
} from "./subscription_write.ts";
import { isVerifyPath, sessionUserFrom } from "../_shared/user_auth.ts";
import { storeTimeout } from "../_shared/store_http.ts";
import { readAccountGone } from "../_shared/store_account_gone.ts";
import { fetchOrder } from "./order_refund.ts";
import {
  acknowledgeSubscription,
  createGoogleVerifyHandler,
  type ExistingGoogleRow,
} from "./purchase_verify.ts";

const GOOGLE_PLAY_PACKAGE_NAME = Deno.env.get("GOOGLE_PLAY_PACKAGE_NAME") ?? "";
const GOOGLE_PLAY_SERVICE_ACCOUNT_KEY = Deno.env.get(
  "GOOGLE_PLAY_SERVICE_ACCOUNT_KEY",
) ?? "";
// L2-184: Production only unless Sandbox is listed (closed test, store review).
const GOOGLE_ALLOWED_ENVIRONMENTS = parseGoogleAllowedEnvironments(
  Deno.env.get("GOOGLE_ALLOWED_ENVIRONMENTS"),
);
const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const SUPABASE_SERVICE_ROLE_KEY = serviceKeyFor("google-rtdn");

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
//   * RTDN_REQUIRE_OIDC       — legacy setting, no longer disables enforcement.
// Both expected claims are mandatory; missing configuration rejects all push.
const RTDN_PUSH_AUDIENCE = Deno.env.get("RTDN_PUSH_AUDIENCE") ?? "";
const RTDN_PUSH_SA_EMAIL = Deno.env.get("RTDN_PUSH_SA_EMAIL") ?? "";
const RTDN_REQUIRE_OIDC =
  (Deno.env.get("RTDN_REQUIRE_OIDC") ?? "true").toLowerCase() !== "false";

const GOOGLE_OIDC_JWKS = jose.createRemoteJWKSet(
  new URL("https://www.googleapis.com/oauth2/v3/certs"),
);

const ANDROIDPUBLISHER_SCOPE =
  "https://www.googleapis.com/auth/androidpublisher";

const verifyPushOidc = createPushOidcVerifier({
  audience: RTDN_PUSH_AUDIENCE,
  serviceAccountEmail: RTDN_PUSH_SA_EMAIL,
  requireOidc: RTDN_REQUIRE_OIDC,
}, async (token, options) => {
  const result = await jose.jwtVerify(token, GOOGLE_OIDC_JWKS, options);
  return result.payload;
});

// ─── HTTP entry point ────────────────────────────────────────────────────────

const fetchPurchase = async (purchaseToken: string) => {
  const accessToken = await getGoogleAccessToken();
  return await fetchSubscriptionPurchaseV2(
    accessToken,
    GOOGLE_PLAY_PACKAGE_NAME,
    purchaseToken,
  );
};
const upsertSubscription = async (
  row: import("../_shared/types.ts").SubscriptionRow,
) => {
  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false },
  });
  // writeSubscription passes the Postgres error through with its `code`; a
  // 23503 (owner deleted from auth) becomes kind "fk_owner_missing" (YENİ-45);
  // a row bound to another user becomes kind "owner_conflict" (YENI-74).
  const out = await writeSubscription(
    supabase as unknown as SubscriptionsDb,
    row,
  );
  return { error: upsertErrorFromWrite(out) };
};

const webhook = createRtdnHandler({
  packageName: GOOGLE_PLAY_PACKAGE_NAME,
  allowedEnvironments: GOOGLE_ALLOWED_ENVIRONMENTS,
  verifyPushOidc,
  fetchPurchase,
  upsertSubscription,
  claimantGone: async (purchaseToken, claimedUserId) => {
    const owner = (await findOwner(purchaseToken))?.user_id;
    if (!owner) throw new Error("claimant_check_failed: no owner");
    return await accountGone(claimedUserId, owner);
  },
  recordEvent: recordWebhookEvent,
  releaseEvent: deleteWebhookEvent,
  completeEvent: completeWebhookEvent,
});

// LIFE-182: `<function url>/verify` is the signed-in user's purchase check. The
// platform keeps verify_jwt=false (the Pub/Sub push has no Supabase JWT), so
// this route demands the user's session JWT in code (_shared/user_auth.ts).
const verifyPurchase = createGoogleVerifyHandler({
  allowedEnvironments: GOOGLE_ALLOWED_ENVIRONMENTS,
  getUser: async (jwt) => {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
      auth: { persistSession: false },
    });
    return sessionUserFrom(await supabase.auth.getUser(jwt));
  },
  fetchPurchase,
  fetchProduct: async (productId, purchaseToken) =>
    fetchProductPurchase(
      await getGoogleAccessToken(),
      GOOGLE_PLAY_PACKAGE_NAME,
      productId,
      purchaseToken,
    ),
  fetchOrder: async (orderId) =>
    fetchOrder(
      await getGoogleAccessToken(),
      GOOGLE_PLAY_PACKAGE_NAME,
      orderId,
    ),
  accountGone,
  bindOwner,
  findOwner,
  upsertSubscription,
  acknowledge: async (productId, purchaseToken) =>
    acknowledgeSubscription(
      await getGoogleAccessToken(),
      GOOGLE_PLAY_PACKAGE_NAME,
      productId,
      purchaseToken,
    ),
});

const openWebhook = closedWhenIncomplete("google-rtdn", "webhook", webhook);
const openVerify = closedWhenIncomplete(
  "google-rtdn",
  "verify",
  verifyPurchase,
);
// L2-148: many callers turned away at this door become an alarm.
Deno.serve(countingRefusals(
  "google-rtdn",
  (req) => isVerifyPath(req) ? openVerify(req) : openWebhook(req),
  (count) =>
    createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
      auth: { persistSession: false },
    }).rpc("ops_call_refused", {
      p_source: "google-rtdn",
      p_count: count,
    }),
));

/** The stored row of a purchase token (null: no row). Throws on failure. */
async function findOwner(
  purchaseToken: string,
): Promise<ExistingGoogleRow | null> {
  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false },
  });
  // LIFE-192 slice 2: one read-only RPC (migration 20261216400000), not a
  // table SELECT; it returns the same nine columns this read selected.
  const { data, error } = await supabase
    .rpc("store_subscription_lookup", {
      p_store: "google",
      p_otid: purchaseToken,
    })
    .maybeSingle<ExistingGoogleRow>();
  // Fail closed: if ownership cannot be read, do not write.
  if (error) {
    if ((error as { code?: string }).code === "PGRST202") {
      console.error(
        "google-rtdn: lookup RPC missing (PGRST202): apply migration 20261216400000_store_subscription_lookup first",
      );
    }
    throw new Error(`existing_lookup_failed: ${error.message}`);
  }
  return data;
}

/** L2-181: is this account gone for good? See _shared/store_account_gone.ts. */
async function accountGone(
  accountId: string,
  witness: string,
): Promise<boolean> {
  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false },
  });
  return readAccountGone(
    "google-rtdn",
    await supabase.rpc("store_account_gone", {
      p_user: accountId,
      p_witness: witness,
    }),
  );
}

/**
 * L2-181: /verify on a row without an owner. The same narrow RPC as Apple's
 * route (migration 20261216700000): one UPDATE that matches only an unowned
 * row or one this same user owns. Only true/false are verdicts; anything else
 * throws (500, the client may retry), never a 403.
 */
async function bindOwner(
  purchaseToken: string,
  userId: string,
): Promise<"bound" | "owner_conflict"> {
  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false },
  });
  const { data, error } = await supabase.rpc("store_subscription_bind_owner", {
    p_store: "google",
    p_otid: purchaseToken,
    p_user: userId,
  });
  if (error) {
    if ((error as { code?: string }).code === "PGRST202") {
      console.error(
        "google-rtdn: bind RPC missing (PGRST202): apply migration 20261216700000_store_subscription_bind_owner first",
      );
    }
    throw new Error(`owner_bind_failed: ${error.message}`);
  }
  if (data === true) return "bound";
  if (data === false) return "owner_conflict";
  throw new Error("owner_bind_failed: unexpected answer from the bind RPC");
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
    signal: storeTimeout(),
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
): Promise<import("../_shared/types.ts").GooglePlaySubscriptionPurchaseV2> {
  const url =
    `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${
      encodeURIComponent(packageName)
    }/purchases/subscriptionsv2/tokens/${encodeURIComponent(purchaseToken)}`;

  const res = await fetch(url, {
    headers: { authorization: `Bearer ${accessToken}` },
    signal: storeTimeout(),
  });

  if (!res.ok) {
    const text = await res.text();
    throw new Error(`google_play_api_failed: ${res.status} ${text}`);
  }

  return await res
    .json() as import("../_shared/types.ts").GooglePlaySubscriptionPurchaseV2;
}

/** GET .../applications/{pkg}/purchases/products/{productId}/tokens/{purchaseToken} */
async function fetchProductPurchase(
  accessToken: string,
  packageName: string,
  productId: string,
  purchaseToken: string,
): Promise<GooglePlayProductPurchase> {
  const url =
    `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${
      encodeURIComponent(packageName)
    }/purchases/products/${encodeURIComponent(productId)}/tokens/${
      encodeURIComponent(purchaseToken)
    }`;
  const res = await fetch(url, {
    headers: { authorization: `Bearer ${accessToken}` },
    signal: storeTimeout(),
  });
  if (!res.ok) {
    await res.body?.cancel();
    throw new Error(`google_play_api_failed: ${res.status}`);
  }
  return await res.json() as GooglePlayProductPurchase;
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
    environment?: "Sandbox" | "Production" | "Unknown" | null;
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
    // webhook_events.user_id is an FK too: a deleted owner is re-written NULL.
    const { error } = await insertLedgerRow(
      (r) =>
        supabase.rpc("webhook_event_insert", {
          p_store: r.store,
          p_event_id: r.event_id,
          p_user_id: r.user_id,
          p_original_transaction_id: r.original_transaction_id,
          p_notification_type: r.notification_type,
          p_outcome: r.outcome,
          p_environment: r.environment,
          p_detail: r.detail,
          p_redrive_payload: r.redrive_payload,
        }),
      {
        store,
        event_id: eventId,
        user_id: fields?.userId ?? null,
        original_transaction_id: fields?.originalTransactionId ?? null,
        notification_type: fields?.notificationType ?? null,
        outcome: fields?.outcome ?? "processing",
        environment: fields?.environment ?? null,
        detail: fields?.detail ?? null,
        redrive_payload: fields?.redrivePayload ?? null,
      },
    );
    if (!error) return "new";
    // 23505 = unique_violation → already seen.
    if ((error as { code?: string }).code === "23505") {
      if (fields) return "duplicate"; // audit lineage record, not delivery gate
      const { data: existing, error: readError } = await supabase
        .rpc("webhook_event_outcome", {
          p_store: store,
          p_event_id: eventId,
        });
      if (readError) return "unknown";
      // Old NULL gates and in-flight/error gates did not prove completion.
      // Re-processing is safe because subscription writes are idempotent.
      return existing === "processed" ? "duplicate" : "unknown";
    }
    // PGRST202: the ledger RPC does not exist, i.e. this function was
    // deployed before its migration (LIFE-192; H1 order: migration first).
    if ((error as { code?: string }).code === "PGRST202") {
      console.error(
        "google-rtdn: ledger RPC missing (PGRST202): apply migration 20261216100000_store_webhook_ledger_rpc first",
      );
    }
    console.warn("google-rtdn: webhook_events insert warning", error.message);
    return "unknown";
  } catch (err) {
    console.warn("google-rtdn: webhook_events store unavailable", err);
    return "unknown";
  }
}

/**
 * Clear a failed delivery gate. Unclearable gates remain retryable because
 * only an explicit processed outcome suppresses a duplicate.
 */
async function deleteWebhookEvent(
  store: string,
  eventId: string,
): Promise<void> {
  try {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
      auth: { persistSession: false },
    });
    const { error } = await supabase.rpc("webhook_event_release", {
      p_store: store,
      p_event_id: eventId,
    });
    if (error) throw error;
  } catch (err) {
    // In-flight/failed gates remain retryable even if deletion is unavailable.
    console.warn("google-rtdn: could not clear replay gate", err);
  }
}

/** Mark delivery completed only after verification/write or a deliberate ack. */
async function completeWebhookEvent(
  store: string,
  eventId: string,
): Promise<void> {
  try {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
      auth: { persistSession: false },
    });
    const { error } = await supabase.rpc("webhook_event_settle", {
      p_store: store,
      p_event_id: eventId,
      p_outcome: "processed",
    });
    if (error) throw error;
  } catch (err) {
    // Entitlement already landed. A future duplicate will safely reprocess
    // if its completion marker could not be written; it never loses a retry.
    console.warn("google-rtdn: completion marker unavailable", err);
  }
}
