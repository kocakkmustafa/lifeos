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

/**
 * Environments a deployment accepts. DEFAULT IS PRODUCTION ONLY (LIFE-170):
 * an unset, empty or unreadable value must never open the shared entitlement
 * path to Sandbox purchases. Sandbox is an explicit opt-in
 * (`APPLE_ALLOWED_ENVIRONMENTS=Production,Sandbox`).
 */
export function parseAllowedEnvironments(
  raw: string | undefined | null,
): AppleEnvironment[] {
  const parsed = (raw ?? "").split(",").map((s) => s.trim()).filter((
    s,
  ): s is AppleEnvironment => s === "Production" || s === "Sandbox");
  return parsed.length > 0 ? [...new Set(parsed)] : ["Production"];
}

/**
 * Outcomes after which a redelivery is a true duplicate. A gate row that is
 * still "received" or "error" proves nothing was applied, so a redelivery must
 * be processed (the write is idempotent). Only these suppress it.
 */
const TERMINAL_OUTCOMES = new Set([
  "applied",
  "unattributed",
  "owner_conflict",
  "stale",
  "ignored_unknown_type",
  "ignored_no_data",
  "ignored_no_transaction",
]);
export function isTerminalOutcome(outcome: string | null | undefined): boolean {
  return !!outcome && TERMINAL_OUTCOMES.has(outcome);
}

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

export type WriteResult =
  | { kind: "written" }
  | { kind: "owner_conflict" }
  // The owner column points at a user that no longer exists in auth (Postgres
  // 23503, mapped by index.ts from the error CODE, never from message text).
  | { kind: "fk_owner_missing" }
  | { kind: "error"; message: string };

/** Postgres error → WriteResult. 23503 (foreign_key_violation) by CODE only. */
export function writeFailure(
  error: { message: string; code?: string },
): WriteResult {
  return error.code === "23503"
    ? { kind: "fk_owner_missing" }
    : { kind: "error", message: error.message };
}

type DbError = { message: string; code?: string };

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

/**
 * Replaces every occurrence of a user id inside a JSON-able value with
 * `marker` ("[deleted-user]" for a deleted owner, "[other-account]" for a
 * claimed id that is not the bound owner).
 */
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

/**
 * YENI-75: a restrictive write lands on the bound owner WITHOUT the claimed
 * owner; the claimed id belongs to another account and is not written to the
 * owner's row (readable by that owner) nor to a redrive payload. Same marker
 * as google-rtdn (YENI-74).
 */
function withoutClaimedOwner(row: SubscriptionRow): void {
  const claimedUserId = row.user_id;
  row.user_id = null;
  if (claimedUserId) {
    row.raw_payload = redactUserId(
      row.raw_payload,
      claimedUserId,
      "[other-account]",
    );
  }
}

export type AppleDependencies = {
  bundleId: string;
  /** Environments this deployment accepts (see parseAllowedEnvironments). */
  allowedEnvironments: AppleEnvironment[];
  /** Verifies the whole x5c chain and returns the decoded payload; throws. */
  verifyJws<T>(jws: string): Promise<T>;
  findExisting(
    originalTransactionId: string,
  ): Promise<ExistingSubscription>;
  /**
   * L2-181: true only when no account with this id exists any more; `witness`
   * is an account known to exist. Throws when that cannot be said.
   */
  accountGone(accountId: string, witness: string): Promise<boolean>;
  /**
   * Writes the row so that the FIRST bound owner can never be replaced, in one
   * atomic step per statement (index.ts): insert-if-absent, otherwise a
   * conditional update whose WHERE only matches an unowned row or one already
   * owned by `row.user_id`. When `row.user_id` is null the owner column is left
   * untouched. A conditional update that matches nothing is `owner_conflict`.
   */
  writeSubscription(row: SubscriptionRow): Promise<WriteResult>;
  recordEvent(
    eventId: string,
    fields: WebhookFields,
  ): Promise<"new" | "duplicate" | "unknown">;
  releaseEvent(eventId: string): Promise<void>;
  settleEvent(eventId: string, outcome: string): Promise<void>;
};

