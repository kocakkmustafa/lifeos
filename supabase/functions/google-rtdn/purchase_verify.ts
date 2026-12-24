// LIFE-182: server-side verification of a Google Play purchase (route `/verify`).
//
// The signed-in user sends purchaseToken + productId (also used for restore).
// The server reads the subscription from the Play Developer API
// (purchases.subscriptionsv2.get, injected), requires
// obfuscatedExternalAccountId to be THIS user, writes the row through the same
// upsert as the RTDN webhook (the database trigger discards older store
// information), and only then acknowledges a pending purchase. Ports are
// injected so tests run offline; no token, receipt or key is logged.
//
// L2-181: a purchase for which Play holds no account id, and the old one-time
// lifetime product, can be bound once. The purchase token is the proof (Play
// gives it only to the buyer's store account and confirms it here), the app
// sends `bindUnlinked: true` only when the user asked for a restore, and the
// first account stays the owner. A purchase that names an account which no longer
// exists is bound the same way; a living account always keeps its purchase.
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
  type GooglePlayProductPurchase,
  type GooglePlaySubscriptionPurchaseV2,
  periodFromProductId,
  PRODUCT_IDS,
  type SubscriptionRow,
  type SubscriptionStatus,
  tierFromProductId,
} from "../_shared/types.ts";
import {
  googlePurchaseOwner,
  googlePurchaseUnlinked,
} from "./account_owner.ts";
import {
  type GoogleEnvironment,
  redactUserId,
  takesTestPurchases,
} from "./handler.ts";
import {
  type GooglePlayOrder,
  refundVerdict,
  withoutOrder,
} from "./order_refund.ts";

/** Safety margin subtracted from the verification's store-event stamp. */
export const GOOGLE_CLOCK_MARGIN_MS = 60_000;

/**
 * LIFE-182, founder decision 2026-12-16 (option C, N = 10 min): a row a store
 * notification wrote is protected from /verify only while it is FRESH, i.e.
 * its store event time or its arrival time is less than this old. An older
 * notification row is repaired from the store's current answer, which may
 * close access (store says expired) but never overwrites newly arrived
 * payment information.
 */
export const RESTORE_REPAIR_AFTER_MS = 10 * 60_000;

/**
 * #585 P3: how far ahead of `now` a stored time is still trusted as fresh.
 * Equal to the database's plausibility bound (`max_plausible = now() +
 * interval '1 day'`, 20260821120000_distrust_stored_clock.sql): up to it the
 * trigger still orders writes by the stored time, so a repair would be
 * dropped silently while this route answered as if it had written; the row
 * is reported as already bound instead. Beyond it the trigger ignores the
 * stored time, so the row is repairable here too. Without this bound one
 * implausible stamp kept the row "fresh" until that time passed.
 */
export const RESTORE_FUTURE_SKEW_MS = 24 * 60 * 60_000;

export type ExistingGoogleRow = {
  user_id: string | null;
  last_notification_type?: string | null;
  /** Store event time of the stored row (ordering mark). */
  store_event_at?: string | null;
  /** When the server received the notification that wrote the row. */
  last_notification_at?: string | null;
  status?: string | null;
  tier?: string | null;
  period?: string | null;
  product_id?: string | null;
  expires_at?: string | null;
};

