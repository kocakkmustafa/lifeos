import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/entitlement/entitlement_state.dart';
import 'package:lifeos/core/entitlement/feature.dart';
import 'package:lifeos/core/entitlement/feature_gate.dart';
import 'package:lifeos/core/services/premium_service.dart';

void main() {
  group('Entitlement State & Feature Gate', () {
    // ─── v1.0 launch: monetization disabled ────────────────────────────────
    // While `PremiumService.kPremiumGatingEnabled == false` the gate unlocks
    // every feature regardless of the entitlement tier. The block below pins
    // that contract so a future flip to `true` (v1.1+) is caught immediately.

    test('Gating disabled — free tier sees every feature', () {
      // Sanity: production v1.0 must ship with gating disabled.
      expect(PremiumService.kPremiumGatingEnabled, isFalse);

      const state = EntitlementState(currentTier: Tier.free);
      final gate = FeatureGate(state);
      expect(gate.isFeatureEnabled(Feature.financialFreedomEngine), isTrue);
      expect(gate.isFeatureEnabled(Feature.unlimitedRoutines), isTrue);
    });

    test('Gating disabled — expired premium still sees every feature', () {
      final past = DateTime.now().subtract(const Duration(days: 1));
      final state =
          EntitlementState(currentTier: Tier.premium, expiresAt: past);
      final gate = FeatureGate(state);

      // State validity is independent of gating — still expired.
      expect(state.isValid, isFalse);
      // …but the gate ignores it while monetization is off.
      expect(gate.isFeatureEnabled(Feature.unlimitedRoutines), isTrue);
    });

    test('Gating disabled — free tier has no routine cap', () {
      const state = EntitlementState(currentTier: Tier.free);
      final gate = FeatureGate(state);

      // Cap only applies once gating is enabled in v1.1+.
      expect(gate.canAddMoreRoutines(5), isTrue);
      expect(gate.canAddMoreRoutines(50), isTrue);
    });

    // ─── State invariants (independent of gating) ──────────────────────────

    test('Active premium allows features', () {
      final future = DateTime.now().add(const Duration(days: 1));
      final state =
          EntitlementState(currentTier: Tier.premium, expiresAt: future);
      final gate = FeatureGate(state);

      expect(state.isValid, isTrue);
      expect(gate.isFeatureEnabled(Feature.unlimitedRoutines), isTrue);
    });

    test('Premium tier bypasses routine math limits', () {
      const state = EntitlementState(currentTier: Tier.premium);
      final gate = FeatureGate(state);

      expect(gate.canAddMoreRoutines(10), isTrue);
      expect(gate.canAddMoreRoutines(100), isTrue);
    });

    // ─── v1.1 readiness — re-enable when gating turns on ──────────────────
    // The two tests below describe the v1.1 contract. They are skipped while
    // `kPremiumGatingEnabled == false`. Remove the `skip:` argument once the
    // flag flips so regressions in the paid tier are caught.

    test(
      'v1.1: free tier returns false for premium features',
      () {
        const state = EntitlementState(currentTier: Tier.free);
        final gate = FeatureGate(state);
        expect(gate.isFeatureEnabled(Feature.financialFreedomEngine), isFalse);
      },
      skip:
          PremiumService.kPremiumGatingEnabled ? false : 'gating disabled in v1.0',
    );

    test(
      'v1.1: free tier routine limits are enforced (cap at 5)',
      () {
        const state = EntitlementState(currentTier: Tier.free);
        final gate = FeatureGate(state);
        expect(gate.canAddMoreRoutines(4), isTrue);
        expect(gate.canAddMoreRoutines(5), isFalse);
      },
      skip:
          PremiumService.kPremiumGatingEnabled ? false : 'gating disabled in v1.0',
    );

    test(
      'v1.1: expired premium tier restricts features',
      () {
        final past = DateTime.now().subtract(const Duration(days: 1));
        final state =
            EntitlementState(currentTier: Tier.premium, expiresAt: past);
        final gate = FeatureGate(state);

        expect(state.isValid, isFalse);
        expect(gate.isFeatureEnabled(Feature.unlimitedRoutines), isFalse);
      },
      skip:
          PremiumService.kPremiumGatingEnabled ? false : 'gating disabled in v1.0',
    );
  });
}
