import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/providers/health_viewmodels_provider.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';
import 'package:lifeos/features/health/domain/services/recovery_analytics_service.dart';

/// Localized label for a [RecoveryLevel] band.
String _recoveryLevelLabel(AppLocalizations l10n, RecoveryLevel level) {
  switch (level) {
    case RecoveryLevel.ready:
      return l10n.recoveryLevelReady;
    case RecoveryLevel.moderate:
      return l10n.recoveryLevelModerate;
    case RecoveryLevel.fatigued:
      return l10n.recoveryLevelFatigued;
    case RecoveryLevel.rest:
      return l10n.recoveryLevelRest;
  }
}

/// Localized text for a single [RecoveryRecommendation], formatting any
/// numeric argument into the placeholder.
String _recoveryRecLabel(AppLocalizations l10n, RecoveryRecommendation rec) {
  switch (rec.key) {
    case RecoveryRecKey.hrvBelowBaseline:
      return l10n.recoveryRecHrvBelowBaseline;
    case RecoveryRecKey.hrvSuppressed:
      return l10n.recoveryRecHrvSuppressed;
    case RecoveryRecKey.restingHrElevated:
      return l10n.recoveryRecRestingHrElevated((rec.value ?? 0).round());
    case RecoveryRecKey.lowSleepLastNight:
      return l10n.recoveryRecLowSleep((rec.value ?? 0).toStringAsFixed(1));
    case RecoveryRecKey.sleepDebtAccumulated:
      return l10n.recoveryRecSleepDebt((rec.value ?? 0).toStringAsFixed(1));
    case RecoveryRecKey.highTrainingLoad:
      return l10n.recoveryRecHighTrainingLoad;
    case RecoveryRecKey.recoveryGood:
      return l10n.recoveryRecGood;
  }
}

/// True when the user has at least one real recovery biometric logged
/// (sleep duration, HRV, or resting HR). The shared sleep/HRV/RHR providers
/// fall back to demo values when the repository is empty, so this reads the
/// raw repository directly to avoid presenting fabricated readings as real.
final _hasRecoveryDataProvider = FutureProvider.autoDispose<bool>((ref) async {
  final repo = ref.watch(healthRepoV2Provider);
  final now = DateTime.now();
  final from = now.subtract(const Duration(days: 28));
  final sleep = await repo.getBiometrics('sleep_duration_hours', from, now);
  if (sleep.isNotEmpty) return true;
  final hrv = await repo.getBiometrics('hrv_rmssd', from, now);
  if (hrv.isNotEmpty) return true;
  final rhr = await repo.getBiometrics('resting_hr', from, now);
  return rhr.isNotEmpty;
});

