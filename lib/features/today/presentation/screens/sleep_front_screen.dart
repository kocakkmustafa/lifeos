import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/logic/sleep_metrics_calculator.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/today/health/sleep` — Claude Design V2.
class SleepFrontScreen extends ConsumerStatefulWidget {
  const SleepFrontScreen({super.key});

  @override
  ConsumerState<SleepFrontScreen> createState() => _SleepFrontScreenState();
}

class _SleepFrontScreenState extends ConsumerState<SleepFrontScreen> {
  late TimeOfDay _bedtime;
  late TimeOfDay _waketime;
  double _solMinutes = 10;
  double _wasoMinutes = 0;
  SleepMetrics? _metrics;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _bedtime = const TimeOfDay(hour: 23, minute: 0);
    _waketime = const TimeOfDay(hour: 7, minute: 0);
    _recompute();
  }

  void _recompute() {
    final now = DateTime.now();
    final bed = DateTime(
      now.year,
      now.month,
      now.day - 1,
      _bedtime.hour,
      _bedtime.minute,
    );
    final wake = DateTime(
      now.year,
      now.month,
      now.day,
      _waketime.hour,
      _waketime.minute,
    );
    setState(() {
      _metrics = SleepMetricsCalculator.computeFromManual(
        bedtime: bed,
        waketime: wake,
        solMinutes: _solMinutes,
        wasoMinutes: _wasoMinutes,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    final entries = ref.watch(healthEntriesProvider(date));
    final m = _metrics;

    final existingTst = entries
        .where((e) => e.trackerType == TrackerTypes.sleepTstMin)
        .toList();
    final hasSaved = existingTst.isNotEmpty || _saved;

    return GlassScreenScaffold(
      title: AppLocalizations.of(context)!.todaySleepTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          if (m != null)
            GlassSection(
              child: Wrap(
                alignment: WrapAlignment.spaceAround,
                spacing: 12,
                runSpacing: 12,
                children: [
                  _metric(
                    context,
                    'TST',
                    '${m.tstHours.toStringAsFixed(1)} ${l10n.unitHourShort}',
                  ),
                  _metric(
                    context,
                    'TIB',
                    '${m.tibHours.toStringAsFixed(1)} ${l10n.unitHourShort}',
                  ),
                  _metric(
                    context,
                    'SE%',
                    '${m.sleepEfficiencyPct.toStringAsFixed(1)}%',
                    color: _seColor(m.sleepEfficiencyPct),
                  ),
                  _metric(
                    context,
                    'WASO',
                    l10n.todayMinutesShort(m.wasoMinutes.toInt()),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.todaySleepManualEntryHeader,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 12),
                _timePickerRow(
                  context,
                  AppLocalizations.of(context)!.todaySleepBedtime,
                  _bedtime,
                  (t) {
                    setState(() => _bedtime = t);
                    _recompute();
                  },
                ),
                const SizedBox(height: 10),
                _timePickerRow(
                  context,
                  AppLocalizations.of(context)!.todaySleepWaketime,
                  _waketime,
                  (t) {
                    setState(() => _waketime = t);
                    _recompute();
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.todaySleepSol,
                        style: LifeType.caption(context).copyWith(
                          color: LifePalette.of(context).inkSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(
                        context,
                      )!.todayMinutesShort(_solMinutes.toInt()),
                      style: LifeType.numCaption(
                        context,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                MergeSemantics(
                  child: Semantics(
                    label: l10n.todaySleepSol,
                    child: Slider(
                      value: _solMinutes,
                      semanticFormatterCallback: (value) =>
                          l10n.todayMinutesShort(value.toInt()),
                      min: 0,
                      max: 120,
                      divisions: 24,
                      activeColor: LifePalette.of(context).accent,
                      inactiveColor: LifePalette.of(context).line,
                      onChanged: (v) {
                        setState(() => _solMinutes = v);
                        _recompute();
                      },
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.todaySleepWaso,
                        style: LifeType.caption(context).copyWith(
                          color: LifePalette.of(context).inkSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(
                        context,
                      )!.todayMinutesShort(_wasoMinutes.toInt()),
                      style: LifeType.numCaption(
                        context,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                MergeSemantics(
                  child: Semantics(
                    label: l10n.todaySleepWaso,
                    child: Slider(
                      value: _wasoMinutes,
                      semanticFormatterCallback: (value) =>
                          l10n.todayMinutesShort(value.toInt()),
                      min: 0,
                      max: 120,
                      divisions: 24,
                      activeColor: LifePalette.of(context).accent,
                      inactiveColor: LifePalette.of(context).line,
                      onChanged: (v) {
                        setState(() => _wasoMinutes = v);
                        _recompute();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: hasSaved
                    ? LifePalette.of(context).bgInset
                    : LifePalette.of(context).accent,
                foregroundColor: hasSaved
                    ? LifePalette.of(context).inkSecondary
                    : LifePalette.of(context).onAccent,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: hasSaved ? null : _saveSleep,
              child: Text(
                hasSaved
                    ? AppLocalizations.of(context)!.todaySaved
                    : AppLocalizations.of(context)!.todaySleepSave,
                style: LifeType.body(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: hasSaved
                      ? LifePalette.of(context).inkSecondary
                      : LifePalette.of(context).onAccent,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (m != null)
            HowComputedSection(explanation: _sleepExplanation(l10n, m)),
          const SizedBox(height: 16),
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.todaySectionLast7Days,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 12),
                _buildMiniTrend(date),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _sleepExplanation(AppLocalizations l10n, SleepMetrics m) {
    String time(DateTime value) =>
        '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
    return l10n.todaySleepComputationExplanation(
      time(m.waketime),
      time(m.bedtime),
      m.tibMinutes.toStringAsFixed(0),
      m.tibHours.toStringAsFixed(1),
      m.solMinutes.toStringAsFixed(0),
      m.wasoMinutes.toStringAsFixed(0),
      m.tstMinutes.toStringAsFixed(0),
      m.tstHours.toStringAsFixed(1),
      m.sleepEfficiencyPct.toStringAsFixed(1),
    );
  }

  Widget _metric(
    BuildContext context,
    String label,
    String value, {
    Color? color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: LifeType.numLarge(context).copyWith(
            fontSize: 22,
            color: color ?? LifePalette.of(context).inkPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: LifeType.caption(context).copyWith(fontSize: 11)),
      ],
    );
  }

  Widget _timePickerRow(
    BuildContext context,
    String label,
    TimeOfDay time,
    ValueChanged<TimeOfDay> onChanged,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: LifeType.body(context).copyWith(
              color: LifePalette.of(context).inkSecondary,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          enabled: true,
          label: label,
          child: GestureDetector(
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: time,
              );
              if (picked != null) onChanged(picked);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: LifePalette.of(context).bgInset,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: LifePalette.of(context).line),
              ),
              child: Text(
                time.format(context),
                style: LifeType.numCaption(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Color _seColor(double se) {
    if (se >= 85) return LifePalette.of(context).success;
    if (se >= 75) return LifePalette.of(context).warning;
    return LifePalette.of(context).danger;
  }

  Widget _buildMiniTrend(DateTime date) {
    final repo = ref.read(dailyEntryRepositoryProvider);
    final end = date;
    final start = date.subtract(const Duration(days: 6));
    final trendEntries = repo.listEntriesByDateRange(
      start,
      end,
      TrackerTypes.sleepTstMin,
    );

    final dayValues = <int, double>{};
    for (final e in trendEntries) {
      final day = e.date.day;
      dayValues[day] = e.value;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(7, (i) {
        final d = start.add(Duration(days: i));
        final val = dayValues[d.day] ?? 0;
        final hours = val / 60;
        final barHeight = (hours / 10 * 60).clamp(4.0, 60.0);
        final isToday = d.day == date.day;
        return Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                width: 22,
                height: barHeight,
                decoration: BoxDecoration(
                  color: isToday
                      ? LifePalette.of(context).accent
                      : LifePalette.of(context).accent.withValues(alpha: 0.30),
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
                textAlign: TextAlign.center,
                style: LifeType.caption(context).copyWith(
                  fontSize: 9,
                  color: isToday
                      ? LifePalette.of(context).inkPrimary
                      : LifePalette.of(context).inkTertiary,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _saveSleep() async {
    final m = _metrics;
    if (m == null) return;
    final date = ref.read(todayDateProvider);
    final notifier = ref.read(healthEntriesProvider(date).notifier);
    await notifier.addEntry(
      DailyEntry(
        date: date,
        trackerType: TrackerTypes.sleepTstMin,
        value: m.tstMinutes,
        unit: 'min',
        source: EntrySources.manual,
        meta: {
          'bedtime': m.bedtime.toIso8601String(),
          'waketime': m.waketime.toIso8601String(),
        },
      ),
    );
    await notifier.addEntry(
      DailyEntry(
        date: date,
        trackerType: TrackerTypes.sleepTibMin,
        value: m.tibMinutes,
        unit: 'min',
        source: EntrySources.manual,
      ),
    );
    await notifier.addEntry(
      DailyEntry(
        date: date,
        trackerType: TrackerTypes.sleepSePct,
        value: m.sleepEfficiencyPct,
        unit: '%',
        source: EntrySources.manual,
      ),
    );
    if (m.wasoMinutes > 0) {
      await notifier.addEntry(
        DailyEntry(
          date: date,
          trackerType: TrackerTypes.sleepWasoMin,
          value: m.wasoMinutes,
          unit: 'min',
          source: EntrySources.manual,
        ),
      );
    }
    setState(() => _saved = true);
  }
}
