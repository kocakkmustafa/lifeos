import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/brain/domain/on_this_day.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart'
    show BrainInsightsView, brainCrossMetricInsightsProvider;
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart' hide LifeDomain;

/// The clock of the card; tests give a fixed day.
final onThisDayClockProvider = Provider<DateTime Function()>(
  (_) => DateTime.now,
);

/// FK4: bugünün bir yıl öncesinden onaylı kayıtlar (yerel; AI yok).
/// L2-097: health and finance only when the person turned that memory
/// category on; follows every change of the switch.
final onThisDayProvider = FutureProvider<OnThisDay?>((ref) async {
  ref.watch(appDayProvider);
  final view = await ref.watch(brainCrossMetricInsightsProvider.future);
  final enabled = await ref.watch(memoryCategoryPreferencesProvider.future);
  final journal = [
    for (final m in HiveService.readJournalEntriesRaw())
      if (DateTime.tryParse(m['date'] as String? ?? '') case final d?)
        (date: d, content: m['content'] as String? ?? ''),
  ];
  return onThisDay(
    today: ref.watch(onThisDayClockProvider)(),
    byKindDay: view.byKindDay,
    kindAreas: view.kindAreas,
    routineKinds: view.routineKinds,
    enabledSensitive: enabled,
    journal: journal,
  );
});

class OnThisDayCard extends StatefulWidget {
  const OnThisDayCard({super.key, required this.memory, required this.view});

  final OnThisDay memory;
  final BrainInsightsView view;

  @override
  State<OnThisDayCard> createState() => _OnThisDayCardState();
}

class _OnThisDayCardState extends State<OnThisDayCard> {
  /// L2-097: feelings of a year ago only after the person asks (second step).
  bool _feelingsShown = false;

  @override
  void didUpdateWidget(OnThisDayCard old) {
    super.didUpdateWidget(old);
    // Another day, or feelings that changed (the switch went off and on):
    // the person asks again.
    if (old.memory.date != widget.memory.date ||
        !mapEquals(old.memory.feelings, widget.memory.feelings)) {
      _feelingsShown = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final memory = widget.memory;
    final view = widget.view;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final number = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 1,
    );
    final date = DateFormat.yMMMd(locale).format(memory.date);
    String label(String kind) =>
        canonicalInsightLabel(l10n, kind) ?? view.labels[kind] ?? kind;
    String line(Map<String, double> values) => [
      for (final e in values.entries)
        '${label(e.key)}: ${number.format(e.value)}',
    ].join(' · ');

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
            Text(line(memory.metrics), style: LifeType.body(context)),
          if (memory.feelings.isNotEmpty)
            _feelingsShown
                ? Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      line(memory.feelings),
                      key: const ValueKey('on-this-day-feelings'),
                      style: LifeType.body(context),
                    ),
                  )
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      key: const ValueKey('on-this-day-show-feelings'),
                      onPressed: () => setState(() => _feelingsShown = true),
                      child: Text(l10n.onThisDayShowFeelings),
                    ),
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
