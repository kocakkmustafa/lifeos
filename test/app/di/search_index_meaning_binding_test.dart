// L2-149: the meaning part through the app's real search index provider.
// With the switch off (as shipped) there is no meaning part and the record
// search finds the words only; bound, it mixes in records close in meaning,
// and a change of the category permission throws its vectors away at once.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_switch.dart';
import 'package:lifeos/core/search/meaning/meaning_vectors.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/search/records/record_search_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppDatabase db;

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
            id: 'run',
            ownerRef: const Value('acct:a'),
            sourceRef: 'new/run',
            kind: 'event',
            kindVersion: 2,
            occurredAt: 0,
            recordedAt: 1,
            localDay: '2026-12-20',
            utcOffsetMinutes: 180,
            source: 'test',
            payload: jsonEncode({
              'title': 'Sabah koşusu',
              'note': 'Sahilde koştum',
            }),
          ),
        );
  });

  tearDown(() async {
    await db.close();
    ScopeService.setCurrentUserId(null);
  });

  Future<List<String>> search(ProviderContainer c) async => [
    for (final hit in await searchRecords(
      c.read(searchIndexProvider),
      raw: 'koştuğum',
      now: DateTime(2026, 12, 24),
      owner: 'acct:a',
      enabledMask: SearchSensitive.all,
      meaning: true,
    ))
      hit.ref,
  ];

  test('switched off: no meaning part, the words only', () async {
    expect(kMeaningSearch, isFalse);
    final c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(c.dispose);
    await c.read(memoryCategoryPreferencesProvider.future);
    expect(c.read(meaningEmbedderProvider), isNull);
    expect(c.read(searchIndexProvider).hasMeaning, isFalse);
    expect(await search(c), isEmpty);
  });

  test(
    'bound: found by meaning; a permission change drops the vectors',
    () async {
      final c = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          meaningEmbedderProvider.overrideWithValue(const LocalGramEmbedder()),
        ],
      );
      addTearDown(c.dispose);
      await c.read(memoryCategoryPreferencesProvider.future);
      final index = c.read(searchIndexProvider);
      expect(index.hasMeaning, isTrue);
      expect(await search(c), ['run']);
      expect(index.debugMeaning!.debugVectorCount, 1);
      expect(index.debugMeaning!.version?.modelId, LocalGramEmbedder.id);
      await c
          .read(memoryCategoryPreferencesProvider.notifier)
          .setEnabled('health', false);
      expect(index.debugMeaning!.debugVectorCount, 0);
      // Free text needs every area: with health off the record is not there.
      final mask = SearchSensitive.all & ~SearchSensitive.health;
      expect(
        await searchRecords(
          index,
          raw: 'koştuğum',
          now: DateTime(2026, 12, 24),
          owner: 'acct:a',
          enabledMask: mask,
          meaning: true,
        ),
        isEmpty,
      );
    },
  );

  test(
    'the search screen asks for meaning; its answer is not made of it',
    () async {
      final c = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          meaningEmbedderProvider.overrideWithValue(const LocalGramEmbedder()),
        ],
      );
      addTearDown(c.dispose);
      c.listen(recordHitsProvider, (_, _) {});
      c.listen(recordAnswerProvider, (_, _) {});
      c.read(searchQueryProvider.notifier).setQuery('koştuğum');
      final hits = await c.read(recordHitsProvider.future);
      expect([for (final h in hits) h.ref], ['run']);
      // Not by the words as written: by a form of them or by meaning.
      expect(hits.single.byMeaning || hits.single.near, isTrue);
      expect(await c.read(recordAnswerProvider.future), isNull);
      // The words find it too: then the answer counts it.
      c.read(searchQueryProvider.notifier).setQuery('koşusu');
      final words = await c.read(recordHitsProvider.future);
      expect(words.single.byMeaning, isFalse);
      expect(await c.read(recordAnswerProvider.future), isNotNull);
    },
  );
}
