import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/providers/finance_advanced_providers.dart';

/// Dismissible portfolio drift banner.
class DriftNotificationBanner extends ConsumerStatefulWidget {
  const DriftNotificationBanner({super.key});

  @override
  ConsumerState<DriftNotificationBanner> createState() =>
      _DriftNotificationBannerState();
}

class _DriftNotificationBannerState
    extends ConsumerState<DriftNotificationBanner> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();

    final driftAsync = ref.watch(portfolioDriftProvider);

    return driftAsync.when(
      data: (driftDetected) {
        if (!driftDetected) return const SizedBox.shrink();
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFB88A3E).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFB88A3E).withValues(alpha: 0.25)),
          ),
          child: Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  color: const Color(0xFFB88A3E).withValues(alpha: 0.8), size: 16),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Portfolio Drift Detected — Consider rebalancing',
                  style: TextStyle(
                    color: Color(0xFFB88A3E),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _dismissed = true),
                child: Icon(Icons.close,
                    color: const Color(0xFFB88A3E).withValues(alpha: 0.5), size: 14),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
