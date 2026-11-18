import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Shared Gümüş Erik pieces for the auth screens (sign-in / sign-up / reset).

/// Text field decoration: translucent surface (no blur), 18 radius, plum
/// focus ring, danger border on error. Minimum height is the 48 dp target.
InputDecoration authInputDecoration(
  BuildContext context,
  String hint, {
  bool error = false,
}) {
  final p = LifePalette.of(context);
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(LifeTokens.radiusInput + 4),
    borderSide: BorderSide(color: c, width: w),
  );
  return InputDecoration(
    hintText: hint,
    hintStyle: LifeType.body(context).copyWith(color: p.inkSecondary),
    filled: true,
    fillColor: p.glassCard,
    constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: border(error ? p.danger : p.outline),
    enabledBorder: border(error ? p.danger : p.outline),
    focusedBorder: border(error ? p.danger : p.accent, 2),
  );
}

/// Notice / error banner: soft tinted surface, icon and text (color is never
/// the only signal). Replaces the old colored side stripe.
class AuthBanner extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final String? label;
  final bool tinted;
  const AuthBanner({
    super.key,
    required this.icon,
    required this.color,
    required this.text,
    this.label,
    this.tinted = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tinted ? color.withValues(alpha: .10) : p.accentSoft,
        borderRadius: BorderRadius.circular(LifeTokens.radiusInput + 4),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label != null) ...[
                  Text(
                    label!,
                    style: LifeType.label(context).copyWith(color: color),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  text,
                  style: LifeType.body(context).copyWith(color: p.inkPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
