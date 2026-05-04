import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'package:lifeos/core/libraries/lab_reference_ranges_library.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/models/health/lab_panel.dart';
import 'package:lifeos/domain/models/health/lab_result.dart';
import 'package:lifeos/features/health/repositories/lab_results_repository.dart';

class _MockPathProvider extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  @override
  Future<String?> getApplicationSupportPath() async {
    return Directory.systemTemp.createTempSync().path;
  }
}

LabResult _r({
  required String id,
  required String markerId,
  required double value,
  required DateTime date,
  String unit = 'mg/dL',
  String? panelId,
  String? status,
}) {
  final now = DateTime.now();
  return LabResult(
    id: id,
    sampleDate: date,
    markerId: markerId,
    value: value,
    unit: unit,
    panelId: panelId,
    status: status,
    deviceId: 'test-device',
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late LabResultsRepository repo;

  setUpAll(() async {
    PathProviderPlatform.instance = _MockPathProvider();
    final dir = await getApplicationSupportDirectory();
    Hive.init(dir.path);
    await HiveService.initForTesting(dir.path);
  });

  setUp(() async {
    repo = LabResultsRepository();
    // Clear state between tests — Hive boxes persist for the test process.
    for (final p in repo.allPanels()) {
      await repo.deletePanel(p.id);
    }
    // Wipe orphan results that have no panel.
    for (final m in {
      'hba1c',
      'crp_hs',
      'fasting_glucose',
      'ldl_cholesterol',
      'hdl_cholesterol',
      'total_cholesterol',
      'ferritin',
    }) {
      for (final r in repo.historyForMarker(m)) {
        await repo.deleteResult(r.id);
      }
    }
  });

  group('LabResultsRepository — CRUD', () {
    test('addResult persists and computes status from library', () async {
      final r = _r(
        id: 'r-hba1c-1',
        markerId: 'hba1c',
        value: 6.7,
        date: DateTime(2026, 4, 15),
        unit: '%',
      );
      await repo.addResult(r, userSex: 'M', userAge: 35);

      final latest = repo.latestForMarker('hba1c');
      expect(latest, isNotNull);
      expect(latest!.value, 6.7);
      expect(latest.status, LabStatus.high.name);
    });

    test('historyForMarker returns newest → oldest', () async {
      await repo.addResult(_r(
          id: 'h1',
          markerId: 'ldl_cholesterol',
          value: 110,
          date: DateTime(2026, 1, 1),
          unit: 'mg/dL'));
      await repo.addResult(_r(
          id: 'h2',
          markerId: 'ldl_cholesterol',
          value: 95,
          date: DateTime(2026, 4, 1),
          unit: 'mg/dL'));

      final history = repo.historyForMarker('ldl_cholesterol');
      expect(history.length, 2);
      expect(history.first.value, 95); // newest first
      expect(history.last.value, 110);
    });

    test('deleteResult removes a single reading', () async {
      await repo.addResult(_r(
          id: 'd1',
          markerId: 'ferritin',
          value: 50,
          date: DateTime(2026, 4, 1),
          unit: 'ng/mL'));
      expect(repo.latestForMarker('ferritin'), isNotNull);
      await repo.deleteResult('d1');
      expect(repo.latestForMarker('ferritin'), null);
    });
  });

  group('LabResultsRepository — panel cascade', () {
    test('deletePanel removes panel and all linked results', () async {
      final now = DateTime.now();
      final panel = LabPanel(
        id: 'p1',
        sampleDate: DateTime(2026, 4, 1),
        panelType: 'lipid',
        resultIds: ['p1-r1', 'p1-r2'],
        deviceId: 'test',
        createdAt: now,
        updatedAt: now,
      );
      await repo.addPanel(panel);
      await repo.addResult(_r(
        id: 'p1-r1',
        markerId: 'total_cholesterol',
        value: 180,
        date: DateTime(2026, 4, 1),
        panelId: 'p1',
      ));
      await repo.addResult(_r(
        id: 'p1-r2',
        markerId: 'hdl_cholesterol',
        value: 55,
        date: DateTime(2026, 4, 1),
        panelId: 'p1',
      ));

      expect(repo.resultsForPanel('p1').length, 2);
      await repo.deletePanel('p1');
      expect(repo.resultsForPanel('p1').isEmpty, true);
      expect(repo.allPanels().any((p) => p.id == 'p1'), false);
    });
  });

  group('LabResultsRepository — trend computation', () {
    test('returns insufficient when < 2 points', () async {
      await repo.addResult(_r(
          id: 't0',
          markerId: 'crp_hs',
          value: 1.5,
          date: DateTime(2026, 1, 1),
          unit: 'mg/L'));
      final trend = repo.computeTrend('crp_hs');
      expect(trend.sampleSize, 0);
      expect(trend.direction, 'flat');
    });

    test('detects upward trend with positive slope', () async {
      await repo.addResult(_r(
          id: 't1',
          markerId: 'fasting_glucose',
          value: 95,
          date: DateTime(2026, 1, 1),
          unit: 'mg/dL'));
      await repo.addResult(_r(
          id: 't2',
          markerId: 'fasting_glucose',
          value: 105,
          date: DateTime(2026, 4, 1),
          unit: 'mg/dL'));
      final trend = repo.computeTrend('fasting_glucose');
      expect(trend.sampleSize, 2);
      expect(trend.direction, 'up');
      expect(trend.slopePerDay, greaterThan(0));
      expect(trend.percentChange, closeTo(10.5, 0.5));
    });
  });

  group('LabResultsRepository — service input helpers', () {
    test('latestLabValuesAsMap collects only present markers', () async {
      await repo.addResult(_r(
          id: 'm1',
          markerId: 'hba1c',
          value: 5.5,
          date: DateTime(2026, 4, 1),
          unit: '%'));
      await repo.addResult(_r(
          id: 'm2',
          markerId: 'crp_hs',
          value: 0.8,
          date: DateTime(2026, 4, 1),
          unit: 'mg/L'));
      final map = repo.latestLabValuesAsMap(
          markerIds: {'hba1c', 'crp_hs', 'fasting_glucose'});
      expect(map, containsPair('hba1c', 5.5));
      expect(map, containsPair('crp_hs', 0.8));
      expect(map.containsKey('fasting_glucose'), false);
    });

    test('markerHistoryRecords returns chronological records', () async {
      await repo.addResult(_r(
          id: 'h_a',
          markerId: 'ldl_cholesterol',
          value: 130,
          date: DateTime(2026, 1, 1),
          unit: 'mg/dL'));
      await repo.addResult(_r(
          id: 'h_b',
          markerId: 'ldl_cholesterol',
          value: 110,
          date: DateTime(2026, 3, 1),
          unit: 'mg/dL'));
      final records = repo.markerHistoryRecords('ldl_cholesterol');
      expect(records.length, greaterThanOrEqualTo(2));
      // Newest first (mirrors historyForMarker order).
      expect(records.first.value, 110);
    });
  });
}
