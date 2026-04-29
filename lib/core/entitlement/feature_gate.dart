import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/entitlement/entitlement_state.dart';
import 'package:lifeos/core/entitlement/feature.dart';

class EntitlementNotifier extends StateNotifier<EntitlementState> {
  EntitlementNotifier() : super(const EntitlementState(currentTier: Tier.free)) {
    _loadInitialState();
  }

  void _loadInitialState() {
    final isPremium = HiveService.readDebugPremiumOverride();
    if (isPremium) {
      state = const EntitlementState(currentTier: Tier.premium, source: 'local_debug');
    }
  }

  void toggleDebugPremium() {
    final isPremium = state.currentTier == Tier.premium;
    final newTier = isPremium ? Tier.free : Tier.premium;
    HiveService.writeDebugPremiumOverride(!isPremium);
    state = state.copyWith(currentTier: newTier, source: 'local_debug');
  }
}

final entitlementProvider = StateNotifierProvider<EntitlementNotifier, EntitlementState>((ref) {
  return EntitlementNotifier();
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
