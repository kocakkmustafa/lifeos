import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/domain/services/education_analytics_service.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Education Insights bottom sheet: summary, top/behind tracker, deadline risk, recommendations, Weekly Review & Study Coach.
class EducationInsightsSheet extends ConsumerWidget {
  const EducationInsightsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(educationRangeAnalyticsProvider);
    final consistencyAsync = ref.watch(educationConsistencyProvider);
    final range = ref.watch(educationDashboardRangeProvider);

    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(LifeTokens.radiusSheet)),
      ),
      child: SingleChildScrollView(
        child: analyticsAsync.when(
          data: (a) {
            return consistencyAsync.when(
              data: (c) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('İÇGÖRÜLER',
                        style: LifeType.sectionLabel(context)),
                    const SizedBox(height: 6),
                    Text('Eğitim İçgörüleri',
                        style: LifeType.h1(context).copyWith(fontSize: 20)),
                    const SizedBox(height: 4),
                    Text(_rangeLabel(range),
                        style: LifeType.caption(context)),
                    const SizedBox(height: 16),
                    _Section(
                      title: 'BU PERİYOT',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${(a.totalMinutes / 60).toStringAsFixed(1)}sa çalışma · hedefin %${a.completionRatePercent.toStringAsFixed(0)}',
                            style: LifeType.body(context),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${a.totalTasksCompleted}/${a.totalTasksInRange} görev tamamlandı',
                            style: LifeType.caption(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (a.topTrackerByMinutes != null ||
                        a.bottomTrackerByCompletionRate != null)
                      _Section(
                        title: 'TAKİPÇİLER',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (a.topTrackerByMinutes != null)
                              Text(
                                'En çok: ${a.topTrackerByMinutes!.title}',
                                style: LifeType.caption(context).copyWith(
                                    color: LifeTokens.success),
                              ),
                            if (a.bottomTrackerByCompletionRate != null &&
                                a.behindTrackers.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  'Geride: ${a.behindTrackers.first.title} (${a.behindTrackers.first.behindByMinutes}dk)',
                                  style: LifeType.caption(context).copyWith(
                                      color: LifeTokens.accent),
                                ),
                              ),
                          ],
                        ),
                      ),
                    if (a.topTrackerByMinutes != null ||
                        a.bottomTrackerByCompletionRate != null)
                      const SizedBox(height: 16),
                    _Section(
                      title: 'TESLİM RİSKİ',
                      child: Text(
                        '${a.riskCounts.overdue} gecikmiş · ${a.riskCounts.dueSoon} yakında · ${a.riskCounts.ok} planında',
                        style: LifeType.caption(context),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _Section(
                      title: 'ÖNERİLER',
                      child: _buildRecommendations(context, a, c),
                    ),
                    const SizedBox(height: 16),
                    _CloudBackupSection(),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: LifeButton.ghost(
                            label: 'Haftalık',
                            icon: Icons.summarize,
                            onPressed: () => _showWeeklyReview(context, ref),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: LifeButton.ghost(
                            label: 'Koç',
                            icon: Icons.school,
                            onPressed: () =>
                                _showStudyCoach(context, ref, a, c),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                );
              },
              loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: LifeTokens.accent)),
              error: (e, _) => Text('Hata: $e',
                  style: LifeType.body(context)
                      .copyWith(color: LifeTokens.danger)),
            );
          },
          loading: () => const Padding(
            padding: EdgeInsets.all(32),
            child: Center(
                child: CircularProgressIndicator(
                    color: LifeTokens.accent)),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Hata: $e',
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.danger)),
          ),
        ),
      ),
    );
  }

  static String _rangeLabel(EducationTimeRange range) {
    switch (range) {
      case EducationTimeRange.week:
        return 'Bu hafta';
      case EducationTimeRange.month:
        return 'Bu ay';
      case EducationTimeRange.year:
        return 'Bu yıl';
    }
  }

  static Widget _buildRecommendations(BuildContext context,
      EducationRangeAnalytics a, ConsistencyMetrics c) {
    final bullets = <String>[];
    if (a.remainingMinutesToTarget > 60) {
      bullets.add(
          'Bu periyotta hedefe ulaşmak için ${(a.remainingMinutesToTarget / 60).toStringAsFixed(0)}sa ekle.');
    }
    if (a.behindTrackers.isNotEmpty) {
      bullets.add(
          '"${a.behindTrackers.first.title}"e odaklan — ${a.behindTrackers.first.behindByMinutes}dk geride.');
    }
    if (a.nextDeadlines.isNotEmpty) {
      bullets.add(
          '${a.nextDeadlines.first.title} yakında bitiyor — zaman ayır.');
    }
    if (c.consistencyPercent < 50 && c.totalDaysInRange > 0) {
      bullets.add(
          'Daha fazla gün çalışarak tutarlılık inşa et (%${c.consistencyPercent.toStringAsFixed(0)}).');
    }
    if (bullets.isEmpty) bullets.add('Devam et — planındasın.');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: bullets
          .map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('• ',
                        style: LifeType.caption(context).copyWith(
                            color: LifeTokens.success)),
                    Expanded(
                        child: Text(b, style: LifeType.caption(context))),
                  ],
                ),
              ))
          .toList(),
    );
  }

  static void _showWeeklyReview(BuildContext context, WidgetRef ref) {
    Navigator.of(context).pop();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _WeeklyReviewContent(),
    );
  }

  static void _showStudyCoach(BuildContext context, WidgetRef ref,
      EducationRangeAnalytics a, ConsistencyMetrics c) {
    Navigator.of(context).pop();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _StudyCoachContent(analytics: a, consistency: c),
    );
  }
}

