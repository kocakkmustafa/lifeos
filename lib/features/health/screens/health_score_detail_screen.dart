import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/uhi_v2.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/score-detail` — UHI skoru + tam şeffaflık (v2 L1.2/L1.3).
///
/// Skor tek başına değil; penceresi, güveni, alan ağırlıkları, hariç
/// tutulanlar ve modifier'larıyla birlikte sunulur ("bu skor nasıl
/// hesaplanıyor" bölümü). Motorun servis-üretimi serbest metinleri
/// (SubScore.explain — karışık dilli) BİLEREK render edilmez; görünür her
/// metin l10n'den, her sayı motorun gerçek çıktısından gelir. Veri yoksa
/// dürüst EmptyState — sabitten skor uydurulmaz.
class HealthScoreDetailScreen extends ConsumerWidget {
  const HealthScoreDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final asyncUhi = ref.watch(uhiV2Provider);

    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: l10n.healthWellnessTopBarLabel),
      child: asyncUhi.when(
        loading: () => Center(
          child: CircularProgressIndicator(
            color: LifePalette.of(context).accent,
          ),
        ),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.healthScoreLoadError,
              style: LifeType.caption(context),
            ),
          ),
        ),
        data: (uhi) {
          // Hiçbir alanda yeterli veri yoksa skor YOK — uydurma yok.
          if (uhi.explanation.dataQuality.activeDimensions == 0) {
            return Center(
              child: EmptyState(
                icon: Icons.favorite_outline,
                message: l10n.healthScoreEmptyMessage,
                cta: l10n.healthScoreEmptyCta,
                onCta: () => context.go('/health'),
              ),
            );
          }
          return _ScoreBody(uhi: uhi);
        },
      ),
    );
  }
}

class _ScoreBody extends StatelessWidget {
  const _ScoreBody({required this.uhi});
  final UHIv2Result uhi;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final fmt = DateFormat.MMMd(locale);

    // Ağırlığı büyükten küçüğe: skoru en çok neyin belirlediği önce görünür.
    final dims = uhi.appliedWeights.keys.toList()
      ..sort(
        (a, b) =>
            (uhi.appliedWeights[b] ?? 0).compareTo(uhi.appliedWeights[a] ?? 0),
      );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.healthWellnessScoreTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 4),
          // Trend-önce sunum: skor bir GÜN değil, bir PENCERE anlatır.
          Text(
            l10n.healthScoreWindow(
              fmt.format(uhi.rangeStart),
              fmt.format(uhi.rangeEnd),
            ),
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space5),

          // Üst skor + güven
          Center(
            child: Column(
              children: [
                Text(
                  uhi.totalScore.toInt().toString(),
                  style: LifeType.numLarge(context).copyWith(
                    fontSize: 64,
                    fontWeight: FontWeight.w600,
                    color: _scoreColor(context, uhi.totalScore),
                  ),
                ),
                Text(
                  l10n.healthTotalWellness,
                  textAlign: TextAlign.center,
                  style: LifeType.caption(context),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.healthScoreConfidencePct(
                    (uhi.totalConfidence * 100).toInt(),
                  ),
                  style: LifeType.sectionLabel(context).copyWith(fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          if (uhi.totalConfidence < 0.8)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: LifePalette.of(context).warning.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                border: Border.all(
                  color: LifePalette.of(context).warning.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: LifePalette.of(context).warning,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.healthLowConfidenceWarning(
                        (uhi.totalConfidence * 100).toInt(),
                      ),
                      style: LifeType.body(context).copyWith(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),

          Text(
            l10n.healthDomainDistribution,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 12),
          for (final dim in dims) _dimCard(context, dim),

          const SizedBox(height: LifeTokens.space5),
          // ── "Bu skor nasıl hesaplanıyor" — şeffaflık bölümü (L1.2) ──
          Text(l10n.healthHowTitle, style: LifeType.sectionLabel(context)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: LifePalette.of(context).bgInset,
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
              border: Border.all(color: LifePalette.of(context).line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.healthHowShrinkage,
                  style: LifeType.body(
                    context,
                  ).copyWith(fontSize: 13, height: 1.5),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.healthHowDataQuality(
                    uhi.explanation.dataQuality.activeDimensions,
                    uhi.explanation.dataQuality.totalDimensions,
                    (uhi.explanation.dataQuality.averageConfidence * 100)
                        .toInt(),
                  ),
                  style: LifeType.body(context).copyWith(fontSize: 13),
                ),
                for (final entry
                    in uhi.explanation.dataQuality.missingComponents.entries)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      l10n.healthHowExcludedNoData(_dimLabel(l10n, entry.key)),
                      style: LifeType.caption(context).copyWith(fontSize: 12.5),
                    ),
                  ),
                if (uhi.strainModifier != 0) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.healthHowStrain(uhi.strainModifier.toStringAsFixed(1)),
                    style: LifeType.body(context).copyWith(fontSize: 13),
                  ),
                ],
                if (uhi.autonomicModifier != 0) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.healthHowAutonomic(
                      uhi.autonomicModifier.toStringAsFixed(1),
                    ),
                    style: LifeType.body(context).copyWith(fontSize: 13),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                l10n.healthMedicalDisclaimer,
                style: LifeType.caption(context).copyWith(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dimCard(BuildContext context, HealthDimension dim) {
    final l10n = AppLocalizations.of(context)!;
    final adjusted = uhi.adjustedSubScores[dim] ?? 0;
    final weight = uhi.appliedWeights[dim] ?? 0;
    final sub = uhi.subScores[dim];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _dimLabel(l10n, dim),
                style: LifeType.h2(context).copyWith(fontSize: 17),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _scoreColor(context, adjusted).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  adjusted.toInt().toString(),
                  style: LifeType.numInline(context).copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _scoreColor(context, adjusted),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.healthHowWeightConf(
              (weight * 100).toInt(),
              ((sub?.confidence ?? 0) * 100).toInt(),
            ),
            style: LifeType.caption(context).copyWith(fontSize: 12.5),
          ),
          if ((sub?.guidelineRef ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            // Bilimsel referans (ör. "AASM 2015") — evrensel atıf, çevrilmez.
            Text(
              sub!.guidelineRef,
              style: LifeType.caption(
                context,
              ).copyWith(fontSize: 11.5, fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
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

  static Color _scoreColor(BuildContext context, double score) {
    if (score >= 80) return LifePalette.of(context).success;
    if (score >= 50) return LifePalette.of(context).accent;
    return LifePalette.of(context).danger;
  }
}
