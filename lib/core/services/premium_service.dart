import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';

/// Manages premium feature gating and subscription state.
///
/// Source of truth for entitlements is the platform store receipt, which is
/// re-validated by the `subscriptions` Supabase Edge Function. Locally we
/// cache the tier and expiration in the Hive `app_meta` box for offline
/// access — this state is rebuilt on every successful purchase or restore.
class PremiumService {
  static const _unchangedTier = Object();

  /// An account holds a handful of purchases at most.
  static const _maxRows = 50;

  /// A stalled read must not hold a restore; it changes nothing when it ends.
  static const _readTimeout = Duration(seconds: 15);

  const PremiumService({SupabaseClient? client}) : _clientOverride = client;

  final SupabaseClient? _clientOverride;

  /// Master flag: when false, premium gating is disabled and all features are
  /// unlocked for all users. v1.0 launched with this disabled to gather usage
  /// data; flipped to true with v1.5.0 paid-launch — Plus/Pro SKUs are live
  /// on App Store Connect and Google Play Console (live prices are
  /// store-managed, not hardcoded here).
  static const bool kPremiumGatingEnabled = true;

  /// Development override: set to true locally to act as a premium user during
  /// testing. MUST be false in any commit that ships to production.
  static const bool kDevMode = false;

  /// Check if the user has any paid tier (Plus or Pro).
  bool get isPremium {
    if (!kPremiumGatingEnabled) return true;
    if (kDevMode) return true;
    if (isExpired) return false;
    return HiveService.readEntitlement()?['isPremium'] as bool? ?? false;
  }

  /// Resolve the user's current subscription tier — drives paywall UI,
  /// feature gates, and analytics segmentation.
  PremiumTier get currentTier {
    if (!kPremiumGatingEnabled) return PremiumTier.pro;
    if (kDevMode) return PremiumTier.pro;
    if (!isPremium) return PremiumTier.free;
    if (isExpired) return PremiumTier.expired;
    final tierName =
        HiveService.readEntitlement()?['subscriptionTier'] as String?;
    switch (tierName) {
      case 'pro':
        return PremiumTier.pro;
      case 'plus':
        return PremiumTier.plus;
      default:
        return PremiumTier.plus;
    }
  }

  /// Check if a specific feature is available for the current tier.
  bool hasAccess(PremiumFeature feature) {
    if (!kPremiumGatingEnabled) return true;
    if (kDevMode) return true;
    final tier = currentTier;
    if (tier == PremiumTier.expired || tier == PremiumTier.free) {
      return _freeFeatures.contains(feature);
    }
    if (tier == PremiumTier.plus) {
      return _freeFeatures.contains(feature) || _plusFeatures.contains(feature);
    }
    return true;
  }

  /// Reconcile the local entitlement cache with the server-side
  /// `subscriptions` table (the authoritative source written by the
  /// apple-asn-v2 / google-rtdn webhooks).
  ///
  /// ADDITIVE + fail-safe by design:
  ///   * The local Hive cache remains the source of truth for [isPremium] /
  ///     [currentTier]. This method only *updates* that cache from the server
  ///     when the backend is reachable AND returns a definitive row.
  ///   * If the user is signed out, the table doesn't exist yet, the network
  ///     is down, or any error occurs → graceful no-op (we never downgrade a
  ///     user on an inconclusive read). This prevents a not-yet-deployed
  ///     backend from silently revoking everyone's premium.
  ///   * Only a server row in a terminal *inactive* state (expired / revoked /
  ///     refunded) triggers a local deactivation; an active/grace row
  ///     (re)activates locally. Anything else is left untouched.
  ///
  /// Safe to call opportunistically (e.g. on app resume / after auth changes).
  Future<void> reconcileFromServer() async {
    await _reconcileFromServer();
  }

  /// L2-181: the same read, right after a sign-in. True when the server
  /// answered for the account signed in now (with a right, an ended right or
  /// no row at all) and the answer was applied to that account; false when it
  /// could not be asked, did not answer, or the account changed meanwhile.
  Future<bool> readAfterSignIn() async {
    var answered = false;
    await _reconcileFromServer(onAnswered: () => answered = true);
    return answered;
  }

