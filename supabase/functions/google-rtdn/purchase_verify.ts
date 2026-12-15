// LIFE-182: server-side verification of a Google Play purchase (route `/verify`).
//
// The signed-in user sends purchaseToken + productId (also used for restore).
// The server reads the subscription from the Play Developer API
// (purchases.subscriptionsv2.get, injected), requires
// obfuscatedExternalAccountId to be THIS user, writes the row through the same
// upsert as the RTDN webhook (the database trigger discards older store
// information), and only then acknowledges a pending purchase. Ports are
// injected so tests run offline; no token, receipt or key is logged.
import { storeTimeout } from "../_shared/store_http.ts";
import {
  authenticateUser,
  type GetUser,
  jsonResponse,
} from "../_shared/user_auth.ts";
import {
  BodyTooLargeError,
  readLimitedText,
  tooLargeResponse,
} from "../_shared/body_limit.ts";
import {
  type GooglePlaySubscriptionPurchaseV2,
  periodFromProductId,
  PRODUCT_IDS,
  type SubscriptionRow,
  type SubscriptionStatus,
  tierFromProductId,
} from "../_shared/types.ts";

export type GoogleVerifyDependencies = {
  getUser: GetUser;
  fetchPurchase(token: string): Promise<GooglePlaySubscriptionPurchaseV2>;
  /** Owner of the stored row for this purchase token (null: no row). Throws on failure. */
  findOwner(purchaseToken: string): Promise<{ user_id: string | null } | null>;
  upsertSubscription(
    row: SubscriptionRow,
  ): Promise<{ error: { message: string } | null }>;
  /** purchases.subscriptions.acknowledge; throws on failure. */
  acknowledge(productId: string, purchaseToken: string): Promise<void>;
  now?: () => Date;
};

const MAX_BODY_BYTES = 8 * 1024;
const TOKEN_RE = /^[A-Za-z0-9._~-]{1,4096}$/;
const UUID_RE =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const CATALOG = new Set<string>(Object.values(PRODUCT_IDS));

export function statusFromGoogle(
  state: string | undefined,
): SubscriptionStatus | null {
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
    default:
      return null; // pending / unspecified: never grants
  }
}

/** POST .../purchases/subscriptions/{productId}/tokens/{token}:acknowledge */
export async function acknowledgeSubscription(
  accessToken: string,
  packageName: string,
  productId: string,
  purchaseToken: string,
  fetchFn: typeof fetch = fetch,
): Promise<void> {
  const url =
    `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${
      encodeURIComponent(packageName)
    }/purchases/subscriptions/${encodeURIComponent(productId)}/tokens/${
      encodeURIComponent(purchaseToken)
    }:acknowledge`;
  const res = await fetchFn(url, {
    method: "POST",
    headers: {
      authorization: `Bearer ${accessToken}`,
      "content-type": "application/json",
    },
    body: "{}",
    signal: storeTimeout(),
  });
  await res.body?.cancel();
  if (!res.ok) throw new Error(`google_acknowledge_failed: ${res.status}`);
}

