import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/brain/domain/mentor_answer.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart'
    show BrainInsightsView;
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// FK2 — kayda dayalı yanıt kartı. Her cümle bir sayıya ya da içgörüye
/// dayanır; altında kaynak gün sayısı yazar. Eşleşme yoksa uydurmaz.
class MentorAnswerCard extends StatelessWidget {
  const MentorAnswerCard({super.key, required this.answer, required this.view});

  final MentorAnswer answer;
  final BrainInsightsView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final fmt = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 1,
    );
    String label(String kind) =>
        canonicalInsightLabel(l10n, kind) ?? view.labels[kind] ?? kind;

    final lines = <String>[];
    if (!answer.understood) {
      lines.add(
        answer.available.isEmpty
            ? l10n.mentorAnswerNoRecords
            : l10n.mentorAnswerNotUnderstood(
                answer.available.take(5).map(label).join(', '),
              ),
      );
    } else {
      for (final m in answer.metrics) {
        final recent = m.recentMean;
        final base = m.baselineMean;
        if (recent != null && base != null) {
          lines.add(
            l10n.mentorAnswerMetric(
              label(m.kind),
              fmt.format(recent),
              m.recentDays,
              fmt.format(base),
              m.baselineDays,
            ),
          );
        } else if (recent != null) {
          lines.add(
            l10n.mentorAnswerMetricRecentOnly(
              label(m.kind),
              fmt.format(recent),
              m.recentDays,
            ),
          );
        } else if (base != null) {
          lines.add(
            l10n.mentorAnswerMetricBaselineOnly(
              label(m.kind),
              fmt.format(base),
              m.baselineDays,
            ),
          );
        } else {
          lines.add(l10n.mentorAnswerMetricStale(label(m.kind)));
        }
      }
      for (final (a, b) in answer.unlinkedPairs.take(3)) {
        lines.add(l10n.mentorAnswerNoLink(label(a), label(b)));
      }
      for (final i in answer.insights.take(3)) {
        lines.add(
          insightSentenceFor(
            l10n,
            a: i.metricA,
            b: i.metricB,
            lagDays: i.lagDays,
            positive: i.r >= 0,
          ),
        );
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final line in lines) ...[
            Text(line, style: LifeType.body(context)),
            const SizedBox(height: 6),
          ],
          if (answer.understood)
            Text(
              l10n.mentorAnswerSource(answer.sourceDays),
              style: LifeType.caption(context).copyWith(fontSize: 11),
            ),
        ],
      ),
    );
  }
}
