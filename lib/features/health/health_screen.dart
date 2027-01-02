import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/health_analysis_switch.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/widgets/health_ui04.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health.dart';
import 'package:lifeos/shared/design/motion.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health` — Sağlık (Gümüş Erik, LIFE-UI-04): hazırlık skoru kahramanı ve on
/// bir alan satırı; [analysis] açıksa on ikincisi, premium sağlık analitiği
/// (LIFE-148; su ile birlikte R14 dürüstlük kapısının koruduğu rotalar). Yalnız gösterir; kayıt, ölçüm ve stres girdileri sohbette.
/// Satır anahtarları `health-row:<rota>` gezinme sözleşmesinin parçasıdır.
class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key, this.analysis = kHealthAnalysis});

  /// The row of the health analysis, only together with its address.
  final bool analysis;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final rows = _rows(s);
    return LifeScreenScaffold(
      title: s.healthTitle,
      child: ListView(
        padding: kHealthPadding,
        children: [
          LifeEnter(child: _Hero(s: s)),
          const SizedBox(height: LifeTokens.space4),
          LifeEnter(
            child: LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++)
                    LifeRow(
                      key: ValueKey('health-row:${rows[i].route}'),
                      title: rows[i].title,
                      subtitle: rows[i].subtitle,
                      value: _value(ref, s, rows[i].route),
                      divider: i < rows.length - 1,
                      onTap: () => context.push(rows[i].route),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
          const SizedBox(height: 12),
          Text(s.notMedical, style: LifeType.caption(context)),
        ],
      ),
    );
  }

  List<({String title, String subtitle, String route})> _rows(
    LifeStrings s,
  ) => [
    (
      title: s.areaTraining,
      subtitle: s.areaTrainingSub,
      route: '/health/workout',
    ),
    (
      title: s.areaNutrition,
      subtitle: s.areaNutritionSub,
      route: '/health/nutrition',
    ),
    (
      title: s.areaHydration,
      subtitle: s.areaHydrationSub,
      route: '/today/health/hydration',
    ),
    (
      title: s.areaSleep,
      subtitle: s.areaSleepSub,
      route: '/today/health/sleep',
    ),
    (title: s.areaMeds, subtitle: s.areaMedsSub, route: '/health/medications'),
    (
      title: s.areaBiology,
      subtitle: s.areaBiologySub,
      route: '/health/biology',
    ),
    (
      title: s.areaBloodwork,
      subtitle: s.areaBloodworkSub,
      route: '/health/bloodwork',
    ),
    (
      title: s.areaBody,
      subtitle: s.areaBodySub,
      route: '/health/body-measurements',
    ),
    (
      title: s.areaStress,
      subtitle: s.areaStressSub,
      route: '/health/stress-analytics',
    ),
    (
      title: s.areaChronic,
      subtitle: s.areaChronicSub,
      route: '/health/chronic',
    ),
    (
      title: s.areaTimeline,
      subtitle: s.areaTimelineSub,
      route: '/health/timeline',
    ),
    // Premium: rota PremiumFeatureGate ile kapılıdır; satır vaadi görünür kılar.
    if (analysis)
      (
        title: s.areaHealthAnalytics,
        subtitle: s.areaHealthAnalyticsSub,
        route: '/health/analytics',
      ),
  ];

  /// Alan başına tek gerçek ölçüt; veri yoksa değer yok (uydurma sayı yok).
  String? _value(WidgetRef ref, LifeStrings s, String route) {
    switch (route) {
      case '/health/workout':
        final n = ref.watch(trainingEntriesProvider).valueIfRead?.length ?? 0;
        return n > 0 ? s.sessionsValue(n) : null;
      case '/health/nutrition':
        final kcal = ref.watch(dailyNutritionAggregateProvider).valueIfRead;
        return kcal != null && kcal.mealCount > 0
            ? '${kcal.totalCalories} kcal'
            : null;
      case '/today/health/sleep':
        final sleep = ref.watch(sleepEntriesProvider);
        if (sleep.isEmpty) return null;
        final minutes = sleep.first.value.round();
        return s.tr
            ? '${minutes ~/ 60} sa ${minutes % 60} dk'
            : '${minutes ~/ 60}h ${minutes % 60}m';
      case '/health/medications':
        final active = ref
            .watch(medsManagementProvider)
            .items
            .where((m) => m.isActive)
            .length;
        return active > 0 ? s.activeMedsValue(active) : null;
    }
    return null;
  }
}

class _Hero extends ConsumerWidget {
  const _Hero({required this.s});
  final LifeStrings s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final uhi = ref.watch(uhiV2Provider).valueIfRead;
    final active =
        uhi != null && uhi.explanation.dataQuality.activeDimensions > 0;

    final dims = <HealthDimension>[];
    if (active) {
      dims.addAll(
        uhi.appliedWeights.keys.toList()..sort(
          (a, b) => (uhi.appliedWeights[b] ?? 0).compareTo(
            uhi.appliedWeights[a] ?? 0,
          ),
        ),
      );
    }
    final stats = [
      for (final d in dims.take(3))
        LifeHeroStat(
          healthDimensionLabel(l10n, d),
          '${uhi!.scoreOf(d) ?? '—'}',
        ),
    ];

    return Semantics(
      button: true,
      label: s.healthReadiness,
      child: GestureDetector(
        key: const ValueKey('health-hero'),
        behavior: HitTestBehavior.opaque,
        onTap: () => context.push('/health/score-detail'),
        child: LifeHeroCard(
          label: s.healthReadiness,
          value: active ? uhi.totalScore.toInt().toString() : '—',
          caption: active
              ? '${s.healthOutOf100} · ${s.healthConfidence((uhi.totalConfidence * 100).toInt())}'
              : s.healthNoScore,
          progress: active ? (uhi.totalScore / 100).clamp(0.0, 1.0) : null,
          stats: stats,
        ),
      ),
    );
  }
}

/// Sağlık alanı → yerelleştirilmiş ad (mevcut ARB anahtarları).
String healthDimensionLabel(AppLocalizations l10n, HealthDimension dim) =>
    switch (dim) {
      HealthDimension.fitness => l10n.healthDimFitness,
      HealthDimension.strength => l10n.healthDimStrength,
      HealthDimension.sleep => l10n.healthDimSleep,
      HealthDimension.nutrition => l10n.healthDimNutrition,
      HealthDimension.stress => l10n.healthDimStress,
      HealthDimension.cardiometabolic => l10n.healthDimCardio,
    };
