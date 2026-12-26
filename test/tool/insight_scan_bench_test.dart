// L2-222: the measuring program stays runnable and measures real work.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';

import '../../integration_test/insight_scan_bench_test.dart' as device;
import '../../test_driver/insight_scan_bench_files.dart';
import '../../tool/bench/insight_scan_bench.dart';

void main() {
  test('synthetic series are deterministic and the scan finds the built '
      'relations', () async {
    const size = BenchSize(6, 60);
    expect(syntheticSeries(size), syntheticSeries(size));
    final r = await measure(size, runs: 1);
    // m2 and m5 are built from the metric before them a day later.
    expect(r.cards, 2);
    expect(r.tests, 6 * 5 ~/ 2 + 6 * 5 * 7);
    expect(r.scanUs, hasLength(1));
    expect(r.familyUs, hasLength(1));
  });

  test('the measured family is the family the scan uses', () {
    const size = BenchSize(6, 60);
    final byKind = syntheticSeries(size);
    final kinds = byKind.keys.toList();
    final mine = confidenceFamily(kinds, byKind);
    final engine = BrainInsightService.confidenceFamilyForLags(
      kinds,
      byKind,
      kInsightLags,
    ).values.toList();
    expect(mine, hasLength(engine.length));
    for (var i = 0; i < mine.length; i++) {
      expect(
        (mine[i].n, mine[i].lag, mine[i].rho, mine[i].q, mine[i].level),
        (
          engine[i].n,
          engine[i].lag,
          engine[i].rho,
          engine[i].q,
          engine[i].level,
        ),
        reason: 'test $i',
      );
    }
  });

  test('sizes parse as metrics:days', () {
    final s = BenchSize.parse('12:365');
    expect((s.kinds, s.days), (12, 365));
    expect(() => BenchSize.parse('12'), throwsFormatException);
  });

  test('the device sizes give the counts the device round checks', () async {
    final got = [
      for (final size in device.deviceSizes) await measure(size, runs: 1),
    ];
    expect([for (final r in got) r.cards], device.expectedCards);
    expect([for (final r in got) r.tests], device.expectedTests);
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('the report keeps every run and the table of the program', () {
    final r = BenchResult(
      const BenchSize(6, 90),
      [3000, 1000, 2000],
      [500, 700, 600],
      2,
      225,
    );
    final report = benchReport([r], 'profile (AOT)', 3);
    expect(report['mode'], 'profile (AOT)');
    expect(report['runs'], 3);
    final size = (report['sizes']! as List).single as Map;
    expect(size['scan_us'], [3000, 1000, 2000]);
    expect(size['family_us'], [500, 700, 600]);
    expect(size['scan_ms_median'], '2.0');
    expect(
      (size['metrics'], size['days'], size['cards'], size['tests']),
      (6, 90, 2, 225),
    );
    // The program's own header, word for word as before the runner.
    expect(report['table'], [
      '| metrics | days | tests | cards | scan ms median | scan ms min '
          '| family ms median | family share (separate run, approx.) |',
      '|---|---|---|---|---|---|---|---|',
      '| 6 | 90 | 225 | 2 | 2.0 | 1.0 | 0.6 | 30 % |',
    ]);
    expect(benchLine(r, 'AOT', csv: true), 'AOT,6,90,225,2,2.0,1.0,0.6');
    expect(
      '${report['title']}',
      matches(
        RegExp(
          r'^# connection scan · profile \(AOT\) · Dart \S+ · \S+ .+ · '
          r'\d+ cores · runs 3 \(median, min\)$',
        ),
      ),
    );
  });

  test('the driver writes the numbers to a JSON and a Markdown file', () async {
    final dir = await Directory.systemTemp.createTemp('bench_files');
    addTearDown(() => dir.delete(recursive: true));
    final r = BenchResult(const BenchSize(6, 90), [1000], [500], 2, 225);
    final report = benchReport([r], 'debug (JIT, not a speed number)', 1);
    final files = await writeBenchFiles(
      {'insight_scan_bench': report},
      dir,
      now: DateTime.utc(2026, 12, 25, 9, 30, 5),
    );
    expect(files.map((f) => f.uri.pathSegments.last), [
      'insight_scan_bench_2026-12-25T09-30-05.json',
      'insight_scan_bench_2026-12-25T09-30-05.md',
    ]);
    final json = jsonDecode(await files[0].readAsString()) as Map;
    expect(json['measured_at_utc'], '2026-12-25T09:30:05.000Z');
    expect(json['mode'], 'debug (JIT, not a speed number)');
    expect((json['sizes'] as List).single['scan_us'], [1000]);
    final md = await files[1].readAsString();
    expect(md, contains('| 6 | 90 | 225 | 2 | 1.0 | 1.0 | 0.5 | 50 % |'));
    expect(md, contains('measured at 2026-12-25T09:30:05.000Z (UTC)'));
    await expectLater(
      writeBenchFiles({'other': 1}, dir),
      throwsA(isA<StateError>()),
    );
  });
}
