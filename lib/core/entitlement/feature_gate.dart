import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/entitlement/entitlement_state.dart';
import 'package:lifeos/core/entitlement/feature.dart';

/// Gerçek entitlement kaynağına bağlı gate durumu.
///
/// Kaynak önceliği:
///   1. Debug override (geliştirici testi — Hive `debugPremiumOverride`)
///   2. Mağaza durumu: [PremiumService.isPremium] — satın alma / restore
///      sonrası [SubscriptionService]'in Hive'a yazdığı, süresi-dolma
///      farkında entitlement cache'i.
///
/// Canlı satın alma olayları [SubscriptionService.tierStream] üzerinden
/// dinlenir → paywall'dan dönüşte uygulama yeniden başlatılmadan kilitler
/// açılır. (Önceki sürüm YALNIZCA debug override okuyordu — gerçek satın
/// almalar feature gate'e hiç yansımıyordu.)
class EntitlementNotifier extends StateNotifier<EntitlementState> {
  EntitlementNotifier({
    PremiumService premiumService = const PremiumService(),
    Stream<SubscriptionTier>? tierStream,
  })  : _premiumService = premiumService,
        super(const EntitlementState(currentTier: Tier.free)) {
    _syncFromStore();
    _tierSub = tierStream?.listen((_) => _syncFromStore());
  }

  final PremiumService _premiumService;
  StreamSubscription<SubscriptionTier>? _tierSub;

  void _syncFromStore() {
    if (HiveService.readDebugPremiumOverride()) {
      state = const EntitlementState(
          currentTier: Tier.premium, source: 'local_debug');
      return;
    }
    state = _realStoreState();
  }

  EntitlementState _realStoreState() {
    // isPremium süresi-dolma kontrolünü içerir (premiumExpiresAt).
    return _premiumService.isPremium
        ? const EntitlementState(currentTier: Tier.premium, source: 'store')
        : const EntitlementState(currentTier: Tier.free);
  }

  /// Mağaza/Hive durumunu yeniden değerlendir (ör. restore sonrası).
  void refresh() => _syncFromStore();

  void toggleDebugPremium() {
    final newOverride = !HiveService.readDebugPremiumOverride();
    HiveService.writeDebugPremiumOverride(newOverride);
    state = newOverride
        ? const EntitlementState(
            currentTier: Tier.premium, source: 'local_debug')
        // Override kapandı → gerçek mağaza durumuna geri düş.
        : _realStoreState();
  }

  @override
  void dispose() {
    _tierSub?.cancel();
    super.dispose();
  }
}

final entitlementProvider = StateNotifierProvider<EntitlementNotifier, EntitlementState>((ref) {
  return EntitlementNotifier(
    premiumService: ref.watch(premiumServiceProvider),
    tierStream: ref.watch(subscriptionServiceProvider).tierStream,
  );
});

final featureGateProvider = Provider<FeatureGate>((ref) {
  final state = ref.watch(entitlementProvider);
  return FeatureGate(state);
});

class FeatureGate {
  final EntitlementState _state;

  FeatureGate(this._state);

  bool isFeatureEnabled(Feature feature) {
    // v1.0: monetization disabled, all features unlocked.
    if (!PremiumService.kPremiumGatingEnabled) return true;
    // Local development override.
    if (PremiumService.kDevMode) return true;

    if (!_state.isValid) return false;
    if (_state.currentTier == Tier.premium) return true;

    // By default, Free Tier does not have these features.
    return false;
  }

  bool canAddMoreRoutines(int currentActiveCount) {
    if (isFeatureEnabled(Feature.unlimitedRoutines)) return true;
    return currentActiveCount < 5; // Free limit definition
  }
}
