// L2-094 — the text of a photo and the search. Reading a photo stores
// nothing, so nothing of it is found; what the person saves from it is a
// record like any other: found by its words, gone from the index with the
// next search after the deletion, back when the deletion is taken back, as
// the restored database holds it, never found for a second owner on the same
// phone or while its area is off. The phone's reader and the saving are stood
// in for here (a channel answer, a record row).
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/image_text_reader_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/image_text/domain/image_text_reader.dart';
import 'package:lifeos/features/image_text/domain/image_text_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _channel = MethodChannel('lifeos.image.text');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late AppDatabase db;
  late ProviderContainer container;

  ProviderContainer over(AppDatabase db) =>
      ProviderContainer(overrides: [appDatabaseProvider.overrideWithValue(db)]);

  Future<List<String>> find(String text, {String owner = 'acct:a'}) => container
      .read(searchIndexProvider)
      .search(
        SearchQuery(text: text),
        owner: owner,
        enabledMask: SearchSensitive.all,
      );

  void expectNoWord(String word) {
    for (final body in container.read(searchIndexProvider).debugBodies()) {
      expect(searchFold(body), isNot(contains(searchFold(word))));
    }
  }

  /// A photo read by the app's own binding of a reading; the text kept.
  Future<String> readPhoto() async {
    final photo = File('${root.path}/image_picker_1.jpg')
      ..writeAsBytesSync([1, 2, 3]);
    final session = ImageTextSession(
      photos: ({required gallery}) async => photo.path,
      reader: imageTextReaderFor(on: true, platform: TargetPlatform.iOS),
      owner: () => 'u:a',
      release: (path) => File(path).delete(),
    );
    expect(await session.pick(gallery: true), ImageTextPick.picked);
    final read = await session.read();
    await session.close();
    expect(photo.existsSync(), isFalse);
    return keptText((read! as ImageTextRead).lines);
  }

  /// The person sends the text: it is a record of the signed-in owner.
  Future<void> save(String text, {int revision = 1, bool deleted = false}) => db
      .into(db.records)
      .insertOnConflictUpdate(
        RecordsCompanion.insert(
          id: 'from-photo',
          ownerRef: const Value('acct:a'),
          sourceRef: 'new/from-photo',
          kind: 'memory',
          kindVersion: 1,
          occurredAt: 0,
          recordedAt: 1,
          localDay: '2026-12-26',
          utcOffsetMinutes: 180,
          source: 'test',
          revision: Value(revision),
          deleted: Value(deleted),
          payload: jsonEncode({'text': text}),
        ),
      );

  setUp(() async {
    root = Directory.systemTemp.createTempSync('l2_094_');
    BackupLifecycle.debugResetForTesting();
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    ScopeService.setCurrentUserId('a');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          _channel,
          (_) async => ['Işıkgöl konseri', '12 Ocak 20:30'],
        );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = over(db);
    await container.read(memoryCategoryPreferencesProvider.future);
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    container.dispose();
    await db.close();
    ScopeService.setCurrentUserId(null);
    root.deleteSync(recursive: true);
  });

  test('read and not used: no record, no hit, no word in the index', () async {
    final prefs = (await SharedPreferences.getInstance()).getKeys();
    expect(await readPhoto(), contains('Işıkgöl'));
    expect(await find('ışıkgöl'), isEmpty);
    expectNoWord('ışıkgöl');
    expect(await db.select(db.records).get(), isEmpty);
    expect((await SharedPreferences.getInstance()).getKeys(), prefs);
    expect(root.listSync(), isEmpty, reason: 'and no file');
  });

  test('used: found by its words; deleted: hit and words gone; taken back: '
      'found again', () async {
    final text = await readPhoto();
    await save(text);
    expect(await find('isikgol'), ['from-photo']);
    await save(text, revision: 2, deleted: true);
    expect(await find('ışıkgöl'), isEmpty);
    expectNoWord('ışıkgöl');
    await save(text, revision: 3);
    expect(await find('ışıkgöl'), ['from-photo']);
    await db.delete(db.records).go();
    expect(await find('ışıkgöl'), isEmpty);
    expectNoWord('ışıkgöl');
  });

  test('another database file restored: the index says what that file '
      'holds, both ways', () async {
    final text = await readPhoto();
    // One backup before the text, one with it.
    await db.customStatement("VACUUM INTO '${root.path}/before.db'");
    await save(text);
    await db.customStatement("VACUUM INTO '${root.path}/with.db'");
    expect(await find('ışıkgöl'), ['from-photo']);

    Future<void> restore(String name) async {
      await PrivateDataResources.closeAll();
      container.dispose();
      await db.close();
      db = AppDatabase.forTesting(NativeDatabase(File('${root.path}/$name')));
      container = over(db);
      await container.read(memoryCategoryPreferencesProvider.future);
      PrivateDataResources.invalidateAll();
      await PrivateDataResources.reopenAll();
    }

    await restore('before.db');
    expect(await find('ışıkgöl'), isEmpty);
    expectNoWord('ışıkgöl');
    await restore('with.db');
    expect(await find('ışıkgöl'), ['from-photo']);
  });

  test('a second owner on the same phone never finds it', () async {
    await save(await readPhoto());
    expect(await find('ışıkgöl'), ['from-photo']);
    ScopeService.setCurrentUserId('b');
    expect(await find('ışıkgöl', owner: 'acct:b'), isEmpty);
    expect(await find('ışıkgöl'), isEmpty, reason: 'asked under the old name');
    expectNoWord('ışıkgöl');
  });

  test(
    'its words may be of any area: one area off and it is not found',
    () async {
      await save(await readPhoto());
      expect(await find('ışıkgöl'), ['from-photo']);
      await container
          .read(memoryCategoryPreferencesProvider.notifier)
          .setEnabled('health', false);
      expect(await find('ışıkgöl'), isEmpty);
      expectNoWord('ışıkgöl');
    },
  );

  test('the reading of a photo imports no store: whoever wants to keep the '
      'photo or its text there answers for its deletion in the search', () {
    final stores = RegExp(
      r'''^import '(?:package:(?:hive|drift|sqlite3|shared_preferences|path_provider|supabase)|package:lifeos/(?:data/|core/database|core/search|core/sync|core/storage/(?!app_temp_files|backup_lifecycle)))|writeAs|\.copy\(|\.rename\(''',
      multiLine: true,
    );
    for (final f in Directory(
      'lib/features/image_text',
    ).listSync(recursive: true).whereType<File>()) {
      expect(
        stores.firstMatch(f.readAsStringSync())?.group(0),
        isNull,
        reason: f.path,
      );
    }
  });
}