  /// A native restore is not app-account ownership evidence. Only a matching
  /// store transaction in the current user's server-verified rows can restore
  /// an entitlement into that account. An inconclusive read stays a no-op.
  /// [receiptTransactionId] is a Google purchase token, never an Apple app
  /// receipt containing more than one transaction.
  Future<bool> reconcilePurchaseFromServer({
    required String productId,
    required String transactionId,
    String? receiptTransactionId,
    required bool Function() isCurrent,
  }) {
    final transactionIds = {
      if (transactionId.isNotEmpty) transactionId,
      if (receiptTransactionId?.isNotEmpty == true) receiptTransactionId!,
    };
    if (SubscriptionService.tierFromProductId(productId) == null ||
        transactionIds.isEmpty ||
        !isCurrent()) {
      return Future<bool>.value(false);
    }
    return _reconcileFromServer(
      expectedProductId: productId,
      expectedTransactionIds: transactionIds,
      callerIsCurrent: isCurrent,
    );
  }

  Future<bool> _reconcileFromServer({
    String? expectedProductId,
    Set<String>? expectedTransactionIds,
    Set<String?> endedTransactionIds = const {},
    bool Function()? callerIsCurrent,
    void Function()? onAnswered,
  }) async {
    final client = _clientOverride ?? SupabaseService.clientOrNull;
    final session = client?.auth.currentSession;
    final userId = session?.user.id;
    if (client == null ||
        session == null ||
        userId == null ||
        userId != ScopeService.currentUserId() ||
        callerIsCurrent?.call() == false) {
      return false;
    }
    // The existing lifetime clock also changes for A -> B -> A and local wipes.
    // Do not hold a backup lease across HTTP: a wipe must not wait for network.
    final revision = BackupLifecycle.revision;
    if (BackupLifecycle.isWiping) return false;

    // Set once the server's rows reached this account and stays set only when
    // applying them did not fail.
    var answered = false;
    try {
      const columns =
          'tier, status, expires_at, grace_period_expires_at, '
          'product_id, latest_transaction_id, original_transaction_id';
      var query = client
          .from('subscriptions')
          .select(columns)
          .eq('user_id', userId);
      if (expectedProductId != null) {
        query = query.eq('product_id', expectedProductId);
      }
      final List<Map<String, dynamic>> rows;
      if (expectedTransactionIds == null) {
        rows = await query
            // DESC otherwise sorts NULLs FIRST, allowing a replayed old row
            // with no delivery date to outrank the current entitlement.
            .order('last_notification_at', ascending: false, nullsFirst: false)
            .limit(_maxRows)
            .timeout(_readTimeout);
      } else {
        // Filter exact IDs before limiting, including historical lineages.
        // inFilter treats SDK IDs as escaped values. Never put an app receipt
        // or a purchase token into raw PostgREST operator syntax.
        Future<List<Map<String, dynamic>>> matching(String field) async =>
            await client
                .from('subscriptions')
                .select('$columns, last_notification_at')
                .eq('user_id', userId)
                .eq('product_id', expectedProductId!)
                .inFilter(field, expectedTransactionIds.toList())
                .order(
                  'last_notification_at',
                  ascending: false,
                  nullsFirst: false,
                )
                .limit(1);
        final matches = await Future.wait([
          matching('latest_transaction_id'),
          matching('original_transaction_id'),
        ]).timeout(_readTimeout);
        rows = [for (final match in matches) ...match];
        rows.sort((a, b) {
          final left = DateTime.tryParse(
            a['last_notification_at'] as String? ?? '',
          );
          final right = DateTime.tryParse(
            b['last_notification_at'] as String? ?? '',
          );
          if (left == null) return right == null ? 0 : 1;
          if (right == null) return -1;
          return right.compareTo(left);
        });
      }

      if (BackupLifecycle.isWiping ||
          BackupLifecycle.revision != revision ||
          ScopeService.currentUserId() != userId ||
          !identical(client.auth.currentSession, session) ||
          callerIsCurrent?.call() == false) {
        return false;
      }
      answered = true;

      // An older record of a purchase that just ended cannot give it back.
      if (endedTransactionIds.isNotEmpty) {
        rows.removeWhere(
          (row) =>
              endedTransactionIds.contains(row['latest_transaction_id']) ||
              endedTransactionIds.contains(row['original_transaction_id']),
        );
      }
      if (rows.isEmpty) return false; // no server record → trust local cache

      final row = expectedTransactionIds == null
          ? bestServerRow(rows)
          : rows.where((candidate) {
              return candidate['product_id'] == expectedProductId &&
                  candidate['tier'] ==
                      SubscriptionService.tierFromProductId(
                        expectedProductId!,
                      )?.name &&
                  (expectedTransactionIds.contains(
                        candidate['latest_transaction_id'],
                      ) ||
                      expectedTransactionIds.contains(
                        candidate['original_transaction_id'],
                      ));
            }).firstOrNull;
      if (row == null) return false;
      final status = row['status'] as String?;
      final tier = row['tier'] as String?;
      final rowProductId = row['product_id'] as String?;
      final latestTransactionId = row['latest_transaction_id'] as String?;
      final originalTransactionId = row['original_transaction_id'] as String?;
      if (status == null) return false;
      final effectiveExpiry = _effectiveExpiry(row);
      final decision = decideFromServerRow(
        status: status,
        tier: tier,
        expiresAt: effectiveExpiry,
      );

      if (decision == ServerEntitlementDecision.activate) {
        // Reactivate / refresh the local cache from the authoritative row.
        final expires = effectiveExpiry;
        // v2 P2 (adversarial tur 2026-07-29): fallback 31 gün sabitti;
        // `expires_at` boş dönen bir satırda YILLIK abone 31 gün sonra
        // offline "süresi dolmuş" olurdu. Süre artık ürün kimliğinden.
        final productId =
            rowProductId ??
            (HiveService.readEntitlement()?['subscriptionProductId']
                as String?);
        final until = expires ?? SubscriptionService.fallbackExpiry(productId);
        // Restoring one purchase must not shorten or narrow a better right that
        // the server confirmed for another one (an old monthly plan beside a
        // lifetime purchase). The full read above settles the rest.
        if (expectedTransactionIds != null &&
            _holdsBetterRight(
              tier: tier,
              until: until,
              transactionIds: {latestTransactionId, originalTransactionId},
            )) {
          return true;
        }
        await activatePremium(
          transactionId:
              latestTransactionId ??
              originalTransactionId ??
              (HiveService.readEntitlement()?['premiumTransactionId']
                  as String?) ??
              '',
          expiresAt: until,
          // The authoritative path: this row was written by the apple-asn-v2 /
          // google-rtdn webhook after the store verified the receipt.
          verified: true,
          subscriptionTier: tier,
          subscriptionProductId: productId,
        );
        return BackupLifecycle.revision == revision &&
            callerIsCurrent?.call() != false &&
            isPremium &&
            isEntitlementVerified;
      } else if (decision == ServerEntitlementDecision.deactivate) {
        if (expectedTransactionIds != null) {
          // An explicit restore can return an older ended lineage. It may
          // revoke only the product and transaction currently cached locally.
          final cached = HiveService.readEntitlement();
          final cachedTransactionId =
              cached?['premiumTransactionId'] as String?;
          if (cached?['subscriptionProductId'] != rowProductId ||
              cachedTransactionId == null ||
              cachedTransactionId.isEmpty ||
              (cachedTransactionId != latestTransactionId &&
                  cachedTransactionId != originalTransactionId)) {
            return false;
          }
        }
        // Server says the entitlement ended → honor it locally.
        await deactivatePremium();
        // Another purchase of this account may still give a right; one restored
        // just before stepped back behind the right that ended now.
        if (expectedTransactionIds != null) {
          await _reconcileFromServer(
            endedTransactionIds: {?latestTransactionId, ?originalTransactionId},
            callerIsCurrent: callerIsCurrent,
          );
        }
      }
      // ServerEntitlementDecision.leave → local cache untouched.
    } catch (_) {
      // Network error, missing table, RLS, etc. → fail-safe no-op.
      // We deliberately do NOT downgrade the user on an inconclusive read.
      answered = false;
    } finally {
      if (answered &&
          ScopeService.currentUserId() == userId &&
          BackupLifecycle.revision == revision &&
          !BackupLifecycle.isWiping) {
        onAnswered?.call();
      }
    }
    return false;
  }

