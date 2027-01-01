// L2-222: the connection scan runs in a background isolate, with the results
// of the direct call, and nothing of an old account outlives a change.
import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/rust/rust_core.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/insights/insight_confidence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/insight_series_source.dart';
import 'package:lifeos/features/brain/domain/insight_service.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/brain/insight_scan_runner.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/settings/mcp_snapshot_source.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';

import '../../../tool/bench/insight_scan_bench.dart'
    show BenchSize, syntheticSeries;

List<Object?> _confidence(LagTestResult? c) => [
  c?.n,
  c?.lag,
  c?.status,
  c?.rho,
  c?.p,
  c?.q,
  c?.level,
  c?.signConflict,
];

/// Every field of a scan, in order.
List<Object?> _all(InsightScan scan) => [
  for (final i in scan.insights)
    [
      i.metricA,
      i.metricB,
      i.r,
      i.n,
      i.verdict,
      i.note,
      i.firstDay,
      i.lastDay,
      i.lagDays,
      i.ciLow,
      i.ciHigh,
      i.meanBWhenAHigh,
      i.meanBWhenALow,
      i.highDays,
      i.lowDays,
      i.crossesFinance,
      ..._confidence(i.confidence),
    ],
  for (final p in scan.pending) [p.metricA, p.metricB, p.n, p.daysNeeded],
];

InsightScanRequest _request(
  Map<String, Map<String, double>> series, {
  Map<String, LifeDomain> domains = const {},
}) => (kinds: series.keys.toList(), byKindDay: series, domains: domains);

/// A series that counts how often its entries are walked on this isolate.
/// The copy a background isolate gets counts for itself.
class _Watched extends MapBase<String, double> {
  _Watched(this._inner);
  final Map<String, double> _inner;
  static int walks = 0;

  @override
  Iterable<String> get keys {
    walks++;
    return _inner.keys;
  }

  @override
  int get length => _inner.length;
  @override
  double? operator [](Object? key) => _inner[key];
  @override
  void operator []=(String key, double value) => _inner[key] = value;
  @override
  void clear() => _inner.clear();
  @override
  double? remove(Object? key) => _inner.remove(key);
}

/// Memory that only records whether relations were offered to it.
class _Memory extends MemoryFactsService {
  int syncs = 0;
  @override
  List<MemoryFact> all() => const [];
  @override
  List<MemoryFact>? snapshotIfAvailable() => const [];
  @override
  Set<String> decidedDerivedIds() => const {};
  @override
  Future<int> syncDerived(
    List<MemoryFact> derived, {
    bool Function(MemoryFact fact)? hold,
  }) async {
    syncs++;
    return 0;
  }
}

