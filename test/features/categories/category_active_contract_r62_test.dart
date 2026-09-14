import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/categories/category_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

// Independent public contract table: deletion wins; explicit activity is
// applied in either direction; absent activity preserves the stored state.
// Columns are isDeleted, isActive, expected from active, expected from archived.
const _contract = <(bool?, bool?, bool, bool)>[
  (true, true, true, true),
  (true, false, true, true),
  (true, null, true, true),
  (false, true, false, false),
  (false, false, true, true),
  (false, null, false, true),
  (null, true, false, false),
  (null, false, true, true),
  (null, null, false, true),
];

class _StoredFixture {
  _StoredFixture(this.id, this.otherId)
    : targetBefore = HiveService.readTracker(id)!,
      otherBefore = jsonEncode(HiveService.readTracker(otherId)),
      entriesBefore = jsonEncode(HiveService.readTrackerEntries()),
      plansBefore = jsonEncode(HiveService.readTrackerPlans());

  final String id;
  final String otherId;
  final Map<String, dynamic> targetBefore;
  final String otherBefore;
  final String entriesBefore;
  final String plansBefore;

  static Future<_StoredFixture> seed({
    required bool archived,
    bool richMetadata = true,
  }) async {
    expect(SyncService.isEnabled, isFalse);
    final id = await TrackerWriter.createTracker(
      title: 'Activity contract',
      unit: 'count',
      icon: Icons.category.codePoint.toString(),
      colorHex: '#5B8DEF',
      valueType: TrackerValueType.boolean,
      scaleMin: 1,
      scaleMax: 9,
      sortOrder: 7,
      pinnedRank: richMetadata ? 2 : null,
      targetValue: richMetadata ? 3 : null,
      targetDirection: richMetadata ? 'atMost' : 'atLeast',
      aggregation: richMetadata ? 'avg' : 'sum',
    );
    final otherId = await CategoryWriter.createCategory(
      title: 'Untouched category',
      unit: 'count',
    );
    // Seed the precondition through the canonical writer, not the adapter
    // under test or setCategoryActive (the separate control path below).
    await TrackerWriter.updateTracker(
      id: id,
      title: 'Activity contract',
      isArchived: archived,
    );
    for (final trackerId in [id, otherId]) {
      await TrackerEntryWriter.addEntryWithId(
        trackerId: trackerId,
        occurredAt: DateTime(2026, 9, 8, 9),
        valueBool: true,
        note: 'Protected entry',
        meta: {'source': 'r62-synthetic-fixture'},
      );
      await TrackerPlanWriter.upsertPlan(
        trackerId: trackerId,
        cadence: PlanCadence.weekly,
        title: 'Protected plan',
        body: 'Keep this plan unchanged',
      );
    }
    expect(HiveService.readTracker(id)!['isArchived'], archived);
    return _StoredFixture(id, otherId);
  }

  void expectStored({required bool archived}) {
    final raw = HiveService.readTracker(id)!;
    expect(raw['id'], targetBefore['id']);
    expect(raw['createdAtEpochMs'], targetBefore['createdAtEpochMs']);
    expect(raw['isArchived'], archived);
    expect(
      raw['updatedAtEpochMs'],
      greaterThanOrEqualTo(targetBefore['updatedAtEpochMs'] as int),
    );
    final stable = Map<String, dynamic>.of(raw)
      ..remove('isArchived')
      ..remove('updatedAtEpochMs');
    final original = Map<String, dynamic>.of(targetBefore)
      ..remove('isArchived')
      ..remove('updatedAtEpochMs');
    expect(stable, original);
    expect(jsonEncode(HiveService.readTracker(otherId)), otherBefore);
    expect(jsonEncode(HiveService.readTrackerEntries()), entriesBefore);
    expect(jsonEncode(HiveService.readTrackerPlans()), plansBefore);
    expect(SyncService.isEnabled, isFalse);
  }

