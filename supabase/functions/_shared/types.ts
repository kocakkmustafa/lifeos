// Shared TypeScript types for the LifeOS subscription webhook handlers.
//
// Both `apple-asn-v2` and `google-rtdn` Edge Functions write into the same
// `public.subscriptions` table — this file is the single source of truth for
// the row shape, status enum, and store identifiers.
//
// Schema reference (see `supabase/functions/README.md` for the migration):
//   public.subscriptions (
//     id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
//     user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
//     store TEXT NOT NULL CHECK (store IN ('apple','google')),
//     product_id TEXT NOT NULL,
//     tier TEXT NOT NULL CHECK (tier IN ('free','plus','pro')),
//     period TEXT NOT NULL CHECK (period IN ('monthly','yearly','lifetime')),
//     status TEXT NOT NULL,           -- see SubscriptionStatus union
//     original_transaction_id TEXT,   -- Apple's originalTransactionId / Google purchaseToken
//     latest_transaction_id TEXT,
//     environment TEXT,               -- 'Sandbox' | 'Production'
//     expires_at TIMESTAMPTZ,
//     grace_period_expires_at TIMESTAMPTZ,
//     auto_renew BOOLEAN NOT NULL DEFAULT true,
//     last_notification_type TEXT,
//     last_notification_subtype TEXT,
//     last_notification_at TIMESTAMPTZ,
//     raw_payload JSONB,              -- store the full decoded payload for audit
//     created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
//     updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
//     UNIQUE (store, original_transaction_id)
//   );

/** Store identifier — matches the CHECK constraint on `subscriptions.store`. */
export type Store = "apple" | "google";

/** Subscription tier — mirrors `SubscriptionTier` in the Flutter client. */
export type Tier = "free" | "plus" | "pro";

/** Billing period — mirrors `SubscriptionPeriod` in the Flutter client. */
export type Period = "monthly" | "yearly" | "lifetime";

/**
 * Canonical subscription lifecycle states.
 *
 * The state machine is intentionally narrow: every Apple `notificationType`
 * and Google `notificationType` integer maps onto one of these values via
 * the per-store handler.
 */
export type SubscriptionStatus =
  | "active" // paid, currently entitled
  | "in_grace_period" // failed billing retry, still entitled by store policy
  | "on_hold" // Google-only; account hold (entitlement revoked)
  | "paused" // Google-only; user-initiated pause
  | "cancelled" // user cancelled; still entitled until expires_at
  | "expired" // entitlement lapsed
  | "refunded" // store-issued refund — treat as expired immediately
  | "revoked"; // family-sharing revocation or admin revoke

/**
 * Row shape written into `public.subscriptions`. Optional fields are nullable
 * in the database; required fields must always be present on insert/upsert.
 */
export interface SubscriptionRow {
  user_id: string | null;
  store: Store;
  product_id: string;
  tier: Tier;
  period: Period;
  status: SubscriptionStatus;
  original_transaction_id: string;
  latest_transaction_id?: string | null;
  environment?: "Sandbox" | "Production" | null;
  expires_at?: string | null; // ISO 8601
  grace_period_expires_at?: string | null;
  auto_renew?: boolean;
  last_notification_type?: string | null;
  last_notification_subtype?: string | null;
  last_notification_at?: string | null;
  /// Event time reported by the STORE (Apple signedDate / Google
  /// eventTimeMillis) — NOT our receipt time. A retried notification reaches
  /// us later than the original it replays, so last_notification_at orders
  /// retries backwards. The trigger in
  /// 20260820100000_subscriptions_reject_stale_notifications uses this to
  /// discard a stale write.
  store_event_at?: string | null;
  raw_payload?: unknown;
}

// ─── LifeOS product catalogue ────────────────────────────────────────────────
// IDs are shared across App Store Connect and Google Play Console; they are
// also referenced from `lib/core/services/subscription_service.dart`.

export const PRODUCT_IDS = {
  premiumMonthly: "lifeos.premium.monthly",
  premiumYearly: "lifeos.premium.yearly",
  plusMonthly: "com.mustafakaankocak.lifeos.plus.monthly",
  plusYearly: "com.mustafakaankocak.lifeos.plus.yearly",
  proMonthly: "com.mustafakaankocak.lifeos.pro.monthly",
  proYearly: "com.mustafakaankocak.lifeos.pro.yearly",
  proLifetime: "com.mustafakaankocak.lifeos.pro.lifetime",
} as const;

/** Resolve the LifeOS tier from a store product identifier. */
export function tierFromProductId(productId: string): Tier {
  if (
    productId === PRODUCT_IDS.premiumMonthly ||
    productId === PRODUCT_IDS.premiumYearly ||
    productId === PRODUCT_IDS.proMonthly ||
    productId === PRODUCT_IDS.proYearly ||
    productId === PRODUCT_IDS.proLifetime
  ) {
    return "pro";
  }
  if (
    productId === PRODUCT_IDS.plusMonthly ||
    productId === PRODUCT_IDS.plusYearly
  ) {
    return "plus";
  }
  return "free";
}

