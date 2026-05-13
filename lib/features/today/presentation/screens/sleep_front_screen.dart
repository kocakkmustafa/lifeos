import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/logic/sleep_metrics_calculator.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';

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
        now.year, now.month, now.day - 1, _bedtime.hour, _bedtime.minute);
    final wake = DateTime(
        now.year, now.month, now.day, _waketime.hour, _waketime.minute);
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
    final date = ref.watch(todayDateProvider);
    final entries = ref.watch(healthEntriesProvider(date));
    final m = _metrics;

    // Check if already saved today
    final existingTst = entries
        .where((e) => e.trackerType == TrackerTypes.sleepTstMin)
        .toList();
    final hasSaved = existingTst.isNotEmpty || _saved;

    return GlassScreenScaffold(
      title: 'Sleep Analysis',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Summary metrics row
          if (m != null)
            GlassSection(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _metricColumn('TST', '${m.tstHours.toStringAsFixed(1)}h',
                      Colors.blueAccent),
                  _metricColumn('TIB', '${m.tibHours.toStringAsFixed(1)}h',
                      Colors.purpleAccent),
                  _metricColumn(
                      'SE%',
                      '${m.sleepEfficiencyPct.toStringAsFixed(1)}%',
                      _seColor(m.sleepEfficiencyPct)),
                  _metricColumn(
                      'WASO', '${m.wasoMinutes.toInt()}m', Colors.amberAccent),
                ],
              ),
            ),
          const SizedBox(height: 16),

          // Input section
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Manual Sleep Entry',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
                const SizedBox(height: 16),

                // Bedtime
                _timePickerRow('Bed Time', _bedtime, (t) {
                  setState(() => _bedtime = t);
                  _recompute();
                }),
                const SizedBox(height: 12),

                // Wake time
                _timePickerRow('Wake Time', _waketime, (t) {
                  setState(() => _waketime = t);
                  _recompute();
                }),
                const SizedBox(height: 16),

                // SOL slider
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Sleep Onset Latency (SOL)',
                        style: TextStyle(color: Color(0xFF5C5A53), fontSize: 13)),
                    Text('${_solMinutes.toInt()} min',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
                Slider(
                  value: _solMinutes,
                  min: 0,
                  max: 120,
                  divisions: 24,
                  activeColor: Colors.blueAccent,
                  onChanged: (v) {
                    setState(() => _solMinutes = v);
                    _recompute();
                  },
                ),

                // WASO slider
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('WASO (awake during night)',
                        style: TextStyle(color: Color(0xFF5C5A53), fontSize: 13)),
                    Text('${_wasoMinutes.toInt()} min',
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
                Slider(
                  value: _wasoMinutes,
                  min: 0,
                  max: 120,
                  divisions: 24,
                  activeColor: Colors.purpleAccent,
                  onChanged: (v) {
                    setState(() => _wasoMinutes = v);
                    _recompute();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Save button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: hasSaved ? Colors.white24 : Colors.blueAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: hasSaved ? null : _saveSleep,
              child: Text(
                hasSaved ? 'Saved' : 'Save Sleep Data',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // How computed
          if (m != null)
            HowComputedSection(
              explanation: SleepMetricsCalculator.explainComputation(m),
            ),
          const SizedBox(height: 16),

          // 7-day trend placeholder
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('7-Day Trend',
                    style: TextStyle(
                        color: Color(0xFF5C5A53),
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 80,
                  child: _buildMiniTrend(date),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricColumn(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: color, fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label,
            style: const TextStyle(color: Color(0xFF8A887F), fontSize: 11)),
      ],
    );
  }

  Widget _timePickerRow(
      String label, TimeOfDay time, ValueChanged<TimeOfDay> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(color: Color(0xFF5C5A53), fontSize: 14)),
        GestureDetector(
          onTap: () async {
            final picked = await showTimePicker(
              context: context,
              initialTime: time,
              builder: (ctx, child) => Theme(
                data: ThemeData.dark().copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: Colors.blueAccent,
                    surface: Color(0xFF1A1D24),
                  ),
                ),
                child: child!,
              ),
            );
            if (picked != null) onChanged(picked);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Color(0xFFE2DFD7)),
            ),
            child: Text(
              time.format(context),
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }

  Color _seColor(double se) {
    if (se >= 85) return Colors.greenAccent;
    if (se >= 75) return Colors.amberAccent;
    return Colors.redAccent;
  }

  Widget _buildMiniTrend(DateTime date) {
    final repo = ref.read(dailyEntryRepositoryProvider);
    final end = date;
    final start = date.subtract(const Duration(days: 6));
    final trendEntries =
        repo.listEntriesByDateRange(start, end, TrackerTypes.sleepTstMin);

    // Group by day
    final dayValues = <int, double>{};
    for (final e in trendEntries) {
      final day = e.date.day;
      dayValues[day] = e.value; // Use latest per day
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
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: 24,
              height: barHeight,
              decoration: BoxDecoration(
                color: isToday
                    ? Colors.blueAccent
                    : Colors.blueAccent.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d.weekday - 1],
              style: TextStyle(
                color: isToday ? Colors.white : Color(0xFF8A887F),
                fontSize: 9,
              ),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _saveSleep() async {
    final m = _metrics;
    if (m == null) return;

    final date = ref.read(todayDateProvider);
    final notifier = ref.read(healthEntriesProvider(date).notifier);

    // Persist all sleep metrics
    await notifier.addEntry(DailyEntry(
      date: date,
      trackerType: TrackerTypes.sleepTstMin,
      value: m.tstMinutes,
      unit: 'min',
      source: EntrySources.manual,
      meta: {
        'bedtime': m.bedtime.toIso8601String(),
        'waketime': m.waketime.toIso8601String()
      },
    ));
    await notifier.addEntry(DailyEntry(
      date: date,
      trackerType: TrackerTypes.sleepTibMin,
      value: m.tibMinutes,
      unit: 'min',
      source: EntrySources.manual,
    ));
    await notifier.addEntry(DailyEntry(
      date: date,
      trackerType: TrackerTypes.sleepSePct,
      value: m.sleepEfficiencyPct,
      unit: '%',
      source: EntrySources.manual,
    ));
    if (m.wasoMinutes > 0) {
      await notifier.addEntry(DailyEntry(
        date: date,
        trackerType: TrackerTypes.sleepWasoMin,
        value: m.wasoMinutes,
        unit: 'min',
        source: EntrySources.manual,
      ));
    }

    setState(() => _saved = true);
  }
}