class _NoRoutines implements RoutineRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A store with sixteen days of sleep and mood that move together.
Future<BrainStore> _store() async {
  final store = BrainStore.memory();
  const pattern = [6.0, 7.0, 8.0, 5.0, 9.0, 7.0];
  for (final kind in ['sleep', 'mood']) {
    for (var d = 1; d <= 16; d++) {
      final at = DateTime(2026, 5, d, 21);
      await store.session.repository.upsertCell(
        Cell(
          id: '$kind-$d',
          family: CellFamily.measurement,
          domain: LifeDomain.health,
          kind: kind,
          label: kind,
          occurredAt: at,
          recordedAt: at,
          provenance: Provenance.userStated,
          data: {'value': pattern[(d - 1) % 6]},
        ),
      );
    }
  }
  return store;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => ScopeService.setCurrentUserId(null));

  test('the background scan gives what the direct call gives', () async {
    final all = syntheticSeries(const BenchSize(9, 200));
    // One short series, for the "so many days more" part.
    all['short'] = Map.fromEntries(all['m0']!.entries.take(9));
    final domains = {'m1': LifeDomain.finance, 'm2': LifeDomain.health};
    final direct = await BrainInsightService(
      InMemoryBrainRepository(),
      series: FixedInsightSeriesSource(all),
    ).scanV2(all.keys.toList(), domains: domains);
    expect(direct.insights, isNotEmpty);
    expect(direct.pending, isNotEmpty);

    final request = _request(all, domains: domains);
    expect(_all(await scanInsightsInBackground(request)), _all(direct));
    expect(_all(await scanInsightsHere(request)), _all(direct));
  });

  test('the calculation does not run on the calling isolate', () async {
    final series = {
      for (final e in syntheticSeries(const BenchSize(3, 60)).entries)
        e.key: _Watched(e.value),
    };
    _Watched.walks = 0;
    await scanInsightsHere(_request(series));
    expect(_Watched.walks, greaterThan(0));
    _Watched.walks = 0;
    await scanInsightsInBackground(_request(series));
    expect(_Watched.walks, 0);
  });

  test('the app uses the background scan', () {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(insightScanRunnerProvider), same(scanInsightsInBackground));
  });

  test('an error in the isolate is the error of the direct call', () async {
    // Reading this series fails on whichever isolate calculates.
    final series = {
      for (final k in ['a', 'b']) k: _Broken(),
    };
    Future<Object> errorOf(InsightScanRunner run) async {
      try {
        await run(_request(series));
      } catch (e) {
        return e;
      }
      return 'no error';
    }

    final here = await errorOf(scanInsightsHere);
    final there = await errorOf(scanInsightsInBackground);
    expect(here, isA<FormatException>());
    expect(there, isA<FormatException>());
    expect('$there', '$here');
  });

  for (final change in ['account', 'erase']) {
    test('$change while the scan runs: the old result reaches neither the '
        'screen nor the memory', () async {
      ScopeService.setCurrentUserId('acct-a');
      final store = await _store();
      final memory = _Memory();
      final started = Completer<InsightScanRequest>();
      final gate = Completer<void>();
      var runs = 0;
      final c = ProviderContainer(
        overrides: [
          brainStoreProvider.overrideWithValue(store),
          memoryFactsServiceProvider.overrideWithValue(memory),
          insightScanRunnerProvider.overrideWithValue((request) async {
            if (runs++ > 0) return scanInsightsHere(request);
            started.complete(request);
            await gate.future;
            return scanInsightsHere(request);
          }),
        ],
      );
      addTearDown(c.dispose);
      final shown = <AsyncValue<BrainInsightsView>>[];
      c.listen(brainCrossMetricInsightsProvider, (_, now) => shown.add(now));
      final request = await started.future;
      expect(request.byKindDay['sleep'], hasLength(16));

      if (change == 'account') {
        ScopeService.setCurrentUserId('acct-b');
      } else {
        await c.read(brainSessionProvider.notifier).erase();
      }
      gate.complete();
      await pumpEventQueue();

      final view = await c.read(brainCrossMetricInsightsProvider.future);
      await pumpEventQueue();
      expect(view.insights, isEmpty);
      expect(view.series, isEmpty);
      for (final s in shown) {
        expect(s.value?.insights ?? const [], isEmpty);
      }
      // One sync, that of the new (empty) records.
      expect(memory.syncs, lessThanOrEqualTo(1));
    });
  }

  for (final change in ['account', 'erase']) {
    for (final at in [1, 2]) {
      test(
        '$change during scan $at of the external summary: no summary',
        () async {
          ScopeService.setCurrentUserId('acct-a');
          final store = await _store();
          final now = DateTime.now();
          for (final (kind, domain) in [
            ('reading', LifeDomain.education),
            ('screen_time', LifeDomain.life),
          ]) {
            for (var d = 0; d < 5; d++) {
              final day = DateTime(now.year, now.month, now.day - d, 12);
              await store.session.repository.upsertCell(
                Cell(
                  id: '$kind-$d',
                  family: CellFamily.measurement,
                  domain: domain,
                  kind: kind,
                  label: kind,
                  occurredAt: day,
                  recordedAt: day,
                  provenance: Provenance.userStated,
                  data: {'value': 10 + d, 'source': 'quick_capture'},
                ),
              );
            }
          }
          final started = Completer<void>();
          final gate = Completer<void>();
          var runs = 0;
          final c = ProviderContainer(
            overrides: [
              brainStoreProvider.overrideWithValue(store),
              memoryFactsServiceProvider.overrideWithValue(_Memory()),
              routineRepositoryProvider.overrideWithValue(_NoRoutines()),
              mcpLocalizationsProvider.overrideWithValue(
                lookupAppLocalizations(const Locale('en')),
              ),
              insightScanRunnerProvider.overrideWithValue((request) async {
                if (++runs == at) {
                  started.complete();
                  await gate.future;
                }
                return scanInsightsHere(request);
              }),
            ],
          );
          addTearDown(c.dispose);
          Object? result;
          final done = c
              .read(mcpPreviewProvider)({
                McpCategory.education,
                McpCategory.life,
              }, 7)
              .then<void>((p) => result = p, onError: (Object e) => result = e);
          await started.future.timeout(
            const Duration(seconds: 5),
            onTimeout: () => fail('scan $at never began: $result'),
          );
          if (change == 'account') {
            ScopeService.setCurrentUserId('acct-b');
          } else {
            await c.read(brainSessionProvider.notifier).erase();
          }
          gate.complete();
          // It ends; the screen is not left waiting.
          await done.timeout(
            const Duration(seconds: 5),
            onTimeout: () => fail('the summary never ended'),
          );
          expect(result, isA<BrainOperationCancelled>());
        },
      );
    }
  }

  test(
    'without a change the result is shown and offered to the memory',
    () async {
      final memory = _Memory();
      final c = ProviderContainer(
        overrides: [
          brainStoreProvider.overrideWithValue(await _store()),
          memoryFactsServiceProvider.overrideWithValue(memory),
        ],
      );
      addTearDown(c.dispose);
      final view = await c.read(brainCrossMetricInsightsProvider.future);
      expect(view.insights, hasLength(1));
      await pumpEventQueue();
      expect(memory.syncs, 1);
    },
  );

  testWidgets('a failed scan shows the error block', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          insightScanRunnerProvider.overrideWithValue(
            (_) async => throw StateError('scan'),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BrainInsightsScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(FailureDetailBlock), findsWidgets);
  });

  test('the scan takes its statistical part from the given function', () {
    final series = syntheticSeries(const BenchSize(6, 60));
    final kinds = series.keys.toList();
    var asked = 0;
    InsightScan scan(ConfidenceFamily family) =>
        BrainInsightService.scanSeries(kinds, series, family: family);

    final same = scan((days, lags) {
      asked++;
      expect(days, hasLength(kinds.length));
      expect(lags, kInsightLags);
      return confidenceFamilyOf(days, lags);
    });
    expect(asked, 1);
    expect(same.insights, isNotEmpty);
    expect(_all(same), _all(BrainInsightService.scanSeries(kinds, series)));

    // No test passes: no card, whatever the scan itself counts.
    final none = scan(
      (days, lags) => [
        for (final t in confidenceFamilyOf(days, lags))
          LagTestResult(n: t.n, lag: t.lag, status: t.status),
      ],
    );
    expect(none.insights, isEmpty);
  });

  // Last: a core that runs stays the running one of this isolate.
  test('Rust fails beside the screen: the Dart result, and the reason in the '
      'log', () async {
    final log = <String>[];
    Future<void> ok(String _) async {}
    final core = RustCore(
      library: '/no-such-dir/liblifeos_rust.so',
      preload: ok,
      connect: ok,
      log: log.add,
    );
    expect(await core.start(), RustCoreState.ready);

    final request = _request(syntheticSeries(const BenchSize(6, 60)));
    final direct = await scanInsightsHere(request);
    expect(direct.insights, isNotEmpty);
    expect(_all(await scanInsightsInBackground(request)), _all(direct));
    expect(log, [
      'insight scan: Rust core not in use, Dart code active: notLoaded '
          '(ArgumentError)',
    ]);
  });
}

/// Twenty days long, and unreadable.
class _Broken extends MapBase<String, double> {
  @override
  Iterable<String> get keys => throw const FormatException('unreadable');
  @override
  int get length => 20;
  @override
  double? operator [](Object? key) => throw const FormatException('unreadable');
  @override
  void operator []=(String key, double value) {}
  @override
  void clear() {}
  @override
  double? remove(Object? key) => null;
}
