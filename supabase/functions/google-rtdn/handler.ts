// Request/entitlement processing shared by the production entry point and
// offline endpoint regressions. Ports keep store/OIDC/DB transport external;
// the same processing boundary owns replay, state mapping and writes.
import {
  BodyTooLargeError,
  readLimitedText,
  tooLargeResponse,
} from "../_shared/body_limit.ts";
import {
  GoogleDeveloperNotification,
  GoogleOneTimeProductNotification,
  GooglePlaySubscriptionPurchaseV2,
  GoogleSubscriptionNotification,
  GoogleSubscriptionState,
  periodFromProductId,
  PRODUCT_IDS,
  SubscriptionRow,
  SubscriptionStatus,
  tierFromProductId,
} from "../_shared/types.ts";
import { googlePurchaseOwner } from "./account_owner.ts";

// An RTDN envelope is a few hundred bytes; 64 KiB is generous headroom.
const MAX_BODY_BYTES = 64 * 1024;

/**
 * States that take entitlement away; on an owner conflict (YENI-74) only these
 * are applied, to the bound owner. Same list as apple-asn-v2 and the redrive
 * SQL (20261211000000_redrive_owner_conflict.sql).
 */
const RESTRICTIVE: SubscriptionStatus[] = ["expired", "refunded", "revoked"];

export type GoogleEnvironment = "Production" | "Sandbox";

/**
 * L2-184: which purchases may give a right here. An unset, empty or unreadable
 * value means Production only: a Play test purchase (license tester, closed
 * test) is Sandbox and gives a right only with an explicit opt-in
 * (`GOOGLE_ALLOWED_ENVIRONMENTS=Production,Sandbox`), as Apple's Sandbox.
 */
export function parseGoogleAllowedEnvironments(
  raw: string | undefined | null,
): GoogleEnvironment[] {
  const parsed = (raw ?? "").split(",").map((s) => s.trim()).filter((
    s,
  ): s is GoogleEnvironment => s === "Production" || s === "Sandbox");
  return parsed.length > 0 ? [...new Set(parsed)] : ["Production"];
}

/** True only when Sandbox was let in on purpose. */
export function takesTestPurchases(
  allowed: GoogleEnvironment[] | undefined,
): boolean {
  return (allowed ?? []).includes("Sandbox");
}

/** voidedPurchaseNotification.productType: 1 subscription, 2 one-time. */
const VOIDED_ONE_TIME = 2;
/** voidedPurchaseNotification.refundType: 1 full, 2 quantity-based partial. */
const VOIDED_PARTIAL = 2;

export type WebhookFields = {
  userId?: string | null;
  originalTransactionId?: string | null;
  notificationType?: string | null;
  outcome?: string | null;
  /**
   * Store environment of the event, written to the audit ledger so test and
   * production traffic can be counted apart (YENI-7). `Unknown` = the store
   * did not say (one-time product notifications carry no test flag); it is
   * never counted as Production.
   */
  environment?: LedgerEnvironment | null;
  detail?: Record<string, unknown> | null;
  redrivePayload?: Record<string, unknown> | null;
};
/**
 * `kind: "fk_owner_missing"` is set by index.ts from Postgres code 23503 (the
 * owner no longer exists in auth.users); the handler never parses messages.
 */
export type UpsertError = {
  message: string;
  kind?: "fk_owner_missing" | "owner_conflict";
};

type DbError = { message: string; code?: string };

/** Postgres error → UpsertError. 23503 (foreign_key_violation) by CODE only. */
export function upsertErrorFromDb(error: DbError | null): UpsertError | null {
  if (!error) return null;
  return error.code === "23503"
    ? { message: error.message, kind: "fk_owner_missing" }
    : { message: error.message };
}

/**
 * writeSubscription result → UpsertError. A row bound to another user
 * (YENI-74, first owner wins) becomes kind "owner_conflict".
 */
export function upsertErrorFromWrite(
  out: { error: DbError | null; ownerConflict?: boolean },
): UpsertError | null {
  if (out.ownerConflict) {
    return { message: "owner_conflict", kind: "owner_conflict" };
  }
  return upsertErrorFromDb(out.error);
}

/**
 * Inserts a webhook_events row. webhook_events.user_id also references
 * auth.users, so a deleted owner makes the insert fail with 23503 and the gate
 * row would never exist. On that code the SAME row is written once more with
 * user_id null (the deleted id is never kept). Any other error, or a second
 * 23503, is returned unchanged.
 */