export function createGoogleVerifyHandler(deps: GoogleVerifyDependencies) {
  const now = deps.now ?? (() => new Date());
  return async (req: Request): Promise<Response> => {
    if (req.method !== "POST") {
      return new Response("Method Not Allowed", { status: 405 });
    }
    const auth = await authenticateUser(req, deps.getUser);
    if (!auth.ok) return auth.response;
    const userId = auth.userId;

    let purchaseToken: string;
    let productId: string;
    try {
      const body = JSON.parse(await readLimitedText(req, MAX_BODY_BYTES)) as {
        purchaseToken?: unknown;
        productId?: unknown;
        subscriptionId?: unknown;
      };
      const pid = body.productId ?? body.subscriptionId;
      if (
        typeof body.purchaseToken !== "string" ||
        !TOKEN_RE.test(body.purchaseToken)
      ) {
        return jsonResponse({ error: "invalid_purchase_token" }, 400);
      }
      if (typeof pid !== "string" || !CATALOG.has(pid)) {
        return jsonResponse({ error: "unknown_product" }, 400);
      }
      purchaseToken = body.purchaseToken;
      productId = pid;
    } catch (err) {
      if (err instanceof BodyTooLargeError) return tooLargeResponse();
      return jsonResponse({ error: "invalid_json" }, 400);
    }

    // The store-event time is taken BEFORE the store call: the answer reflects
    // the state at or after this moment, never before it, so a webhook that
    // landed while we waited is not overwritten by an older reading.
    const storeEventAt = now().toISOString();

    let purchase: GooglePlaySubscriptionPurchaseV2;
    try {
      purchase = await deps.fetchPurchase(purchaseToken);
    } catch (_err) {
      console.error("google-rtdn/verify: store API failed");
      return jsonResponse({ error: "store_api_failed" }, 502);
    }

    const line = purchase.lineItems?.find((l) => l.productId === productId);
    if (!line) return jsonResponse({ error: "product_mismatch" }, 400);

    const account = purchase.externalAccountIdentifiers
      ?.obfuscatedExternalAccountId;
    if (typeof account !== "string" || !UUID_RE.test(account)) {
      return jsonResponse({ error: "account_id_missing" }, 403);
    }
    if (account.toLowerCase() !== userId) {
      return jsonResponse({ error: "account_id_mismatch" }, 403);
    }

    const status = statusFromGoogle(purchase.subscriptionState);
    if (!status) return jsonResponse({ error: "purchase_pending" }, 409);

    // First owner wins (same rule as the Apple route): a row already bound to
    // another account is never rewritten from here.
    try {
      const existing = await deps.findOwner(purchaseToken);
      if (existing?.user_id && existing.user_id.toLowerCase() !== userId) {
        return jsonResponse({ error: "owner_conflict" }, 403);
      }
    } catch (_err) {
      return jsonResponse({ error: "ownership_lookup_failed" }, 500);
    }

    const row: SubscriptionRow = {
      user_id: userId,
      store: "google",
      product_id: productId,
      tier: tierFromProductId(productId),
      period: periodFromProductId(productId),
      status,
      original_transaction_id: purchaseToken,
      latest_transaction_id: line.latestSuccessfulOrderId ??
        purchase.latestOrderId ?? purchaseToken,
      environment: purchase.testPurchase ? "Sandbox" : "Production",
      expires_at: line.expiryTime ?? null,
      grace_period_expires_at: null,
      auto_renew: line.autoRenewingPlan?.autoRenewEnabled ?? true,
      last_notification_type: "CLIENT_VERIFY",
      last_notification_subtype: null,
      last_notification_at: now().toISOString(),
      store_event_at: storeEventAt,
      raw_payload: { source: "client_verify", purchase },
    };

    const { error } = await deps.upsertSubscription(row).catch((e) => ({
      error: { message: e instanceof Error ? e.message : String(e) },
    }));
    if (error) {
      console.error("google-rtdn/verify: subscription write failed");
      return jsonResponse({ error: "db_write_failed" }, 500);
    }

    let acknowledged = false;
    // Only a purchase that is entitled right now is acknowledged; acknowledging
    // an expired/held/paused one would confirm a purchase the user does not have.
    const entitled = status === "active" || status === "in_grace_period" ||
      (status === "cancelled" && !!row.expires_at &&
        Date.parse(row.expires_at) > now().getTime());
    if (
      entitled &&
      purchase.acknowledgementState === "ACKNOWLEDGEMENT_STATE_PENDING"
    ) {
      try {
        await deps.acknowledge(productId, purchaseToken);
        acknowledged = true;
      } catch (_err) {
        console.error("google-rtdn/verify: acknowledge failed");
        // The entitlement IS written; the client may retry (idempotent).
        return jsonResponse(
          { error: "acknowledge_failed", entitlement_written: true },
          502,
        );
      }
    }

    return jsonResponse({
      ok: true,
      status,
      tier: row.tier,
      period: row.period,
      product_id: productId,
      expires_at: row.expires_at,
      acknowledged,
    }, 200);
  };
}
