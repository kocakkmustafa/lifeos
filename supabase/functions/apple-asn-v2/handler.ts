// Request/entitlement processing for Apple ASN V2, separated from transport
// (JWS chain verification, Supabase) so negative cases run offline in tests.
// Ports are injected by index.ts; this file imports nothing remote.
import {
  BodyTooLargeError,
  readLimitedText,
  tooLargeResponse,
} from "../_shared/body_limit.ts";
import {
  AppleJWSRenewalInfoDecodedPayload,
  AppleJWSTransactionDecodedPayload,
  AppleNotificationSubtype,
  AppleNotificationType,
  AppleResponseBodyV2DecodedPayload,
  periodFromProductId,
  SubscriptionRow,
  SubscriptionStatus,
  tierFromProductId,
} from "../_shared/types.ts";

export type AppleEnvironment = "Sandbox" | "Production";

export type ExistingSubscription = {
  user_id: string | null;
  store_event_at: string | null;
} | null;

export type WebhookFields = {
  userId?: string | null;
  originalTransactionId?: string | null;
  notificationType?: string | null;
  outcome: string;
  detail?: Record<string, unknown> | null;
  redrivePayload?: Record<string, unknown> | null;
};

export type AppleDependencies = {
  bundleId: string;
  /** Environments this deployment accepts (default both; see index.ts). */
  allowedEnvironments: AppleEnvironment[];
  /** Verifies the whole x5c chain and returns the decoded payload; throws. */
  verifyJws<T>(jws: string): Promise<T>;
  findExisting(
    originalTransactionId: string,
  ): Promise<ExistingSubscription>;
  upsertSubscription(
    row: SubscriptionRow,
  ): Promise<{ error: { message: string } | null }>;
  recordEvent(
    eventId: string,
    fields: WebhookFields,
  ): Promise<"new" | "duplicate" | "unknown">;
  releaseEvent(eventId: string): Promise<void>;
  settleEvent(eventId: string, outcome: string): Promise<void>;
};

// A notification is one JWS with a 3-certificate x5c chain (a few KiB).
const MAX_BODY_BYTES = 64 * 1024;