  void expectFreshProviders({required bool archived}) {
    final container = ProviderContainer();
    try {
      expect(container.read(categoryByIdProvider(id))!.isArchived, archived);
      expect(
        container.read(allCategoriesProvider).map((item) => item.id),
        unorderedEquals([id, otherId]),
      );
      expect(
        container.read(categoriesProvider).map((item) => item.id),
        unorderedEquals(archived ? [otherId] : [id, otherId]),
      );
    } finally {
      container.dispose();
    }
  }
}

Finder get _detail => find.byType(CategoryDetailScreen);
Finder get _bodyScrollable => find
    .descendant(
      of: find.descendant(of: _detail, matching: find.byType(ListView)),
      matching: find.byType(Scrollable),
    )
    .first;

class _DetailFixture {
  _DetailFixture(this.stored, this.container);
  final _StoredFixture stored;
  final ProviderContainer container;

  static Future<_DetailFixture> mount(
    WidgetTester tester,
    String language,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final stored = (await tester.runAsync(
      () => _StoredFixture.seed(archived: false),
    ))!;
    final container = ProviderContainer();
    final fixture = _DetailFixture(stored, container);
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox.shrink());
      container.dispose();
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: Locale(language),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => CategoryDetailScreen(categoryId: stored.id),
                  ),
                ),
                child: const Text('Open stored category'),
              ),
            ),
          ),
        ),
      ),
    );
    await fixture.open(tester);
    return fixture;
  }

  AppLocalizations labels(WidgetTester tester) =>
      AppLocalizations.of(tester.element(_detail))!;

  Finder activeSwitch(WidgetTester tester) => find.ancestor(
    of: find.text(labels(tester).categoriesActive),
    matching: find.byType(SwitchListTile),
  );

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('Open stored category'));
    await tester.pumpAndSettle();
    expect(_detail, findsOneWidget);
    expect(tester.takeException(), isNull);
  }

  Future<void> reopen(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new));
    await tester.pumpAndSettle();
    expect(_detail, findsNothing);
    await open(tester);
  }

  Future<void> toggleAndSave(
    WidgetTester tester, {
    required bool active,
  }) async {
    final tile = activeSwitch(tester);
    await tester.scrollUntilVisible(
      tile,
      -160,
      scrollable: _bodyScrollable,
      maxScrolls: 20,
    );
    expect(tester.widget<SwitchListTile>(tile).value, !active);
    expect(tile.hitTestable(), findsOneWidget);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(tile).value, active);
    final save = find.text(labels(tester).categoriesSave);
    await tester.scrollUntilVisible(
      save,
      160,
      scrollable: _bodyScrollable,
      maxScrolls: 20,
    );
    expect(save.hitTestable(), findsOneWidget);
    final beforeRefresh = container.read(appRefreshProvider);
    // Begin the actual public callback in the real IO zone: Hive file writes
    // must finish before teardown. The production refresh is the completion
    // signal, not a test-side invalidation or the desired archive value.
    await tester.runAsync(() async {
      await tester.tap(save);
      for (var attempt = 0; attempt < 100; attempt++) {
        if (container.read(appRefreshProvider) > beforeRefresh) break;
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    });
    await tester.pumpAndSettle();
    expect(container.read(appRefreshProvider), greaterThan(beforeRefresh));
    expect(_detail, findsOneWidget);
    expect(tester.takeException(), isNull);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('lifeos_r62_activity_');
    await HiveService.initForTesting(directory.path);
    expect(SyncService.isEnabled, isFalse);
  });
  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  for (final initiallyArchived in [false, true]) {
    for (final row in _contract) {
      test('tri-state initialArchived=$initiallyArchived '
          'isDeleted=${row.$1} isActive=${row.$2}', () async {
        final fixture = await _StoredFixture.seed(archived: initiallyArchived);
        await CategoryWriter.updateCategory(
          id: fixture.id,
          title: fixture.targetBefore['title'] as String,
          unit: fixture.targetBefore['unit'] as String,
          isDeleted: row.$1,
          isActive: row.$2,
        );
        final expectedArchived = initiallyArchived ? row.$4 : row.$3;
        fixture.expectStored(archived: expectedArchived);
        fixture.expectFreshProviders(archived: expectedArchived);
      });
    }
    test('omitted activity preserves archived=$initiallyArchived', () async {
      final fixture = await _StoredFixture.seed(archived: initiallyArchived);
      await CategoryWriter.updateCategory(
        id: fixture.id,
        title: fixture.targetBefore['title'] as String,
        unit: fixture.targetBefore['unit'] as String,
      );
      fixture.expectStored(archived: initiallyArchived);
      fixture.expectFreshProviders(archived: initiallyArchived);
    });
  }

  test('existing setCategoryActive control supports false then true', () async {
    // This control exercises ordinary category metadata. Rich target/pinning
    // metadata preservation belongs to the adapter matrix, not this old API.
    final fixture = await _StoredFixture.seed(
      archived: false,
      richMetadata: false,
    );
    await CategoryWriter.setCategoryActive(fixture.id, false);
    fixture.expectStored(archived: true);
    fixture.expectFreshProviders(archived: true);
    await CategoryWriter.setCategoryActive(fixture.id, true);
    fixture.expectStored(archived: false);
    fixture.expectFreshProviders(archived: false);
  });

  test('updateCategory supports false then true without data loss', () async {
    final fixture = await _StoredFixture.seed(archived: false);
    await CategoryWriter.updateCategory(
      id: fixture.id,
      title: fixture.targetBefore['title'] as String,
      unit: fixture.targetBefore['unit'] as String,
      isActive: false,
    );
    fixture.expectStored(archived: true);
    fixture.expectFreshProviders(archived: true);
    await CategoryWriter.updateCategory(
      id: fixture.id,
      title: fixture.targetBefore['title'] as String,
      unit: fixture.targetBefore['unit'] as String,
      isActive: true,
    );
    fixture.expectStored(archived: false);
    fixture.expectFreshProviders(archived: false);
  });

  test(
    'setCategoryActive preserves rich metadata through false then true',
    () async {
      final fixture = await _StoredFixture.seed(archived: false);
      await CategoryWriter.setCategoryActive(fixture.id, false);
      fixture.expectStored(archived: true);
      fixture.expectFreshProviders(archived: true);
      await CategoryWriter.setCategoryActive(fixture.id, true);
      fixture.expectStored(archived: false);
      fixture.expectFreshProviders(archived: false);
    },
  );

  for (final language in ['en', 'tr']) {
    testWidgets('public detail false Save reopen true Save $language', (
      tester,
    ) async {
      final fixture = await _DetailFixture.mount(tester, language);
      expect(
        tester.widget<SwitchListTile>(fixture.activeSwitch(tester)).value,
        isTrue,
      );
      await fixture.toggleAndSave(tester, active: false);
      fixture.stored.expectStored(archived: true);
      expect(
        fixture.container
            .read(categoryByIdProvider(fixture.stored.id))!
            .isActive,
        isFalse,
      );
      await fixture.reopen(tester);
      expect(
        tester.widget<SwitchListTile>(fixture.activeSwitch(tester)).value,
        isFalse,
      );
      await fixture.toggleAndSave(tester, active: true);
      fixture.stored.expectStored(archived: false);
      expect(
        fixture.container
            .read(categoryByIdProvider(fixture.stored.id))!
            .isActive,
        isTrue,
      );
      await fixture.reopen(tester);
      expect(
        tester.widget<SwitchListTile>(fixture.activeSwitch(tester)).value,
        isTrue,
      );
      fixture.stored.expectStored(archived: false);
      fixture.stored.expectFreshProviders(archived: false);
    });
  }
}
