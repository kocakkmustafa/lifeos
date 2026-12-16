// LIFE-182: server-side verification of an Apple purchase (route `/verify`).
//
// The signed-in user sends the transactionId of a purchase or restore. The
// server asks the App Store Server API (injected), verifies the returned JWS
// with verify.ts, requires the purchase's appAccountToken to be THIS user, and
// writes the subscription through the same write path as the webhook
// (index.ts writeSubscription: first owner wins, older info never replaces
// newer). Ports are injected so tests run offline; nothing here logs a receipt,
// a JWS or a key.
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
  type AppleJWSRenewalInfoDecodedPayload,
  type AppleJWSTransactionDecodedPayload,
  type AppleResponseBodyV2DecodedPayload,
  PRODUCT_IDS,
  type SubscriptionRow,
  type SubscriptionStatus,
} from "../_shared/types.ts";
import {
  type AppleEnvironment,
  buildSubscriptionRow,
  type ExistingSubscription,
  type WriteResult,
} from "./handler.ts";
import type { AppleStatusResult } from "./app_store_api.ts";
import { AppleApiNotFound } from "./app_store_api.ts";

export type AppleVerifyDependencies = {
  bundleId: string;
  allowedEnvironments: AppleEnvironment[];
  getUser: GetUser;
  fetchStatus(transactionId: string): Promise<AppleStatusResult>;
  /** Get Transaction Info: the signed JWS of one transaction. Throws AppleApiNotFound on 404. */
  fetchTransactionInfo(
    transactionId: string,
    environment: AppleEnvironment,
  ): Promise<string>;
  verifyJws<T>(jws: string): Promise<T>;
  findExisting(originalTransactionId: string): Promise<ExistingAppleRow>;
  writeSubscription(row: SubscriptionRow): Promise<WriteResult>;
  /**
   * Binds an UNOWNED row to `userId` without touching any other field. Atomic:
   * "owner_conflict" when another account owns the row by then. Throws on failure.
   */
  bindOwner(
    originalTransactionId: string,
    userId: string,
  ): Promise<"bound" | "owner_conflict">;
};

/** The stored row as the verify route reads it (the webhook reads only the first two). */
export type ExistingAppleRow =
  | (NonNullable<ExistingSubscription> & {
    status?: string | null;
    tier?: string | null;
    period?: string | null;
    product_id?: string | null;
    expires_at?: string | null;
  })
  | null;

const MAX_BODY_BYTES = 4 * 1024;
const TRANSACTION_ID_RE = /^[0-9]{1,32}$/;
const UUID_RE =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const CATALOG = new Set<string>(Object.values(PRODUCT_IDS));

/** App Store Server API `status` field -> our status. */
export function statusFromApple(code: number | undefined): SubscriptionStatus {
  switch (code) {
    case 1:
      return "active";
    case 4:
      return "in_grace_period";
    case 5:
      return "revoked";
    default:
      return "expired"; // 2 expired, 3 billing retry, unknown: no entitlement
  }
}

