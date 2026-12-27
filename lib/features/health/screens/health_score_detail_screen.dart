import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/uhi_v2.dart';
import 'package:lifeos/features/health/health_screen.dart'
    show healthDimensionLabel;
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/widgets/health_ui04.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/score-detail` — Sağlık skoru ve tam şeffaflık (Gümüş Erik, UI-04).
///
/// Skor penceresi, güveni, alan ağırlıkları, hariç tutulanlar ve
/// değiştiricileriyle birlikte sunulur. Motorun serbest metin açıklamaları
/// (SubScore.explain, karışık dilli) bilerek gösterilmez; her metin ARB ya da
/// kendi alan metinlerinden, her sayı motorun gerçek çıktısından gelir. Veri
/// yoksa skor uydurulmaz. Yalnız okur.
class HealthScoreDetailScreen extends ConsumerWidget {
  const HealthScoreDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final asyncUhi = ref.watch(uhiV2Provider);

    return LifeScreenScaffold(
      title: s.scoreTitle,
      showBack: true,
      child: asyncUhi.when(
        loading: () => healthLoading(context),
        error: (e, _) => ListView(
          padding: kHealthPadding,
          children: [HealthNote(l10n.healthScoreLoadError)],
        ),
        data: (uhi) {
          // Hiçbir alanda yeterli veri yoksa skor yok.
          if (uhi.explanation.dataQuality.activeDimensions == 0) {
            return ListView(
              padding: kHealthPadding,
              children: [
                HealthNote(l10n.healthScoreEmptyMessage),
                const SizedBox(height: 12),
                HealthRows(
                  rows: [
                    LifeRow(
                      title: l10n.healthScoreEmptyCta,
                      divider: false,
                      onTap: () => context.go('/health'),
                    ),
                  ],
                ),
                HealthFooter(chatLabel: s.chatAsk),
              ],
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
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final fmt = DateFormat.MMMd(locale);
    final p = LifePalette.of(context);

    // Ağırlığı büyükten küçüğe: skoru en çok neyin belirlediği önce görünür.
    final dims = uhi.appliedWeights.keys.toList()
      ..sort(
        (a, b) =>
            (uhi.appliedWeights[b] ?? 0).compareTo(uhi.appliedWeights[a] ?? 0),
      );
    final confidencePct = (uhi.totalConfidence * 100).toInt();

    return ListView(
      padding: kHealthPadding,
      children: [
        LifeHeroCard(
          label: l10n.healthScoreWindow(
            fmt.format(uhi.rangeStart),
            fmt.format(uhi.rangeEnd),
          ),
          value: uhi.totalScore.toInt().toString(),
          caption: '${s.healthOutOf100} · ${s.healthConfidence(confidencePct)}',
          progress: (uhi.totalScore / 100).clamp(0.0, 1.0),
        ),
        if (uhi.totalConfidence < 0.8) ...[
          const SizedBox(height: 12),
          LifeCard(
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 20, color: p.warning),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.healthLowConfidenceWarning(confidencePct),
                    style: LifeType.body(context),
                  ),
                ),
              ],
            ),
          ),
        ],
        HealthSectionLabel(s.components),
        LifeCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < dims.length; i++)
                _DimRow(uhi: uhi, dim: dims[i], divider: i < dims.length - 1),
            ],
          ),
        ),
        HealthSectionLabel(s.howTitle),
        LifeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.healthHowShrinkage, style: LifeType.body(context)),
              const SizedBox(height: 10),
              Text(
                l10n.healthHowDataQuality(
                  uhi.explanation.dataQuality.activeDimensions,
                  uhi.explanation.dataQuality.totalDimensions,
                  (uhi.explanation.dataQuality.averageConfidence * 100).toInt(),
                ),
                style: LifeType.body(context),
              ),
              for (final entry
                  in uhi.explanation.dataQuality.missingComponents.entries)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    l10n.healthHowExcludedNoData(
                      healthDimensionLabel(l10n, entry.key),
                    ),
                    style: LifeType.caption(context),
                  ),
                ),
              if (uhi.strainModifier != 0) ...[
                const SizedBox(height: 10),
                Text(
                  l10n.healthHowStrain(uhi.strainModifier.toStringAsFixed(1)),
                  style: LifeType.body(context),
                ),
              ],
              if (uhi.autonomicModifier != 0) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.healthHowAutonomic(
                    uhi.autonomicModifier.toStringAsFixed(1),
                  ),
                  style: LifeType.body(context),
                ),
              ],
            ],
          ),
        ),
        HealthFooter(chatLabel: s.chatAsk, correlation: true),
      ],
    );
  }
}

class _DimRow extends StatelessWidget {
  const _DimRow({required this.uhi, required this.dim, required this.divider});
  final UHIv2Result uhi;
  final HealthDimension dim;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final adjusted = uhi.adjustedSubScores[dim] ?? 0;
    final weight = uhi.appliedWeights[dim] ?? 0;
    final sub = uhi.subScores[dim];
    final label = healthDimensionLabel(l10n, dim);
    return Container(
      constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: LifeType.body(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                '${uhi.scoreOf(dim) ?? '—'}',
                style: LifeType.numInline(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LifeBar(
            value: (adjusted / 100).clamp(0.0, 1.0),
            semanticLabel: '$label ${uhi.scoreOf(dim) ?? '—'}',
          ),
          const SizedBox(height: 6),
          Text(
            l10n.healthHowWeightConf(
              (weight * 100).toInt(),
              ((sub?.confidence ?? 0) * 100).toInt(),
            ),
            style: LifeType.caption(context),
          ),
          if ((sub?.guidelineRef ?? '').isNotEmpty)
            // Bilimsel referans (ör. "AASM 2015") — evrensel atıf, çevrilmez.
            Text(
              sub!.guidelineRef,
              style: LifeType.caption(
                context,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
        ],
      ),
    );
  }
}