/** Statuses that only take entitlement away; safe to apply on any owner. */
const RESTRICTIVE: SubscriptionStatus[] = ["expired", "refunded", "revoked"];

const UUID_RE =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

// A notification is one JWS with a 3-certificate x5c chain (a few KiB).
const MAX_BODY_BYTES = 64 * 1024;

export function createAppleHandler(deps: AppleDependencies) {
  const checkEnvelope = (
    data: { bundleId?: string; environment?: string } | undefined,
  ): Response | null => {
    if (!data?.bundleId || data.bundleId !== deps.bundleId) {
      console.warn(
        `apple-asn-v2: rejecting bundleId (got=${data?.bundleId ?? "none"})`,
      );
      return jsonResponse({ error: "bundle_id_mismatch" }, 400);
    }
    if (
      !data.environment ||
      !deps.allowedEnvironments.includes(data.environment as AppleEnvironment)
    ) {
      console.warn(
        `apple-asn-v2: rejecting environment (got=${
          data.environment ?? "none"
        })`,
      );
      return jsonResponse({ error: "environment_mismatch" }, 400);
    }
    return null;
  };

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

    const data = payload.data;

    // TEST: acknowledge, but a TEST that names another app/environment is not
    // ours. (Apple's own TEST carries data; absent data is simply acked.)
    if (payload.notificationType === "TEST") {
      if (data) {
        const bad = checkEnvelope(data);
        if (bad) return bad;
      }
      console.log("apple-asn-v2: TEST notification received");
      return jsonResponse({ ok: true, notificationType: "TEST" }, 200);
    }

    if (
      !payload.notificationUUID || typeof payload.notificationUUID !== "string"
    ) {
      return jsonResponse({ error: "missing_notification_uuid" }, 400);
    }

    // Some verified types carry no `data` at all (RESCIND_CONSENT has appData,
    // EXTERNAL_PURCHASE_TOKEN has externalPurchaseToken, RENEWAL_EXTENSION
    // SUMMARY has summary). They never touch subscription state: log the type,
    // keep a ledger row, acknowledge so Apple stops retrying.
    if (!data) {
      console.warn(
        `apple-asn-v2: notificationType=${payload.notificationType} carries no data; state unchanged`,
      );
      await deps.recordEvent(payload.notificationUUID, {
        notificationType: payload.notificationType,
        outcome: "ignored_no_data",
        detail: { subtype: payload.subtype ?? null },
      });
      return jsonResponse(
        { ok: true, skipped: true, reason: "no_data" },
        200,
      );
    }

    // LIFE-170: bundle id and environment are MANDATORY, not "checked if
    // present" — a payload that simply omits them used to skip the guard.
    const badEnvelope = checkEnvelope(data);
    if (badEnvelope) return badEnvelope;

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
      await deps.recordEvent(payload.notificationUUID, {
        notificationType: payload.notificationType,
        outcome: "ignored_no_transaction",
        detail: { subtype: payload.subtype ?? null },
      });
      return jsonResponse(
        { ok: true, skipped: true, reason: "no_transaction_info" },
        200,
      );
    }

    // The inner transaction must belong to the same app AND environment as
    // the envelope (an absent inner environment is a mismatch, not a pass),
    // and must carry the identity we key the row on.
    if (
      transactionInfo.bundleId !== deps.bundleId ||
      transactionInfo.environment !== data.environment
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
    let status = mapAppleStatus(payload.notificationType, payload.subtype);
    // A later event about a transaction that Apple took back (auto-renew off, a
    // declined second request) still carries its revocation date. Only Apple's
    // own reversal gives the right back. An upgrade refunds the rest of the old
    // plan while the new one runs, so it is no loss.
    if (
      status !== null && !RESTRICTIVE.includes(status) &&
      transactionInfo.revocationDate &&
      payload.notificationType !== "REFUND_REVERSED" &&
      payload.subtype !== "UPGRADE"
    ) {
      status = "revoked";
    }
    // A signed renewal info from another environment or another transaction
    // (or, if it names one, another bundle) can never supply the owner token.
    // YENI-76: such a renewal info is treated as absent: it supplies no
    // grace period or auto-renew flag either, and it is not stored raw (it
    // may carry a third account's token); only the rejection reasons are kept.
    // A renewal info WITHOUT an environment (older payloads) is not rejected:
    // its grace period and auto-renew flag still apply (dropping them would
    // end a paying user's grace period), but, as before, it supplies no owner
    // token, and that token is not stored.
    const renewalRejected: string[] = [];
    let renewalUsed = renewalInfo;
    if (renewalInfo) {
      const renewalEnvironment =
        (renewalInfo as { environment?: string }).environment;
      if (renewalEnvironment === undefined || renewalEnvironment === null) {
        renewalUsed = { ...renewalInfo, appAccountToken: undefined };
      } else if (renewalEnvironment !== data.environment) {
        renewalRejected.push("environment");
      }
      if (
        renewalInfo.originalTransactionId !==
          transactionInfo.originalTransactionId
      ) {
        renewalRejected.push("original_transaction");
      }
      const renewalBundle = (renewalInfo as { bundleId?: string }).bundleId;
      if (renewalBundle !== undefined && renewalBundle !== deps.bundleId) {
        renewalRejected.push("bundle");
      }
    }
    const renewalTrusted = renewalRejected.length === 0;
    const row = buildSubscriptionRow(
      payload,
      data.environment,
      transactionInfo,
      renewalTrusted ? renewalUsed : null,
      status ?? "active",
    );
    if (renewalTrusted && renewalUsed !== renewalInfo) {
      row.raw_payload = {
        ...(row.raw_payload as Record<string, unknown>),
        renewalInfoTokenIgnored: "environment_missing",
      };
    }
    if (!renewalTrusted) {
      row.raw_payload = {
        ...(row.raw_payload as Record<string, unknown>),
        renewalInfoRejected: renewalRejected,
      };
    }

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

    let existing: ExistingSubscription;
    try {
      existing = await deps.findExisting(row.original_transaction_id);
    } catch (err) {
      // Ownership unreadable → no write; keep Apple's retry alive.
      console.error("apple-asn-v2: ownership lookup failed", err);
      await deps.releaseEvent(payload.notificationUUID);
      return jsonResponse({ error: "ownership_lookup_failed" }, 500);
    }

    // The first verified owner of a purchase stays the owner (LIFE-170).
    //  - token absent         → write, owner column untouched;
    //  - same token           → normal write;
    //  - UNBOUND row          → this token claims it (atomically, below);
    //  - a DIFFERENT token    → ownership never moves. Only a notification
    //    that takes entitlement away (expired/refunded/revoked) is applied,
    //    to the existing owner; anything else is recorded as owner_conflict.
    //    L2-181: the named account can be gone, and the buyer has restored the
    //    purchase into a new one. Apple keeps naming the deleted id, so a
    //    renewal arrives like this; it belongs to the present owner.
    if (existing?.user_id && row.user_id && row.user_id !== existing.user_id) {
      let gone = false;
      if (!RESTRICTIVE.includes(row.status)) {
        try {
          gone = await deps.accountGone(row.user_id, existing.user_id);
        } catch (_err) {
          console.error("apple-asn-v2: account lookup failed");
          await deps.releaseEvent(payload.notificationUUID);
          return jsonResponse({ error: "account_lookup_failed" }, 500);
        }
      }
      if (!RESTRICTIVE.includes(row.status) && !gone) {
        console.warn(
          `apple-asn-v2: owner conflict on otid=${row.original_transaction_id}; write refused`,
        );
        await deps.settleEvent(payload.notificationUUID, "owner_conflict");
        return jsonResponse(
          { ok: true, skipped: true, reason: "owner_conflict" },
          200,
        );
      }
      withoutClaimedOwner(row);
    }

    if (
      existing && row.store_event_at && existing.store_event_at &&
      Date.parse(row.store_event_at) < Date.parse(existing.store_event_at)
    ) {
      await deps.settleEvent(payload.notificationUUID, "stale");
      return jsonResponse(
        { ok: true, skipped: true, reason: "stale_notification" },
        200,
      );
    }

    if (!row.user_id && !existing?.user_id) {
      console.warn(
        `apple-asn-v2: UNATTRIBUTED purchase — no appAccountToken on otid=${row.original_transaction_id}.`,
      );
    }

    let result: WriteResult;
    try {
      result = await deps.writeSubscription(row);
    } catch (err) {
      result = {
        kind: "error",
        message: err instanceof Error ? err.message : String(err),
      };
    }

    // The token names a user that was deleted from auth: the store keeps
    // notifying, and a 500 would loop its retries forever. Record the purchase
    // WITHOUT an owner claim (user_id NULL) and acknowledge; the deleted id is
    // never persisted (not as owner, not in the ledger, not in redrive).
    let deletedUserId: string | null = null;
    if (result.kind === "fk_owner_missing") {
      deletedUserId = row.user_id;
      console.warn(
        `apple-asn-v2: owner no longer exists; writing otid=${row.original_transaction_id} unowned`,
      );
      row.user_id = null;
      if (deletedUserId) {
        row.raw_payload = redactUserId(row.raw_payload, deletedUserId);
      }
      try {
        result = await deps.writeSubscription(row);
      } catch (err) {
        result = {
          kind: "error",
          message: err instanceof Error ? err.message : String(err),
        };
      }
      if (result.kind === "fk_owner_missing") {
        result = { kind: "error", message: "fk_owner_missing_after_null" };
      }
    }

    // The row is owned (by someone else) even though our claim was removed.
    let boundToOtherOwner = false;
    let applyToOwner = RESTRICTIVE.includes(row.status);
    if (result.kind === "owner_conflict" && !applyToOwner && row.user_id) {
      // The same for a renewal, when the named account is gone (L2-181).
      try {
        const owner = (await deps.findExisting(row.original_transaction_id))
          ?.user_id;
        if (!owner) throw new Error("no owner");
        applyToOwner = await deps.accountGone(row.user_id, owner);
      } catch (_err) {
        console.error("apple-asn-v2: account lookup failed");
        await deps.releaseEvent(payload.notificationUUID);
        return jsonResponse({ error: "account_lookup_failed" }, 500);
      }
    }
    if (result.kind === "owner_conflict" && applyToOwner) {
      // A concurrent bind (A) beat our unowned read. A refund/revoke/expiry
      // must still land on the (now known) owner: retry WITHOUT an owner
      // claim, so the conditional write matches whoever owns the row.
      withoutClaimedOwner(row);
      boundToOtherOwner = true;
      try {
        result = await deps.writeSubscription(row);
      } catch (err) {
        result = {
          kind: "error",
          message: err instanceof Error ? err.message : String(err),
        };
      }
    }

    if (result.kind === "owner_conflict") {
      // Lost a race to a different first owner between the read and the write.
      await deps.settleEvent(payload.notificationUUID, "owner_conflict");
      return jsonResponse(
        { ok: true, skipped: true, reason: "owner_conflict" },
        200,
      );
    }
    if (result.kind === "error") {
      console.error("apple-asn-v2: subscription write failed", result.message);
      // Restore Apple's retry: the gate row would otherwise call it a duplicate.
      await deps.releaseEvent(payload.notificationUUID);
      await deps.recordEvent(`${payload.notificationUUID}:error`, {
        userId: row.user_id,
        originalTransactionId: row.original_transaction_id,
        notificationType: payload.notificationType,
        outcome: "error",
        detail: { message: result.message },
        redrivePayload: row as unknown as Record<string, unknown>,
      });
      return jsonResponse({ error: "db_upsert_failed" }, 500);
    }

    await deps.settleEvent(
      payload.notificationUUID,
      row.user_id || existing?.user_id || boundToOtherOwner
        ? "applied"
        : "unattributed",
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
  renewalTokenTrusted = true,
): SubscriptionRow {
  const productId = transactionInfo.productId;
  // Only a UUID can be an owner (it is interpolated into a filter in index.ts).
  const token = transactionInfo.appAccountToken ??
    (renewalTokenTrusted ? renewalInfo?.appAccountToken : undefined) ?? null;
  const userId = typeof token === "string" && UUID_RE.test(token)
    ? token.toLowerCase()
    : null;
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
