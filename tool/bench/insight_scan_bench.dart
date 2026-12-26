// L2-222: repeatable measurement of the slowest calculation of the app, the
// connection scan (BrainInsightService.scanV2: every pair of metrics × lags
// 0..7, Pearson + Spearman + BH-FDR over the whole family).
//
// Plain Dart, no Flutter: the engine and the confidence core compile as a
// normal program. Numbers are from the machine it runs on and are named as
// such; they say nothing about heat, battery or a real phone.
//
//   dart compile exe tool/bench/insight_scan_bench.dart -o /tmp/insight_bench
//   /tmp/insight_bench                      # AOT, closest to a release app
//   dart run tool/bench/insight_scan_bench.dart --runs 3   # JIT, quick look
//
// Options: --runs N (measured runs per size, default 7), --sizes K:D,K:D
// (metrics:days, default 6:90,12:90,12:365,24:365,12:1095,24:1095),
// --csv (one machine-readable line per size).
import 'dart:io';

import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/insight_series_source.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';

/// The scan reads only from [FixedInsightSeriesSource]; the repository is
/// never asked (the real one pulls in Flutter, which a plain program lacks).
class _UnusedRepository implements BrainRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('the bench reads fixed series only');
}

/// One measured size: [kinds] metrics with up to [days] days each.
class BenchSize {
  const BenchSize(this.kinds, this.days);
  final int kinds;
  final int days;

  static BenchSize parse(String s) {
    final p = s.split(':');
    if (p.length != 2) throw FormatException('size must be K:D, got $s');
    return BenchSize(int.parse(p[0]), int.parse(p[1]));
  }

  @override
  String toString() => '$kinds:$days';
}

/// Result of one size: timings in microseconds and what the scan found.
class BenchResult {
  BenchResult(this.size, this.scanUs, this.familyUs, this.cards, this.tests);
  final BenchSize size;
  final List<int> scanUs;
  final List<int> familyUs;

  /// Cards of the last scan; the same on every run (deterministic data).
  final int cards;

  /// Number of (pair × lag) tests in the family.
  final int tests;
}

/// Deterministic synthetic series: values 1..20 from a linear congruential
/// generator, about one day in five left out (not mentioned), and every third
/// metric related to the one before it a day later, so the scan has real work
/// (cards) and not only silent pairs.
Map<String, Map<String, double>> syntheticSeries(BenchSize size) {
  var x = 12345;
  int next() => x = (1103515245 * x + 12345) % 2147483648;
  // Calendar days by the date constructor (no 24-hour steps across a DST change).
  final byKind = <String, Map<String, double>>{};
  for (var k = 0; k < size.kinds; k++) {
    final series = <String, double>{};
    for (var d = 0; d < size.days; d++) {
      if ((next() >> 16) % 5 == 0) continue;
      final day = insightDayKey(DateTime(2025, 1, 1 + d));
      final prev = byKind['m${k - 1}'];
      final prevDay = insightDayKey(DateTime(2025, 1, d));
      final v = k % 3 == 2 && prev != null && prev.containsKey(prevDay)
          ? 2 * prev[prevDay]! + 1
          : 1.0 + (next() >> 16) % 20;
      series[day] = v;
    }
    byKind['m$k'] = series;
  }
  return byKind;
}

/// The confidence family alone, built from the public core the way the scan
/// builds it: same-day pairs once, lagged pairs both ways, BH-FDR over all.
List<LagTestResult> confidenceFamily(
  List<String> kinds,
  Map<String, Map<String, double>> byKind,
) {
  final days = {for (final k in kinds) k: DaySeries.of(byKind[k]!)};
  final tests = <LagTestResult>[];
  for (var i = 0; i < kinds.length; i++) {
    for (var j = 0; j < kinds.length; j++) {
      if (i == j) continue;
      for (final lag in kInsightLags) {
        if (lag == 0 && i > j) continue;
        tests.add(assessLagDays(days[kinds[i]]!, days[kinds[j]]!, lag));
      }
    }
  }
  return applyFdr(tests);
}