  static DateTime? _effectiveExpiry(Map<String, dynamic> row) {
    DateTime? date(String key) => DateTime.tryParse(row[key] as String? ?? '');
    final expires = date('expires_at');
    final grace = date('grace_period_expires_at');
    return row['status'] == 'in_grace_period' &&
            grace != null &&
            (expires == null || grace.isAfter(expires))
        ? grace
        : expires;
  }

  static int _tierRank(String? tier) => switch (tier) {
    'pro' => 2,
    'plus' => 1,
    _ => 0,
  };

  /// The row that decides for the account. [rows] are newest first.
  ///
  /// Someone can hold more than one purchase: a lifetime purchase and an old
  /// subscription that ran out later. The newest row alone would then take the
  /// lifetime right away. So a row that grants a right today wins, the higher
  /// tier first, then the one that lasts longer; when none does, the newest row
  /// decides as before.
  @visibleForTesting
  static Map<String, dynamic> bestServerRow(List<Map<String, dynamic>> rows) {
    final now = DateTime.now();
    Map<String, dynamic>? best;
    var bestRank = 0;
    DateTime? bestUntil;
    for (final row in rows) {
      final status = row['status'] as String?;
      if (status == null) continue;
      final tier = row['tier'] as String?;
      final expires = _effectiveExpiry(row);
      if (decideFromServerRow(status: status, tier: tier, expiresAt: expires) !=
          ServerEntitlementDecision.activate) {
        continue;
      }
      // Only a lifetime purchase has no end. A plan without one is unclear and
      // must not outrank a newer row.
      if (expires == null &&
          !identical(row, rows.first) &&
          SubscriptionService.periodFromProductId(
                row['product_id'] as String? ?? '',
              ) !=
              SubscriptionPeriod.lifetime) {
        continue;
      }
      final until =
          expires ??
          SubscriptionService.fallbackExpiry(row['product_id'] as String?);
      if (!until.isAfter(now)) continue;
      final rank = _tierRank(tier);
      if (best == null ||
          rank > bestRank ||
          (rank == bestRank && until.isAfter(bestUntil!))) {
        best = row;
        bestRank = rank;
        bestUntil = until;
      }
    }
    return best ?? rows.first;
  }

