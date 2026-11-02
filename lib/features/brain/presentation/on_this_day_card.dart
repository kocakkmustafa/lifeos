import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/brain/domain/on_this_day.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart'
    show BrainInsightsView, brainCrossMetricInsightsProvider;
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart' hide LifeDomain;

/// FK4: bugünün bir yıl öncesinden onaylı kayıtlar (yerel; AI yok).
final onThisDayProvider = FutureProvider<OnThisDay?>((ref) async {
  final view = await ref.watch(brainCrossMetricInsightsProvider.future);
  final journal = [
    for (final m in HiveService.readJournalEntriesRaw())
      if (DateTime.tryParse(m['date'] as String? ?? '') case final d?)
        (date: d, content: m['content'] as String? ?? ''),
  ];
  return onThisDay(
    today: DateTime.now(),
    byKindDay: view.byKindDay,
    journal: journal,
  );
});

class OnThisDayCard extends StatelessWidget {
  const OnThisDayCard({super.key, required this.memory, required this.view});

  final OnThisDay memory;
  final BrainInsightsView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final number = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 1,
    );
    final date = DateFormat.yMMMd(locale).format(memory.date);
    String label(String kind) =>
        canonicalInsightLabel(l10n, kind) ?? view.labels[kind] ?? kind;

    return Container(
      key: const ValueKey('on-this-day'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.onThisDayTitle(date),
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 8),
          if (memory.metrics.isNotEmpty)
            Text(
              [
                for (final e in memory.metrics.entries)
                  '${label(e.key)}: ${number.format(e.value)}',
              ].join(' · '),
              style: LifeType.body(context),
            ),
          for (final note in memory.notes) ...[
            const SizedBox(height: 6),
            Text(
              '“$note”',
              style: LifeType.body(
                context,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            l10n.onThisDaySource,
            style: LifeType.caption(context).copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