export type GoogleVerifyDependencies = {
  getUser: GetUser;
  /** L2-184: absent means Production only (parseGoogleAllowedEnvironments). */
  allowedEnvironments?: GoogleEnvironment[];
  fetchPurchase(token: string): Promise<GooglePlaySubscriptionPurchaseV2>;
  /** purchases.products.get, for a one-time product; throws on failure. */
  fetchProduct(
    productId: string,
    token: string,
  ): Promise<GooglePlayProductPurchase>;
  /** orders.get, asked before a one-time purchase is bound; throws on failure. */
  fetchOrder(orderId: string): Promise<GooglePlayOrder>;
  /**
   * True only when no account with this id exists any more; `witness` is an
   * account known to exist. Throws when that cannot be said.
   */
  accountGone(accountId: string, witness: string): Promise<boolean>;
  /** Owner of the stored row for this purchase token (null: no row). Throws on failure. */
  findOwner(purchaseToken: string): Promise<ExistingGoogleRow | null>;
  upsertSubscription(
    row: SubscriptionRow,
  ): Promise<
    { error: { message: string; kind?: string } | null }
  >;
  /**
   * Binds an UNOWNED row to `userId` and changes nothing else. One conditional
   * update: "owner_conflict" when another account owns the row. Throws on failure.
   */
  bindOwner(
    purchaseToken: string,
    userId: string,
  ): Promise<"bound" | "owner_conflict">;
  /** purchases.subscriptions / purchases.products acknowledge; throws on failure. */
  acknowledge(productId: string, purchaseToken: string): Promise<void>;
  now?: () => Date;
};

const MAX_BODY_BYTES = 8 * 1024;
const TOKEN_RE = /^[A-Za-z0-9._~-]{1,4096}$/;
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

/**
 * True when either the stored store event time or the arrival time is less
 * than RESTORE_REPAIR_AFTER_MS before `nowMs` (a time up to
 * RESTORE_FUTURE_SKEW_MS in the future counts as fresh; one further ahead is
 * ignored). A row with no such readable time is not fresh: nothing shows newly
 * arrived information, so it may be repaired (the trigger still orders it).
 */
export function isFresh(row: ExistingGoogleRow, nowMs: number): boolean {
  for (const at of [row.store_event_at, row.last_notification_at]) {
    if (typeof at !== "string") continue;
    const t = Date.parse(at);
    if (!Number.isFinite(t) || t - nowMs > RESTORE_FUTURE_SKEW_MS) continue;
    if (nowMs - t < RESTORE_REPAIR_AFTER_MS) return true;
  }
  return false;
}

/** A one-time product is read through purchases.products, never as a subscription. */
export const isOneTimeProduct = (productId: string) =>
  productId === PRODUCT_IDS.proLifetime;

/**
 * purchases.products.get in the shape of a subscription answer, so that owner,
 * status, write and acknowledge follow the same rules. A lifetime purchase has
 * no expiry; a canceled one (Play reports a refund this way) is `refunded` in
 * [oneTimeStatus], never the "entitled until expiry" of a cancelled plan.
 */
export function oneTimeAsPurchase(
  productId: string,
  product: GooglePlayProductPurchase,
): GooglePlaySubscriptionPurchaseV2 {
  return {
    lineItems: [{
      // What Play names wins over what was asked: another product is refused.
      productId: product.productId ?? productId,
      latestSuccessfulOrderId: product.orderId,
      autoRenewingPlan: { autoRenewEnabled: false },
    }],
    externalAccountIdentifiers: {
      obfuscatedExternalAccountId: product.obfuscatedExternalAccountId,
    },
    testPurchase: product.purchaseType === 0 ? {} : undefined,
    acknowledgementState: product.acknowledgementState === 0
      ? "ACKNOWLEDGEMENT_STATE_PENDING"
      : "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
  };
}

export function oneTimeStatus(
  state: number | undefined,
): SubscriptionStatus | null {
  switch (state) {
    case 0:
      return "active";
    case 1:
      return "refunded";
    default:
      return null; // pending or not said: never grants
  }
}