  bool _holdsBetterRight({
    required String? tier,
    required DateTime until,
    required Set<String?> transactionIds,
  }) {
    if (!isEntitlementVerified) return false;
    final cached = HiveService.readEntitlement()!;
    if (transactionIds.contains(cached['premiumTransactionId'])) return false;
    final rank = _tierRank(cached['subscriptionTier'] as String?);
    if (rank != _tierRank(tier)) return rank > _tierRank(tier);
    final expires = DateTime.tryParse(
      cached['premiumExpiresAt'] as String? ?? '',
    );
    return expires != null && expires.isAfter(until);
  }

  /// Whether the active entitlement has been confirmed by a server-verified
  /// event, as opposed to granted optimistically from the platform SDK's word.
  ///
  /// The roadmap's invariant for LIFEOS-P0-05 is that an entitlement changes
  /// only on a server-verified event. The optimistic grant is kept anyway —
  /// telling someone who has just paid that they are not premium, while a
  /// webhook crosses the network, is worse than the risk it avoids — so what
  /// matters is that the two are DISTINGUISHABLE rather than silently equal.
  bool get isEntitlementVerified {
    if (!isPremium) return false;
    return HiveService.readEntitlement()?['premiumVerified'] as bool? ?? false;
  }

  /// How long an entitlement may stay unconfirmed before the app offers to
  /// repair it.
  ///
  /// A store webhook normally lands in seconds, so anything past a day is not
  /// "in flight" — it is a purchase the server never attributed to this
  /// account. The window is generous rather than tight because the cost of
  /// being early is a scary message shown to someone who just paid and is
  /// perfectly fine, while the cost of being late is only that a
  /// self-repairing prompt appears a few hours later.
  static const Duration entitlementRepairGrace = Duration(hours: 24);

  /// When the current entitlement first became an unconfirmed grant, or null
  /// if it was confirmed (or there is no entitlement).
  DateTime? get unverifiedSince {
    if (!isPremium) return null;
    final raw = HiveService.readEntitlement()?['premiumUnverifiedSince'];
    return raw is String ? DateTime.tryParse(raw) : null;
  }

