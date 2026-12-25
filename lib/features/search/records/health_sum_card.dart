import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/search/health_sums.dart';
import 'package:lifeos/core/search/sourced_answer.dart';
import 'package:lifeos/features/search/records/record_search_providers.dart';
import 'package:lifeos/features/search/records/search_part_words.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// L2-103: the health sums of the found records, only when proved (see
/// [proveHealthSums]): average, lowest, highest and, where adding up means
/// something, the total, each with its unit, then every record with its own
/// value. Says plainly that it is arithmetic over the person's records and
/// not an assessment. Nothing while computing or without proof.
class HealthSumCard extends ConsumerWidget {
  const HealthSumCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answer = ref.watch(recordAnswerProvider).asData?.value;
    if (answer == null) return const SizedBox.shrink();
    ProvedFigure? of(AnswerOp op) => answer.figures
        .where((f) => f.op == op && f.field != null && f.field != kMoneyField)
        .firstOrNull;
    final avg = of(AnswerOp.average);
    final low = of(AnswerOp.min);
    final high = of(AnswerOp.max);
    if (avg == null || low == null || high == null) {
      return const SizedBox.shrink();
    }
    final total = of(AnswerOp.sum);
    final l10n = AppLocalizations.of(context)!;
    final format = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    )..maximumFractionDigits = 1;
    final unit = healthUnitOf(avg);
    String n(num v) => searchNumberWithUnit(l10n, format.format(v), unit);
    final words = {
      for (final hit in answer.sources) hit.ref: hitText(context, hit),
    };
    final p = LifePalette.of(context);
    final caption = LifeType.caption(context).copyWith(color: p.inkSecondary);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LifeCard(
        key: const ValueKey('record-answer-health'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.searchHealthAverage(n(avg.value), avg.refs.length),
              style: LifeType.body(context),
            ),
            Text(
              l10n.searchHealthRange(n(low.value), n(high.value)),
              style: LifeType.body(context),
            ),
            if (total != null)
              Text(
                l10n.searchHealthTotal(n(total.value)),
                key: const ValueKey('record-answer-health-total'),
                style: LifeType.body(context),
              ),
            for (var i = 0; i < avg.refs.length; i++)
              Padding(
                key: ValueKey('record-answer-health-source-${avg.refs[i]}'),
                padding: const EdgeInsets.only(top: 6),
                // The record in the app's words carries its own value.
                child: Text(
                  words[avg.refs[i]] ?? n(avg.values[i]),
                  style: caption,
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.searchHealthNote,
                key: const ValueKey('record-answer-health-note'),
                style: caption,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
