import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/entitlement/entitlement_state.dart';
import 'package:lifeos/core/entitlement/feature.dart';
import 'package:lifeos/core/entitlement/feature_gate.dart';

void main() {
  group('Entitlement State & Feature Gate', () {
    test('Free tier returns false for premium features', () {
      const state = EntitlementState(currentTier: Tier.free);
      final gate = FeatureGate(state);
      expect(gate.isFeatureEnabled(Feature.financialFreedomEngine), isFalse);
    });

    test('Expired premium tier restricts features', () {
      final past = DateTime.now().subtract(const Duration(days: 1));
      final state = EntitlementState(currentTier: Tier.premium, expiresAt: past);
      final gate = FeatureGate(state);
      
      expect(state.isValid, isFalse);
      expect(gate.isFeatureEnabled(Feature.unlimitedRoutines), isFalse);
    });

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
    });
    
    test('Premium tier bypasses routine math limits', () {
      const state = EntitlementState(currentTier: Tier.premium);
      final gate = FeatureGate(state);
      
      expect(gate.canAddMoreRoutines(10), isTrue); 
      expect(gate.canAddMoreRoutines(100), isTrue); 
    });
  });
}