  /// Whether the app should offer to repair this entitlement.
  ///
  /// This is the production consumer of [isEntitlementVerified], which had
  /// none until the independent P0-05 review measured that verified and
  /// unverified entitlements granted byte-identical access. A field that
  /// asserts an invariant nothing enforces is worse than no field: it reads as
  /// enforced.
  ///
  /// DECISION 2026-08-20 — this drives a PROMPT, never a revocation.
  /// Revocation was measured and rejected: every gate in this app is
  /// client-side ([kPremiumGatingEnabled] is a const bool), so anyone able to
  /// patch a grant can patch the gate, and revoking buys almost nothing
  /// against a real attacker while reliably taking access from people who
  /// paid. The population this actually finds is the one
  /// `v_unattributed_purchases` counts server-side: buyers whose purchase
  /// carried no store account token, whose entitlement therefore cannot reach
  /// them, and who lose everything on reinstall without ever being told.
  bool get needsEntitlementRepair {
    if (!isPremium) return false;
    if (isEntitlementVerified) return false;
    final since = unverifiedSince;
    if (since == null) return false;
    return DateTime.now().difference(since) > entitlementRepairGrace;
  }

  /// Test seam for the grace window. Production has no way to move this clock:
  /// it is written only by [activatePremium].
  @visibleForTesting
  Future<void> debugSetUnverifiedSince(DateTime when) async {
    await HiveService.writeEntitlement({
      ...?HiveService.readEntitlement(),
      'premiumUnverifiedSince': when.toIso8601String(),
    });
  }

  /// Activate premium.
  ///
  /// [verified] is REQUIRED rather than defaulted on purpose. A default would
  /// be answered by whichever value looked harmless at each call site, and the
  /// one that matters — "did anything actually confirm this receipt?" — is
  /// exactly the question a default hides. Making it required puts that
  /// decision in front of whoever adds the next caller.
  Future<void> activatePremium({
    required String transactionId,
    required DateTime expiresAt,
    required bool verified,
    Object? subscriptionTier = _unchangedTier,
    String? subscriptionProductId,
  }) async {
    final meta = HiveService.readEntitlement() ?? {};

    // Replay guard for the CLIENT path only.
    //
    // That distinction is load-bearing and the first version got it wrong. The
    // client computes its expiry as DateTime.now() + duration, so a re-emitted
    // purchase event for the same transaction really would walk the expiry
    // forward every time the stream fired. A SERVER expiry is not computed by
    // us — it is reported — and a redelivered webhook reports the SAME value,
    // so applying it is idempotent by construction.
    //
    // Applying the guard to verified grants too meant reconcileFromServer,
    // which passes the transaction id already in app_meta, saw sameTransaction
    // on EVERY reconcile and discarded the authoritative expires_at the
    // webhook had just written. A subscriber whose renewal the server
    // confirmed stayed locked out — worse than before the guard existed.
    final sameTransaction =
        meta['premiumTransactionId'] == transactionId &&
        transactionId.isNotEmpty;
    final isClientReplay = sameTransaction && !verified;
    final wasVerified = meta['premiumVerified'] as bool? ?? false;

    await HiveService.writeEntitlement({
      ...meta,
      // Omitted means preserve; an explicit nullable server tier replaces it.
      if (!identical(subscriptionTier, _unchangedTier))
        'subscriptionTier': subscriptionTier as String?,
      'subscriptionProductId': ?subscriptionProductId,
      'isPremium': true,
      'premiumTransactionId': transactionId,
      // A client replay keeps the original expiry; anything the server tells
      // us, and any genuinely new transaction, moves it.
      'premiumExpiresAt': isClientReplay
          ? (meta['premiumExpiresAt'] as String? ?? expiresAt.toIso8601String())
          : expiresAt.toIso8601String(),
      // Verification only ever ratchets UP for a given entitlement. A device
      // re-emitting a restored purchase after the webhook already confirmed it
      // must not un-verify what the server established, or the state
      // oscillates with whichever event happened to arrive last.
      'premiumVerified': verified || (sameTransaction && wasVerified),
      // The repair clock. Set on the FIRST unconfirmed grant and left alone
      // afterwards, so a purchase stream that re-emits does not keep pushing
      // the deadline out and silence the prompt forever. Cleared the moment
      // anything confirms the entitlement, including a ratcheted-up replay —
      // otherwise a user whose subscription the server has since confirmed
      // keeps being nagged.
      'premiumUnverifiedSince': (verified || (sameTransaction && wasVerified))
          ? null
          : (meta['premiumUnverifiedSince'] as String? ??
                DateTime.now().toIso8601String()),
    });
  }

