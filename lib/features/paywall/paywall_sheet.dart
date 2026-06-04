import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/entitlement/feature_gate.dart';
import 'package:lifeos/core/entitlement/feature.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Backwards-compatible entrypoint kept for callers that still trigger the
/// "old" upgrade prompt. Forwards to the new full-screen paywall and routes
/// the user through the StoreKit / Play Billing flow.
Future<void> showPaywallSheet(
  BuildContext context, {
  required String domain,
  SubscriptionTier highlight = SubscriptionTier.pro,
}) async {
  await showPaywall(
    context,
    highlight: highlight,
    contextLabel: domain,
  );
}

/// Wraps a feature/screen and shows the paywall when the user lacks the
/// required entitlement. v1.0 short-circuits via
/// [PremiumService.kPremiumGatingEnabled] so all features remain unlocked
/// during launch; v1.1+ flips the flag to enforce gating.
class PremiumGate extends ConsumerStatefulWidget {
  const PremiumGate({
    super.key,
    required this.domain,
    required this.child,
    this.requiredFeature,
  });

  final String domain;
  final Widget child;
  final Feature? requiredFeature;

  @override
  ConsumerState<PremiumGate> createState() => _PremiumGateState();
}

class _PremiumGateState extends ConsumerState<PremiumGate> {
  var _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!PremiumService.kPremiumGatingEnabled) return;
    if (PremiumService.kDevMode) return;

    final gate = ref.watch(featureGateProvider);
    final hasAccess = widget.requiredFeature != null
        ? gate.isFeatureEnabled(widget.requiredFeature!)
        : gate.isFeatureEnabled(Feature.advancedFinanceDashboard);

    if (hasAccess || _shown) return;
    _shown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showPaywall(context, contextLabel: widget.domain);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!PremiumService.kPremiumGatingEnabled) return widget.child;
    if (PremiumService.kDevMode) return widget.child;

    final gate = ref.watch(featureGateProvider);
    final hasAccess = widget.requiredFeature != null
        ? gate.isFeatureEnabled(widget.requiredFeature!)
        : gate.isFeatureEnabled(Feature.advancedFinanceDashboard);

    if (hasAccess) return widget.child;
    return _LockedScreen(domain: widget.domain);
  }
}

class _LockedScreen extends StatelessWidget {
  const _LockedScreen({required this.domain});

  final String domain;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(domain)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48),
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)!.miscPaywallLockedTitle(domain),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context)!.miscPaywallLockedBody,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () =>
                    showPaywall(context, contextLabel: domain),
                child: Text(AppLocalizations.of(context)!.miscPaywallUpgrade),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
