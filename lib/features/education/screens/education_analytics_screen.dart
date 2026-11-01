import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// `/education/analytics` — Claude Design V2.
///
/// Renders real study analytics computed from the user's own study logs:
/// total hours, streak, active days, and a per-subject distribution. When the
/// user hasn't logged any study time, an honest [EmptyState] is shown instead
/// of fabricated charts.
///
/// v2 L-030 — bu ekran paywall'lı olduğu hâlde HİÇBİR yazarı olmayan eski
/// Hive tracker yığınından besleniyordu: yapısal olarak asla dolamıyordu
/// (premium değer vaadi karşılıksız). Artık Pomodoro'nun ve AI kaydının
/// yazdığı kanonik `StudyDailyLogs`'tan okur. "Hedef tamamlama %" KPI'sı
/// kaldırıldı — kullanıcının belirlediği bir çalışma hedefi yok, o yüzden
/// oran uydurma olurdu; yerine gerçek "çalışılan gün" sayısı geldi.
class EducationAnalyticsScreen extends ConsumerWidget {
  const EducationAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final statsAsync = ref.watch(educationRangeStatsProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l.educationAnalyticsAppBar,
        sync: SyncStatus.synced,
      ),
      child: statsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => EmptyState(
          message: l.educationAnalyticsError,
          icon: Icons.bar_chart_outlined,
        ),
        data: (stats) {
          if (stats.isEmpty) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Text(
                  l.educationAnalyticsSubtitle,
                  style: LifeType.h1(context).copyWith(fontSize: 24),
                ),
                const SizedBox(height: 24),
                EmptyState(
                  message: l.educationAnalyticsEmpty,
                  icon: Icons.school_outlined,
                ),
              ],
            );
          }

          final subjectTotal = stats.byCourse.fold<int>(
            0,
            (sum, e) => sum + e.minutes,
          );
          final totalHours = (stats.totalMinutes / 60).floor();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(
                l.educationAnalyticsSubtitle,
                style: LifeType.h1(context).copyWith(fontSize: 24),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: _Kpi(
                      l: l.educationAnalyticsKpiTotalHours,
                      v: '$totalHours',
                      u: l.educationAnalyticsUnitHours,
                    ),
                  ),
                  Expanded(
                    child: _Kpi(
                      l: l.educationAnalyticsKpiStreak,
                      v: '${stats.streakDays}',
                      u: l.educationAnalyticsUnitDays,
                    ),
                  ),
                  Expanded(
                    child: _Kpi(
                      l: l.educationAnalyticsKpiActiveDays,
                      v: '${stats.activeDays}',
                      u: l.educationAnalyticsUnitDays,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: LifeTokens.space5),
              Text(
                l.educationAnalyticsSubjectDistribution,
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: LifeTokens.space2),
              if (stats.byCourse.isEmpty)
                EmptyState(
                  message: l.educationAnalyticsNoSubjects,
                  icon: Icons.menu_book_outlined,
                )
              else
                for (final s in stats.byCourse)
                  _subjectRow(
                    context,
                    s.name,
                    s.minutes,
                    subjectTotal == 0 ? 0 : s.minutes / subjectTotal,
                  ),
            ],
          );
        },
      ),
    );
  }

  Widget _subjectRow(
    BuildContext context,
    String name,
    int minutes,
    double pct,
  ) {
    final l = AppLocalizations.of(context)!;
    final hours = (minutes / 60).floor();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: LifePalette.of(context).line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  name,
                  style: LifeType.h2(context).copyWith(fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$hours${l.educationAnalyticsUnitHours} · %${(pct * 100).round()}',
                style: LifeType.numCaption(context).copyWith(
                  fontSize: 12,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: SizedBox(
              height: 3,
              child: Stack(
                children: [
                  Container(color: LifePalette.of(context).bgInset),
                  FractionallySizedBox(
                    widthFactor: pct.clamp(0.0, 1.0),
                    child: Container(
                      color: LifePalette.of(context).domainEducation,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  final String l;
  final String v;
  final String u;
  const _Kpi({required this.l, required this.v, required this.u});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.toUpperCase(),
          style: LifeType.sectionLabel(context).copyWith(fontSize: 10),
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              v,
              style: LifeType.numLarge(
                context,
              ).copyWith(fontSize: 28, height: 1),
            ),
            const SizedBox(width: 3),
            Text(
              u,
              style: LifeType.numCaption(context).copyWith(
                fontSize: 13,
                color: LifePalette.of(context).inkTertiary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