  /// Deactivate premium (expired or cancelled).
  Future<void> deactivatePremium() async {
    final meta = HiveService.readEntitlement() ?? {};
    await HiveService.writeEntitlement({
      ...meta,
      'isPremium': false,
      'subscriptionTier': null,
      'subscriptionProductId': null,
      // Cleared with the entitlement: a stale verified flag left on a free
      // account would let the next optimistic grant inherit trust it never
      // earned, and a stale repair clock would hand the next grant an
      // already-expired grace window and prompt on the spot.
      'premiumVerified': false,
      'premiumUnverifiedSince': null,
    });
  }

  /// What a server `subscriptions` row means for the local entitlement.
  ///
  /// Extracted from [reconcileFromServer] so the rule is reachable from a
  /// test. The method itself needs a live Supabase client, so its decision
  /// table could not be exercised by anything — which is how 'cancelled' sat
  /// in the terminal set unnoticed.
  ///
  /// R2 review 2026-08-21: 'cancelled' USED to be terminal. Google maps
  /// SUBSCRIPTION_CANCELED to it and the webhook's own comment says "user
  /// cancelled; entitled until expiry", so switching off auto-renew with three
  /// weeks paid for was revoking those three weeks on the next app resume. A
  /// cancellation stops the RENEWAL, not the current period.
  static ServerEntitlementDecision decideFromServerRow({
    required String status,
    required String? tier,
    required DateTime? expiresAt,
  }) {
    const activeStates = {'active', 'in_grace_period'};
    // Terminal regardless of the date on the row: a refund with time left on
    // the clock is still a refund.
    //
    // R2 round-2: 'on_hold' and 'paused' used to sit in the ACTIVE set, and
    // Play's contract is the opposite of what the names suggest. Account hold
    // means the payment FAILED after the grace period ended; a paused
    // subscription confers no access for the duration of the pause. Both
    // resolve back to 'active' with their own notification, so treating them
    // as ended costs a returning user nothing and stops giving away access
    // nobody is paying for.
    const terminalStates = {
      'expired',
      'revoked',
      'refunded',
      'on_hold',
      'paused',
    };

    if (terminalStates.contains(status)) {
      return ServerEntitlementDecision.deactivate;
    }
    if (status == 'cancelled') {
      // No expiry on the row is inconclusive, and the fail-safe rule the rest
      // of reconcileFromServer follows is that an inconclusive read never
      // costs anyone access.
      if (expiresAt == null) return ServerEntitlementDecision.leave;
      return DateTime.now().isAfter(expiresAt)
          ? ServerEntitlementDecision.deactivate
          : ServerEntitlementDecision.activate;
    }
    if (activeStates.contains(status) && tier != null && tier != 'free') {
      return ServerEntitlementDecision.activate;
    }
    return ServerEntitlementDecision.leave;
  }

  /// Legacy key that marks the one-time move of a pre-scoping entitlement.
  static const String _adoptionFlag = 'entitlementScopeAdopted';

  /// Which scope adopted the legacy record. A 'guest' value is PROVISIONAL —
  /// see [adoptLegacyEntitlementForCurrentScope].
  static const String _adoptedByKey = 'entitlementAdoptedBy';

  /// Whether THIS process run performed the guest adoption. Deliberately not
  /// persisted: it is what limits the provisional claim to the session whose
  /// auth race caused it.
  static bool _adoptedGuestThisSession = false;

  /// Test seam for "the app restarted".
  @visibleForTesting
  static void debugEndAdoptionSessionForTesting() {
    _adoptedGuestThisSession = false;
  }

  /// Keys the entitlement used to occupy at the TOP level of `app_meta`.
  static const List<String> _legacyKeys = [
    'isPremium',
    'subscriptionTier',
    'subscriptionProductId',
    'premiumTransactionId',
    'premiumExpiresAt',
    'premiumVerified',
    'premiumUnverifiedSince',
  ];

