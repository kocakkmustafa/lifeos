import 'package:flutter/material.dart';

class PremiumAccess {
  static const bool isEnabled = true;
}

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

class PremiumGate extends StatefulWidget {
  const PremiumGate({
    super.key,
    required this.domain,
    required this.child,
  });

  final String domain;
  final Widget child;

  @override
  State<PremiumGate> createState() => _PremiumGateState();
}

class _PremiumGateState extends State<PremiumGate> {
  var _shown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (PremiumAccess.isEnabled || _shown) return;
    _shown = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showPaywallSheet(context, domain: widget.domain);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (PremiumAccess.isEnabled) return widget.child;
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
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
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
