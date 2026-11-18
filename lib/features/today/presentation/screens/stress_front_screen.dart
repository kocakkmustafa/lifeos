import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/logic/stress_index_calculator.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/features/today/presentation/widgets/health_front_page.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Bugün > Sağlık > Stres (LIFE-UI-04). Ekran yalnız okur: bugünün uyku ve
/// antrenman kayıtlarından hesaplanan skor, etkenler ve "nasıl hesaplandı".
/// Elle RMSSD / dinlenik nabız / NASA-TLX girişleri ve "Kaydet" kalktı;
/// kayıt sohbette yazılır.
class StressFrontScreen extends ConsumerWidget {
  const StressFrontScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    final entries = ref.watch(healthEntriesProvider(date));

    final sleepSeEntries =
        entries.where((e) => e.trackerType == TrackerTypes.sleepSePct).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final sleepTstEntries =
        entries.where((e) => e.trackerType == TrackerTypes.sleepTstMin).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final double? sleepSe = sleepSeEntries.isNotEmpty
        ? sleepSeEntries.first.value
        : null;
    final double? sleepTst = sleepTstEntries.isNotEmpty
        ? sleepTstEntries.first.value
        : null;
    final double? sleepDebt = sleepTst != null
        ? ((8 * 60 - sleepTst) / 60).clamp(0, 8)
        : null;

    double trimpToday = 0;
    for (final e in entries) {
      if (e.trackerType == TrackerTypes.cardioMinutes) {
        trimpToday += StressIndexCalculator.computeTRIMP(
          durationMinutes: e.value,
        );
      }
      if (e.trackerType == TrackerTypes.workoutSetDone) {
        trimpToday += 2; // ~2 TRIMP units per set
      }
    }

    final result = StressIndexCalculator.calculate(
      sleepEfficiencyPct: sleepSe,
      sleepDebtHours: sleepDebt,
      trimpToday: trimpToday,
    );
    final p = LifePalette.of(context);

    return HealthFrontPage(
      title: l10n.todayStressTitle,
      chatLabel: s.chatAsk,
      children: [
        LifeHeroCard(
          label: l10n.todayStressTitle,
          value: '${result.score} / 100',
          caption: _levelLabel(l10n, result.level),
          progress: (result.score / 100).clamp(0.0, 1.0),
        ),
        LifeCard(
          title: s.stressFactors,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Column(
            children: [
              for (final f in result.factors)
                HealthKvRow(
                  title:
                      '${_factorName(l10n, f.id)}'
                      '${f.available ? '' : l10n.todayStressFactorDefaultSuffix}',
                  subtitle: f.rawValue?.toStringAsFixed(1),
                  trailing: SizedBox(
                    width: 96,
                    child: LifeBar(
                      value: f.normalizedValue.clamp(0.0, 1.0),
                      tone: f.normalizedValue < 0.3
                          ? p.success
                          : f.normalizedValue < 0.6
                          ? p.warning
                          : p.danger,
                      semanticLabel: _factorName(l10n, f.id),
                    ),
                  ),
                  divider: f != result.factors.last,
                ),
            ],
          ),
        ),
        HowComputedSection(explanation: _stressExplanation(l10n, result)),
        Text(
          s.stressNoInputsNote,
          style: LifeType.caption(context).copyWith(color: p.inkSecondary),
        ),
      ],
    );
  }

  String _levelLabel(AppLocalizations l10n, StressLevel level) {
    switch (level) {
      case StressLevel.optimal:
        return l10n.stressLevelOptimal;
      case StressLevel.low:
        return l10n.stressLevelLow;
      case StressLevel.moderate:
        return l10n.stressLevelModerate;
      case StressLevel.high:
        return l10n.stressLevelHigh;
      case StressLevel.overreached:
        return l10n.stressLevelOverreached;
    }
  }

  /// lifeos-12: the panel is assembled from localized templates; numbers and
  /// formulas are language-neutral, factor names and level come from l10n.
  String _stressExplanation(AppLocalizations l10n, StressResult r) {
    final buf = StringBuffer(l10n.todayStressComputationHeader)..write('\n\n');
    for (final f in r.factors) {
      buf
        ..write(
          l10n.todayStressComputationFactor(
            _factorName(l10n, f.id),
            f.available ? '' : l10n.todayStressFactorDefaultSuffix,
            f.rawValue?.toStringAsFixed(1) ?? '–',
            f.formula,
            f.normalizedValue.toStringAsFixed(3),
            f.weight.toStringAsFixed(2),
            f.contribution.toStringAsFixed(3),
          ),
        )
        ..write('\n\n');
    }
    buf.write(
      l10n.todayStressComputationFooter(
        r.totalContribution.toStringAsFixed(3),
        '${r.score}',
        _levelLabel(l10n, r.level),
      ),
    );
    return buf.toString();
  }

  String _factorName(AppLocalizations l10n, StressFactorId id) {
    switch (id) {
      case StressFactorId.hrv:
        return l10n.stressFactorHrv;
      case StressFactorId.rhr:
        return l10n.stressFactorRestingHr;
      case StressFactorId.sleep:
        return l10n.stressFactorSleepDebt;
      case StressFactorId.trainingLoad:
        return l10n.stressFactorTrainingLoad;
      case StressFactorId.nasaTlx:
        return l10n.stressFactorNasaTlx;
    }
  }
}