/** POST .../purchases/{subscriptions|products}/{productId}/tokens/{token}:acknowledge */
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
    }/purchases/${isOneTimeProduct(productId) ? "products" : "subscriptions"}/${
      encodeURIComponent(productId)
    }/tokens/${encodeURIComponent(purchaseToken)}:acknowledge`;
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
    let bindUnlinked = false;
    try {
      const body = JSON.parse(await readLimitedText(req, MAX_BODY_BYTES)) as {
        purchaseToken?: unknown;
        productId?: unknown;
        subscriptionId?: unknown;
        bindUnlinked?: unknown;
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
      bindUnlinked = body.bindUnlinked === true;
    } catch (err) {
      if (err instanceof BodyTooLargeError) return tooLargeResponse();
      return jsonResponse({ error: "invalid_json" }, 400);
    }

    // The store-event time is taken BEFORE the store call, minus a safety
    // margin (GOOGLE_CLOCK_MARGIN_MS): our clock and Google's can differ, and a
    // stamp that runs ahead could overwrite a cancellation the webhook just
    // stored. Losing a race because of the margin is safe: the webhook fetches
    // the current state itself, so the conservative side is the older stamp.
    // Never null: the stale-row trigger copies a NULL from the stored row and
    // WRITES, which would defeat the ordering.
    const storeEventAt = new Date(now().getTime() - GOOGLE_CLOCK_MARGIN_MS)
      .toISOString();

    let purchase: GooglePlaySubscriptionPurchaseV2;
    let status: SubscriptionStatus | null;
    let product: GooglePlayProductPurchase | null = null;
    try {
      if (isOneTimeProduct(productId)) {
        product = await deps.fetchProduct(productId, purchaseToken);
        purchase = oneTimeAsPurchase(productId, product);
        status = oneTimeStatus(product.purchaseState);
      } else {
        purchase = await deps.fetchPurchase(purchaseToken);
        status = statusFromGoogle(purchase.subscriptionState);
      }
    } catch (_err) {
      console.error("google-rtdn/verify: store API failed");
      return jsonResponse({ error: "store_api_failed" }, 502);
    }

    const line = purchase.lineItems?.find((l) => l.productId === productId);
    if (!line) return jsonResponse({ error: "product_mismatch" }, 400);
    // L2-184: a test purchase gives no right here unless let in on purpose;
    // the same answer as Apple's for a Sandbox purchase in production.
    if (
      purchase.testPurchase && !takesTestPurchases(deps.allowedEnvironments)
    ) {
      return jsonResponse({ error: "environment_mismatch" }, 400);
    }

    // Same owner read as the RTDN webhook (YENI-68).
    const account = googlePurchaseOwner(purchase);
    const unlinked = bindUnlinked && googlePurchaseUnlinked(purchase);
    if (account === null && !unlinked) {
      return jsonResponse({ error: "account_id_missing" }, 403);
    }
    // The purchase names another account. It can move only when the user asked
    // for a restore and that account is proven to be gone; the answer for a
    // living one is the same as without the question.
    const named = account !== null && account !== userId ? account : null;
    if (named !== null) {
      let gone = false;
      if (bindUnlinked) {
        try {
          gone = await deps.accountGone(named, userId);
        } catch (_err) {
          console.error("google-rtdn/verify: account lookup failed");
          return jsonResponse({ error: "account_lookup_failed" }, 500);
        }
      }
      if (!gone) return jsonResponse({ error: "account_id_mismatch" }, 403);
    }
    // Nobody the store names can claim it: the token is the proof, once.
    const byProof = unlinked || named !== null;

    if (!status) return jsonResponse({ error: "purchase_pending" }, 409);

    // First owner wins (same rule as the Apple route): a row already bound to
    // another account is never rewritten from here.
    let existing: ExistingGoogleRow | null = null;
    try {
      existing = await deps.findOwner(purchaseToken);
      if (existing?.user_id && existing.user_id.toLowerCase() !== userId) {
        return jsonResponse({ error: "owner_conflict" }, 403);
      }
      // A plan change or a new sign-up gives the same subscription a new token
      // that names the old one. If the old one belongs to another account, the
      // new token is not a purchase without an owner.
      if (byProof && purchase.linkedPurchaseToken) {
        const before = await deps.findOwner(purchase.linkedPurchaseToken);
        if (before?.user_id && before.user_id.toLowerCase() !== userId) {
          return jsonResponse({ error: "owner_conflict" }, 403);
        }
      }
    } catch (_err) {
      return jsonResponse({ error: "ownership_lookup_failed" }, 500);
    }
    // A one-time purchase that was refunded never comes back under the same
    // token. products.get may still say "purchased" (a refund without a
    // revocation), so the stored refund wins.
    if (isOneTimeProduct(productId) && existing?.status === "refunded") {
      status = "refunded";
    }
    // The stored refund may have gone with a deleted account, so Play's order is
    // asked before the purchase gets a new owner.
    if (
      byProof && product && status === "active" && !existing?.user_id &&
      !withoutOrder(product)
    ) {
      if (!product.orderId) {
        return jsonResponse({ error: "refund_unclear" }, 409);
      }
      let order: GooglePlayOrder;
      try {
        order = await deps.fetchOrder(product.orderId);
      } catch (_err) {
        console.error("google-rtdn/verify: order read failed");
        return jsonResponse({ error: "store_api_failed" }, 502);
      }
      const verdict = refundVerdict(order, purchaseToken);
      if (verdict === "unclear") {
        return jsonResponse({ error: "refund_unclear" }, 409);
      }
      if (verdict === "refunded") status = "refunded";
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
    // The id of a deleted account is not kept.
    if (named !== null) row.raw_payload = redactUserId(row.raw_payload, named);

    // A row of this same user that a STORE NOTIFICATION wrote (its
    // last_notification_type is an RTDN label, not CLIENT_VERIFY) is left
    // alone while it is fresh (RESTORE_REPAIR_AFTER_MS): a snapshot taken now
    // may lag behind it. An older one is a candidate for repair (a missed
    // RTDN): it is rewritten from the store's answer, and the stale-row
    // trigger still drops the write if the stored event time is newer.
    const alreadyBound = !!existing?.user_id &&
      !!existing.last_notification_type &&
      existing.last_notification_type !== "CLIENT_VERIFY" &&
      isFresh(existing, now().getTime());

    if (!alreadyBound) {
      const { error } = await deps.upsertSubscription(row).catch((
        e,
      ): { error: { message: string; kind?: string } } => ({
        error: { message: e instanceof Error ? e.message : String(e) },
      }));
      // YENI-74: another account bound the row after the read above; the
      // write refused to move it (first owner wins), nothing was written.
      if (error?.kind === "owner_conflict") {
        return jsonResponse({ error: "owner_conflict" }, 403);
      }
      if (error) {
        console.error("google-rtdn/verify: subscription write failed");
        return jsonResponse({ error: "db_write_failed" }, 500);
      }
      // A notification stores the row of such a purchase WITHOUT an owner, and
      // the database drops our write, owner included, when that row is newer.
      // The bind is one conditional update: its answer says who owns it. A
      // refunded purchase is not bound: the kept row could still grant.
      if (
        status !== "refunded" && (byProof || (existing && !existing.user_id))
      ) {
        try {
          const bound = await deps.bindOwner(purchaseToken, userId);
          if (bound === "owner_conflict") {
            return jsonResponse({ error: "owner_conflict" }, 403);
          }
        } catch (_err) {
          console.error("google-rtdn/verify: owner bind failed");
          return jsonResponse({ error: "db_write_failed" }, 500);
        }
      }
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

    if (alreadyBound && existing) {
      // `status` is always a SubscriptionStatus (same contract as the Apple
      // route and the write path): the stored, notification-written one, or
      // the store's current one if the stored row carries none.
      const storedStatus = existing.status ?? status;
      return jsonResponse({
        ok: true,
        status: storedStatus,
        already_bound: true,
        subscription_status: storedStatus,
        tier: existing.tier ?? row.tier,
        period: existing.period ?? row.period,
        product_id: existing.product_id ?? productId,
        expires_at: existing.expires_at ?? null,
        acknowledged,
      }, 200);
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