  /// Moves a pre-scoping entitlement into the account scope that is active
  /// right now, exactly once per install.
  ///
  /// Existing installs hold their entitlement in the flat `app_meta` map, so
  /// scoped reads would find nothing and every current subscriber would be
  /// logged out of what they paid for — a worse outcome than the leak being
  /// fixed. The alternative, reading the legacy keys as a FALLBACK whenever a
  /// scope has no record, is not a migration at all: it is the device-wide
  /// entitlement with extra steps, since every scope would fall back to the
  /// same map.
  ///
  /// So it is a move, and it happens once. The scope active at that moment is
  /// the best available owner and is not a guess in the common case: app.dart
  /// sets the scope from the restored session before the widget tree builds,
  /// so an upgrading subscriber adopts their own entitlement. If nobody is
  /// signed in the record lands on the guest scope, which is the honest owner
  /// — a purchase made while signed out really is device-local and
  /// unattributed (it is the same population `v_unattributed_purchases`
  /// counts server-side). Signing in later goes through reconcileFromServer,
  /// which grants from the authoritative row.
  ///
  /// Idempotent, and safe to call on every auth change.
  static Future<void> adoptLegacyEntitlementForCurrentScope() async {
    // Storage may not be open yet, and the first version of this shipped
    // called from LifeOSApp.initState — where it never is, because BootScreen
    // owns HiveService.init() and is built afterwards. The write below threw
    // into unawaited's error zone and every existing subscriber lost the
    // premium they had paid for, silently. The call site is fixed; this guard
    // is what makes the next miswiring survivable.
    //
    // Crucially it does NOT mark adoption done. Marking it here would turn a
    // mistimed call into permanent loss — the correctly-timed call would find
    // the flag set and skip the work.
    if (!HiveService.isInitialized) return;

    // A null app_meta means the box has never been written, not that there is
    // nothing to do: returning early here would skip the flag write below, and
    // a one-shot guard that can be skipped is not one. A later write of the
    // legacy keys — a restore from an old backup, a resurrected code path —
    // would then be adopted by whichever account happened to be signed in.
    // Found by the test that pins the flag independently of key removal.
    final meta = HiveService.readAppMeta() ?? <String, dynamic>{};
    final scope = ScopeService.currentScope();
    final adoptedBy = meta[_adoptedByKey] as String?;

    // Guest adoption is PROVISIONAL. Supabase initialisation is unawaited in
    // main(), so the scope can still be 'guest' when adoption runs even for a
    // signed-in subscriber; treating that as final would strand a paying user
    // on a scope they never use again, with the one-shot flag blocking any
    // recovery. The first real account to appear therefore claims a
    // guest-held record. Once a real account holds it, it is final.
    // A guest adoption is provisional only within the SESSION that made it.
    //
    // The race it exists for is milliseconds wide: SupabaseService.initialize()
    // is unawaited in main(), so a session can restore just after BootScreen
    // runs adoption — same app run. A claim on a LATER launch is not that
    // race, it is a different person picking up the phone, and allowing it
    // narrowed the original device-wide leak to one shot instead of closing
    // it: on a shared device the first account to sign in walked off with the
    // payer's tier. Someone genuinely stranded on guest still has Restore
    // Purchases, which attributes through the store rather than through a
    // guess.
    // ...and only when the account arrived by RESTORING a session that
    // already existed. Limiting it to the session was not enough — the
    // reviewer's own attack showed a stranger signing in during that same run
    // still walked off with the tier, because "same run" is not "same person".
    // AuthChangeEvent.initialSession is the library's own name for the race
    // this exists for.
    //
    // A payer who really was signed out and signs in by hand is blocked too.
    // That is deliberate: we cannot tell them from the stranger, and they have
    // Restore Purchases, which attributes through the store instead of through
    // a guess we would be making on their behalf.
    final isProvisional =
        adoptedBy == ScopeService.guestScope &&
        _adoptedGuestThisSession &&
        ScopeService.isRestoredSession;
    final canClaim = isProvisional && scope != ScopeService.guestScope;
    if (meta[_adoptionFlag] == true && !canClaim) return;

    if (canClaim) {
      // Move the provisional record rather than re-reading the legacy keys,
      // which adoption already removed.
      final guestRecord = HiveService.readEntitlementForScope(
        ScopeService.guestScope,
      );
      // Never overwrite an entitlement this account already holds. The claim
      // is a whole-map replace, so without this a current subscriber could be
      // replaced by a stale guest record — flagged as latent by review, and a
      // two-line guard is cheaper than the argument about reachability.
      final alreadyEntitled = const PremiumService().isPremium;
      if (!alreadyEntitled &&
          guestRecord != null &&
          guestRecord['isPremium'] == true) {
        await HiveService.writeEntitlement(guestRecord);
        await HiveService.clearEntitlementForScope(ScopeService.guestScope);
      }
      // Re-read. `meta` was captured before the move, and spreading the stale
      // copy here put the pre-move `scopes` map back — silently undoing both
      // the write and the clear, so the marker said the account had claimed an
      // entitlement that was still sitting on the guest scope.
      await HiveService.writeAppMeta({
        ...?HiveService.readAppMeta(),
        _adoptedByKey: scope,
      });
      return;
    }

    final legacy = <String, dynamic>{
      for (final k in _legacyKeys)
        if (meta.containsKey(k)) k: meta[k],
    };

    // The flag is written even when there is nothing to adopt. Otherwise a
    // fresh install would keep re-checking forever, and — worse — a scope that
    // happened to write the legacy keys later would be adopted by whoever
    // signed in after it.
    final cleaned = Map<String, dynamic>.from(meta)
      ..removeWhere((k, _) => _legacyKeys.contains(k));
    cleaned[_adoptionFlag] = true;
    cleaned[_adoptedByKey] = scope;
    await HiveService.writeAppMeta(cleaned);
    if (scope == ScopeService.guestScope) _adoptedGuestThisSession = true;

    if (legacy['isPremium'] == true) {
      await HiveService.writeEntitlement(legacy);
    }
  }