export async function insertLedgerRow<R extends { user_id: string | null }>(
  insert: (row: R) => PromiseLike<{ error: DbError | null }>,
  row: R,
): Promise<{ error: DbError | null }> {
  const first = await insert(row);
  if (first.error?.code === "23503" && row.user_id) {
    return await insert(withoutDeletedOwner(row, row.user_id));
  }
  return first;
}

/**
 * Copy of a ledger row with the deleted owner removed from EVERY field: the
 * top-level and redrive_payload `user_id` become null, any other exact-match
 * string (raw_payload, detail, ...) becomes "[deleted-user]".
 */
function withoutDeletedOwner<
  R extends { user_id: string | null; redrive_payload?: unknown },
>(row: R, deletedUserId: string): R {
  const clean = redactUserId(row, deletedUserId) as R;
  clean.user_id = null;
  const redrive = row.redrive_payload as
    | Record<string, unknown>
    | null
    | undefined;
  if (redrive && typeof redrive === "object" && "user_id" in redrive) {
    (clean.redrive_payload as Record<string, unknown>).user_id = null;
  }
  return clean;
}

/** Replaces every occurrence of a (deleted) user id inside a JSON-able value. */
export function redactUserId<T>(
  value: T,
  userId: string,
  marker = "[deleted-user]",
): T {
  const needle = userId.toLowerCase();
  return JSON.parse(
    JSON.stringify(value),
    (_k, v) => typeof v === "string" && v.toLowerCase() === needle ? marker : v,
  ) as T;
}
export type LedgerEnvironment = "Sandbox" | "Production" | "Unknown";
export type RtdnDependencies = {
  packageName: string;
  /** L2-184: absent means Production only (see parseGoogleAllowedEnvironments). */
  allowedEnvironments?: GoogleEnvironment[];
  verifyPushOidc(req: Request): Promise<string | null>;
  fetchPurchase(token: string): Promise<GooglePlaySubscriptionPurchaseV2>;
  upsertSubscription(
    row: SubscriptionRow,
  ): Promise<{ error: UpsertError | null }>;
  /**
   * L2-181: true only when the account a purchase names is gone and the row of
   * this token has another, present owner. Throws when that cannot be said.
   */
  claimantGone(purchaseToken: string, claimedUserId: string): Promise<boolean>;
  recordEvent(
    store: string,
    eventId: string,
    fields?: WebhookFields,
  ): Promise<"new" | "duplicate" | "unknown">;
  releaseEvent(store: string, eventId: string): Promise<void>;
  completeEvent(store: string, eventId: string): Promise<void>;
};

