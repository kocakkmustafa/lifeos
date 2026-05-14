import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

class WeeklyReviewScreen extends ConsumerWidget {
  const WeeklyReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(educationMetricsProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: 'Eğitim · Haftalık Değerlendirme',
        trailing: [
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Rapor dışa aktarılıyor...')));
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Icon(Icons.share,
                  size: 18, color: LifeTokens.inkSecondary),
            ),
          ),
        ],
      ),
      child: metricsAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: LifeTokens.accent)),
        error: (e, s) => Center(
          child: Text('Hata: $e',
              style: LifeType.body(context)
                  .copyWith(color: LifeTokens.danger)),
        ),
        data: (metrics) {
          final score = (metrics.goalCompletionRate * 100).toInt();
          String grade = 'F';
          Color gradeColor = LifeTokens.danger;
          if (score >= 90) {
            grade = 'A';
            gradeColor = LifeTokens.success;
          } else if (score >= 80) {
            grade = 'B';
            gradeColor = LifeTokens.success;
          } else if (score >= 70) {
            grade = 'C';
            gradeColor = LifeTokens.accent;
          } else if (score >= 60) {
            grade = 'D';
            gradeColor = LifeTokens.warning;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('BU HAFTA', style: LifeType.sectionLabel(context)),
                const SizedBox(height: 6),
                Text('Haftalık performansın.',
                    style: LifeType.h1(context).copyWith(fontSize: 24)),
                const SizedBox(height: 16),
                // Grade Card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: LifeTokens.bgInset,
                    borderRadius:
                        BorderRadius.circular(LifeTokens.radiusCard),
                    border: Border.all(color: LifeTokens.line),
                  ),
                  child: Column(
                    children: [
                      Text('HAFTALIK PERFORMANS',
                          style: LifeType.sectionLabel(context)),
                      const SizedBox(height: 16),
                      Container(
                        width: 100,
                        height: 100,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: gradeColor, width: 6),
                        ),
                        child: Text(grade,
                            style: LifeType.numLarge(context).copyWith(
                                fontSize: 48, color: gradeColor)),
                      ),
                      const SizedBox(height: 16),
                      Text('${metrics.totalHoursFormatted} çalışma',
                          style: LifeType.body(context).copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 17)),
                      const SizedBox(height: 4),
                      Text(
                          'Bu hafta hedeflerinin %$score\'ini tamamladın.',
                          textAlign: TextAlign.center,
                          style: LifeType.caption(context)),
                    ],
                  ),
                ),
                const SizedBox(height: LifeTokens.space5),
                Text('KONU BAZINDA',
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 10),
                ...metrics.trackersWithStats.map((t) {
                  final progress = t.progressWeeklyMinutes;
                  final target = t.goal.weeklyTargetMinutes;
                  final ratio = target > 0 ? progress / target : 0.0;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: LifeTokens.bgInset,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t.title,
                                    style: LifeType.body(context).copyWith(
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(
                                    value: ratio.clamp(0.0, 1.0),
                                    minHeight: 4,
                                    backgroundColor: LifeTokens.line,
                                    color: LifeTokens.accent,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text('${progress}dk / ${target}dk',
                                    style: LifeType.numCaption(context)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          if (ratio >= 1.0)
                            const Icon(Icons.star,
                                color: LifeTokens.warning, size: 20)
                          else if (ratio < 0.5)
                            const Icon(Icons.warning_amber_rounded,
                                color: LifeTokens.danger, size: 20),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: LifeTokens.space5),
                // AI Coach
                const AiCard(
                  roleTag: 'AI KOÇ · GELECEK HAFTA',
                  body:
                      '"Performansına göre, notunu iyileştirmek için \'Matematik\' ve \'Fizik\'e öncelik ver. \'Tarih\' konusunda tutarlılığın mükemmel!"',
                ),
                const SizedBox(height: 16),
                LifeButton.accent(
                  label: 'Hedefleri Otomatik Ayarla',
                  onPressed: () {},
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