class _CloudBackupSection extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(educationSettingsProvider);
    final syncService = ref.watch(educationSyncServiceProvider);
    return settingsAsync.when(
      data: (s) => _Section(
        title: 'BULUT YEDEK',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Eğitim verilerini senkronize et',
                  style: LifeType.caption(context)),
              value: s.cloudSyncEnabled,
              onChanged: (v) async {
                await syncService.setCloudSyncEnabled(v);
                ref.invalidate(educationSettingsProvider);
              },
              activeThumbColor: LifeTokens.accent,
            ),
            if (s.cloudSyncEnabled && s.lastSyncAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Son sync: ${_formatDate(s.lastSyncAt!)}',
                  style: LifeType.numCaption(context),
                ),
              ),
          ],
        ),
      ),
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
    );
  }

  static String _formatDate(DateTime d) {
    final now = DateTime.now();
    if (d.day == now.day && d.month == now.month && d.year == now.year) {
      return 'Bugün ${d.hour}:${d.minute.toString().padLeft(2, '0')}';
    }
    return '${d.day}/${d.month}/${d.year}';
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;

  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: LifeType.sectionLabel(context)),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _WeeklyReviewContent extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(educationRangeAnalyticsProvider);
    final consistencyAsync = ref.watch(educationConsistencyProvider);

    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(LifeTokens.radiusSheet)),
      ),
      child: SingleChildScrollView(
        child: analyticsAsync.when(
          data: (a) => consistencyAsync.when(
            data: (c) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('HAFTALIK DEĞERLENDIRME',
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 6),
                Text('Bu haftanın özeti',
                    style: LifeType.h1(context).copyWith(fontSize: 18)),
                const SizedBox(height: 12),
                Text(
                    'Öne çıkanlar: ${(a.totalMinutes / 60).toStringAsFixed(1)}sa çalışma. ${a.topTrackerByMinutes != null ? "En çok odak: ${a.topTrackerByMinutes!.title}." : ""}',
                    style: LifeType.caption(context)),
                const SizedBox(height: 10),
                Text(
                    'Tutarlılık: %${c.consistencyPercent.toStringAsFixed(0)} gün (seri ${c.currentStreakDays}, en iyi ${c.bestStreakDays}).',
                    style: LifeType.caption(context)),
                if (a.behindTrackers.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                        'Sorun: ${a.behindTrackers.first.title} ${a.behindTrackers.first.behindByMinutes}dk geride.',
                        style: LifeType.caption(context).copyWith(
                            color: LifeTokens.accent)),
                  ),
                const SizedBox(height: 12),
                Text('Gelecek hafta: İvmeyi koru. Yaklaşan görevlere zaman ayır.',
                    style: LifeType.caption(context).copyWith(
                        color: LifeTokens.success)),
              ],
            ),
            loading: () => const Center(
                child: CircularProgressIndicator(color: LifeTokens.accent)),
            error: (_, __) => const SizedBox.shrink(),
          ),
          loading: () => const Center(
              child: CircularProgressIndicator(color: LifeTokens.accent)),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _StudyCoachContent extends StatelessWidget {
  final EducationRangeAnalytics analytics;
  final ConsistencyMetrics consistency;

  const _StudyCoachContent(
      {required this.analytics, required this.consistency});

  @override
  Widget build(BuildContext context) {
    final wentWell = <String>[
      if (analytics.completionRatePercent >= 70)
        'Bu periyotta hedefini karşılıyor/aşıyorsun.',
      if (consistency.currentStreakDays >= 2)
        '${consistency.currentStreakDays} günlük serin var.',
      if (analytics.totalTasksCompleted > 0)
        '${analytics.totalTasksCompleted} görev tamamlandı.',
    ];
    if (wentWell.isEmpty) {
      wentWell.add('Çalışma süresi kaydettin — her bit önemli.');
    }

    final toFix = <String>[
      if (analytics.remainingMinutesToTarget > 60)
        'Hedefe ulaşmak için ${(analytics.remainingMinutesToTarget / 60).toStringAsFixed(0)}sa ekle.',
      if (analytics.behindTrackers.isNotEmpty)
        '"${analytics.behindTrackers.first.title}" konusunda yetiş.',
      if (analytics.riskCounts.overdue > 0)
        '${analytics.riskCounts.overdue} gecikmiş görev var.',
      if (consistency.consistencyPercent < 40)
        'Tutarlılık için daha fazla gün çalış.',
    ];

    final nextActions = <String>[
      if (analytics.nextDeadlines.isNotEmpty)
        '"${analytics.nextDeadlines.first.title}"i planına ekle.',
      'Yarın için en yüksek öncelikli takipçine zaman ayır.',
      'Haftalık rutinini gözden geçir.',
    ];

    return Container(
      constraints:
          BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: LifeTokens.bgPrimary,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(LifeTokens.radiusSheet)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('ÇALIŞMA KOÇU', style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            Text('Koç tavsiyeleri',
                style: LifeType.h1(context).copyWith(fontSize: 18)),
            const SizedBox(height: 16),
            Text('İYİ GİDEN',
                style: LifeType.sectionLabel(context).copyWith(
                    color: LifeTokens.success)),
            const SizedBox(height: 4),
            ...wentWell.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text('• $s', style: LifeType.caption(context)))),
            const SizedBox(height: 14),
            Text('GELİŞTİRİLMESİ GEREKEN',
                style: LifeType.sectionLabel(context).copyWith(
                    color: LifeTokens.accent)),
            const SizedBox(height: 4),
            ...(toFix.isEmpty ? ['Büyük sorun yok — devam.'] : toFix).map(
                (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child:
                        Text('• $s', style: LifeType.caption(context)))),
            const SizedBox(height: 14),
            Text('SONRAKİ EYLEMLER',
                style: LifeType.sectionLabel(context).copyWith(
                    color: LifeTokens.success)),
            const SizedBox(height: 4),
            ...nextActions.take(3).map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text('• $s', style: LifeType.caption(context)))),
          ],
        ),
      ),
    );
  }
}