export function createAppleHandler(deps: AppleDependencies) {
  return async (req: Request): Promise<Response> => {
    if (req.method !== "POST") {
      return new Response("Method Not Allowed", { status: 405 });
    }

    let signedPayload: string;
    try {
      const body = JSON.parse(
        await readLimitedText(req, MAX_BODY_BYTES),
      ) as { signedPayload?: string };
      if (!body.signedPayload || typeof body.signedPayload !== "string") {
        return jsonResponse({ error: "missing_signed_payload" }, 400);
      }
      signedPayload = body.signedPayload;
    } catch (err) {
      if (err instanceof BodyTooLargeError) return tooLargeResponse();
      return jsonResponse({ error: "invalid_json" }, 400);
    }

    let payload: AppleResponseBodyV2DecodedPayload;
    try {
      payload = await deps.verifyJws<AppleResponseBodyV2DecodedPayload>(
        signedPayload,
      );
    } catch (err) {
      console.error("apple-asn-v2: JWS verification failed", err);
      return jsonResponse({ error: "invalid_signature" }, 400);
    }

    // TEST carries no transaction and often no data; acknowledge.
    if (payload.notificationType === "TEST") {
      console.log("apple-asn-v2: TEST notification received");
      return jsonResponse({ ok: true, notificationType: "TEST" }, 200);
    }

    // LIFE-170: bundle id and environment are MANDATORY, not "checked if
    // present" — a payload that simply omits them used to skip the guard.
    const data = payload.data;
    if (!data?.bundleId || data.bundleId !== deps.bundleId) {
      console.warn(
        `apple-asn-v2: rejecting bundleId (got=${data?.bundleId ?? "none"})`,
      );
      return jsonResponse({ error: "bundle_id_mismatch" }, 400);
    }
    if (
      !data.environment ||
      !deps.allowedEnvironments.includes(data.environment)
    ) {
      console.warn(
        `apple-asn-v2: rejecting environment (got=${
          data.environment ?? "none"
        })`,
      );
      return jsonResponse({ error: "environment_mismatch" }, 400);
    }
    if (
      !payload.notificationUUID || typeof payload.notificationUUID !== "string"
    ) {
      return jsonResponse({ error: "missing_notification_uuid" }, 400);
    }

    // Inner JWS: an unverifiable one is rejected, never silently dropped.
    let transactionInfo: AppleJWSTransactionDecodedPayload | null = null;
    let renewalInfo: AppleJWSRenewalInfoDecodedPayload | null = null;
    try {
      if (data.signedTransactionInfo) {
        transactionInfo = await deps.verifyJws<
          AppleJWSTransactionDecodedPayload
        >(data.signedTransactionInfo);
      }
      if (data.signedRenewalInfo) {
        renewalInfo = await deps.verifyJws<AppleJWSRenewalInfoDecodedPayload>(
          data.signedRenewalInfo,
        );
      }
    } catch (err) {
      console.error("apple-asn-v2: inner JWS verification failed", err);
      return jsonResponse({ error: "invalid_signature" }, 400);
    }

    if (!transactionInfo) {
      console.warn(
        `apple-asn-v2: no transaction info for notificationType=${payload.notificationType}`,
      );
      return jsonResponse(
        { ok: true, skipped: true, reason: "no_transaction_info" },
        200,
      );
    }

    // The inner transaction must belong to the same app/environment as the
    // envelope, and must carry the identity we key the row on.
    if (
      transactionInfo.bundleId !== deps.bundleId ||
      (transactionInfo.environment &&
        transactionInfo.environment !== data.environment)
    ) {
      return jsonResponse({ error: "transaction_mismatch" }, 400);
    }
    if (
      !transactionInfo.originalTransactionId ||
      !transactionInfo.transactionId || !transactionInfo.productId
    ) {
      return jsonResponse({ error: "missing_identity" }, 400);
    }

    // LIFE-170: an unknown/unsupported type must not move subscription state.
    const status = mapAppleStatus(payload.notificationType, payload.subtype);
    const row = buildSubscriptionRow(
      payload,
      data.environment,
      transactionInfo,
      renewalInfo,
      status ?? "active",
    );

    const seen = await deps.recordEvent(payload.notificationUUID, {
      userId: row.user_id,
      originalTransactionId: row.original_transaction_id,
      notificationType: payload.notificationType,
      outcome: "received",
      detail: { subtype: payload.subtype ?? null, status },
    });
    if (seen === "duplicate") {
      return jsonResponse(
        {
          ok: true,
          duplicate: true,
          notificationType: payload.notificationType,
        },
        200,
      );
    }

    if (status === null) {
      console.warn(
        `apple-asn-v2: unknown notificationType=${payload.notificationType}; state unchanged`,
      );
      await deps.settleEvent(payload.notificationUUID, "ignored_unknown_type");
      return jsonResponse(
        { ok: true, skipped: true, reason: "unknown_notification_type" },
        200,
      );
    }

    // LIFE-170: the first verified owner of a purchase is the owner. A later
    // notification carrying another (or no) appAccountToken can neither move
    // the row to a different account nor orphan it; and a notification older
    // than what is stored cannot overwrite newer state.
    let existing: ExistingSubscription;
    try {
      existing = await deps.findExisting(row.original_transaction_id);
    } catch (err) {
      // Ownership unreadable → no write; keep Apple's retry alive.
      console.error("apple-asn-v2: ownership lookup failed", err);
      await deps.releaseEvent(payload.notificationUUID);
      return jsonResponse({ error: "ownership_lookup_failed" }, 500);
    }
    if (existing) {
      if (
        existing.user_id &&
        (!row.user_id || row.user_id !== existing.user_id)
      ) {
        console.warn(
          `apple-asn-v2: owner conflict on otid=${row.original_transaction_id}; write refused`,
        );
        await deps.settleEvent(payload.notificationUUID, "owner_conflict");
        return jsonResponse(
          { ok: true, skipped: true, reason: "owner_conflict" },
          200,
        );
      }
      if (
        row.store_event_at && existing.store_event_at &&
        Date.parse(row.store_event_at) < Date.parse(existing.store_event_at)
      ) {
        await deps.settleEvent(payload.notificationUUID, "stale");
        return jsonResponse(
          { ok: true, skipped: true, reason: "stale_notification" },
          200,
        );
      }
    }

    if (!row.user_id) {
      console.warn(
        `apple-asn-v2: UNATTRIBUTED purchase — no appAccountToken on otid=${row.original_transaction_id}.`,
      );
    }

    const { error } = await deps.upsertSubscription(row);
    if (error) {
      console.error("apple-asn-v2: supabase upsert failed", error);
      // Restore Apple's retry: the gate row would otherwise call it a duplicate.
      await deps.releaseEvent(payload.notificationUUID);
      await deps.recordEvent(`${payload.notificationUUID}:error`, {
        userId: row.user_id,
        originalTransactionId: row.original_transaction_id,
        notificationType: payload.notificationType,
        outcome: "error",
        detail: { message: error.message },
        redrivePayload: row as unknown as Record<string, unknown>,
      });
      return jsonResponse({ error: "db_upsert_failed" }, 500);
    }

    await deps.settleEvent(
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
  };
}

function appleSignedDate(
  payload: { signedDate?: number },
  transactionInfo: { signedDate?: number },
): string | null {
  const ms = payload.signedDate ?? transactionInfo.signedDate;
  return typeof ms === "number" ? new Date(ms).toISOString() : null;
}

export function buildSubscriptionRow(
  payload: AppleResponseBodyV2DecodedPayload,
  environment: AppleEnvironment,
  transactionInfo: AppleJWSTransactionDecodedPayload,
  renewalInfo: AppleJWSRenewalInfoDecodedPayload | null,
  status: SubscriptionStatus,
): SubscriptionRow {
  const productId = transactionInfo.productId;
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
    environment,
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
    // The STORE's own signing time (retries reach us later than originals).
    store_event_at: appleSignedDate(payload, transactionInfo),
    raw_payload: {
      notificationUUID: payload.notificationUUID,
      transactionInfo,
      renewalInfo,
    },
  };
}

