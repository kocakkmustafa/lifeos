// L2-092: the app's search index is a private data resource and follows the
// category permission at once.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late SearchIndex index;

  Future<List<String>> find(String text) => index.search(
    SearchQuery(text: text),
    owner: 'acct:a',
    enabledMask: SearchSensitive.all,
  );

  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    ScopeService.setCurrentUserId('a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db
        .into(db.records)
        .insert(
          RecordsCompanion.insert(
            id: 'physics',
            ownerRef: const Value('acct:a'),
            sourceRef: 'new/physics',
            kind: 'event',
            kindVersion: 2,
            occurredAt: 0,
            recordedAt: 1,
            localDay: '2026-12-20',
            utcOffsetMinutes: 180,
            source: 'test',
            payload: jsonEncode({'title': 'Fizik dersi', 'courseId': 'c1'}),
          ),
        );
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    await container.read(memoryCategoryPreferencesProvider.future);
    index = container.read(searchIndexProvider);
    expect(await find('fizik'), ['physics']);
    expect(index.debugKey, isNotNull);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    ScopeService.setCurrentUserId(null);
  });

  test('only the active owner is answered', () async {
    expect(
      await index.search(
        const SearchQuery(text: 'fizik'),
        owner: 'acct:b',
        enabledMask: SearchSensitive.all,
      ),
      isEmpty,
    );
    ScopeService.setCurrentUserId('b');
    expect(await find('fizik'), isEmpty);
  });

  test('an area turned off straight in storage is followed at the next '
      'search', () async {
    await db
        .into(db.records)
        .insert(
          RecordsCompanion.insert(
            id: 'fee',
            ownerRef: const Value('acct:a'),
            sourceRef: 'new/fee',
            kind: 'movement',
            kindVersion: 2,
            occurredAt: 0,
            recordedAt: 1,
            localDay: '2026-12-20',
            utcOffsetMinutes: 180,
            source: 'test',
            payload: jsonEncode({'amount': 300, 'currency': 'TRY'}),
          ),
        );
    expect(await find('try'), ['fee']);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(MemoryCategoryPreferences.key('finance'), false);
    expect(await find('try'), isEmpty);
    expect(index.debugBodies().join(' '), isNot(contains('TRY')));
  });

  test('an erasure drops the app\'s index: it is registered', () async {
    await PrivateDataResources.closeAll();
    expect(index.debugKey, isNull);
    expect(index.debugDocumentCount, 0);
  });

  test('an invalidation (restore) drops the app\'s index', () {
    PrivateDataResources.invalidateAll();
    expect(index.debugKey, isNull);
  });

  test('turning an area off drops the index at once', () async {
    await container
        .read(memoryCategoryPreferencesProvider.notifier)
        .setEnabled('finance', false);
    expect(index.debugKey, isNull);
    expect(index.debugDocumentCount, 0);
  });

  test('disposing the provider drops the index', () async {
    container.dispose();
    expect(index.debugKey, isNull);
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
  });
}