/** Resolve the billing period from a store product identifier. */
export function periodFromProductId(productId: string): Period {
  if (productId.endsWith(".lifetime")) return "lifetime";
  if (productId.endsWith(".yearly")) return "yearly";
  return "monthly";
}

// ─── Apple ASN v2 — notification payload shapes ──────────────────────────────
// Reference: https://developer.apple.com/documentation/appstoreservernotifications/responsebodyv2

/** The decoded `signedPayload` JWS payload from an Apple ASN v2 webhook. */
export interface AppleResponseBodyV2DecodedPayload {
  notificationType: AppleNotificationType;
  subtype?: AppleNotificationSubtype;
  notificationUUID: string;
  data?: AppleNotificationData;
  version: string;
  signedDate: number;
  /** Present for `RENEWAL_EXTENSION` notifications. */
  summary?: unknown;
  /** Present for `EXTERNAL_PURCHASE_TOKEN` notifications. */
  externalPurchaseToken?: unknown;
}

export interface AppleNotificationData {
  appAppleId?: number;
  bundleId: string;
  bundleVersion?: string;
  environment: "Sandbox" | "Production";
  signedRenewalInfo?: string;
  signedTransactionInfo?: string;
  status?: number;
}

/** JWS payload of `signedTransactionInfo`. */
export interface AppleJWSTransactionDecodedPayload {
  transactionId: string;
  originalTransactionId: string;
  webOrderLineItemId?: string;
  bundleId: string;
  productId: string;
  subscriptionGroupIdentifier?: string;
  purchaseDate: number;
  originalPurchaseDate: number;
  expiresDate?: number;
  quantity: number;
  type:
    | "Auto-Renewable Subscription"
    | "Non-Consumable"
    | "Consumable"
    | "Non-Renewing Subscription";
  inAppOwnershipType: "PURCHASED" | "FAMILY_SHARED";
  signedDate: number;
  environment: "Sandbox" | "Production";
  revocationDate?: number;
  revocationReason?: number;
  isUpgraded?: boolean;
  offerType?: number;
  offerIdentifier?: string;
  storefront?: string;
  storefrontId?: string;
  transactionReason?: "PURCHASE" | "RENEWAL";
  /** App Account Token — the user-supplied UUID we set on the client. */
  appAccountToken?: string;
}

/** JWS payload of `signedRenewalInfo`. */
export interface AppleJWSRenewalInfoDecodedPayload {
  originalTransactionId: string;
  autoRenewProductId: string;
  productId: string;
  autoRenewStatus: 0 | 1; // 0 = off, 1 = on
  renewalDate?: number;
  expirationIntent?: 1 | 2 | 3 | 4 | 5;
  isInBillingRetryPeriod?: boolean;
  gracePeriodExpiresDate?: number;
  environment: "Sandbox" | "Production";
  signedDate: number;
  appAccountToken?: string;
}

export type AppleNotificationType =
  | "SUBSCRIBED"
  | "DID_RENEW"
  | "DID_CHANGE_RENEWAL_PREF"
  | "DID_CHANGE_RENEWAL_STATUS"
  | "DID_FAIL_TO_RENEW"
  | "EXPIRED"
  | "GRACE_PERIOD_EXPIRED"
  | "OFFER_REDEEMED"
  | "PRICE_INCREASE"
  | "REFUND"
  | "REFUND_DECLINED"
  | "REFUND_REVERSED"
  | "RENEWAL_EXTENDED"
  | "RENEWAL_EXTENSION"
  | "REVOKE"
  | "TEST"
  | "CONSUMPTION_REQUEST"
  | "EXTERNAL_PURCHASE_TOKEN";

export type AppleNotificationSubtype =
  | "INITIAL_BUY"
  | "RESUBSCRIBE"
  | "DOWNGRADE"
  | "UPGRADE"
  | "AUTO_RENEW_ENABLED"
  | "AUTO_RENEW_DISABLED"
  | "VOLUNTARY"
  | "BILLING_RETRY"
  | "PRICE_INCREASE"
  | "GRACE_PERIOD"
  | "BILLING_RECOVERY"
  | "PENDING"
  | "ACCEPTED"
  | "PRODUCT"
  | "SUMMARY"
  | "FAILURE"
  | "UNREPORTED";

// ─── Google RTDN — notification payload shapes ───────────────────────────────
// Reference: https://developer.android.com/google/play/billing/rtdn-reference

/** The (base64-decoded) `message.data` payload from a Pub/Sub push. */
export interface GoogleDeveloperNotification {
  version: string;
  packageName: string;
  eventTimeMillis: string;
  subscriptionNotification?: GoogleSubscriptionNotification;
  oneTimeProductNotification?: GoogleOneTimeProductNotification;
  voidedPurchaseNotification?: GoogleVoidedPurchaseNotification;
  testNotification?: { version: string };
}

