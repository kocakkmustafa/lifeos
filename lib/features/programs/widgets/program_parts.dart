import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Sonlu 0..1 oran; NaN/∞/negatif/sıfır bölen güvenli.
double programFraction(num done, num total) {
  if (!done.isFinite || !total.isFinite || total <= 0 || done <= 0) return 0;
  final v = done / total;
  return v.isFinite ? v.clamp(0.0, 1.0) : 0;
}

/// Tam yüzde (0..100), sonlu-kontrollü.
int programPercent(num done, num total) =>
    (programFraction(done, total) * 100).round();

/// Program yürütme eylemi (başlat, duraklat, devam, bırak...). Yerel
/// yürütme düğmesidir, veri girişi değildir. En az 48 dp; büyük yazıda
/// satır kırar.
class ProgramAction extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool primary;
  final bool danger;
  final IconData? icon;
  const ProgramAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = false,
    this.danger = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final ink = danger ? p.danger : p.accentText;
    final text = Text(label, textAlign: TextAlign.center);
    final size = const Size(double.infinity, kLifeTouchTarget);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
    );
    final style = LifeType.body(context).copyWith(fontWeight: FontWeight.w600);
    if (primary) {
      return FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: size,
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          textStyle: style,
          shape: shape,
        ),
        child: text,
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: size,
        foregroundColor: ink,
        textStyle: style,
        side: BorderSide(color: danger ? p.danger : p.line),
        shape: shape,
      ),
      child: text,
    );
  }
}
