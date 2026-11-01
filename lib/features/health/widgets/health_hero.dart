import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Sağlık panosu hero'su — UHIv2'nin GERÇEK skoru (v2 L1.3 de-mock).
///
/// Eski hâli hardcoded '—'/0 ve sahte hedefler ('/ 10.000', '/ 2.100 kcal')
/// gösteriyordu; provider hiçbir yere bağlı değildi. Şimdi: veri yokken
/// dürüst '—' (uydurma yok), veri varken gerçek toplam skor + ağırlığı en
/// yüksek 3 alanın gerçek skorları. Tıklayınca şeffaflık ekranına gider.
class HealthHero extends ConsumerWidget {
  const HealthHero({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final uhi = ref.watch(uhiV2Provider).value;
    final active =
        uhi != null && uhi.explanation.dataQuality.activeDimensions > 0;

    // Ağırlığı en yüksek 3 alan (skoru gerçekten belirleyenler).
    final topDims = <HealthDimension>[];
    if (active) {
      topDims.addAll(
        uhi.appliedWeights.keys.toList()..sort(
          (a, b) => (uhi.appliedWeights[b] ?? 0).compareTo(
            uhi.appliedWeights[a] ?? 0,
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push('/health/score-detail'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 124,
            height: 124,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(124, 124),
                  painter: _RingPainter(
                    progress: active ? (uhi.totalScore / 100).clamp(0, 1) : 0.0,
                    trackColor: LifePalette.of(context).bgInset,
                    fillColor: LifePalette.of(context).accent,
                    strokeWidth: 6,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      active ? uhi.totalScore.toInt().toString() : '—',
                      style: LifeType.numLarge(context).copyWith(fontSize: 32),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.healthReadinessLabel,
                      style: LifeType.sectionLabel(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < 3; i++)
                  MetricRow(
                    label: i < topDims.length
                        ? _dimLabel(l10n, topDims[i])
                        : _placeholderLabel(l10n, i),
                    value: i < topDims.length
                        ? (uhi!.adjustedSubScores[topDims[i]] ?? 0)
                              .toInt()
                              .toString()
                        : '—',
                    showTopBorder: i != 0,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Veri yokken gösterilen dürüst placeholder satır etiketleri — sahte
  /// hedef ('/ 10.000') YOK, yalnız alan adı + '—'.
  static String _placeholderLabel(AppLocalizations l10n, int i) {
    switch (i) {
      case 0:
        return l10n.healthDimSleep;
      case 1:
        return l10n.healthDimFitness;
      default:
        return l10n.healthDimNutrition;
    }
  }

  static String _dimLabel(AppLocalizations l10n, HealthDimension dim) {
    switch (dim) {
      case HealthDimension.fitness:
        return l10n.healthDimFitness;
      case HealthDimension.strength:
        return l10n.healthDimStrength;
      case HealthDimension.sleep:
        return l10n.healthDimSleep;
      case HealthDimension.nutrition:
        return l10n.healthDimNutrition;
      case HealthDimension.stress:
        return l10n.healthDimStress;
      case HealthDimension.cardiometabolic:
        return l10n.healthDimCardio;
    }
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color fillColor;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, track);

    if (progress > 0) {
      final fill = Paint()
        ..color = fillColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -1.5708, // üstten başla
        6.2832 * progress,
        false,
        fill,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.trackColor != trackColor ||
      old.fillColor != fillColor;
}