export function createAppleVerifyHandler(deps: AppleVerifyDependencies) {
  return async (req: Request): Promise<Response> => {
    if (req.method !== "POST") {
      return new Response("Method Not Allowed", { status: 405 });
    }
    const auth = await authenticateUser(req, deps.getUser);
    if (!auth.ok) return auth.response;
    const userId = auth.userId;

    let transactionId: string;
    try {
      const body = JSON.parse(await readLimitedText(req, MAX_BODY_BYTES)) as {
        transactionId?: unknown;
        originalTransactionId?: unknown;
      };
      const raw = body.transactionId ?? body.originalTransactionId;
      if (typeof raw !== "string" || !TRANSACTION_ID_RE.test(raw)) {
        return jsonResponse({ error: "invalid_transaction_id" }, 400);
      }
      transactionId = raw;
    } catch (err) {
      if (err instanceof BodyTooLargeError) return tooLargeResponse();
      return jsonResponse({ error: "invalid_json" }, 400);
    }

    let result: AppleStatusResult;
    try {
      result = await deps.fetchStatus(transactionId);
    } catch (err) {
      if (err instanceof AppleApiNotFound) {
        return jsonResponse({ error: "transaction_not_found" }, 404);
      }
      console.error("apple-asn-v2/verify: store API failed");
      return jsonResponse({ error: "store_api_failed" }, 502);
    }

    let transaction: AppleJWSTransactionDecodedPayload | null = null;
    let renewal: AppleJWSRenewalInfoDecodedPayload | null = null;
    let statusCode: number | undefined;
    try {
      const verified: Array<{
        entry: AppleStatusResult["lastTransactions"][number];
        tx: AppleJWSTransactionDecodedPayload;
      }> = [];
      for (const entry of result.lastTransactions) {
        if (!entry.signedTransactionInfo) continue;
        verified.push({
          entry,
          tx: await deps.verifyJws<AppleJWSTransactionDecodedPayload>(
            entry.signedTransactionInfo,
          ),
        });
      }
      // The row is keyed on originalTransactionId; take the entry that is
      // the purchase the user named (by either of its ids).
      let match = verified.find(({ tx }) =>
        tx.transactionId === transactionId ||
        tx.originalTransactionId === transactionId
      );
      if (!match) {
        // An OLDER renewal id is neither the original nor the latest one:
        // resolve its originalTransactionId through Get Transaction Info (a
        // signed answer, verified like the rest), then take the status entry
        // of that same purchase.
        let signed: string;
        try {
          signed = await deps.fetchTransactionInfo(
            transactionId,
            result.environment,
          );
        } catch (err) {
          if (err instanceof AppleApiNotFound) {
            return jsonResponse({ error: "transaction_not_found" }, 404);
          }
          console.error("apple-asn-v2/verify: store API failed");
          return jsonResponse({ error: "store_api_failed" }, 502);
        }
        const named = await deps.verifyJws<AppleJWSTransactionDecodedPayload>(
          signed,
        );
        match = verified.find(({ tx }) =>
          !!named.originalTransactionId &&
          tx.originalTransactionId === named.originalTransactionId
        );
      }
      if (match) {
        transaction = match.tx;
        statusCode = match.entry.status;
        renewal = match.entry.signedRenewalInfo
          ? await deps.verifyJws<AppleJWSRenewalInfoDecodedPayload>(
            match.entry.signedRenewalInfo,
          )
          : null;
      }
    } catch (_err) {
      console.error("apple-asn-v2/verify: JWS verification failed");
      return jsonResponse({ error: "invalid_signature" }, 502);
    }
    if (!transaction) {
      return jsonResponse({ error: "transaction_not_found" }, 404);
    }

    if (transaction.bundleId !== deps.bundleId) {
      return jsonResponse({ error: "bundle_id_mismatch" }, 400);
    }
    if (
      transaction.environment !== result.environment ||
      !deps.allowedEnvironments.includes(transaction.environment)
    ) {
      return jsonResponse({ error: "environment_mismatch" }, 400);
    }
    if (
      !transaction.originalTransactionId || !transaction.transactionId ||
      !transaction.productId
    ) {
      return jsonResponse({ error: "missing_identity" }, 400);
    }
    if (!CATALOG.has(transaction.productId)) {
      return jsonResponse({ error: "unknown_product" }, 400);
    }

    // Binding: the purchase must have been made for THIS account.
    const renewalTrusted = !!renewal &&
      renewal.environment === transaction.environment &&
      renewal.originalTransactionId === transaction.originalTransactionId;
    const token = transaction.appAccountToken ??
      (renewalTrusted ? renewal?.appAccountToken : undefined);
    if (typeof token !== "string" || !UUID_RE.test(token)) {
      return jsonResponse({ error: "account_token_missing" }, 403);
    }
    if (token.toLowerCase() !== userId) {
      return jsonResponse({ error: "account_token_mismatch" }, 403);
    }

    let existing: ExistingAppleRow;
    try {
      existing = await deps.findExisting(transaction.originalTransactionId);
    } catch (_err) {
      return jsonResponse({ error: "ownership_lookup_failed" }, 500);
    }
    if (existing?.user_id && existing.user_id.toLowerCase() !== userId) {
      return jsonResponse({ error: "owner_conflict" }, 403);
    }

    const status = transaction.revocationDate
      ? "revoked"
      : statusFromApple(statusCode);
    const synthetic = {
      notificationType: "SUBSCRIBED",
      notificationUUID: "client_verify",
      version: "2.0",
      signedDate: transaction.signedDate,
    } as AppleResponseBodyV2DecodedPayload;
    const row = buildSubscriptionRow(
      synthetic,
      transaction.environment,
      transaction,
      renewal,
      status,
      renewalTrusted,
    );
    row.user_id = userId;
    row.last_notification_type = "CLIENT_VERIFY";
    row.last_notification_subtype = null;
    row.raw_payload = { source: "client_verify", transaction, renewal };

    const summary = {
      ok: true,
      status: row.status,
      tier: row.tier,
      period: row.period,
      product_id: row.product_id,
      expires_at: row.expires_at ?? null,
    };

    // Older information never replaces newer (same rule as the webhook). The
    // answer then reports the STORED row, the one that stays in force (same
    // as the Google route's bound-row answer), not the older snapshot.
    if (
      existing?.store_event_at && row.store_event_at &&
      Date.parse(row.store_event_at) < Date.parse(existing.store_event_at)
    ) {
      // An unowned row (a store notification wrote it without an account) is
      // bound to this user, who proved the purchase above, as the Google route
      // does; only the owner changes, the newer stored fields stay.
      if (!existing.user_id) {
        let bound: "bound" | "owner_conflict";
        try {
          bound = await deps.bindOwner(
            transaction.originalTransactionId,
            userId,
          );
        } catch (_err) {
          console.error("apple-asn-v2/verify: owner bind failed");
          return jsonResponse({ error: "db_write_failed" }, 500);
        }
        if (bound === "owner_conflict") {
          return jsonResponse({ error: "owner_conflict" }, 403);
        }
      }
      return jsonResponse({
        ok: true,
        status: existing.status ?? row.status,
        tier: existing.tier ?? row.tier,
        period: existing.period ?? row.period,
        product_id: existing.product_id ?? row.product_id,
        expires_at: existing.expires_at ?? null,
        stale: true,
      }, 200);
    }

    let written: WriteResult;
    try {
      written = await deps.writeSubscription(row);
    } catch (err) {
      written = {
        kind: "error",
        message: err instanceof Error ? err.message : String(err),
      };
    }
    if (written.kind === "owner_conflict") {
      return jsonResponse({ error: "owner_conflict" }, 403);
    }
    // Anything but "written" is a failed write: an fk_owner_missing (YENİ-45:
    // the session user was deleted from auth before the write) must not be
    // answered 200 with a summary of a row that was never stored.
    if (written.kind !== "written") {
      console.error("apple-asn-v2/verify: subscription write failed");
      return jsonResponse({ error: "db_write_failed" }, 500);
    }
    return jsonResponse(summary, 200);
  };
}
