import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/home/domain/aggregators/strategic_aggregator.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/features/home/domain/services/daily_focus_service.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Provider that derives the daily focus from the strategic summary.
final dailyFocusProvider = Provider<AsyncValue<DailyFocus>>((ref) {
  final summaryAsync = ref.watch(strategicSummaryProvider);
  return summaryAsync.when(
    data: (summary) {
      const service = DailyFocusService();
      return AsyncValue.data(service.determineFocus(summary));
    },
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
  );
});

/// A prominent "One Big Thing" card displayed at the top of the home screen.
///
/// Inspired by Oura's daily focus approach: shows the AI-determined most
/// important thing for today with an actionable message and navigation button.
class DailyFocusWidget extends ConsumerWidget {
  const DailyFocusWidget({super.key});

  static const _moduleColors = {
    'health': GlassTheme.healthColor,
    'education': GlassTheme.educationColor,
    'finance': GlassTheme.financeColor,
    'life': GlassTheme.lifeColor,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final focusAsync = ref.watch(dailyFocusProvider);

    return focusAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (focus) => _buildCard(context, focus),
    );
  }

  Widget _buildCard(BuildContext context, DailyFocus focus) {
    final accentColor = _moduleColors[focus.module] ?? const Color(0xFFA159D7);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: accentColor.withValues(alpha: 0.3),
                width: 1,
              ),
              gradient: LinearGradient(
                colors: [
                  accentColor.withValues(alpha: 0.15),
                  Colors.white.withValues(alpha: 0.06),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.15),
                  blurRadius: 24,
                  spreadRadius: -4,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row: icon + label
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        focus.icon,
                        color: accentColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bugun odagin',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: accentColor.withValues(alpha: 0.9),
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _moduleLabel(focus.module),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.5),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Subtle pulse indicator
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accentColor,
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withValues(alpha: 0.6),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Main message
                Text(
                  focus.message,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.4,
                    letterSpacing: -0.3,
                  ),
                ),

                const SizedBox(height: 16),

                // Action button
                Align(
                  alignment: Alignment.centerRight,
                  child: _ActionButton(
                    label: focus.actionLabel,
                    color: accentColor,
                    onTap: () => context.push(focus.route),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _moduleLabel(String module) {
    switch (module) {
      case 'health':
        return 'Saglik';
      case 'education':
        return 'Egitim';
      case 'finance':
        return 'Finans';
      case 'life':
        return 'Yasam';
      default:
        return module;
    }
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: color.withValues(alpha: 0.2),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.arrow_forward_rounded,
              size: 16,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}