/**
 * Project (notificationType, subtype) onto SubscriptionStatus. Returns null
 * for a type this function does not know: the caller records it and leaves
 * the subscription untouched (LIFE-170; it used to default to "active").
 */
export function mapAppleStatus(
  type: AppleNotificationType,
  subtype: AppleNotificationSubtype | undefined,
): SubscriptionStatus | null {
  switch (type) {
    case "SUBSCRIBED":
    case "DID_RENEW":
      return "active";
    case "DID_FAIL_TO_RENEW":
      return subtype === "GRACE_PERIOD" ? "in_grace_period" : "expired";
    case "EXPIRED":
    case "GRACE_PERIOD_EXPIRED":
      return "expired";
    case "REFUND":
      return "refunded";
    case "REFUND_REVERSED":
      return "active";
    case "REVOKE":
      return "revoked";
    case "DID_CHANGE_RENEWAL_STATUS":
    case "DID_CHANGE_RENEWAL_PREF":
    case "PRICE_INCREASE":
    case "OFFER_REDEEMED":
    case "RENEWAL_EXTENDED":
    case "RENEWAL_EXTENSION":
    case "REFUND_DECLINED":
      return "active";
    default:
      return null;
  }
}

function jsonResponse(body: unknown, status: number): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { "content-type": "application/json" },
  });
}
