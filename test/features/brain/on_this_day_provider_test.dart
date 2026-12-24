// L2-097: the On This Day card reads the one memory category switch of
// L2-096; health and finance stay hidden until the person turns them on.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/presentation/on_this_day_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;

  String keyOf(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_097_');
    ScopeService.setCurrentUserId(null);
    await HiveService.initForTesting(dir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  ProviderContainer container() {
    // A fixed day: 29 February has no twin, the card reads 28 February.
    final now = DateTime(2028, 2, 29, 23, 59);
    final key = keyOf(DateTime(2027, 2, 28));
    final view = BrainInsightsView(
      insights: const [],
      labels: const {},
      domains: const {},
      series: const {},
      byKindDay: {
        'sleep': {key: 7},
        'spend': {key: 40},
        'reading': {key: 20},
        'mood': {key: 3},
        'routine_pills': {key: 1},
      },
      routineKinds: const {'routine_pills'},
      kindAreas: const {
        'sleep': {LifeDomain.health},
        'spend': {LifeDomain.finance},
        'reading': {LifeDomain.education},
        'mood': {LifeDomain.health},
        'routine_pills': {LifeDomain.life},
      },
    );
    final c = ProviderContainer(
      overrides: [
        brainCrossMetricInsightsProvider.overrideWith((ref) async => view),
        onThisDayClockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('unanswered = off: only the area that is not sensitive', () async {
    SharedPreferences.setMockInitialValues({});
    final r = (await container().read(onThisDayProvider.future))!;
    expect(r.metrics, {'reading': 20.0});
    expect(r.feelings, isEmpty);
  });

  test('switched off by the person: still hidden', () async {
    SharedPreferences.setMockInitialValues({
      MemoryCategoryPreferences.key('health'): false,
      MemoryCategoryPreferences.key('finance'): false,
    });
    final r = (await container().read(onThisDayProvider.future))!;
    expect(r.metrics, {'reading': 20.0});
  });

  test('turned on by the person: that area, and the card follows the '
      'switch', () async {
    SharedPreferences.setMockInitialValues({
      MemoryCategoryPreferences.key('health'): true,
    });
    final c = container();
    final sub = c.listen(onThisDayProvider, (_, _) {});
    addTearDown(sub.close);
    var r = (await c.read(onThisDayProvider.future))!;
    expect(r.metrics, {'reading': 20.0, 'routine_pills': 1.0, 'sleep': 7.0});
    expect(r.feelings, {'mood': 3.0});

    await c
        .read(memoryCategoryPreferencesProvider.notifier)
        .setEnabled('finance', true);
    r = (await c.read(onThisDayProvider.future))!;
    expect(r.metrics, {
      'reading': 20.0,
      'routine_pills': 1.0,
      'sleep': 7.0,
      'spend': 40.0,
    });

    await c
        .read(memoryCategoryPreferencesProvider.notifier)
        .setEnabled('health', false);
    r = (await c.read(onThisDayProvider.future))!;
    expect(r.metrics, {'reading': 20.0, 'spend': 40.0});
    expect(r.feelings, isEmpty);
  });
}
