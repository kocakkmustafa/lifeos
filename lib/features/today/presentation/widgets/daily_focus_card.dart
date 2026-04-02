import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/home/presentation/widgets/daily_focus_widget.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// AI-generated daily priority recommendation card.
///
/// Watches [dailyFocusProvider] for the real AI-determined focus area.
/// Falls back to a generic message when no data is available.
class DailyFocusCard extends ConsumerWidget {
  const DailyFocusCard({super.key});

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
      loading: () => _buildStatic(),
      error: (_, __) => _buildStatic(),
      data: (focus) => _buildCard(context, focus),
    );
  }

  Widget _buildCard(BuildContext context, DailyFocus focus) {
    final accentColor = _moduleColors[focus.module] ?? GlassTheme.primary;

    return GestureDetector(
      onTap: () => context.push(focus.route),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: GlassTheme.cardDecoration(
          radius: 16,
          color: accentColor.withValues(alpha: 0.06),
          border: accentColor.withValues(alpha: 0.15),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                focus.icon,
                color: accentColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Focus',
                    style: GlassTheme.label.copyWith(
                      color: accentColor,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    focus.message,
                    style: GlassTheme.bodyMedium.copyWith(
                      color: GlassTheme.textPrimary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _tag(_moduleLabel(focus.module), accentColor),
                      const SizedBox(width: 6),
                      _tag(focus.actionLabel, GlassTheme.secondary),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Fallback card shown while loading or on error.
  Widget _buildStatic() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: GlassTheme.cardDecoration(
        radius: 16,
        color: GlassTheme.primary.withValues(alpha: 0.06),
        border: GlassTheme.primary.withValues(alpha: 0.15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: GlassTheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: GlassTheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Focus',
                  style: GlassTheme.label.copyWith(
                    color: GlassTheme.primary,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Analyzing your data to determine today\'s priority...',
                  style: GlassTheme.bodyMedium.copyWith(
                    color: GlassTheme.textTertiary,
                    height: 1.4,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _moduleLabel(String module) {
    switch (module) {
      case 'health':
        return 'Health';
      case 'education':
        return 'Education';
      case 'finance':
        return 'Finance';
      case 'life':
        return 'Life';
      default:
        return module;
    }
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
