import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/onboarding/onboarding_providers.dart';

/// Non-blocking reminder banner shown on Home/Today when onboarding
/// was deferred ("Finish Later").
///
/// Usage: place at the top of a Column or SliverList.
class OnboardingReminderBanner extends ConsumerWidget {
  const OnboardingReminderBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showReminder = ref.watch(onboardingReminderProvider);

    return showReminder.when(
      data: (show) {
        if (!show) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFC86B3C).withValues(alpha: 0.25),
                Colors.indigo.withValues(alpha: 0.15),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFC86B3C).withValues(alpha: 0.3),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => context.push('/onboarding'),
              child: const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.tune_rounded,
                      color: Color(0xFFEADFCF),
                      size: 22,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Setup Incomplete',
                            style: TextStyle(
                              color: Color(0xFFEADFCF),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Tap to continue personalizing your experience.',
                            style: TextStyle(
                              color: Color(0xFF8A887F),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFFEADFCF),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
