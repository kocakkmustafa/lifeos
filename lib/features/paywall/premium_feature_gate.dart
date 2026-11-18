import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Wraps a whole screen and shows a locked state when the user's tier lacks
/// [feature]. The single-source, feature-level successor to the old domain
/// `PremiumGate` — entitlement is resolved through [PremiumService] only, and
/// the lock is per specific premium feature (not per domain).
class PremiumFeatureGate extends ConsumerWidget {
  const PremiumFeatureGate({
    super.key,
    required this.feature,
    required this.label,
    required this.child,
  });

  final PremiumFeature feature;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasAccess = ref.watch(premiumServiceProvider).hasAccess(feature);
    if (hasAccess) return child;
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(label)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48),
              const SizedBox(height: 12),
              Text(
                l10n.paywallFeaturePremiumLabel(label),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => showPaywall(context, contextLabel: label),
                child: Text(l10n.paywallUpgradeCta),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
