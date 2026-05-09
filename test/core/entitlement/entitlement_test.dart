import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/entitlement/entitlement_state.dart';
import 'package:lifeos/core/entitlement/feature.dart';
import 'package:lifeos/core/entitlement/feature_gate.dart';
import 'package:lifeos/core/services/premium_service.dart';

void main() {
  // The `kPremiumGatingEnabled = false` master flag short-circuits
  // FeatureGate.isFeatureEnabled to always return true during the v1.0
  // free-launch period. The tier-discrimination logic below only has
  // observable behavior once gating is enabled in v1.1+, so we skip
  // these assertions while the flag is off — but keep the tests live so
  // they fail loudly the moment the flag flips and the assertions are
  // actually meaningful again.
  final gatingDisabledReason = PremiumService.kPremiumGatingEnabled
      ? null
      : 'kPremiumGatingEnabled is false (v1.0 launch); '
          'unlock and re-enable in v1.1.';

  group('Entitlement State & Feature Gate', () {
    test('Free tier returns false for premium features', () {
      const state = EntitlementState(currentTier: Tier.free);
      final gate = FeatureGate(state);
      expect(gate.isFeatureEnabled(Feature.financialFreedomEngine), isFalse);
    }, skip: gatingDisabledReason);

    test('Expired premium tier restricts features', () {
      final past = DateTime.now().subtract(const Duration(days: 1));
      final state = EntitlementState(currentTier: Tier.premium, expiresAt: past);
      final gate = FeatureGate(state);

      expect(state.isValid, isFalse);
      expect(gate.isFeatureEnabled(Feature.unlimitedRoutines), isFalse);
    }, skip: gatingDisabledReason);

    test('Active premium allows features', () {
      final future = DateTime.now().add(const Duration(days: 1));
      final state = EntitlementState(currentTier: Tier.premium, expiresAt: future);
      final gate = FeatureGate(state);

      expect(state.isValid, isTrue);
      expect(gate.isFeatureEnabled(Feature.unlimitedRoutines), isTrue);
    });

    test('Free tier routine limits are enforced mathematically', () {
      const state = EntitlementState(currentTier: Tier.free);
      final gate = FeatureGate(state);

      expect(gate.canAddMoreRoutines(4), isTrue); // 4 < 5
      expect(gate.canAddMoreRoutines(5), isFalse); // Limit is 5
    }, skip: gatingDisabledReason);

    test('Premium tier bypasses routine math limits', () {
      const state = EntitlementState(currentTier: Tier.premium);
      final gate = FeatureGate(state);

      expect(gate.canAddMoreRoutines(10), isTrue);
      expect(gate.canAddMoreRoutines(100), isTrue);
    });
  });
}
