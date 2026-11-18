import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/features/health/presentation/widgets/health_detail_parts.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/providers/health_viewmodels_provider.dart';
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

/// Recovery Center detail screen (LIFE-UI-04, Gümüş Erik).
/// Shows readiness, the factors behind it, sleep duration and sleep debt.
/// Read-only: the screen only reads; the chat link is "Ask in chat"
/// (HRV/heart-rate cannot be written by chat).
class RecoveryDetailScreen extends ConsumerWidget {
  const RecoveryDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final hasDataAsync = ref.watch(_hasRecoveryDataProvider);
    final recoveryAsync = ref.watch(recoveryResultProvider);
    final sleepVmAsync = ref.watch(sleepDurationVMProvider);
    final hrvVmAsync = ref.watch(hrvTrendVMProvider);
    final rhrVmAsync = ref.watch(rhrTrendVMProvider);

    Widget loading() => const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: CircularProgressIndicator(),
      ),
    );

    List<Widget> content(bool hasData) {
      if (!hasData) {
        return [
          LifeCard(
            child: EmptyState(
              message: '${l10n.healthRecoveryEmpty}\n${s.recoveryEmptyBody}',
              icon: Icons.bedtime_outlined,
            ),
          ),
        ];
      }
      final result = recoveryAsync.asData?.value;
      final sleepVm = sleepVmAsync.asData?.value;
      final hrvVm = hrvVmAsync.asData?.value;
      final rhrVm = rhrVmAsync.asData?.value;
      final recs = result == null
          ? const <String>[]
          : [
              for (final r in result.recommendations)
                _recoveryRecLabel(l10n, r),
            ];
      return [
        if (result != null) ...[
          LifeHeroCard(
            label: s.recoveryToday,
            value: s.recoveryScoreOf100(
              result.readinessScore.toStringAsFixed(0),
            ),
            caption: _recoveryLevelLabel(l10n, result.readinessLevel),
            progress: (result.readinessScore / 100).clamp(0.0, 1.0),
          ),
          const SizedBox(height: 16),
        ] else if (recoveryAsync.isLoading)
          loading(),
        HealthSectionLabel(s.factors),
        LifeCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              if (hrvVm != null)
                LifeRow(
                  title: l10n.healthRecoveryHrvTitle,
                  subtitle: l10n.healthRecoveryBaselineValue(
                    hrvVm.medianBaseline.toStringAsFixed(1),
                    l10n.healthRecoveryUnitMs,
                  ),
                  value:
                      '${hrvVm.currentValue.toStringAsFixed(1)} ${l10n.healthRecoveryUnitMs}',
                ),
              if (rhrVm != null)
                LifeRow(
                  title: l10n.healthRecoveryRhrTitle,
                  subtitle: l10n.healthRecoveryBaselineValue(
                    rhrVm.medianBaseline.toStringAsFixed(1),
                    l10n.healthRecoveryUnitBpm,
                  ),
                  value:
                      '${rhrVm.currentValue.toStringAsFixed(1)} ${l10n.healthRecoveryUnitBpm}',
                ),
              if (sleepVm != null) ...[
                LifeRow(
                  title: l10n.healthRecoverySleepDurationTitle,
                  subtitle: sleepVm.meetsAASM
                      ? l10n.healthRecoveryMeetsAasm
                      : l10n.healthRecoveryBelowAasm,
                  value: l10n.healthRecoverySevenDayAvg(
                    sleepVm.averageHours.toStringAsFixed(1),
                  ),
                ),
                LifeRow(
                  title: l10n.healthRecoverySleepDebtTitle,
                  value: l10n.healthRecoverySleepDebtValue(
                    sleepVm.sleepDebtHours.toStringAsFixed(1),
                  ),
                  divider: false,
                ),
              ] else if (sleepVmAsync.hasError)
                LifeRow(title: l10n.healthRecoverySleepError, divider: false),
            ],
          ),
        ),
        if (sleepVm != null && sleepVm.recentDurations.isNotEmpty) ...[
          const SizedBox(height: 16),
          LifeCard(
            title: l10n.healthRecoverySleepDurationTitle,
            child: LifeColumnChart(
              values: sleepVm.recentDurations,
              labels: [
                for (final h in sleepVm.recentDurations) h.toStringAsFixed(1),
              ],
              target: 7,
              semanticLabel:
                  '${l10n.healthRecoverySleepDurationTitle}: ${sleepVm.recentDurations.map((h) => h.toStringAsFixed(1)).join(', ')}',
            ),
          ),
        ],
        if (recs.isNotEmpty) ...[
          const SizedBox(height: 16),
          LifeInsightCard(tag: s.suggestionTag, text: recs.join('\n')),
        ],
        const SizedBox(height: 12),
        Text(
          '${l10n.healthRecoveryHrvNote} ${l10n.healthRecoveryAasmDisclaimer}',
          style: LifeType.caption(context).copyWith(color: p.inkSecondary),
        ),
      ];
    }

    return LifeScreenScaffold(
      title: l10n.healthRecoveryScreenTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          ...hasDataAsync.when(
            data: content,
            loading: () => [loading()],
            error: (_, _) => [
              Text(
                l10n.healthRecoverySleepError,
                style: LifeType.caption(context).copyWith(color: p.danger),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LifeChatLink(label: s.chatAsk),
          const HealthNotMedical(),
        ],
      ),
    );
  }
}