export function createRtdnHandler(deps: RtdnDependencies) {
  return async (req: Request): Promise<Response> => {
    if (req.method !== "POST") {
      return new Response("Method Not Allowed", { status: 405 });
    }

    // Authenticate the Pub/Sub push caller via OIDC BEFORE doing any work.
    // Fail-closed: an unauthenticated request can never reach the upsert path.
    const oidcError = await deps.verifyPushOidc(req);
    if (oidcError) {
      console.warn(`google-rtdn: OIDC rejected (${oidcError})`);
      return jsonResponse({ error: "unauthorized" }, 401);
    }

    let envelope: PubSubEnvelope;
    try {
      envelope = JSON.parse(await readLimitedText(req, MAX_BODY_BYTES));
    } catch (err) {
      if (err instanceof BodyTooLargeError) return tooLargeResponse();
      return jsonResponse({ error: "invalid_json" }, 400);
    }

    const messageData = envelope.message?.data;
    if (!messageData) {
      return jsonResponse({ error: "missing_message_data" }, 400);
    }

    // Only a completed event may be acknowledged as a duplicate. In-flight or
    // failed processing stays retryable, including a failed gate cleanup.
    // Store writes remain idempotent on (store, original_transaction_id).
    const messageId = envelope.message?.messageId;
    if (messageId) {
      const seen = await deps.recordEvent("google", messageId);
      if (seen === "duplicate") {
        return jsonResponse({ ok: true, reason: "duplicate" }, 200);
      }
    }

    const processNotification = async (): Promise<Response> => {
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
      if (notification.packageName !== deps.packageName) {
        console.warn(
          `google-rtdn: package mismatch (got=${notification.packageName}, expected=${deps.packageName})`,
        );
        return jsonResponse({ ok: false, reason: "package_mismatch" }, 200);
      }

      // RTDN ships several notification flavors — we only act on subscriptions
      // and one-time products. Test pings and voided-purchase notifications are
      // logged and acknowledged.
      if (notification.testNotification) {
        console.log("google-rtdn: TEST notification received");
        // A Play Console test ping is test traffic by definition: it is
        // written to the ledger as Sandbox so it can never be read as a
        // production event. No subscription row is created.
        await deps.recordEvent(
          "google",
          `${messageId ?? "no-message-id"}:test`,
          {
            notificationType: "TEST",
            outcome: "test_notification",
            environment: "Sandbox",
          },
        );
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
          deps,
        );
      }

      if (notification.oneTimeProductNotification) {
        return await handleOneTimeProduct(
          notification.oneTimeProductNotification,
          storeEventAt,
          deps,
        );
      }

      if (notification.voidedPurchaseNotification) {
        const voided = notification.voidedPurchaseNotification;
        console.log("google-rtdn: voidedPurchaseNotification received");
        // L2-181: a refund of a one-time purchase arrives ONLY here (its own
        // notification type 2 covers a pending purchase that was canceled),
        // and it has no expiry that would end it. The lifetime product is the
        // only one-time product. A subscription's refund reaches us as its own
        // subscription notification with the state read from Play; a
        // quantity-based partial refund (2) does not void the purchase.
        if (
          voided.productType === VOIDED_ONE_TIME &&
          voided.refundType !== VOIDED_PARTIAL
        ) {
          return await handleOneTimeProduct(
            {
              version: notification.version,
              notificationType: 2,
              purchaseToken: voided.purchaseToken,
              sku: PRODUCT_IDS.proLifetime,
            },
            // A refund of a one-time purchase is final and has no later event.
            // With its own time, a late delivery would lose against a restore
            // checked in between, and nothing else would end the right.
            new Date().toISOString(),
            deps,
          );
        }
        return jsonResponse({ ok: true, kind: "voided" }, 200);
      }

      return jsonResponse({ ok: true, kind: "unknown" }, 200);
    };
    let response: Response;
    try {
      response = await processNotification();
    } catch (err) {
      console.error("google-rtdn: notification processing failed", err);
      response = jsonResponse({ error: "notification_processing_failed" }, 500);
    }
    // A 500 asks Pub/Sub for another delivery. Its gate must not turn that
    // delivery into a successful duplicate before verification/write succeeds.
    if (response.status >= 500 && messageId) {
      try {
        await deps.releaseEvent("google", messageId);
      } catch (err) {
        // An uncleared in-flight gate is retryable too: duplicate lookup only
        // suppresses events explicitly marked processed after successful work.
        console.warn("google-rtdn: retry gate release unavailable", err);
      }
    } else if (messageId) {
      await deps.completeEvent("google", messageId);
    }
    return response;
  };
}

// ─── Subscription notification handler ───────────────────────────────────────

