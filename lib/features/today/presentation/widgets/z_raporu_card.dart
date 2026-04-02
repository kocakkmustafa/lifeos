import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Z-Raporu (daily debrief) entry point card.
/// Allows the user to log a daily reflection via voice or text.
/// Buttons navigate to /z-raporu route.
class ZRaporuCard extends StatelessWidget {
  const ZRaporuCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: GlassTheme.cardDecoration(
        radius: 16,
        color: GlassTheme.bgTertiary.withValues(alpha: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: GlassTheme.warmGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.edit_note_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Z-Raporu',
                  style: GlassTheme.headingSmall.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Log your daily debrief',
                  style: GlassTheme.bodySmall,
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _actionButton(
                Icons.mic_rounded,
                GlassTheme.secondary,
                () => context.push('/z-raporu'),
              ),
              const SizedBox(width: 8),
              _actionButton(
                Icons.keyboard_rounded,
                GlassTheme.primary,
                () => context.push('/z-raporu'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionButton(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.20)),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }
}
