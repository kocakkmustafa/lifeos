import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/logic/stress_index_calculator.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class StressFrontScreen extends ConsumerStatefulWidget {
  const StressFrontScreen({super.key});

  @override
  ConsumerState<StressFrontScreen> createState() => _StressFrontScreenState();
}

class _StressFrontScreenState extends ConsumerState<StressFrontScreen> {
  final _lifetime = PrivateDataLifetime();
  // Optional manual inputs
  double? _rmssd;
  double? _restingHR;
  double? _nasaTlx;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(todayDateProvider);
    final entries = ref.watch(healthEntriesProvider(date));

    // Gather available data from today's entries
    final sleepSeEntries =
        entries.where((e) => e.trackerType == TrackerTypes.sleepSePct).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final sleepTstEntries =
        entries.where((e) => e.trackerType == TrackerTypes.sleepTstMin).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    double? sleepSe = sleepSeEntries.isNotEmpty
        ? sleepSeEntries.first.value
        : null;
    double? sleepTst = sleepTstEntries.isNotEmpty
        ? sleepTstEntries.first.value
        : null;
    double? sleepDebt = sleepTst != null
        ? ((8 * 60 - sleepTst) / 60).clamp(0, 8)
        : null;

    // Training load from today's cardio + workout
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

    // Compute
    final result = StressIndexCalculator.calculate(
      rmssd: _rmssd,
      restingHR: _restingHR,
      sleepEfficiencyPct: sleepSe,
      sleepDebtHours: sleepDebt,
      trimpToday: trimpToday,
      nasaTlxScore: _nasaTlx,
    );

    // Existing saved score
    final savedScoreEntries = entries
        .where((e) => e.trackerType == TrackerTypes.stressScore)
        .toList();
    final hasSaved = savedScoreEntries.isNotEmpty || _saved;

