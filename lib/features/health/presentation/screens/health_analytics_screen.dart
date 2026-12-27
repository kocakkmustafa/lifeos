import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/services/health_insights_service.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/unified_health_index_engine.dart';
import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Sağlık analizi (LIFE-UI-04, Gümüş Erik): performans ve beslenme/metabolik
/// içgörüleri. Yalnız okur; soru ve kayıt sohbettedir.
class HealthAnalyticsScreen extends ConsumerWidget {
  const HealthAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final insightsAsync = ref.watch(healthInsightsProvider);
    final uhi = ref.watch(uhiV2Provider).valueIfRead;

    return LifeScreenScaffold(
      title: l10n.healthAnalyticsScreenTitle,
      showBack: true,
      child: insightsAsync.when(
        loading: () =>
            Center(child: CircularProgressIndicator(color: p.accent)),
        error: (_, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.healthAnalyticsLoadError,
              style: LifeType.body(context).copyWith(color: p.danger),
            ),
          ),
        ),
        data: (insights) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            if (insights.isEmpty)
              LifeCard(
                child: EmptyState(
                  message: l10n.healthAnalyticsEmpty,
                  icon: Icons.insights_outlined,
                ),
              )
            else
              ..._sections(insights, uhi, l10n, s),
            const SizedBox(height: 20),
            LifeChatLink(label: s.chatAsk),
            const SizedBox(height: 12),
            Text(s.correlationNote, style: LifeType.caption(context)),
            const HealthNotMedical(),
          ],
        ),
      ),
    );
  }

  List<Widget> _sections(
    List<HealthInsight> insights,
    UHIv2Result? uhi,
    AppLocalizations l10n,
    LifeStrings s,
  ) {
    // v2 L12.2: Korelasyon matrisi ve sakatlık tahmini kartları kaldırılmıştı
    // (veriden bağımsız boş kartlardı); gerçek korelasyon motoru /brain/insights.
    final training = insights
        .where(
          (i) =>
              i.id.contains('fitness') ||
              i.id.contains('strength') ||
              i.id.contains('load'),
        )
        .toList();
    final nutrition = insights
        .where(
          (i) => i.id.contains('nutrition') || i.id.contains('cardiometabolic'),
        )
        .toList();
    // "None detected" is said only when all of the section was scored.
    String none(String text, List<HealthDimension> of) =>
        of.every((d) => uhi?.scoreOf(d) != null)
        ? text
        : l10n.lifeTrendNotEnoughData;
    return [
      LifeHeroCard(
        label: s.analysisHeroLabel,
        value: '${training.length + nutrition.length}',
        caption: s.analysisHeroCaption(training.length, nutrition.length),
      ),
      const SizedBox(height: 16),
      _Section(
        title: l10n.healthAnalyticsPerformanceTitle,
        emptyText: none(l10n.healthAnalyticsNoPerformanceIssues, const [
          HealthDimension.fitness,
          HealthDimension.strength,
        ]),
        items: training,
      ),
      const SizedBox(height: 16),
      _Section(
        title: l10n.healthAnalyticsDeficiencyTitle,
        emptyText: none(l10n.healthAnalyticsNoDeficiencies, const [
          HealthDimension.nutrition,
        ]),
        items: nutrition,
      ),
    ];
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String emptyText;
  final List<HealthInsight> items;
  const _Section({
    required this.title,
    required this.emptyText,
    required this.items,
  });

  static String _severity(LifeStrings s, InsightSeverity v) => switch (v) {
    InsightSeverity.alert => s.severityAlert,
    InsightSeverity.warning => s.severityWarning,
    InsightSeverity.nudge => s.severityNudge,
    InsightSeverity.info => s.severityInfo,
  };

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    return LifeCard(
      title: title,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: items.isEmpty
          ? Text(emptyText, style: LifeType.caption(context))
          : Column(
              children: [
                for (var i = 0; i < items.length; i++)
                  LifeRow(
                    title: items[i].title,
                    subtitle: items[i].reason,
                    value: _severity(s, items[i].severity),
                    divider: i < items.length - 1,
                  ),
              ],
            ),
    );
  }
}
