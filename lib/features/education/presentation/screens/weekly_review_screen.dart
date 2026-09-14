import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/services/study_plan_service.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class WeeklyReviewScreen extends ConsumerWidget {
  const WeeklyReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(weeklyReviewStatsProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.educationWeeklyReviewAppBar,
      ),
      child: metricsAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(
            color: LifePalette.of(context).accent,
          ),
        ),
        error: (e, s) => Center(
          child: Text(
            AppLocalizations.of(context)!.educationWeeklyReviewError(e),
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).danger),
          ),
        ),
        data: (metrics) {
          // Denetim düzeltmesi: hedef girilmemişse NOT VERİLMEZ. Eskiden
          // hedefsiz kullanıcıya koşulsuz kırmızı "F" gösteriliyordu.
          final completion = metrics.completion;
          final score = completion == null ? 0 : (completion * 100).toInt();
          String grade = completion == null ? '—' : 'F';
          Color gradeColor = completion == null
              ? LifePalette.of(context).inkTertiary
              : LifePalette.of(context).danger;
          if (completion == null) {
            // not yok
          } else if (score >= 90) {
            grade = 'A';
            gradeColor = LifePalette.of(context).success;
          } else if (score >= 80) {
            grade = 'B';
            gradeColor = LifePalette.of(context).success;
          } else if (score >= 70) {
            grade = 'C';
            gradeColor = LifePalette.of(context).accent;
          } else if (score >= 60) {
            grade = 'D';
            gradeColor = LifePalette.of(context).warning;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  AppLocalizations.of(context)!.educationWeeklyReviewThisWeek,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 6),
                Text(
                  AppLocalizations.of(context)!.educationWeeklyReviewSubtitle,
                  style: LifeType.h1(context).copyWith(fontSize: 24),
                ),
                const SizedBox(height: 16),
                // Grade Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: LifePalette.of(context).bgInset,
                    borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                    border: Border.all(color: LifePalette.of(context).line),
                  ),
                  child: Column(
                    children: [
                      Text(
                        AppLocalizations.of(
                          context,
                        )!.educationWeeklyReviewWeeklyPerformance,
                        style: LifeType.sectionLabel(context),
                      ),
                      const SizedBox(height: 16),
                      if (completion != null)
                        Container(
                          width: 100,
                          height: 100,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: gradeColor, width: 6),
                          ),
                          child: Text(
                            grade,
                            style: LifeType.numLarge(
                              context,
                            ).copyWith(fontSize: 48, color: gradeColor),
                          ),
                        )
                      else
                        Text(
                          AppLocalizations.of(context)!.educationEmptyPlan,
                          textAlign: TextAlign.center,
                          style: LifeType.caption(context),
                        ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(
                          context,
                        )!.educationWeeklyReviewStudyTotal(
                          AppLocalizations.of(context)!.unitHoursMinutesShort(
                            '${metrics.totalMinutes ~/ 60}',
                            '${metrics.totalMinutes % 60}',
                          ),
                        ),
                        style: LifeType.body(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600, fontSize: 17),
                      ),
                      const SizedBox(height: 4),
                      if (completion != null)
                        Text(
                          AppLocalizations.of(
                            context,
                          )!.educationWeeklyReviewGoalsCompleted(score),
                          textAlign: TextAlign.center,
                          style: LifeType.caption(context),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: LifeTokens.space5),
                Text(
                  AppLocalizations.of(context)!.educationWeeklyReviewBySubject,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 10),
                ...metrics.subjects.map((t) {
                  final progress = t.actualMinutes;
                  final target = t.plannedMinutes;
                  final ratio = t.ratio;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: LifePalette.of(context).bgInset,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.name,
                                  style: LifeType.body(
                                    context,
                                  ).copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 8),
                                if (ratio != null) ...[
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(3),
                                    child: LinearProgressIndicator(
                                      value: ratio.clamp(0.0, 1.0),
                                      minHeight: 4,
                                      backgroundColor: LifePalette.of(
                                        context,
                                      ).line,
                                      color: LifePalette.of(context).accent,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                ],
                                Text(
                                  ratio == null
                                      ? AppLocalizations.of(
                                          context,
                                        )!.educationPomodoroDurationMinutes(
                                          progress,
                                        )
                                      : AppLocalizations.of(
                                          context,
                                        )!.unitMinutesRange(
                                          '$progress',
                                          '$target',
                                        ),
                                  style: LifeType.numCaption(context),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (ratio != null && ratio >= 1.0)
                            Icon(
                              Icons.star,
                              color: LifePalette.of(context).warning,
                              size: 20,
                            )
                          else if (ratio != null && ratio < 0.5)
                            Icon(
                              Icons.warning_amber_rounded,
                              color: LifePalette.of(context).danger,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: LifeTokens.space5),
                // AI Coach
                AiCard(
                  roleTag: AppLocalizations.of(
                    context,
                  )!.educationWeeklyReviewAiCoachTag,
                  body: AppLocalizations.of(
                    context,
                  )!.educationWeeklyReviewCoachEmpty,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
