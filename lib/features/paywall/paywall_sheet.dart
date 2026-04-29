import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/entitlement/feature_gate.dart';
import 'package:lifeos/core/entitlement/feature.dart';
Future<void> showPaywallSheet(
  BuildContext context, {
  required String domain,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Upgrade for $domain',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'This area is part of LifeOS Premium. Upgrade to unlock all domains and advanced insights.',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Upgrade'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Not now'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}


class PremiumGate extends ConsumerStatefulWidget {
  const PremiumGate({
    super.key,
    required this.domain,
    required this.child,
    this.requiredFeature,
  });

  final String domain;
  final Widget child;
  final Feature? requiredFeature; // Specific feature to check, defaults to a general gateway check

  @override
  ConsumerState<PremiumGate> createState() => _PremiumGateState();
}

class _PremiumGateState extends ConsumerState<PremiumGate> {
  var _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // v1.0: monetization disabled, never trigger paywall.
    if (!PremiumService.kPremiumGatingEnabled) return;
    // Local development override.
    if (PremiumService.kDevMode) return;

    final gate = ref.watch(featureGateProvider);
    // For general domain gates like Finance or Education, we check a macro feature.
    // If it's a specific widget constraint, we check widget.requiredFeature.
    final hasAccess = widget.requiredFeature != null
        ? gate.isFeatureEnabled(widget.requiredFeature!)
        : gate.isFeatureEnabled(Feature.advancedFinanceDashboard); // using this as the proxy for the entire domain for now

    if (hasAccess || _shown) return;
    _shown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showPaywallSheet(context, domain: widget.domain);
    });
  }

  @override
  Widget build(BuildContext context) {
    // v1.0: monetization disabled, always show content.
    if (!PremiumService.kPremiumGatingEnabled) return widget.child;
    // Local development override.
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
      appBar: AppBar(
        title: Text(domain),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline, size: 48),
              const SizedBox(height: 12),
              Text(
                '$domain is a Premium domain',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              const Text(
                'Upgrade to unlock all domains and advanced analytics.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => showPaywallSheet(context, domain: domain),
                child: const Text('Upgrade'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