  /// Check premium expiry.
  bool get isExpired {
    final expiresStr =
        HiveService.readEntitlement()?['premiumExpiresAt'] as String?;
    if (expiresStr == null) return true;
    final expires = DateTime.tryParse(expiresStr);
    if (expires == null) return true;
    return DateTime.now().isAfter(expires);
  }
}

/// What a server `subscriptions` row means for the local entitlement.
enum ServerEntitlementDecision { activate, deactivate, leave }

/// Features that can be gated behind premium tiers.
///
/// Mapping:
///   - Free:  basic tracking across all 5 domains, weekly digest, manual
///            entry, single-domain insights.
///   - Plus:  cross-domain correlation insights, AI journal extraction,
///            Health Connect / HealthKit sync, monthly digest, custom
///            themes, unlimited trackers.
///   - Pro:   AI Companion (Z-Raporu daily debrief), proactive alerts,
///            multi-agent coaching, advanced analytics, PDF/CSV export,
///            cloud sync (multi-device), priority support.
enum PremiumFeature {
  // Only features actually gated via hasAccess() in the UI are kept.
  // Dormant/never-checked enum values (basicTracking, weeklyDigest,
  // manualEntry, singleDomainInsights, customThemes, proactiveAlerts,
  // multiAgentCoaching, prioritySupport) were removed in the 2026-06-20 audit.

  // Plus tier
  aiJournalAnalysis,
  crossDomainInsights,
  monthlyDigest,
  healthConnect,
  unlimitedTrackers,

  // Pro tier
  aiCompanion,
  advancedAnalytics,
  cloudSync,

  // Plus and Premium (L2-180): the doctor report. Exporting one's own
  // records (CSV/JSON, Settings > Export) is NOT a feature here: it is free
  // and has no gate at all.
  doctorReport,
}

/// Free tier is ungated (no feature is gated as "free"); the empty set is kept
/// so hasAccess() can keep its uniform set-membership shape.
const _freeFeatures = <PremiumFeature>{};

/// Features available in the Plus tier (in addition to free).
const _plusFeatures = <PremiumFeature>{
  PremiumFeature.aiJournalAnalysis,
  PremiumFeature.crossDomainInsights,
  PremiumFeature.monthlyDigest,
  PremiumFeature.healthConnect,
  PremiumFeature.unlimitedTrackers,
  PremiumFeature.doctorReport,
};

enum PremiumTier { free, plus, pro, expired }

extension PremiumTierLabel on PremiumTier {
  /// Localized display label — used by paywall and settings UI.
  String get label {
    switch (this) {
      case PremiumTier.free:
        return 'Ücretsiz';
      case PremiumTier.plus:
        return 'Plus';
      case PremiumTier.pro:
        return 'Pro';
      case PremiumTier.expired:
        return 'Süresi Dolmuş';
    }
  }
}

final premiumServiceProvider = Provider<PremiumService>((ref) {
  return const PremiumService();
});

final isPremiumProvider = Provider<bool>((ref) {
  return ref.watch(premiumServiceProvider).isPremium;
});

final currentTierProvider = Provider<PremiumTier>((ref) {
  return ref.watch(premiumServiceProvider).currentTier;
});
