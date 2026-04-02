import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// A polished empty-state widget for module screens.
///
/// Shows a module-colored icon, a friendly Turkish message, and a CTA button
/// that invites the user to start tracking.
class ModuleEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onCtaTap;
  final Color? accentColor;

  const ModuleEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onCtaTap,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? GlassTheme.primary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon circle
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.12),
                border: Border.all(
                  color: color.withValues(alpha: 0.25),
                  width: 1.5,
                ),
              ),
              child: Icon(icon, size: 32, color: color),
            ),
            const SizedBox(height: 20),

            // Title
            Text(
              title,
              style: GlassTheme.headingSmall.copyWith(
                color: GlassTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Subtitle
            Text(
              subtitle,
              style: GlassTheme.bodyMedium.copyWith(
                color: GlassTheme.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // CTA button
            FilledButton.icon(
              onPressed: onCtaTap,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(ctaLabel),
              style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: GlassTheme.bgPrimary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: const TextStyle(
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
