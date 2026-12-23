// LIFE-182: server-side verification of an Apple purchase (route `/verify`).
//
// The signed-in user sends the transactionId of a purchase or restore. The
// server asks the App Store Server API (injected), verifies the returned JWS
// with verify.ts, requires the purchase's appAccountToken to be THIS user, and
// writes the subscription through the same write path as the webhook
// (index.ts writeSubscription: first owner wins, older info never replaces
// newer). Ports are injected so tests run offline; nothing here logs a receipt,
// a JWS or a key.
//
// L2-181: a purchase WITHOUT an appAccountToken (bought signed out, or before
// the app sent the token) and the old one-time lifetime product can be bound
// once. A transactionId is a number and proves nothing, so this path also asks
// for the transaction as the App Store signed it on the buyer's device
// (`signedTransaction`) and for `bindUnlinked: true`, which the app sends only
// when the user asked for a restore. The first account stays the owner; a
// token that names a living account is never overruled. When every account the
// purchase names is proven to be gone, the same proof binds it the same way.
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
  redactUserId,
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
  /** The same check for the copy kept on the device, whose certificate may have run out. */
  verifyDeviceJws<T>(jws: string): Promise<T>;
  findExisting(originalTransactionId: string): Promise<ExistingAppleRow>;
  /**
   * True only when no account with this id exists any more; `witness` is an
   * account known to exist. Throws when that cannot be said.
   */
  accountGone(accountId: string, witness: string): Promise<boolean>;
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

// One transaction JWS with its three certificates is 5 to 7 KiB.
const MAX_BODY_BYTES = 16 * 1024;
const TRANSACTION_ID_RE = /^[0-9]{1,32}$/;
const UUID_RE =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const CATALOG = new Set<string>(Object.values(PRODUCT_IDS));

