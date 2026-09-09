import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// `/education/history` — çalışma geçmişi (ısı haritası + son haftalar).
///
/// v2 L-028a — bu ekran TAMAMEN UYDURMAYDI: ısı haritasının yoğunluğu
/// `(index % 7) / 6.0` ile üretiliyor, haftalık özetler '12s 30dk' gibi
/// literal sabitlerdi; `ConsumerWidget` olmasına rağmen `build()` tek bir
/// provider bile okumuyordu. Artık gerçek `StudyDailyLogs` kayıtlarından
/// beslenir; kayıt yoksa dürüst boş durum gösterir (sahte grafik YOK).
class EducationHistoryScreen extends ConsumerWidget {
  const EducationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final heatmapAsync = ref.watch(studyHeatmapProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.educationHistoryAppBar,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            l10n.educationHistoryStudyHistory,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.educationHistorySubtitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 16),
          heatmapAsync.when(
            skipLoadingOnRefresh: false,
            loading: () => const SizedBox(
              height: 120,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            error: (_, _) => EmptyState(
              icon: Icons.error_outline,
              message: l10n.genericError,
              cta: l10n.retry,
              onCta: () => ref.invalidate(studyHeatmapProvider),
            ),
            data: (byDay) {
              if (byDay.values.every((m) => m <= 0)) {
                return EmptyState(
                  icon: Icons.school_outlined,
                  message: l10n.educationHistoryEmpty,
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _heatmap(context, byDay),
                  const SizedBox(height: LifeTokens.space5),
                  Text(
                    l10n.educationHistoryRecentWeeks,
                    style: LifeType.sectionLabel(context),
                  ),
                  const SizedBox(height: 10),
                  ..._weeklyRows(context, byDay),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// Son 90 günün ısı haritası — hücre yoğunluğu O GÜNÜN gerçek dakikasının
  /// dönemdeki en yoğun güne oranıdır (uydurma değil, ölçüm).
  Widget _heatmap(BuildContext context, Map<String, int> byDay) {
    final l10n = AppLocalizations.of(context)!;
    final today = DateTime.now();
    final days = <DateTime>[
      // DST güvenliği: takvim aritmetiği (Duration(days:) saat-değişiminde
      // günü atlayabilir).
      for (var i = 89; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i),
    ];
    final maxMinutes = byDay.values
        .fold<int>(0, (m, v) => v > m ? v : m)
        .clamp(1, 1 << 30);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l10n.educationHistoryConsistencyHeatmap,
                  style: LifeType.body(
                    context,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                l10n.educationHistoryLast90Days,
                style: LifeType.numCaption(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final day in days)
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: LifePalette.of(context).success.withValues(
                      alpha:
                          0.08 +
                          ((byDay[StudyLogService.dayKey(day)] ?? 0) /
                                  maxMinutes) *
                              0.92,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Son 4 haftanın gerçek toplamları (bu hafta → 3 hafta önce). Hedef
  /// karşılaştırması YOK: haftalık çalışma hedefi diye bir kullanıcı ayarı
  /// yok, uydurma bir hedefe göre ✓/⚠ göstermek eski ekranın yalanıydı.
  List<Widget> _weeklyRows(BuildContext context, Map<String, int> byDay) {
    final l10n = AppLocalizations.of(context)!;
    final labels = [
      l10n.educationHistoryThisWeek,
      l10n.educationHistoryLastWeek,
      l10n.educationHistoryTwoWeeksAgo,
      l10n.educationHistoryThreeWeeksAgo,
    ];
    final now = DateTime.now();
    final startOfThisWeek = DateTime(
      now.year,
      now.month,
      now.day - (now.weekday - 1),
    );

    return [
      for (var w = 0; w < labels.length; w++)
        () {
          final start = DateTime(
            startOfThisWeek.year,
            startOfThisWeek.month,
            startOfThisWeek.day - 7 * w,
          );
          var total = 0;
          for (var d = 0; d < 7; d++) {
            final day = DateTime(start.year, start.month, start.day + d);
            total += byDay[StudyLogService.dayKey(day)] ?? 0;
          }
          return _weekRow(context, labels[w], total);
        }(),
    ];
  }

  Widget _weekRow(BuildContext context, String label, int minutes) {
    final l10n = AppLocalizations.of(context)!;
    final h = minutes ~/ 60;
    final m = minutes % 60;
    final duration = h > 0
        ? l10n.educationPomodoroDurationHoursMinutes(h, m)
        : l10n.educationPomodoroDurationMinutes(m);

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
                    label,
                    style: LifeType.body(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(duration, style: LifeType.caption(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
