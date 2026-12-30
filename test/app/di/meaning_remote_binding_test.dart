// L2-190: the outside meaning service through the app's real bindings: the
// search index provider, the consent store in the real encrypted personal
// meta box, the consent control. Switched off (as shipped) nothing is bound.
// With the stand-in bound: nothing is sent before the account's consent, the
// consent is the owner's own, and a withdrawal drops the vectors and asks the
// service to forget the account.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/meaning_consent_binding.dart';
import 'package:lifeos/app/di/meaning_remote_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/meaning/fake_meaning_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_consent_control.dart';
import 'package:lifeos/core/search/meaning/meaning_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_switch.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/search/meaning_consent_store.dart';
import 'package:lifeos/data/search/meaning_phone_mark.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = List<int>.generate(32, (i) => (i * 11 + 3) % 256);
  late Directory dir;
  late AppDatabase db;

  Future<void> add(String id, String owner, String title) => db
      .into(db.records)
      .insert(
        RecordsCompanion.insert(
          id: id,
          ownerRef: Value(owner),
          sourceRef: 'new/$id',
          kind: 'event',
          kindVersion: 2,
          occurredAt: 0,
          recordedAt: 1,
          localDay: '2026-12-20',
          utcOffsetMinutes: 180,
          source: 'test',
          payload: jsonEncode({'title': title, 'note': 'Yağ değişimi'}),
        ),
      );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_190_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    BackupLifecycle.debugResetForTesting();
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    FlutterSecureStorage.setMockInitialValues({});
    MeaningPhoneMark.debugReset();
    ScopeService.setCurrentUserId('a');
    await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await add('car', 'acct:a', 'Araba servisi');
    await add('carB', 'acct:b', 'Araba servisi');
  });

  tearDown(() async {
    await db.close();
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Future<List<String>> search(ProviderContainer c, {String? owner}) async => [
    for (final hit in await searchRecords(
      c.read(searchIndexProvider),
      raw: 'otomobil',
      now: DateTime(2026, 12, 24),
      owner: owner ?? 'acct:${ScopeService.currentScope()}',
      enabledMask: SearchSensitive.all,
      meaning: true,
    ))
      hit.ref,
  ];

  test('switched off: no service, no consent control, nothing sent', () async {
    expect(kMeaningRemote, isFalse);
    final c = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    addTearDown(c.dispose);
    await c.read(memoryCategoryPreferencesProvider.future);
    expect(c.read(meaningProviderProvider), isNull);
    expect(c.read(remoteMeaningEmbedderProvider), isNull);
    expect(c.read(meaningConsentControlProvider), isNull);
    expect(c.read(meaningEmbedderProvider), isNull);
    expect(await search(c), isEmpty);
  });

  test('bound: consent in the real box, per owner; withdraw forgets', () async {
    final service = FakeMeaningProvider();
    final c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        meaningProviderProvider.overrideWithValue(service),
      ],
    );
    addTearDown(c.dispose);
    await c.read(memoryCategoryPreferencesProvider.future);
    final index = c.read(searchIndexProvider);
    expect(c.read(meaningEmbedderProvider), isA<RemoteMeaningEmbedder>());
    final control = c.read(meaningConsentControlProvider)!;

    // Unanswered: off, nothing sent.
    expect(control.granted, isFalse);
    expect(await search(c), isEmpty);
    expect(service.totalCalls, 0);

    // Given by A: stored in A's part of the encrypted box.
    expect(await control.grant(), MeaningConsentOutcome.done);
    expect(
      PersonalMetaBox.read(scope: 'a')[meaningConsentKey],
      containsPair('v', meaningConsentVersion),
    );
    expect(await search(c), ['car']);
    expect(service.callsFor('acct:a'), greaterThan(0));
    expect(index.debugMeaning!.debugVectorCount, 1);

    // B never consented: nothing of B is sent, A's consent does not count.
    ScopeService.setCurrentUserId('b');
    expect(control.granted, isFalse);
    expect(PersonalMetaBox.read(scope: 'b')[meaningConsentKey], isNull);
    expect(await search(c), isEmpty);
    expect(service.callsFor('acct:b'), 0);

    // Back to A: withdraw closes the gate, drops vectors, forgets A only.
    ScopeService.setCurrentUserId('a');
    expect(await search(c), ['car']);
    expect(await control.withdraw(), MeaningConsentOutcome.done);
    expect(
      PersonalMetaBox.read(scope: 'a')[meaningConsentKey],
      allOf(containsPair('granted', false), containsPair('forget', false)),
    );
    expect(index.debugMeaning!.debugVectorCount, 0);
    expect(index.debugMeaning!.debugQueryCount, 0);
    expect(service.forgotten, {'acct:a'});
    expect(await search(c), isEmpty);
    expect(service.callsFor('acct:a'), 0);
  });

  test('the records on a new phone: nothing is sent until the person agrees '
      'there', () async {
    Future<(FakeMeaningProvider, ProviderContainer)> start() async {
      final service = FakeMeaningProvider();
      final c = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          meaningProviderProvider.overrideWithValue(service),
        ],
      );
      addTearDown(c.dispose);
      await c.read(memoryCategoryPreferencesProvider.future);
      // The mark of the phone is read after the start.
      c.read(meaningConsentControlProvider)!.granted;
      await MeaningPhoneMark.load();
      return (service, c);
    }

    final (_, first) = await start();
    expect(
      await first.read(meaningConsentControlProvider)!.grant(),
      MeaningConsentOutcome.done,
    );

    // The same phone, started again: it still counts.
    MeaningPhoneMark.debugReset();
    final (again, second) = await start();
    expect(second.read(meaningConsentControlProvider)!.granted, isTrue);
    expect(await search(second), ['car']);
    expect(again.callsFor('acct:a'), greaterThan(0));

    // Another phone holds the same box; the secure store did not come along.
    FlutterSecureStorage.setMockInitialValues({});
    MeaningPhoneMark.debugReset();
    final (service, moved) = await start();
    final control = moved.read(meaningConsentControlProvider)!;
    expect(
      PersonalMetaBox.read(scope: 'a')[meaningConsentKey],
      containsPair('granted', true),
    );
    expect(control.granted, isFalse);
    expect(control.canWithdraw, isTrue);
    expect(await search(moved), isEmpty);
    expect(service.totalCalls, 0);

    expect(await control.grant(), MeaningConsentOutcome.done);
    expect(control.granted, isTrue);
    expect(await search(moved), ['car']);
    expect(service.callsFor('acct:a'), greaterThan(0));
  });
}
