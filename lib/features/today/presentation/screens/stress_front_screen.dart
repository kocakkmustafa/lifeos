import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/logic/stress_index_calculator.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';

class StressFrontScreen extends ConsumerStatefulWidget {
  const StressFrontScreen({super.key});

  @override
  ConsumerState<StressFrontScreen> createState() => _StressFrontScreenState();
}

class _StressFrontScreenState extends ConsumerState<StressFrontScreen> {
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
    final sleepSeEntries = entries
        .where((e) => e.trackerType == TrackerTypes.sleepSePct)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final sleepTstEntries = entries
        .where((e) => e.trackerType == TrackerTypes.sleepTstMin)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    double? sleepSe =
        sleepSeEntries.isNotEmpty ? sleepSeEntries.first.value : null;
    double? sleepTst =
        sleepTstEntries.isNotEmpty ? sleepTstEntries.first.value : null;
    double? sleepDebt =
        sleepTst != null ? ((8 * 60 - sleepTst) / 60).clamp(0, 8) : null;

    // Training load from today's cardio + workout
    double trimpToday = 0;
    for (final e in entries) {
      if (e.trackerType == TrackerTypes.cardioMinutes) {
        trimpToday +=
            StressIndexCalculator.computeTRIMP(durationMinutes: e.value);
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
      title: 'Stress Index',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Score card
          GlassSection(
            child: Column(
              children: [
                // Big score
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _scoreColor(result.score).withValues(alpha: 0.3),
                        blurRadius: 20,
                        spreadRadius: -4,
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 100,
                        height: 100,
                        child: CircularProgressIndicator(
                          value: result.score / 100,
                          backgroundColor: Colors.white10,
                          color: _scoreColor(result.score),
                          strokeWidth: 6,
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${result.score}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold)),
                          Text('/100',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: _scoreColor(result.score).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: _scoreColor(result.score), width: 1),
                  ),
                  child: Text(result.label,
                      style: TextStyle(
                          color: _scoreColor(result.score),
                          fontWeight: FontWeight.bold)),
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
                const Text('Factor Breakdown',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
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
                const Text('Manual Inputs (Optional)',
                    style: TextStyle(
                        color: Color(0xFF5C5A53),
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
                const SizedBox(height: 12),
                _inputRow(
                    'HRV RMSSD (ms)',
                    _rmssd,
                    (v) => setState(() {
                          _rmssd = v;
                        })),
                _inputRow(
                    'Resting HR (bpm)',
                    _restingHR,
                    (v) => setState(() {
                          _restingHR = v;
                        })),
                _inputRow(
                    'NASA-TLX (0-100)',
                    _nasaTlx,
                    (v) => setState(() {
                          _nasaTlx = v;
                        })),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Save
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    hasSaved ? Colors.white24 : _scoreColor(result.score),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: hasSaved ? null : () => _save(result),
              child: Text(
                hasSaved ? 'Saved' : 'Save Stress Score',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // How computed
          HowComputedSection(
            explanation: StressIndexCalculator.explainComputation(result),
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
                  '${f.name}${f.available ? '' : ' (default)'}',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                'Raw: ${f.rawValue?.toStringAsFixed(1) ?? 'N/A'}',
                style: const TextStyle(color: Color(0xFF8A887F), fontSize: 11),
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
                    backgroundColor: Colors.white10,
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
                  style: TextStyle(
                      color: _factorColor(f.normalizedValue),
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'w=${f.weight.toStringAsFixed(2)}  norm=${f.normalizedValue.toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.white24, fontSize: 9),
          ),
        ],
      ),
    );
  }

  Widget _inputRow(
      String label, double? value, ValueChanged<double?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
              child: Text(label,
                  style: const TextStyle(color: Color(0xFF8A887F), fontSize: 13))),
          SizedBox(
            width: 100,
            child: TextField(
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: value?.toStringAsFixed(0) ?? '—',
                hintStyle:
                    TextStyle(color: Colors.white.withValues(alpha: 0.3)),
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
    final trendEntries =
        repo.listEntriesByDateRange(start, date, TrackerTypes.stressScore);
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
              width: 24,
              height: barHeight,
              decoration: BoxDecoration(
                color: isToday
                    ? _scoreColor(val.toInt())
                    : _scoreColor(val.toInt()).withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              ['M', 'T', 'W', 'T', 'F', 'S', 'S'][d.weekday - 1],
              style: TextStyle(
                  color: isToday ? Colors.white : Color(0xFF8A887F), fontSize: 9),
            ),
          ],
        );
      }),
    );
  }

  Future<void> _save(StressResult result) async {
    final date = ref.read(todayDateProvider);
    final notifier = ref.read(healthEntriesProvider(date).notifier);

    await notifier.addEntry(DailyEntry(
      date: date,
      trackerType: TrackerTypes.stressScore,
      value: result.score.toDouble(),
      unit: 'score',
      source: EntrySources.manual,
      meta: {
        'label': result.label,
        'weights': {
          'hrv': 0.35,
          'rhr': 0.20,
          'sleep': 0.20,
          'load': 0.15,
          'tlx': 0.10,
        },
      },
    ));

    // Persist component norms
    for (final f in result.factors) {
      String type;
      switch (f.name) {
        case 'HRV (RMSSD)':
          type = TrackerTypes.stressHrvNorm;
          break;
        case 'Resting HR':
          type = TrackerTypes.stressRhrNorm;
          break;
        case 'Sleep Debt':
          type = TrackerTypes.stressSleepNorm;
          break;
        case 'Training Load':
          type = TrackerTypes.stressLoadNorm;
          break;
        case 'Subjective (NASA-TLX)':
          type = TrackerTypes.stressTlxNorm;
          break;
        default:
          continue;
      }
      await notifier.addEntry(DailyEntry(
        date: date,
        trackerType: type,
        value: f.normalizedValue,
        source: EntrySources.manual,
        meta: {'rawValue': f.rawValue, 'weight': f.weight},
      ));
    }

    setState(() => _saved = true);
  }

  Color _scoreColor(int score) {
    if (score < 30) return Colors.greenAccent;
    if (score < 60) return Colors.amberAccent;
    return Colors.redAccent;
  }

  Color _factorColor(double norm) {
    if (norm < 0.3) return Colors.greenAccent;
    if (norm < 0.6) return Colors.amberAccent;
    return Colors.redAccent;
  }
}