/** A one-time product has no subscription status, only its transaction. */
const isOneTime = (productId: string | undefined) =>
  productId === PRODUCT_IDS.proLifetime;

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
    let signedTransaction: string | null = null;
    let bindUnlinked = false;
    try {
      const body = JSON.parse(await readLimitedText(req, MAX_BODY_BYTES)) as {
        transactionId?: unknown;
        originalTransactionId?: unknown;
        signedTransaction?: unknown;
        bindUnlinked?: unknown;
      };
      const raw = body.transactionId ?? body.originalTransactionId;
      if (typeof raw !== "string" || !TRANSACTION_ID_RE.test(raw)) {
        return jsonResponse({ error: "invalid_transaction_id" }, 400);
      }
      transactionId = raw;
      if (body.signedTransaction !== undefined) {
        if (
          typeof body.signedTransaction !== "string" || !body.signedTransaction
        ) {
          return jsonResponse({ error: "invalid_signed_transaction" }, 400);
        }
        signedTransaction = body.signedTransaction;
      }
      bindUnlinked = body.bindUnlinked === true;
    } catch (err) {
      if (err instanceof BodyTooLargeError) return tooLargeResponse();
      return jsonResponse({ error: "invalid_json" }, 400);
    }

    // The buyer's own signed transaction: evidence for the unlinked path below,
    // and the way to know a one-time product before a store call. It never
    // decides the status; the store's current answer does.
    let shown: AppleJWSTransactionDecodedPayload | null = null;
    if (signedTransaction !== null) {
      try {
        shown = await deps.verifyDeviceJws<AppleJWSTransactionDecodedPayload>(
          signedTransaction,
        );
      } catch (_err) {
        return jsonResponse({ error: "invalid_signed_transaction" }, 400);
      }
      if (
        shown.transactionId !== transactionId &&
        shown.originalTransactionId !== transactionId
      ) {
        return jsonResponse({ error: "signed_transaction_mismatch" }, 400);
      }
      if (shown.bundleId !== deps.bundleId) {
        return jsonResponse({ error: "bundle_id_mismatch" }, 400);
      }
      if (!deps.allowedEnvironments.includes(shown.environment)) {
        return jsonResponse({ error: "environment_mismatch" }, 400);
      }
    }
    const oneTime = isOneTime(shown?.productId);

    let result: AppleStatusResult;
    try {
      // For a one-time product the store's current word is Get Transaction
      // Info: signed again on every call, with the revocation date after a
      // refund. "Active" (1) here only means "not a subscription state".
      result = oneTime && shown
        ? {
          environment: shown.environment,
          lastTransactions: [{
            status: 1,
            signedTransactionInfo: await deps.fetchTransactionInfo(
              transactionId,
              shown.environment,
            ),
          }],
        }
        : await deps.fetchStatus(transactionId);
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
      if (!match && !oneTime) {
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
    // A one-time product read as a subscription, or the reverse, has no
    // trustworthy status.
    if (
      oneTime !== isOneTime(transaction.productId) ||
      (oneTime && transaction.type !== "Non-Consumable")
    ) {
      return jsonResponse({ error: "product_mismatch" }, 400);
    }

    // Binding: the purchase must have been made for THIS account.
    const renewalTrusted = !!renewal &&
      renewal.environment === transaction.environment &&
      renewal.originalTransactionId === transaction.originalTransactionId;
    // The store's answer names the account first; the shown copy only when the
    // answer names none.
    const token = transaction.appAccountToken ??
      (renewalTrusted ? renewal?.appAccountToken : undefined) ??
      shown?.appAccountToken;
    const unlinked = token === undefined || token === null;
    // Only the buyer's signed transaction of this same purchase, sent for a
    // restore, is a proof; a family member's copy is not the purchase.
    const shownHere = bindUnlinked && !!shown &&
      shown.originalTransactionId === transaction.originalTransactionId &&
      shown.environment === transaction.environment;
    const purchaser = shown?.inAppOwnershipType === "PURCHASED" &&
      transaction.inAppOwnershipType === "PURCHASED";
    // Accounts the purchase names that are proven to be gone.
    const goneAccounts: string[] = [];
    if (unlinked) {
      // Nothing names an account.
      if (!shownHere || renewal?.appAccountToken) {
        return jsonResponse({ error: "account_token_missing" }, 403);
      }
      if (!purchaser) {
        return jsonResponse({ error: "not_the_purchaser" }, 403);
      }
    } else if (typeof token !== "string" || !UUID_RE.test(token)) {
      return jsonResponse({ error: "account_token_missing" }, 403);
    } else if (token.toLowerCase() !== userId) {
      // Another account. The proof comes first, so that nobody else learns from
      // the answer whether that account still exists.
      if (!shownHere) {
        return jsonResponse({ error: "account_token_mismatch" }, 403);
      }
      if (!purchaser) {
        return jsonResponse({ error: "not_the_purchaser" }, 403);
      }
      // Every account named anywhere in the purchase has to be gone.
      for (
        const name of [
          token,
          renewal?.appAccountToken,
          shown?.appAccountToken,
        ]
      ) {
        if (name === undefined || name === null) continue;
        const id = String(name).toLowerCase();
        if (id === userId || goneAccounts.includes(id)) continue;
        let gone = false;
        try {
          gone = UUID_RE.test(id) && await deps.accountGone(id, userId);
        } catch (_err) {
          console.error("apple-asn-v2/verify: account lookup failed");
          return jsonResponse({ error: "account_lookup_failed" }, 500);
        }
        if (!gone) {
          return jsonResponse({ error: "account_token_mismatch" }, 403);
        }
        goneAccounts.push(id);
      }
    }
    const byProof = unlinked || goneAccounts.length > 0;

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
    // The id of a deleted account is not kept.
    for (const id of goneAccounts) {
      row.raw_payload = redactUserId(row.raw_payload, id);
    }

    const summary = {
      ok: true,
      status: row.status,
      tier: row.tier,
      period: row.period,
      product_id: row.product_id,
      expires_at: row.expires_at ?? null,
      // The device may hold an older transaction than the stored one; this is
      // the id under which it finds the row.
      original_transaction_id: row.original_transaction_id,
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
        // Never bind a stored right to a purchase that Apple took back.
        if (transaction.revocationDate) return jsonResponse(summary, 200);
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
        original_transaction_id: row.original_transaction_id,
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
    // A notification may have stored a newer, unowned row between the read and
    // the write; the database then keeps its row and drops ours, owner
    // included. The bind is one conditional update, so its answer is the proof
    // of who owns the purchase. A purchase that Apple took back is not bound: the
    // kept row could still grant.
    if (byProof && !transaction.revocationDate) {
      try {
        const bound = await deps.bindOwner(
          transaction.originalTransactionId,
          userId,
        );
        if (bound === "owner_conflict") {
          return jsonResponse({ error: "owner_conflict" }, 403);
        }
      } catch (_err) {
        console.error("apple-asn-v2/verify: owner bind failed");
        return jsonResponse({ error: "db_write_failed" }, 500);
      }
    }
    return jsonResponse(summary, 200);
  };
}