/// Recovery Center detail screen.
/// Shows sleep duration, sleep stages, sleep debt, HRV/Resting HR baseline,
/// and readiness score with AASM-referenced scoring.
class RecoveryDetailScreen extends ConsumerWidget {
  const RecoveryDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final hasDataAsync = ref.watch(_hasRecoveryDataProvider);
    final recoveryAsync = ref.watch(recoveryResultProvider);
    final sleepVmAsync = ref.watch(sleepDurationVMProvider);
    final hrvVmAsync = ref.watch(hrvTrendVMProvider);
    final rhrVmAsync = ref.watch(rhrTrendVMProvider);

    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      appBar: AppBar(
        title: Text(
          l10n.healthRecoveryScreenTitle,
          style: TextStyle(
            color: LifePalette.of(context).inkPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: LifePalette.of(context).bgPrimary,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: IconThemeData(
          color: LifePalette.of(context).inkPrimary,
          size: 18,
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.add_circle_outline,
              color: LifePalette.of(context).accent,
            ),
            onPressed: () => context.push('/today/health/sleep'),
            tooltip: l10n.healthRecoveryLogTooltip,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // AASM Disclaimer
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LifePalette.of(context).bgInset,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LifePalette.of(context).line),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: LifePalette.of(context).accent,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.healthRecoveryAasmDisclaimer,
                      style: TextStyle(
                        color: LifePalette.of(context).inkSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // When no real recovery biometrics exist, show an honest empty
            // state instead of demo-filled charts.
            hasDataAsync.when(
              data: (hasData) {
                if (!hasData) {
                  return EmptyState(
                    message: l10n.healthRecoveryEmpty,
                    icon: Icons.bedtime_outlined,
                    cta: l10n.healthRecoveryEmptyCta,
                    onCta: () => context.push('/today/health/sleep'),
                  );
                }
                return Column(
                  children: [
                    // Sleep Duration Chart
                    sleepVmAsync.when(
                      data: (vm) => _SleepDurationCard(vm: vm),
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => Text(
                        l10n.healthRecoverySleepError,
                        style: TextStyle(color: LifePalette.of(context).danger),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Sleep Debt
                    sleepVmAsync.when(
                      data: (vm) =>
                          _SleepDebtCard(debtHours: vm.sleepDebtHours),
                      loading: () => const SizedBox(),
                      error: (_, _) => const SizedBox(),
                    ),
                    const SizedBox(height: 12),

                    // HRV Baseline Trend
                    hrvVmAsync.when(
                      data: (vm) => _BaselineTrendCard(
                        title: l10n.healthRecoveryHrvTitle,
                        vm: vm,
                        unit: l10n.healthRecoveryUnitMs,
                        color: LifePalette.of(context).success,
                        note: l10n.healthRecoveryHrvNote,
                      ),
                      loading: () => const SizedBox(),
                      error: (_, _) => const SizedBox(),
                    ),
                    const SizedBox(height: 12),

                    // Resting HR Baseline Trend
                    rhrVmAsync.when(
                      data: (vm) => _BaselineTrendCard(
                        title: l10n.healthRecoveryRhrTitle,
                        vm: vm,
                        unit: l10n.healthRecoveryUnitBpm,
                        color: LifePalette.of(context).accent,
                        note: l10n.healthRecoveryRhrNote,
                      ),
                      loading: () => const SizedBox(),
                      error: (_, _) => const SizedBox(),
                    ),
                    const SizedBox(height: 12),

                    // Readiness — only when computed from real biometrics.
                    recoveryAsync.when(
                      data: (result) {
                        if (result == null) return const SizedBox();
                        return GlassHealthCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GlassCardHeader(
                                title: l10n.healthRecoveryReadinessTitle,
                                icon: Icons.flash_on,
                                accentColor: LifePalette.of(context).warning,
                              ),
                              const SizedBox(height: 12),
                              Center(
                                child: Text(
                                  result.readinessScore.toStringAsFixed(0),
                                  style: TextStyle(
                                    color: result.readinessScore >= 70
                                        ? LifePalette.of(context).success
                                        : LifePalette.of(context).warning,
                                    fontSize: 48,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Center(
                                child: Text(
                                  _recoveryLevelLabel(
                                    l10n,
                                    result.readinessLevel,
                                  ),
                                  style: TextStyle(
                                    color: LifePalette.of(context).inkSecondary,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...result.recommendations.map(
                                (r) => Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.arrow_right,
                                        color: LifePalette.of(
                                          context,
                                        ).inkTertiary,
                                        size: 16,
                                      ),
                                      Expanded(
                                        child: Text(
                                          _recoveryRecLabel(l10n, r),
                                          style: TextStyle(
                                            color: LifePalette.of(
                                              context,
                                            ).inkSecondary,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (_, _) => const SizedBox(),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => Text(
                l10n.healthRecoverySleepError,
                style: TextStyle(color: LifePalette.of(context).danger),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SleepDurationCard extends StatelessWidget {
  final SleepDurationVM vm;
  const _SleepDurationCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GlassHealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCardHeader(
            title: l10n.healthRecoverySleepDurationTitle,
            icon: Icons.bedtime,
            accentColor: LifePalette.of(context).accent,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.healthRecoverySevenDayAvg(
                  vm.averageHours.toStringAsFixed(1),
                ),
                style: TextStyle(
                  color: LifePalette.of(context).inkPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                vm.meetsAASM
                    ? l10n.healthRecoveryMeetsAasm
                    : l10n.healthRecoveryBelowAasm,
                style: TextStyle(
                  color: vm.meetsAASM
                      ? LifePalette.of(context).success
                      : LifePalette.of(context).warning,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 60,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: vm.recentDurations.map((h) {
                final ratio = (h / 10).clamp(0.0, 1.0);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          h.toStringAsFixed(1),
                          style: TextStyle(
                            color: LifePalette.of(context).inkTertiary,
                            fontSize: 8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          height: 40 * ratio,
                          decoration: BoxDecoration(
                            color: h >= 7
                                ? LifePalette.of(context).accent
                                : LifePalette.of(context).warning,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SleepDebtCard extends StatelessWidget {
  final double debtHours;
  const _SleepDebtCard({required this.debtHours});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = debtHours > 5
        ? LifePalette.of(context).danger
        : debtHours > 2
        ? LifePalette.of(context).warning
        : LifePalette.of(context).success;

    return GlassHealthCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.timelapse, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.healthRecoverySleepDebtTitle,
                style: TextStyle(
                  color: LifePalette.of(context).inkPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                l10n.healthRecoverySleepDebtValue(debtHours.toStringAsFixed(1)),
                style: TextStyle(
                  color: LifePalette.of(context).inkSecondary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BaselineTrendCard extends StatelessWidget {
  final String title;
  final BaselineTrendVM vm;
  final String unit;
  final Color color;
  final String note;

  const _BaselineTrendCard({
    required this.title,
    required this.vm,
    required this.unit,
    required this.color,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GlassHealthCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassCardHeader(
            title: title,
            icon: Icons.timeline,
            accentColor: color,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                l10n.healthRecoveryCurrentValue(
                  vm.currentValue.toStringAsFixed(1),
                  unit,
                ),
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.healthRecoveryBaselineValue(
                  vm.medianBaseline.toStringAsFixed(1),
                  unit,
                ),
                style: TextStyle(
                  color: LifePalette.of(context).inkSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            note,
            style: TextStyle(
              color: LifePalette.of(context).inkTertiary,
              fontSize: 9,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
