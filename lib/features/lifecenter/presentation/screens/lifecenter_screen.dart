import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/exports/lifecenter_models.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/domain/services/alignment_compute_service.dart';
import 'package:lifeos/features/lifecenter/presentation/alignment_suggestion_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/design/life_strings_varlik_a.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/today/lifecenter` — Gümüş Erik Yaşam merkezi (LIFE-UI-05, tuval Varlik5).
///
/// Okuma ekranı: günlük uyum kahramanı, alan puanları, öneri ve bugünkü
/// kayıtlar. Kayıt ekleme formu kalktı. Dürüstlük notu: sohbetin yazdığı
/// `life_alignment` verisi Drift `dailyAlignmentLogs` tablosuna gider; bu
/// ekranın okuduğu bugünkü kayıtlar ise Hive `LifeCenterEntry`'dir. İkisi
/// henüz bağlı değil (köprü LIFE-UI-08), bu yüzden "Sohbette ekle" denmez.
class LifeCenterScreen extends ConsumerWidget {
  const LifeCenterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final date = ref.watch(lifeCenterDateProvider);
    final alignment = ref.watch(alignmentScoreProvider(date));
    final entries = ref.watch(lifeCenterEntriesProvider(date));
    final score = alignment.score;
    double? of(AlignmentArea area, double value) =>
        alignment.noData.contains(area) ? null : value;
    final suggestion = alignmentSuggestionText(l10n, alignment.suggestion);

    return LifeScreenScaffold(
      title: l10n.lifeCenterScreenTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          LifeHeroCard(
            label: s.lifeCenterHeroLabel,
            value: score == null ? '—' : '$score',
            caption: score == null
                ? l10n.alignNoDataYet
                : s.lifeCenterHeroOutOf(score),
            progress: score == null ? null : (score / 100).clamp(0.0, 1.0),
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeCard(
            title: s.lifeCenterAreas,
            child: Column(
              children: [
                _AreaRow(
                  label: l10n.lifeCenterScoreHealth,
                  value: of(AlignmentArea.health, alignment.healthScore),
                ),
                _AreaRow(
                  // Time asleep of the time in bed, not how long the night was.
                  label: '${l10n.lifeCenterScoreSleep} · ${s.sleepEfficiency}',
                  value: of(AlignmentArea.sleep, alignment.sleepScore),
                ),
                _AreaRow(
                  label: l10n.lifeCenterScoreFinance,
                  value: of(AlignmentArea.finance, alignment.financeScore),
                ),
                _AreaRow(
                  label: l10n.lifeCenterScoreEducation,
                  value: of(AlignmentArea.education, alignment.educationScore),
                ),
                _AreaRow(
                  label: l10n.lifeCenterScoreLifeCenter,
                  value: of(
                    AlignmentArea.lifeCenter,
                    alignment.lifeCenterScore,
                  ),
                  last: true,
                ),
              ],
            ),
          ),
          if (suggestion.trim().isNotEmpty) ...[
            const SizedBox(height: LifeTokens.space4),
            LifeInsightCard(tag: s.insightTag, text: suggestion),
          ],
          const SizedBox(height: LifeTokens.space4),
          LifeCard(
            title: entries.isEmpty
                ? s.lifeCenterEntriesTitle
                : '${s.lifeCenterEntriesTitle} · ${s.lifeCenterEntryCount(entries.length)}',
            child: entries.isEmpty
                ? Text(
                    s.lifeCenterEntriesEmpty,
                    style: LifeType.body(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkSecondary),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < entries.length; i++)
                        _EntryRow(
                          entry: entries[i],
                          divider: i < entries.length - 1,
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }
}

/// Alan puanı: etiket ve yüzde (metin), altında ilerleme çubuğu. Dar ekranda
/// ve büyük yazıda etiket/yüzde alt alta sarar.
class _AreaRow extends StatelessWidget {
  final String label;

  /// Null: nothing was recorded, so there is no number and no bar.
  final double? value;
  final bool last;
  const _AreaRow({required this.label, required this.value, this.last = false});

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final value = this.value;
    final text = value == null
        ? '—'
        : lifePercent((value.clamp(0.0, 1.0) * 100).round());
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 2,
            children: [
              Text(label, style: LifeType.body(context)),
              Text(
                text,
                style: LifeType.numInline(
                  context,
                ).copyWith(color: p.inkSecondary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          if (value != null) ...[
            const SizedBox(height: 8),
            LifeBar(value: value, semanticLabel: '$label $text'),
          ],
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  final LifeCenterEntry entry;
  final bool divider;
  const _EntryRow({required this.entry, required this.divider});

  @override
  Widget build(BuildContext context) {
    final time =
        '${entry.createdAt.hour.toString().padLeft(2, '0')}:'
        '${entry.createdAt.minute.toString().padLeft(2, '0')}';
    final category = entry.category == null
        ? null
        : LifeCenterCategories.label(entry.category!);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? Border(bottom: BorderSide(color: LifePalette.of(context).line))
            : null,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 2,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.text, style: LifeType.body(context)),
                  if (category != null)
                    Text(category, style: LifeType.caption(context)),
                ],
              ),
              Text(time, style: LifeType.numCaption(context)),
            ],
          ),
        ),
      ),
    );
  }
}