Future<BenchResult> measure(BenchSize size, {int runs = 7}) async {
  final byKind = syntheticSeries(size);
  final kinds = byKind.keys.toList();
  final svc = BrainInsightService(
    _UnusedRepository(),
    series: FixedInsightSeriesSource(byKind),
  );
  final scanUs = <int>[];
  final familyUs = <int>[];
  var cards = 0;
  var tests = 0;
  // Two warm-up runs (JIT compiles, caches fill); then the measured runs.
  for (var i = 0; i < runs + 2; i++) {
    final sw = Stopwatch()..start();
    final scan = await svc.scanV2(kinds);
    sw.stop();
    final fw = Stopwatch()..start();
    final family = confidenceFamily(kinds, byKind);
    fw.stop();
    cards = scan.insights.length;
    tests = family.length;
    if (i >= 2) {
      scanUs.add(sw.elapsedMicroseconds);
      familyUs.add(fw.elapsedMicroseconds);
    }
  }
  return BenchResult(size, scanUs, familyUs, cards, tests);
}

int median(List<int> v) {
  final s = [...v]..sort();
  return s[s.length ~/ 2];
}

String ms(int us) => (us / 1000).toStringAsFixed(1);

/// The mode of this program: AOT (compiled exe) or JIT (`dart run`).
String get mode =>
    const bool.fromEnvironment('dart.vm.product') ? 'AOT' : 'JIT';

/// First line of every report: mode, Dart, system, cores and runs.
String benchTitle(String mode, int runs) =>
    '# connection scan · $mode · Dart ${Platform.version.split(' ').first} · '
    '${Platform.operatingSystem} ${Platform.operatingSystemVersion} · '
    '${Platform.numberOfProcessors} cores · runs $runs (median, min)';

const benchTableHead = [
  '| metrics | days | tests | cards | scan ms median | scan ms min '
      '| family ms median | family share (separate run, approx.) |',
  '|---|---|---|---|---|---|---|---|',
];

/// One size as a table line, or as one CSV line beginning with [mode].
String benchLine(BenchResult r, String mode, {bool csv = false}) {
  final scan = median(r.scanUs);
  final fam = median(r.familyUs);
  final min = r.scanUs.reduce((a, b) => a < b ? a : b);
  final share = scan == 0 ? 0 : (100 * fam / scan).round().clamp(0, 100);
  final size = r.size;
  return csv
      ? '$mode,${size.kinds},${size.days},${r.tests},${r.cards},'
            '${ms(scan)},${ms(min)},${ms(fam)}'
      : '| ${size.kinds} | ${size.days} | ${r.tests} | ${r.cards} '
            '| ${ms(scan)} | ${ms(min)} | ${ms(fam)} | $share % |';
}

/// Every number of a run, for a file: no judgement, only what was measured.
Map<String, Object> benchReport(
  List<BenchResult> results,
  String mode,
  int runs,
) => {
  'title': benchTitle(mode, runs),
  'mode': mode,
  'runs': runs,
  'sizes': [
    for (final r in results)
      {
        'metrics': r.size.kinds,
        'days': r.size.days,
        'tests': r.tests,
        'cards': r.cards,
        'scan_us': r.scanUs,
        'family_us': r.familyUs,
        'scan_ms_median': ms(median(r.scanUs)),
      },
  ],
  'table': [...benchTableHead, for (final r in results) benchLine(r, mode)],
};

Future<void> main(List<String> args) async {
  var runs = 7;
  var sizes = '6:90,12:90,12:365,24:365,12:1095,24:1095'
      .split(',')
      .map(BenchSize.parse)
      .toList();
  var csv = false;
  for (var i = 0; i < args.length; i++) {
    switch (args[i]) {
      case '--runs':
        runs = int.parse(args[++i]);
        if (runs < 1) {
          stderr.writeln('--runs must be at least 1');
          exitCode = 64;
          return;
        }
      case '--sizes':
        sizes = args[++i].split(',').map(BenchSize.parse).toList();
      case '--csv':
        csv = true;
      default:
        stderr.writeln('unknown option ${args[i]}');
        exitCode = 64;
        return;
    }
  }
  stdout.writeln(benchTitle(mode, runs));
  if (!csv) {
    for (final l in benchTableHead) {
      stdout.writeln(l);
    }
  }
  for (final size in sizes) {
    stdout.writeln(benchLine(await measure(size, runs: runs), mode, csv: csv));
  }
}