async function handleSubscription(
  n: GoogleSubscriptionNotification,
  storeEventAt: string | null,
  deps: RtdnDependencies,
): Promise<Response> {
  let purchase: GooglePlaySubscriptionPurchaseV2 | null = null;
  try {
    purchase = await deps.fetchPurchase(n.purchaseToken);
  } catch (err) {
    // A network error can name the URL, and the URL holds the purchase token:
    // the buyer's proof of a restore does not go into the log.
    console.error(
      "google-rtdn: failed to fetch SubscriptionPurchaseV2",
      String(err)
        .replaceAll(n.purchaseToken, "[token]")
        .replaceAll(encodeURIComponent(n.purchaseToken), "[token]"),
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
  if (!row) {
    // Pending payment and unknown/missing states are never paid access.
    // Keep other existing lineages intact; the next store state has its own
    // messageId and will be authoritatively verified again.
    return jsonResponse({ ok: true, reason: "non_entitlement_state" }, 200);
  }

  // L2-184: a test purchase gives no right unless test purchases were let in
  // on purpose (the same opt-in as Apple's Sandbox). Nothing is written (an end
  // of a right still is: it can only take away); the ledger counts it as test
  // traffic. 200: a redelivery would change nothing.
  if (
    purchase.testPurchase && !RESTRICTIVE.includes(row.status) &&
    !takesTestPurchases(deps.allowedEnvironments)
  ) {
    await deps.recordEvent(
      "google",
      `${n.purchaseToken}:test_purchase:${storeEventAt ?? "na"}`,
      {
        userId: null,
        notificationType: String(n.notificationType),
        outcome: "test_purchase_refused",
        environment: "Sandbox",
      },
    );
    return jsonResponse({ ok: true, reason: "test_purchase" }, 200);
  }

  // An unattributable purchase is logged loudly rather than accepted quietly.
  // subscriptions.user_id is nullable and Play sends no
  // obfuscatedExternalAccountId when the buyer was signed out, but
  // reconcileFromServer matches on user_id — so a NULL row can never reach the
  // person who paid. Surfaced in public.v_unattributed_purchases.
  if (!row.user_id) {
    console.warn(
      `google-rtdn: UNATTRIBUTED purchase — no obfuscatedExternalAccountId. The buyer cannot receive this entitlement until it is back-filled.`,
    );
  }

  let { error } = await deps.upsertSubscription(row);

  // The buyer id names a user deleted from auth: a 500 would loop Pub/Sub
  // retries forever. Write the purchase unowned (user_id NULL) and acknowledge;
  // the deleted id is not persisted as owner, in the ledger, or in redrive.
  if (error?.kind === "fk_owner_missing") {
    const deletedUserId = row.user_id;
    console.warn(
      "google-rtdn: owner no longer exists; writing the purchase unowned",
    );
    row.user_id = null;
    if (deletedUserId) {
      row.raw_payload = redactUserId(row.raw_payload, deletedUserId);
    }
    ({ error } = await deps.upsertSubscription(row));
    if (error?.kind === "fk_owner_missing") {
      error = { message: "fk_owner_missing_after_null" };
    }
  }

  // YENI-74: the first verified owner of a purchase token stays the owner
  // (same rule as apple-asn-v2, LIFE-170, and the redrive SQL). Play fixes
  // obfuscatedExternalAccountId on a token at purchase time, so another owner
  // for the same row is never a legitimate flow. Only a state that takes
  // entitlement away is still applied, to the bound owner; anything else is
  // acknowledged (200, no Pub/Sub retry loop) and recorded, without any id.
  let ownerConflict = false;
  let boundAfterDeletion = false;
  if (error?.kind === "owner_conflict") {
    ownerConflict = true;
    console.warn(
      "google-rtdn: owner conflict; the bound owner stays",
    );
    // The claimed id belongs to another account: it is not written to the
    // bound owner's row (readable by that owner) nor to a redrive payload.
    const claimedUserId = row.user_id;
    row.user_id = null;
    if (claimedUserId) {
      row.raw_payload = redactUserId(
        row.raw_payload,
        claimedUserId,
        "[other-account]",
      );
    }
    // L2-181: the buyer restored the purchase of a deleted account into a new
    // one. Play keeps naming the deleted id, so a renewal arrives like this; it
    // belongs to the present owner.
    if (!RESTRICTIVE.includes(row.status) && claimedUserId) {
      try {
        boundAfterDeletion = await deps.claimantGone(
          n.purchaseToken,
          claimedUserId,
        );
      } catch (_err) {
        console.error("google-rtdn: account lookup failed");
        return jsonResponse({ error: "account_lookup_failed" }, 500);
      }
      if (boundAfterDeletion) ownerConflict = false;
    }
    if (!RESTRICTIVE.includes(row.status) && !boundAfterDeletion) {
      await deps.recordEvent(
        "google",
        `${n.purchaseToken}:owner_conflict:${storeEventAt ?? "na"}`,
        {
          userId: null,
          originalTransactionId: row.original_transaction_id,
          notificationType: String(n.notificationType),
          outcome: "owner_conflict",
          environment: row.environment ?? "Unknown",
          detail: {
            status: row.status,
            productId: row.product_id,
            applied: false,
          },
        },
      );
      return jsonResponse(
        { ok: true, skipped: true, reason: "owner_conflict" },
        200,
      );
    }
    ({ error } = await deps.upsertSubscription(row));
  }

  if (error) {
    console.error("google-rtdn: supabase upsert failed", error);
    // The request boundary keeps every failed delivery retryable.
    // Recorded so a store retrying into a permanent failure leaves a trace to
    // act on rather than only a log line that scrolls away.
    await deps.recordEvent("google", `${n.purchaseToken}:error`, {
      userId: row.user_id,
      originalTransactionId: row.original_transaction_id,
      notificationType: String(n.notificationType),
      outcome: "error",
      environment: row.environment ?? "Unknown",
      // Google's own retry covers the next few minutes; this covers what
      // happens after its window closes.
      redrivePayload: row as unknown as Record<string, unknown>,
      detail: { message: error.message },
    });
    return jsonResponse({ error: "db_upsert_failed" }, 500);
  }

  // Lineage for the successful path: which event produced which entitlement,
  // and who it was attributed to.
  await deps.recordEvent(
    "google",
    `${n.purchaseToken}:applied:${storeEventAt ?? "na"}`,
    {
      userId: row.user_id,
      originalTransactionId: row.original_transaction_id,
      notificationType: String(n.notificationType),
      outcome: ownerConflict
        ? "owner_conflict"
        : row.user_id || boundAfterDeletion
        ? "applied"
        : "unattributed",
      environment: row.environment ?? "Unknown",
      detail: ownerConflict
        ? { status: row.status, productId: row.product_id, applied: true }
        : { status: row.status, productId: row.product_id },
    },
  );

  return jsonResponse(
    {
      ok: true,
      notificationType: n.notificationType,
      productId: row.product_id,
    },
    200,
  );
}

// ─── One-time product (lifetime SKU) handler ─────────────────────────────────

async function handleOneTimeProduct(
  n: GoogleOneTimeProductNotification,
  storeEventAt: string | null,
  deps: RtdnDependencies,
): Promise<Response> {
  // The lifetime SKU (`com.mustafakaankocak.lifeos.pro.lifetime`) is registered
  // as a one-time product on Play Console. We record the purchase with no
  // expiry; revocation is the only way to lose it (handled below by status).
  //
  // We do NOT call the Play Developer API here — the notification carries
  // enough information for a single non-consumable purchase. The owner is not
  // in it: /verify binds the row (purchase_verify.ts).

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
    // A one-time product notification has no test flag and this path does not
    // call the Play API, so the environment is genuinely unknown. The row
    // stays NULL (the subscriptions CHECK only allows Sandbox|Production and
    // NULL is never counted as Production, so this cannot grant production
    // AI access); the ledger below records the explicit value "Unknown".
    environment: null,
    expires_at: null, // lifetime — no expiry
    auto_renew: false,
    last_notification_type: `ONE_TIME_${n.notificationType}`,
    last_notification_subtype: null,
    last_notification_at: new Date().toISOString(),
    store_event_at: storeEventAt,
    raw_payload: { notification: n },
  };

  const { error } = await deps.upsertSubscription(row);
  if (error) {
    console.error("google-rtdn: one-time upsert failed", error);
    // Keep the failed payload for manual re-drive; the request boundary
    // keeps Pub/Sub retries open for one-time products as well.
    await deps.recordEvent("google", `${n.purchaseToken}:error`, {
      userId: row.user_id,
      originalTransactionId: row.original_transaction_id,
      notificationType: `ONE_TIME_${n.notificationType}`,
      outcome: "error",
      environment: "Unknown",
      redrivePayload: row as unknown as Record<string, unknown>,
      detail: { message: error.message },
    });
    return jsonResponse({ error: "db_upsert_failed" }, 500);
  }
  await deps.recordEvent(
    "google",
    `${n.purchaseToken}:applied:${storeEventAt ?? "na"}`,
    {
      originalTransactionId: row.original_transaction_id,
      notificationType: `ONE_TIME_${n.notificationType}`,
      outcome: "unattributed",
      environment: "Unknown",
      detail: { status: row.status, productId: row.product_id },
    },
  );
  return jsonResponse({ ok: true, kind: "one_time", sku: n.sku }, 200);
}

// ─── Notification → row mapping ──────────────────────────────────────────────

function buildSubscriptionRow(
  n: GoogleSubscriptionNotification,
  purchase: GooglePlaySubscriptionPurchaseV2,
  storeEventAt: string | null,
): SubscriptionRow | null {
  const productId = purchase?.lineItems?.[0]?.productId ?? n.subscriptionId;
  const expiryTimeIso = purchase?.lineItems?.[0]?.expiryTime ?? null;
  const autoRenew =
    purchase?.lineItems?.[0]?.autoRenewingPlan?.autoRenewEnabled ?? true;

  // Only the authoritative API state may grant or revoke an entitlement.
  // RTDN's notification type alone is insufficient (pending is unpaid).
  const status = mapGoogleState(purchase.subscriptionState);
  if (!status) return null;

  // Same owner read as /verify (YENI-68): obfuscatedExternalAccountId only,
  // lower-cased; a missing or non-UUID value is unattributed.
  const userId = googlePurchaseOwner(purchase);

  return {
    user_id: userId,
    store: "google",
    product_id: productId,
    tier: tierFromProductId(productId),
    period: periodFromProductId(productId),
    status,
    original_transaction_id: n.purchaseToken,
    latest_transaction_id: purchase.lineItems?.[0]?.latestSuccessfulOrderId ??
      purchase.latestOrderId ?? n.purchaseToken,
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

function mapGoogleState(
  state: GoogleSubscriptionState | undefined,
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
    case "SUBSCRIPTION_STATE_PENDING":
    default:
      return null;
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