export interface GoogleSubscriptionNotification {
  version: string;
  notificationType: GoogleSubscriptionNotificationType;
  purchaseToken: string;
  subscriptionId: string;
}

export interface GoogleOneTimeProductNotification {
  version: string;
  notificationType: number;
  purchaseToken: string;
  sku: string;
}

export interface GoogleVoidedPurchaseNotification {
  purchaseToken: string;
  orderId: string;
  productType: number;
  refundType: number;
}

/**
 * Subscription notification types per Google RTDN reference. We name the
 * union elements after their numeric codes so the switch statement reads
 * close to the official documentation.
 */
export type GoogleSubscriptionNotificationType =
  | 1 // SUBSCRIPTION_RECOVERED
  | 2 // SUBSCRIPTION_RENEWED
  | 3 // SUBSCRIPTION_CANCELED
  | 4 // SUBSCRIPTION_PURCHASED
  | 5 // SUBSCRIPTION_ON_HOLD
  | 6 // SUBSCRIPTION_IN_GRACE_PERIOD
  | 7 // SUBSCRIPTION_RESTARTED
  | 8 // SUBSCRIPTION_PRICE_CHANGE_CONFIRMED
  | 9 // SUBSCRIPTION_DEFERRED
  | 10 // SUBSCRIPTION_PAUSED
  | 11 // SUBSCRIPTION_PAUSE_SCHEDULE_CHANGED
  | 12 // SUBSCRIPTION_REVOKED
  | 13 // SUBSCRIPTION_EXPIRED
  | 20; // SUBSCRIPTION_PENDING_PURCHASE_CANCELED

/**
 * Subset of the SubscriptionPurchaseV2 response from Google Play Developer
 * API v3 that we actually consume. The API returns much more, but a narrow
 * interface keeps the type contract tight.
 *
 * Reference: https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.subscriptionsv2/get
 */
export interface GooglePlaySubscriptionPurchaseV2 {
  kind?: string;
  regionCode?: string;
  lineItems?: Array<{
    productId: string;
    expiryTime?: string; // RFC 3339
    latestSuccessfulOrderId?: string; // Current V2 line-item order identifier.
    autoRenewingPlan?: {
      autoRenewEnabled?: boolean;
    };
    prepaidPlan?: {
      allowExtendAfterTime?: string;
    };
    offerDetails?: {
      basePlanId?: string;
      offerId?: string;
    };
  }>;
  startTime?: string;
  subscriptionState?: GoogleSubscriptionState;
  latestOrderId?: string;
  linkedPurchaseToken?: string;
  pausedStateContext?: {
    autoResumeTime?: string;
  };
  canceledStateContext?: {
    userInitiatedCancellation?: unknown;
    systemInitiatedCancellation?: unknown;
    developerInitiatedCancellation?: unknown;
    replacementCancellation?: unknown;
  };
  testPurchase?: unknown;
  acknowledgementState?:
    | "ACKNOWLEDGEMENT_STATE_UNSPECIFIED"
    | "ACKNOWLEDGEMENT_STATE_PENDING"
    | "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED";
  externalAccountIdentifiers?: {
    externalAccountId?: string;
    obfuscatedExternalAccountId?: string;
    obfuscatedExternalProfileId?: string;
  };
  subscribeWithGoogleInfo?: {
    profileId?: string;
    profileName?: string;
    emailAddress?: string;
  };
}

/**
 * Subset of purchases.products.get, the answer for a one-time product (the old
 * lifetime purchase).
 *
 * Reference: https://developers.google.com/android-publisher/api-ref/rest/v3/purchases.products
 */
export interface GooglePlayProductPurchase {
  productId?: string;
  orderId?: string;
  /** 0 purchased, 1 canceled (also after a refund), 2 pending. */
  purchaseState?: number;
  /** 0 not yet acknowledged, 1 acknowledged. */
  acknowledgementState?: number;
  /** Absent for a normal purchase; 0 is a licence tester's. */
  purchaseType?: number;
  obfuscatedExternalAccountId?: string;
}

export type GoogleSubscriptionState =
  | "SUBSCRIPTION_STATE_UNSPECIFIED"
  | "SUBSCRIPTION_STATE_PENDING"
  | "SUBSCRIPTION_STATE_ACTIVE"
  | "SUBSCRIPTION_STATE_PAUSED"
  | "SUBSCRIPTION_STATE_IN_GRACE_PERIOD"
  | "SUBSCRIPTION_STATE_ON_HOLD"
  | "SUBSCRIPTION_STATE_CANCELED"
  | "SUBSCRIPTION_STATE_EXPIRED";

/** Decoded service account key — minimal shape we need for JWT signing. */
export interface GoogleServiceAccountKey {
  type: "service_account";
  project_id: string;
  private_key_id: string;
  private_key: string;
  client_email: string;
  client_id?: string;
  auth_uri?: string;
  token_uri: string;
}