    return GlassScreenScaffold(
      title: AppLocalizations.of(context)!.todayStressTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // Score card
          GlassSection(
            child: Column(
              children: [
                // Big score
                SizedBox(
                  width: 100,
                  height: 100,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 100,
                        height: 100,
                        child: CircularProgressIndicator(
                          value: result.score / 100,
                          backgroundColor: LifePalette.of(context).line,
                          color: _scoreColor(result.score),
                          strokeWidth: 6,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${result.score}',
                            style: LifeType.numLarge(
                              context,
                            ).copyWith(fontSize: 28),
                          ),
                          Text(
                            '/100',
                            style: LifeType.caption(context).copyWith(
                              fontSize: 11,
                              color: LifePalette.of(context).inkTertiary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _scoreColor(result.score).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _scoreColor(result.score),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    _levelLabel(context, result.level),
                    style: LifeType.body(context).copyWith(
                      color: _scoreColor(result.score),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Factor breakdown
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(
                    context,
                  )!.todayStressFactorBreakdownHeader,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 12),
                ...result.factors.map(_buildFactorRow),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Optional inputs
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.todayStressManualInputsHeader,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 12),
                _inputRow(
                  AppLocalizations.of(context)!.todayStressInputRmssd,
                  _rmssd,
                  (v) => setState(() {
                    _rmssd = v;
                  }),
                ),
                _inputRow(
                  AppLocalizations.of(context)!.todayStressInputRestingHr,
                  _restingHR,
                  (v) => setState(() {
                    _restingHR = v;
                  }),
                ),
                _inputRow(
                  AppLocalizations.of(context)!.todayStressInputNasaTlx,
                  _nasaTlx,
                  (v) => setState(() {
                    _nasaTlx = v;
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Save
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: hasSaved
                    ? LifePalette.of(context).bgInset
                    : LifePalette.of(context).accent,
                foregroundColor: hasSaved
                    ? LifePalette.of(context).inkSecondary
                    : LifePalette.of(context).bgPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: hasSaved ? null : () => _save(result),
              child: Text(
                hasSaved
                    ? AppLocalizations.of(context)!.todaySaved
                    : AppLocalizations.of(context)!.todayStressSave,
                style: LifeType.body(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // How computed
          HowComputedSection(explanation: _stressExplanation(context, result)),
          const SizedBox(height: 16),

          // 7-day trend
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.todaySectionLast7Days,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 12),
                SizedBox(height: 80, child: _buildTrend(date)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFactorRow(StressFactorResult f) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${_factorName(context, f.id)}${f.available ? '' : AppLocalizations.of(context)!.todayStressFactorDefaultSuffix}',
                  style: LifeType.body(
                    context,
                  ).copyWith(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                'Raw: ${f.rawValue?.toStringAsFixed(1) ?? 'N/A'}',
                style: LifeType.numCaption(context).copyWith(fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: f.normalizedValue.clamp(0.0, 1.0),
                    backgroundColor: LifePalette.of(context).line,
                    color: _factorColor(f.normalizedValue),
                    minHeight: 6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 48,
                child: Text(
                  (f.contribution * 100).toStringAsFixed(1),
                  textAlign: TextAlign.right,
                  style: LifeType.numCaption(context).copyWith(
                    color: _factorColor(f.normalizedValue),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'w=${f.weight.toStringAsFixed(2)}  norm=${f.normalizedValue.toStringAsFixed(2)}',
            style: LifeType.numCaption(
              context,
            ).copyWith(fontSize: 9, color: LifePalette.of(context).inkTertiary),
          ),
        ],
      ),
    );
  }

  Widget _inputRow(
    String label,
    double? value,
    ValueChanged<double?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: LifeType.caption(context).copyWith(
                color: LifePalette.of(context).inkSecondary,
                fontSize: 13,
              ),
            ),
          ),
          SizedBox(
            width: 100,
            child: TextField(
              keyboardType: TextInputType.number,
              style: LifeType.numInline(context),
              decoration: InputDecoration(
                hintText: value?.toStringAsFixed(0) ?? '—',
                hintStyle: LifeType.numInline(
                  context,
                ).copyWith(color: LifePalette.of(context).inkTertiary),
                border: InputBorder.none,
                isDense: true,
              ),
              onChanged: (s) => onChanged(double.tryParse(s)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrend(DateTime date) {
    final repo = ref.read(dailyEntryRepositoryProvider);
    final start = date.subtract(const Duration(days: 6));
    final trendEntries = repo.listEntriesByDateRange(
      start,
      date,
      TrackerTypes.stressScore,
    );
    final dayValues = <int, double>{};
    for (final e in trendEntries) {
      dayValues[e.date.day] = e.value;
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(7, (i) {
        final d = start.add(Duration(days: i));
        final val = dayValues[d.day] ?? 0;
        final barHeight = (val / 100 * 60).clamp(4.0, 60.0);
        final isToday = d.day == date.day;
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: 22,
              height: barHeight,
              decoration: BoxDecoration(
                color: isToday
                    ? _scoreColor(val.toInt())
                    : _scoreColor(val.toInt()).withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              [
                AppLocalizations.of(context)!.todayWeekdayShortMon,
                AppLocalizations.of(context)!.todayWeekdayShortTue,
                AppLocalizations.of(context)!.todayWeekdayShortWed,
                AppLocalizations.of(context)!.todayWeekdayShortThu,
                AppLocalizations.of(context)!.todayWeekdayShortFri,
                AppLocalizations.of(context)!.todayWeekdayShortSat,
                AppLocalizations.of(context)!.todayWeekdayShortSun,
              ][d.weekday - 1],
              style: LifeType.caption(context).copyWith(
                fontSize: 9,
                color: isToday
                    ? LifePalette.of(context).inkPrimary
                    : LifePalette.of(context).inkTertiary,
              ),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _save(StressResult result) async {
    if (!mounted || !_lifetime.isCurrent) return;
    final date = ref.read(todayDateProvider);
    final notifier = ref.read(healthEntriesProvider(date).notifier);

    await notifier.addEntry(
      DailyEntry(
        date: date,
        trackerType: TrackerTypes.stressScore,
        value: result.score.toDouble(),
        unit: 'score',
        source: EntrySources.manual,
        meta: {
          'level': result.level.name,
          'weights': {
            'hrv': 0.35,
            'rhr': 0.20,
            'sleep': 0.20,
            'load': 0.15,
            'tlx': 0.10,
          },
        },
      ),
    );

    // Persist component norms
    for (final f in result.factors) {
      if (!mounted || !_lifetime.isCurrent) return;
      String type;
      switch (f.id) {
        case StressFactorId.hrv:
          type = TrackerTypes.stressHrvNorm;
          break;
        case StressFactorId.rhr:
          type = TrackerTypes.stressRhrNorm;
          break;
        case StressFactorId.sleep:
          type = TrackerTypes.stressSleepNorm;
          break;
        case StressFactorId.trainingLoad:
          type = TrackerTypes.stressLoadNorm;
          break;
        case StressFactorId.nasaTlx:
          type = TrackerTypes.stressTlxNorm;
          break;
      }
      await notifier.addEntry(
        DailyEntry(
          date: date,
          trackerType: type,
          value: f.normalizedValue,
          source: EntrySources.manual,
          meta: {'rawValue': f.rawValue, 'weight': f.weight},
        ),
      );
    }

    if (mounted && _lifetime.isCurrent) setState(() => _saved = true);
  }

  String _levelLabel(BuildContext context, StressLevel level) {
    final l10n = AppLocalizations.of(context)!;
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
  String _stressExplanation(BuildContext context, StressResult r) {
    final l10n = AppLocalizations.of(context)!;
    final buf = StringBuffer(l10n.todayStressComputationHeader)..write('\n\n');
    for (final f in r.factors) {
      buf
        ..write(
          l10n.todayStressComputationFactor(
            _factorName(context, f.id),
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
        _levelLabel(context, r.level),
      ),
    );
    return buf.toString();
  }

  String _factorName(BuildContext context, StressFactorId id) {
    final l10n = AppLocalizations.of(context)!;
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

  Color _scoreColor(int score) {
    if (score < 30) return LifePalette.of(context).success;
    if (score < 60) return LifePalette.of(context).warning;
    return LifePalette.of(context).danger;
  }

  Color _factorColor(double norm) {
    if (norm < 0.3) return LifePalette.of(context).success;
    if (norm < 0.6) return LifePalette.of(context).warning;
    return LifePalette.of(context).danger;
  }
}
