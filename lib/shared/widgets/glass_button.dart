import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';

/// Night Pulse signature button — frosted glass with subtle neon glow.
///
/// Three variants:
/// - [GlassButtonVariant.primary]  — filled lime pill, dark text (hero CTA)
/// - [GlassButtonVariant.secondary] — outlined glass pill (default)
/// - [GlassButtonVariant.ghost]    — text-only, no bg (tertiary actions)
enum GlassButtonVariant { primary, secondary, ghost }

/// Size presets matching GlassCard spacing (44pt min touch per a11y).
enum GlassButtonSize { small, medium, large }

class GlassButton extends StatefulWidget {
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

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 120),
    lowerBound: 0,
    upperBound: 0.04,
  );

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  double _verticalPad() {
    switch (widget.size) {
      case GlassButtonSize.small:
        return 10;
      case GlassButtonSize.medium:
        return 14;
      case GlassButtonSize.large:
        return 18;
    }
  }

  double _fontSize() {
    switch (widget.size) {
      case GlassButtonSize.small:
        return 13;
      case GlassButtonSize.medium:
        return 15;
      case GlassButtonSize.large:
        return 17;
    }
  }

  double _iconSize() {
    switch (widget.size) {
      case GlassButtonSize.small:
        return 16;
      case GlassButtonSize.medium:
        return 18;
      case GlassButtonSize.large:
        return 20;
    }
  }

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null || widget.loading;
    final accent = widget.accentColor ?? GlassTheme.primary;

    final isPrimary = widget.variant == GlassButtonVariant.primary;
    final isGhost = widget.variant == GlassButtonVariant.ghost;

    final bgColor = isPrimary
        ? accent
        : isGhost
            ? Colors.transparent
            : GlassTheme.cardGlass;

    final borderColor = isPrimary
        ? Colors.transparent
        : isGhost
            ? Colors.transparent
            : GlassTheme.cardBorder;

    final textColor = isPrimary
        ? GlassTheme.bgPrimary
        : disabled
            ? GlassTheme.textTertiary
            : GlassTheme.textPrimary;

    Widget content = AnimatedBuilder(
      animation: _ctrl,
      builder: (ctx, _) => Transform.scale(
        scale: 1 - _ctrl.value,
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: _verticalPad(),
            horizontal: widget.size == GlassButtonSize.small ? 14 : 20,
          ),
          constraints: const BoxConstraints(minHeight: 44),
          decoration: BoxDecoration(
            color: disabled && isPrimary
                ? accent.withValues(alpha: 0.4)
                : bgColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: borderColor, width: 1),
            boxShadow: isPrimary && !disabled
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.25),
                      blurRadius: 24,
                      spreadRadius: 0,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize:
                widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.loading)
                SizedBox(
                  width: _iconSize(),
                  height: _iconSize(),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(textColor),
                  ),
                )
              else if (widget.icon != null)
                Icon(widget.icon, size: _iconSize(), color: textColor),
              if ((widget.icon != null || widget.loading) &&
                  widget.label.isNotEmpty)
                const SizedBox(width: 8),
              if (widget.label.isNotEmpty)
                Flexible(
                  child: Text(
                    widget.label,
                    style: TextStyle(
                      color: textColor,
                      fontSize: _fontSize(),
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    // Frosted glass on secondary variant only (primary is opaque, ghost has no bg).
    if (widget.variant == GlassButtonVariant.secondary) {
      content = ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: content,
        ),
      );
    }

    return Semantics(
      button: true,
      enabled: !disabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: disabled
            ? null
            : (_) {
                _ctrl.forward();
                HapticFeedback.selectionClick();
              },
        onTapUp: disabled ? null : (_) => _ctrl.reverse(),
        onTapCancel: disabled ? null : () => _ctrl.reverse(),
        onTap: disabled ? null : widget.onPressed,
        behavior: HitTestBehavior.opaque,
        child: Opacity(
          opacity: disabled ? 0.5 : 1,
          child: content,
        ),
      ),
    );
  }
}
