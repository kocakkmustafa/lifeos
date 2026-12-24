// L2-093: the app's search index reads the kept memory facts from the
// memory's real store (the `ai_memory_facts` box), through the real binding.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory dir;
  late AppDatabase db;
  late ProviderContainer container;
  late SearchIndex index;

  Future<List<String>> find(String text, {String owner = 'acct:a'}) =>
      index.search(
        SearchQuery(text: text),
        owner: owner,
        enabledMask: SearchSensitive.all,
      );

  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    MemoryFactsService.resetQueueForTest();
    dir = await Directory.systemTemp.createTemp('l2_093_memory');
    Hive.init(dir.path);
    await Hive.openBox<Map>('ai_memory_facts');
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    ScopeService.setCurrentUserId('a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    await container.read(memoryCategoryPreferencesProvider.future);
    index = container.read(searchIndexProvider);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    await dir.delete(recursive: true);
  });

  test('a fact kept in the memory is found; forgotten, it is not', () async {
    final facts = MemoryFactsService();
    final fact = await facts.add(content: 'Işıl ile salı yüzer');
    expect(await find('ışıl'), ['$kMemoryRefPrefix${fact.id}']);
    expect(await facts.delete(fact.id), isTrue);
    expect(await find('ışıl'), isEmpty);
  });

  test('after an erasure the facts kept since are found', () async {
    await BackupLifecycle.wipe(() async {});
    final fact = await MemoryFactsService().add(content: 'Işıl ile salı yüzer');
    expect(await find('ışıl'), ['$kMemoryRefPrefix${fact.id}']);
  });

  test('a fact of another account is not found', () async {
    await MemoryFactsService().add(content: 'Işıl ile salı yüzer');
    ScopeService.setCurrentUserId('b');
    expect(await find('ışıl', owner: 'acct:b'), isEmpty);
    expect(await find('ışıl'), isEmpty);
  });
}
