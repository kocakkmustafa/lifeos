import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/tokens.dart';

/// `GlassButton` — Claude Design V2 alias.
///
/// Was a frosted glass pill with neon glow. Now a flat pill button with
/// three variants:
/// - `primary`   — terracotta filled
/// - `secondary` — hairline outlined
/// - `ghost`     — text-only
///
/// Class & enum names preserved for binary compatibility with ~50
/// callers.
enum GlassButtonVariant { primary, secondary, ghost }

enum GlassButtonSize { small, medium, large }

class GlassButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final GlassButtonVariant variant;
  final GlassButtonSize size;
  final bool expand;
  final bool loading;
  final Color? accentColor;

  const GlassButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.variant = GlassButtonVariant.secondary,
    this.size = GlassButtonSize.medium,
    this.expand = false,
    this.loading = false,
    this.accentColor,
  });

  double _vPad() => switch (size) {
    GlassButtonSize.small => 10,
    GlassButtonSize.medium => 13,
    GlassButtonSize.large => 16,
  };

  double _font() => switch (size) {
    GlassButtonSize.small => 13,
    GlassButtonSize.medium => 14,
    GlassButtonSize.large => 16,
  };

  double _iconSize() => switch (size) {
    GlassButtonSize.small => 14,
    GlassButtonSize.medium => 16,
    GlassButtonSize.large => 18,
  };

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;
    final accent = accentColor ?? LifePalette.of(context).accent;

    final isPrimary = variant == GlassButtonVariant.primary;
    final isGhost = variant == GlassButtonVariant.ghost;

    Color bgColor;
    Color fgColor;
    Color? borderColor;
    if (isPrimary) {
      bgColor = disabled ? LifePalette.of(context).bgInset : accent;
      fgColor = disabled
          ? LifePalette.of(context).inkTertiary
          : LifePalette.of(context).bgPrimary;
      borderColor = null;
    } else if (isGhost) {
      bgColor = Colors.transparent;
      fgColor = disabled
          ? LifePalette.of(context).inkTertiary
          : LifePalette.of(context).inkSecondary;
      borderColor = null;
    } else {
      bgColor = LifePalette.of(context).bgPrimary;
      fgColor = disabled
          ? LifePalette.of(context).inkTertiary
          : LifePalette.of(context).inkPrimary;
      borderColor = LifePalette.of(context).line;
    }

    final content = Container(
      padding: EdgeInsets.symmetric(
        vertical: _vPad(),
        horizontal: size == GlassButtonSize.small ? 14 : 20,
      ),
      constraints: const BoxConstraints(minHeight: 44),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        border: borderColor != null ? Border.all(color: borderColor) : null,
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (loading)
            SizedBox(
              width: _iconSize(),
              height: _iconSize(),
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(fgColor),
              ),
            )
          else if (icon != null)
            Icon(icon, size: _iconSize(), color: fgColor),
          if ((icon != null || loading) && label.isNotEmpty)
            const SizedBox(width: 8),
          if (label.isNotEmpty)
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: fgColor,
                  fontSize: _font(),
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );

    return Semantics(
      button: true,
      enabled: !disabled,
      label: label,
      child: GestureDetector(
        onTap: disabled ? null : onPressed,
        behavior: HitTestBehavior.opaque,
        child: content,
      ),
    );
  }
}
