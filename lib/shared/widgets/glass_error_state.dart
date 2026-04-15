import 'package:flutter/material.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/glass_button.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

/// Full-width error panel with retry CTA. Pair with AsyncValue.when error arm.
///
/// ```dart
/// data.when(
///   loading: () => const GlassCardSkeleton(),
///   error: (e, st) => GlassErrorState(
///     message: 'Veriler yüklenemedi',
///     onRetry: () => ref.refresh(myProvider),
///   ),
///   data: (...) => ...,
/// );
/// ```
class GlassErrorState extends StatelessWidget {
  final String title;
  final String? message;
  final IconData icon;
  final VoidCallback? onRetry;
  final String retryLabel;
  final EdgeInsets padding;

  const GlassErrorState({
    super.key,
    this.title = 'Bir şeyler ters gitti',
    this.message,
    this.icon = Icons.error_outline_rounded,
    this.onRetry,
    this.retryLabel = 'Tekrar dene',
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: GlassCard(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: GlassTheme.error.withValues(alpha: 0.1),
                border: Border.all(
                  color: GlassTheme.error.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(icon, color: GlassTheme.error, size: 26),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: GlassTheme.headingSmall,
              textAlign: TextAlign.center,
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: GlassTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              GlassButton(
                label: retryLabel,
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
                variant: GlassButtonVariant.secondary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact inline error — fits inside lists/cards without overwhelming.
class GlassInlineError extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const GlassInlineError({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: GlassTheme.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(GlassTheme.radiusMd),
        border: Border.all(color: GlassTheme.error.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 18, color: GlassTheme.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: GlassTheme.bodySmall.copyWith(color: GlassTheme.error),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(width: 8),
            InkWell(
              onTap: onRetry,
              borderRadius: BorderRadius.circular(999),
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(Icons.refresh_rounded,
                    size: 18, color: GlassTheme.error),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
