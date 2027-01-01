// L2-045: the copy of the old store into the protected area
// (requests/L2-045.md section 4). Invented data only.
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/legacy_plain_migration.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Cut implements Exception {}

void main() {
  late Directory dir;
  late AppDatabase db;
  late Box<dynamic> daily;
  late Box<dynamic> fin;

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('l2045_');
    Hive.init(dir.path);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    daily = await Hive.openBox<dynamic>('daily_log_entries');
    fin = await Hive.openBox<dynamic>('finance_daily_entries');
    // 7 values of A, 4 of B, 3 of the guest, 2 bare (unclaimed).
    for (var i = 0; i < 7; i++) {
      await daily.put('acct-a::d$i', {
        'note': 'a$i',
        'at': DateTime.utc(2026, 1, 1, 0, 0, 0, 0, i + 1),
      });
    }
    for (var i = 0; i < 4; i++) {
      await daily.put('acct-b::d$i', {'note': 'b$i', 'n': 1 << 60});
    }
    for (var i = 0; i < 3; i++) {
      await daily.put('guest::d$i', {'note': 'g$i', 'x': double.nan});
    }
    await daily.put('bare1', {'note': 'no owner'});
    await daily.put(7, 'int key');
    await daily.put('acct-a::d0::aside', {'note': 'earlier a0'});
    await fin.put('f1', {'_financeOwnerV1': 'acct:acct-a', 'amount': 12.5});
    await fin.put('f2', {'_financeOwnerV1': 'acct:acct-b', 'amount': 3.25});
    await fin.put('f3', {'amount': 1.0}); // no stamp: unclaimed
  });

  tearDown(() async {
    await Hive.close();
    await db.close();
    dir.deleteSync(recursive: true);
  });

  List<LegacyCopySource> sources() => [
    HiveBoxCopySource(daily),
    HiveBoxCopySource(fin),
  ];

  Future<List<Map<String, Object?>>> holds() async => [
    for (final r
        in await db
            .customSelect(
              'SELECT owner_ref, source_ref, legacy_name, reason, payload, '
              'held_at FROM legacy_holds ORDER BY owner_ref, source_ref',
            )
            .get())
      r.data,
  ];

  Future<Map<String, String?>> digests() async => {
    for (final r
        in await db
            .customSelect(
              "SELECT store || '/' || name || '/' || owner_ref AS k, digest, "
              'difference FROM legacy_copy_runs WHERE owner_ref <> ?',
              variables: [Variable.withString('*')],
            )
            .get())
      r.read<String>('k'):
          '${r.read<String?>('digest')}|${r.read<String?>('difference')}',
  };

  final money = {
    'hive/finance_daily_entries': (Object? v) => v is Map && v['amount'] is num
        ? {'': v['amount'] as num}
        : const <String, num>{},
  };

  test(
    'a full copy: every value held once under its own owner, equal',
    () async {
      final r = await LegacyCopier(db, batch: 4, moneyOf: money).run(sources());
      expect(r.equal, isTrue, reason: '${r.sources.map((s) => s.differences)}');
      final h = await holds();
      expect(h.length, 7 + 4 + 3 + 3 + 3);
      int count(String owner) => h.where((x) => x['owner_ref'] == owner).length;
      expect(count('acct:acct-a'), 7 + 1 + 1);
      expect(count('acct:acct-b'), 4 + 1);
      expect(count('guest'), 3);
      expect(count(''), 3); // bare1, int key 7, f3
      // Int key and string key never meet.
      expect(
        h.map((x) => x['source_ref']),
        contains('hive/daily_log_entries/i:7'),
      );
      // Every value comes back exactly, to the microsecond and the big int.
      final a3 = h.firstWhere(
        (x) => x['source_ref'] == 'hive/daily_log_entries/s:acct-a::d3',
      );
      expect(legacyDecode(a3['payload']! as String), {
        'note': 'a3',
        'at': DateTime.utc(2026, 1, 1, 0, 0, 0, 0, 4),
      });
      final sums = await db
          .customSelect(
            'SELECT owner_ref, sums FROM legacy_copy_runs WHERE name = ? '
            'AND sums IS NOT NULL ORDER BY owner_ref',
            variables: [Variable.withString('finance_daily_entries')],
          )
          .get();
      expect(
        [for (final s in sums) s.read<String>('sums')],
        ['{"":1.0}', '{"":12.5}', '{"":3.25}'],
      );
    },
  );

  test(
    'the aside row is held under its owner, readable, with its reason',
    () async {
      await LegacyCopier(db).run(sources());
      final mine = await LegacyHoldReader(db).forOwner('acct:acct-a');
      final aside = mine.singleWhere((h) => h.sourceRef.endsWith('::aside'));
      expect(aside.reason, kLegacyAsideReason);
      expect(LegacyHoldReader.valueOf(aside), {'note': 'earlier a0'});
      expect(
        mine.where((h) => h.sourceRef.endsWith('s:acct-a::d0')),
        hasLength(1),
      );
      // Another owner never sees it.
      expect(
        (await LegacyHoldReader(
          db,
        ).forOwner('acct:acct-b')).where((h) => h.sourceRef.contains('acct-a')),
        isEmpty,
      );
      expect(await LegacyHoldReader(db).forOwner(''), isEmpty);
    },
  );

  for (final cutAfter in [1, 3, 4, 5, 8, 12]) {
    test('a cut after $cutAfter holds of a batch resumes to the same '
        'holds, sums and digests', () async {
      await LegacyCopier(db, batch: 4, moneyOf: money).run(sources());
      final want = await holds();
      final wantDigests = await digests();

      // A fresh database, cut once, then resumed.
      await db.close();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      var total = 0;
      var cut = false;
      Future<void> once() => LegacyCopier(
        db,
        batch: 4,
        moneyOf: money,
        cutAt: (store, name, n) {
          if (!cut && ++total == cutAfter) {
            cut = true;
            throw _Cut();
          }
        },
      ).run(sources());
      await expectLater(once(), throwsA(isA<_Cut>()));
      // The cut batch left nothing: only whole batches are held.
      final partial = (await holds()).length;
      expect(partial % 4 == 0 || partial >= 17, isTrue, reason: '$partial');
      final r = await LegacyCopier(db, batch: 4, moneyOf: money).run(sources());
      expect(r.equal, isTrue);
      final got = await holds();
      String strip(Map<String, Object?> m) =>
          '${m['owner_ref']}|${m['source_ref']}|${m['payload']}|${m['reason']}';
      expect(got.map(strip), want.map(strip));
      final gotDigests = await digests();
      expect(gotDigests.length, wantDigests.length);
      for (final k in wantDigests.keys) {
        expect(gotDigests[k], wantDigests[k], reason: k);
      }
    });
  }

  test('a second run changes nothing; a changed old value replaces its '
      'payload; a vanished one keeps its hold and is reported', () async {
    var now = 1000;
    LegacyCopier copier() =>
        LegacyCopier(db, batch: 3, moneyOf: money, nowMs: () => now);
    await copier().run(sources());
    final first = await holds();
    now = 2000;
    final again = await copier().run(sources());
    expect(again.equal, isTrue);
    expect(await holds(), first); // same rows, same held_at
    await daily.put('acct-b::d1', {'note': 'changed'});
    await daily.delete('acct-b::d2');
    final third = await copier().run(sources());
    final h = await holds();
    expect(
      legacyDecode(
        h.firstWhere(
              (x) => x['source_ref'] == 'hive/daily_log_entries/s:acct-b::d1',
            )['payload']!
            as String,
      ),
      {'note': 'changed'},
    );
    expect(
      h.where((x) => x['source_ref'] == 'hive/daily_log_entries/s:acct-b::d2'),
      hasLength(1),
    );
    final daySource = third.sources.firstWhere(
      (s) => s.name == 'daily_log_entries',
    );
    expect(daySource.differences['acct:acct-b'], contains('without a current'));
  });

  test('a source that fails while it is read is a difference of its own; '
      'the sources after it are still copied', () async {
    final r = await LegacyCopier(db).run([
      SettingsCopySource(
        LegacySettingsArea.preferences,
        'preferences',
        () async => throw StateError('box closed'),
        (_) async => 1,
      ),
      HiveBoxCopySource(fin),
    ]);
    expect(r.equal, isFalse);
    expect(r.sources.first.differences[''], contains('not readable'));
    expect(r.sources.last.differences, isEmpty);
    expect((await holds()).length, 3);
  });

  test('a value the codec refuses is reported and not copied', () async {
    final e = legacyBoxEntry('daily_log_entries', 'x')!;
    final r = await LegacyCopier(db).run([
      _ListSource([
        LegacyCopyValue(
          sourceRef: 'hive/daily_log_entries/s:acct-a::bad',
          entry: e,
          ownerRef: 'acct:acct-a',
          value: {'f': Object()},
        ),
        LegacyCopyValue(
          sourceRef: 'hive/daily_log_entries/s:acct-a::good',
          entry: e,
          ownerRef: 'acct:acct-a',
          value: 1,
        ),
      ]),
    ]);
    expect(r.sources.single.refused, 1);
    expect(r.sources.single.copied, 1);
    expect(r.sources.single.differences['acct:acct-a'], contains('refused'));
    expect((await holds()).map((x) => x['source_ref']), [
      'hive/daily_log_entries/s:acct-a::good',
    ]);
  });

  test(
    'a secret-like key holds its name only; exempt keys are not read',
    () async {
      final read = <String>[];
      final values = {
        'my_api_key': 'invented-value',
        'reviewPromptCount': 3,
        'hydrationGoalMl': 2000,
        'some_unknown_pref': 'kept',
      };
      final source = SettingsCopySource(
        LegacySettingsArea.preferences,
        'preferences',
        () async => values.keys.toList(),
        (k) async {
          read.add(k);
          return values[k];
        },
      );
      await LegacyCopier(db).run([source]);
      final h = await holds();
      final sealed = h.singleWhere(
        (x) => x['source_ref'] == 'setting/preferences/my_api_key',
      );
      expect(sealed['payload'], kLegacySealedPayload);
      expect(
        h.map((x) => '${x['payload']}').join(),
        isNot(contains('invented')),
      );
      expect(read, isNot(contains('my_api_key')));
      expect(read, isNot(contains('reviewPromptCount')));
      expect(
        h.map((x) => x['source_ref']),
        isNot(contains('setting/preferences/reviewPromptCount')),
      );
      expect(
        h.map((x) => x['source_ref']),
        containsAll([
          'setting/preferences/hydrationGoalMl',
          'setting/preferences/some_unknown_pref',
        ]),
      );
      final row = (await LegacyHoldReader(
        db,
      ).unclaimed()).firstWhere((r) => r.sourceRef.endsWith('my_api_key'));
      expect(LegacyHoldReader.isSealed(row), isTrue);
      expect(() => LegacyHoldReader.valueOf(row), throwsStateError);
    },
  );

  test(
    'unclaimed holds: claimed only for a named owner, once, and never '
    'against the scope the kept key names; a later run adds no copy',
    () async {
      await LegacyCopier(db).run(sources());
      final reader = LegacyHoldReader(db);
      final bare = (await reader.unclaimed()).firstWhere(
        (h) => h.sourceRef.endsWith('s:bare1'),
      );
      expect(await reader.claim(bare.id, ''), isFalse);
      expect(await reader.claim(bare.id, 'acct:'), isFalse);
      expect(await reader.claim(bare.id, 'acct:acct-b'), isTrue);
      expect(await reader.claim(bare.id, 'acct:acct-a'), isFalse);
      expect(
        legacyNamedOwner('hive/daily_log_entries/s:acct-a::d1', null),
        'acct:acct-a',
      );
      expect(legacyNamedOwner('hive/daily_log_entries/s:bare1', null), '');
      final again = await LegacyCopier(db).run(sources());
      expect(
        (await holds()).where((x) => '${x['source_ref']}'.endsWith('s:bare1')),
        hasLength(1),
      );
      expect(again.sources.first.differences[''], isNull);
      expect(again.equal, isTrue, reason: '${again.sources.first.differences}');
      // A changed old value reaches the claimed hold; nothing is extra.
      await daily.put('bare1', {'changed': true});
      final third = await LegacyCopier(db).run(sources());
      expect(third.equal, isTrue, reason: '${third.sources.first.differences}');
      final claimed = (await holds()).where(
        (x) => '${x['source_ref']}'.endsWith('s:bare1'),
      );
      expect(claimed.single['owner_ref'], 'acct:acct-b');
      expect(legacyDecode('${claimed.single['payload']}'), {'changed': true});
    },
  );

  test(
    'a value whose owner changes keeps the old owner\'s hold unchanged, '
    'named as moved; its unclaimed hold is never given to another person',
    () async {
      final e = legacyBoxEntry('daily_log_entries', 'x')!;
      const ref = 'hive/daily_log_entries/s:x1';
      Future<LegacyCopyResult> runAs(String owner, Object value) =>
          LegacyCopier(db).run([
            _ListSource([
              LegacyCopyValue(
                sourceRef: ref,
                entry: e,
                ownerRef: owner,
                value: value,
              ),
            ]),
          ]);
      Future<Map<String, Object?>> holdOf(String owner) async => {
        for (final h in await holds())
          if (h['owner_ref'] == owner) 'v': legacyDecode('${h['payload']}'),
      };
      // A's stamp is lost later: A's hold stays A's, the unclaimed value gets
      // its own hold.
      await runAs('acct:acct-a', {'v': 1});
      final lost = await runAs('', {'v': 2});
      expect(await holdOf('acct:acct-a'), {
        'v': {'v': 1},
      });
      expect(await holdOf(''), {
        'v': {'v': 2},
      });
      expect(lost.sources.single.differences['acct:acct-a'], contains('moved'));
      expect(lost.sources.single.differences[''], isNull);
      final reader = LegacyHoldReader(db);
      final bare = (await reader.unclaimed()).single;
      // Neither another person nor A (A holds that ref already) can claim it.
      expect(await reader.claim(bare.id, 'acct:acct-b'), isFalse);
      expect(await reader.claim(bare.id, 'acct:acct-a'), isFalse);
      expect((await reader.unclaimed()).single.id, bare.id);
      // A guest value moved to an account: the guest hold stays, named.
      await db.customStatement('DELETE FROM legacy_holds');
      await runAs('guest', {'v': 3});
      final adopted = await runAs('acct:acct-a', {'v': 3});
      expect(await holdOf('guest'), {
        'v': {'v': 3},
      });
      expect(adopted.sources.single.differences['guest'], contains('moved'));
      expect(adopted.sources.single.differences['acct:acct-a'], isNull);
    },
  );

  test('the owner a hold names refuses a claim by another person, whatever '
      'store it comes from', () async {
    // A snapshot day of B whose stamp is missing is held unclaimed.
    expect(
      legacyNamedOwner(
        'hive/finance_portfolio_snapshots/s:o:acct:acct-b|2026-01-01',
        {'v': 1},
      ),
      'acct:acct-b',
    );
    // A preference qualified for B.
    expect(
      legacyNamedOwner('setting/preferences/o:acct:acct-b|budget', 1),
      'acct:acct-b',
    );
    // An owner stamp in the value.
    expect(
      legacyNamedOwner('drift/x/["1"]', {'_financeOwnerV1': 'acct:acct-b'}),
      'acct:acct-b',
    );
    expect(legacyNamedOwner('drift/finance_transactions/["f3"]', {}), '');
    // Key and stamp name two owners: nobody can claim it.
    expect(
      legacyNamedOwner(
        'hive/finance_portfolio_snapshots/s:o:acct:acct-a|2026-01-01',
        {'_financeOwnerV1': 'acct:acct-b'},
      ),
      kLegacyOwnersDisagree,
    );
    expect(legacyNamedOwner('hive/daily_log_entries/i:7', null), '');
    // A key of a scope-suffix entry names its scope LAST, not first.
    expect(
      legacyNamedOwner('setting/preferences/chat_pending_notes_v1::acct-b', 1),
      'acct:acct-b',
    );
    await db.customStatement(
      'INSERT INTO legacy_holds (id, owner_ref, legacy_store, source_ref, '
      'legacy_name, reason, payload, held_at) VALUES (\'h1\', \'\', '
      "'setting', "
      "'setting/preferences/o:acct:acct-b|budget', 'x', 'r', "
      "'${legacyEncode(1)}', 1)",
    );
    final reader = LegacyHoldReader(db);
    expect(await reader.claim('h1', 'acct:acct-a'), isFalse);
    expect(await reader.claim('h1', 'acct:acct-b'), isTrue);
  });

  test('two old values under one ref are a difference, never equal', () async {
    final r = await LegacyCopier(db).run([
      SettingsCopySource(
        LegacySettingsArea.preferences,
        'preferences',
        () async => ['theme_mode', 'theme_mode'],
        (_) async => 'dark',
      ),
    ]);
    expect(r.equal, isFalse);
    expect(r.sources.single.differences.values.single, contains('share a ref'));
  });

  test('a run that was cut after an equal one is continued at the next start, '
      'not a day later', () async {
    expect((await LegacyCopier(db).run(sources())).equal, isTrue);
    // The handover's own run begins and the app is closed.
    await expectLater(
      LegacyCopier(
        db,
        cutAt: (_, _, _) => throw StateError('cut'),
      ).run(sources()),
      throwsStateError,
    );
    final r = await startLegacyCopyRuntime(
      db,
      enabled: true,
      sources: sources(),
    );
    expect(r?.equal, isTrue);
    final open = await db
        .customSelect(
          'SELECT 1 FROM legacy_copy_runs WHERE finished_at IS NULL',
        )
        .get();
    expect(open, isEmpty);
    // Complete and equal: the start after that one does not copy again.
    expect(
      await startLegacyCopyRuntime(db, enabled: true, sources: sources()),
      isNull,
    );
  });

  test('an equal run of the last day is not repeated at the start; only the '
      'last runs are kept', () async {
    var now = 1000;
    final copier = LegacyCopier(db, nowMs: () => now);
    expect(await copier.recentEqualRun(const Duration(hours: 24)), isFalse);
    for (var i = 0; i < LegacyCopier.keptRuns + 2; i++) {
      now += 10;
      expect((await copier.run(sources())).equal, isTrue);
    }
    final runs = await db
        .customSelect('SELECT DISTINCT run_id FROM legacy_copy_runs')
        .get();
    expect(runs, hasLength(LegacyCopier.keptRuns));
    expect(await copier.recentEqualRun(const Duration(hours: 24)), isTrue);
    now += const Duration(hours: 24).inMilliseconds;
    expect(await copier.recentEqualRun(const Duration(hours: 24)), isFalse);
    // A clock set back after the run never skips the copy.
    now = 0;
    expect(await copier.recentEqualRun(const Duration(hours: 24)), isFalse);
    // A run with a difference is repeated at once.
    now = 5000000000;
    await copier.run([
      SettingsCopySource(
        LegacySettingsArea.preferences,
        'preferences',
        () async => ['theme_mode', 'theme_mode'],
        (_) async => 'dark',
      ),
    ]);
    expect(await copier.recentEqualRun(const Duration(hours: 24)), isFalse);
    // Holds are never removed with old runs.
    expect(await holds(), isNotEmpty);
  });

  test('switch off: nothing is read and no row is written', () async {
    var asked = false;
    final r = await startLegacyCopyRuntime(
      db,
      enabled: false,
      sources: [
        SettingsCopySource(
          LegacySettingsArea.preferences,
          'preferences',
          () async {
            asked = true;
            return ['x'];
          },
          (_) async => 1,
        ),
      ],
    );
    expect(r, isNull);
    expect(asked, isFalse);
    expect(await holds(), isEmpty);
    expect(
      await db.customSelect('SELECT 1 FROM legacy_copy_runs').get(),
      isEmpty,
    );
    expect(kLegacyCopyEnabled, isFalse);
  });

  test('switch on through the runtime copies the given sources', () async {
    final r = await startLegacyCopyRuntime(
      db,
      enabled: true,
      sources: [HiveBoxCopySource(fin)],
    );
    expect(r!.equal, isTrue);
    expect((await holds()).length, 3);
  });

  test('a copy that fails at start returns null and throws nothing', () async {
    // A failure of the store itself (not of a source) stops the run; it
    // continues at the next start.
    await db.customStatement('DROP TABLE legacy_copy_runs');
    final r = await startLegacyCopyRuntime(
      db,
      enabled: true,
      sources: [HiveBoxCopySource(fin)],
    );
    expect(r, isNull);
    expect(await holds(), isEmpty);
  });

  test('the start screen starts the copy in the background after the '
      'write gate', () {
    final src = File(
      'lib/features/system/recovery/boot_screen.dart',
    ).readAsStringSync();
    final gate = src.indexOf('unawaited(startWriteGateRuntime(db));');
    final copy = src.indexOf('startLegacyCopyRuntime(db, brain: () => brain)');
    expect(gate, greaterThan(0));
    expect(copy, greaterThan(gate));
    // L2-046: the brain owner of the app is passed (cells and relations).
    expect(
      src.indexOf('final brain = ref.read(brainPersistenceOwnerProvider);'),
      inInclusiveRange(gate, copy),
    );
    expect('startLegacyCopyRuntime('.allMatches(src).length, 1);
  });

  test('the real source list reads boxes opened with a value type', () async {
    SharedPreferences.setMockInitialValues({});
    final typed = await Hive.openBox<Map>('finance_rules');
    await typed.put('s:acct:acct-a::r1', {'k': 1});
    final events = await Hive.openBox<String>('lifeos_events');
    await events.put('e1', 'x');
    final names = {
      for (final s in await legacyCopySources(db)) '${s.store}/${s.name}',
    };
    expect(names, containsAll(['hive/finance_rules', 'hive/lifeos_events']));
    // A named box on disk that cannot be read is reported, never skipped.
    final closed = await Hive.openBox<dynamic>('finance_prefs');
    await closed.put('k', 1);
    await closed.close();
    closedBoxReader = (_) async => throw StateError('mid-migration');
    addTearDown(() => closedBoxReader = null);
    final list = await legacyCopySources(db);
    final unread = list.whereType<LegacyUnreadableSource>().single;
    expect(unread.name, 'finance_prefs');
    // A's earlier hold of that box: A's handover waits too.
    await db.customStatement(
      'INSERT INTO legacy_holds (id, owner_ref, legacy_store, source_ref, '
      "legacy_name, reason, payload, held_at) VALUES ('hx', 'acct:acct-a', "
      "'box', 'hive/finance_prefs/s:o:acct:acct-a|k', 'finance_prefs', 'r', "
      "'1', 1)",
    );
    final r = await LegacyCopier(db).run([unread]);
    expect(r.equal, isFalse);
    expect(r.sources.single.differences[''], contains('not open'));
    expect(r.sources.single.differences['acct:acct-a'], contains('not open'));
    await Hive.deleteBoxFromDisk('finance_prefs');
    await typed.deleteFromDisk();
    await events.deleteFromDisk();
  });

  test('boxes the app opens late are read at the start, copied and closed '
      'again; a plain box is not moved', () async {
    SharedPreferences.setMockInitialValues({});
    final key = List<int>.generate(32, (i) => i);
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    addTearDown(() => EncryptedBoxOpener.debugCipherProvider = null);
    // An encrypted box of an owned store, opened and closed by the app.
    final enc = await EncryptedBoxOpener.open<dynamic>('ai_feedback');
    await enc.put('acct-a::f1', {'note': 'late a'});
    await enc.close();
    // An old plain box the app has not opened (and so not moved) yet.
    final plain = await Hive.openBox<dynamic>('finance_prefs');
    await plain.put('k', 1);
    await plain.close();
    final names = [
      for (final s in await legacyCopySources(db))
        if (s is HiveBoxCopySource) s.name,
    ];
    expect(names, containsAll(['ai_feedback', 'finance_prefs']));
    // The plain box is closed again and stays plain (no migration).
    expect(Hive.isBoxOpen('finance_prefs'), isFalse);
    final reg = Hive.box<dynamic>('box_cipher_registry');
    expect(reg.get('finance_prefs'), isNull);
    expect(reg.get('ai_feedback'), isTrue);
    // The real start path copies both, the run is equal.
    final r = await startLegacyCopyRuntime(db, enabled: true);
    expect(r!.equal, isTrue, reason: '${r.sources.map((s) => s.differences)}');
    final refs = [for (final h in await holds()) h['source_ref']! as String];
    expect(refs, contains(startsWith('hive/ai_feedback/')));
    expect(refs, contains(startsWith('hive/finance_prefs/')));
    // The encrypted box stays open and is read live: a write made after the
    // source list was taken still reaches the copy.
    final live = await legacyCopySources(db);
    await Hive.box<dynamic>('ai_feedback').put('acct-a::f2', {'note': 'new'});
    await LegacyCopier(db).run(live);
    expect([
      for (final h in await holds()) h['source_ref'],
    ], contains('hive/ai_feedback/s:acct-a::f2'));
    final plainAgain = await Hive.openBox<dynamic>('finance_prefs');
    expect(plainAgain.get('k'), 1);
    await plainAgain.deleteFromDisk();
    await Hive.box<dynamic>('ai_feedback').deleteFromDisk();
  });

  test('the mark of the finished move to encrypted boxes, on every phone, '
      'does not hold up the copy', () async {
    SharedPreferences.setMockInitialValues({});
    await LegacyPlainMigration.run(
      names: const [],
      keyAvailable: true,
      openTyped: (_) => throw StateError('no box to move'),
    );
    addTearDown(
      () => Hive.deleteBoxFromDisk(LegacyPlainMigration.markerBoxName),
    );
    final list = await legacyCopySources(db);
    expect(list.whereType<LegacyUnreadableSource>().map((s) => s.reason), []);
    final r = await LegacyCopier(db).run(list);
    expect(r.equal, isTrue, reason: '${r.sources.map((s) => s.differences)}');
    expect([
      for (final h in await holds())
        if ('${h['source_ref']}'.contains(LegacyPlainMigration.markerBoxName))
          h['source_ref'],
    ], isEmpty);
  });

  test('an open box of a type the copy cannot take is reported; the other '
      'sources are still copied', () async {
    SharedPreferences.setMockInitialValues({});
    final odd = await Hive.openBox<int>('finance_prefs');
    await odd.put('k', 1);
    final list = await legacyCopySources(db);
    final unread = list.whereType<LegacyUnreadableSource>().single;
    expect(unread.name, 'finance_prefs');
    expect(unread.reason, contains('not readable'));
    expect([
      for (final s in list) s.name,
    ], containsAll(['daily_log_entries', 'finance_daily_entries']));
    await odd.deleteFromDisk();
  });

  test('a box whose data is only in its encryption twin is reported', () async {
    SharedPreferences.setMockInitialValues({});
    final twin = await Hive.openBox<dynamic>('finance_prefs__enc');
    await twin.put('k', 1);
    await twin.close();
    final unread = (await legacyCopySources(
      db,
    )).whereType<LegacyUnreadableSource>().single;
    expect(unread.name, 'finance_prefs');
    await Hive.deleteBoxFromDisk('finance_prefs__enc');
  });

  test('drift rows: owner from owner_ref, from the parent row', () async {
    await db.customStatement(
      'INSERT INTO routines (id, owner_ref, module_type, name, frequency, '
      'updated_at, '
      "created_at) VALUES ('r1', 'acct:acct-a', 'life', 'walk', 'daily', 1, 1), "
      "('r2', '', 'life', 'old', 'daily', 1, 1)",
    );
    await db.customStatement(
      'INSERT INTO routine_logs (id, routine_id, date, completed, created_at, '
      "updated_at) VALUES ('l1', 'r1', '2026-01-01', 1, 1, 1), "
      "('l2', 'r2', '2026-01-01', 0, 1, 1)",
    );
    final r = await LegacyCopier(db, batch: 1).run([
      DriftTableCopySource(db, 'routines', legacyDriftEntry('routines')!),
      DriftTableCopySource(
        db,
        'routine_logs',
        legacyDriftEntry('routine_logs')!,
      ),
    ]);
    expect(r.equal, isTrue);
    final h = {for (final x in await holds()) x['source_ref']: x['owner_ref']};
    expect(h, {
      'drift/routines/["r1"]': 'acct:acct-a',
      'drift/routines/["r2"]': '',
      'drift/routine_logs/["l1"]': 'acct:acct-a',
      'drift/routine_logs/["l2"]': '',
    });
    expect(
      legacyDriftEntry('finance_transactions')!.name,
      'FinanceTransactions',
    );
    expect(legacyDriftEntry('no_such_table'), isNull);
  });

  test('drift rows: a table with its own owner column that is not an '
      'OwnedRows root keeps each owner; negative rowids are read', () async {
    await db.customStatement(
      'INSERT INTO finance_transactions (rowid, owner_ref, id, date, type, '
      'amount, category, created_at, updated_at) VALUES '
      "(-5, 'acct:acct-a', 'f1', '2026-01-01', 'expense', 10.5, 'food', 1, 1), "
      "(2, 'acct:acct-b', 'f2', '2026-01-01', 'expense', 3, 'food', 1, 1), "
      "(3, '', 'f3', '2026-01-01', 'expense', 1, 'food', 1, 1)",
    );
    final r = await LegacyCopier(db, batch: 1, moneyOf: legacyCopyMoney).run([
      DriftTableCopySource(
        db,
        'finance_transactions',
        legacyDriftEntry('finance_transactions')!,
      ),
    ]);
    expect(r.equal, isTrue);
    final h = {for (final x in await holds()) x['source_ref']: x['owner_ref']};
    expect(h, {
      'drift/finance_transactions/["f1"]': 'acct:acct-a',
      'drift/finance_transactions/["f2"]': 'acct:acct-b',
      'drift/finance_transactions/["f3"]': '',
    });
  });

  test(
    'app_meta: top-level keys unclaimed, slice keys with their scope',
    () async {
      final meta = await Hive.openBox<dynamic>('app_meta');
      await meta.put('meta', {
        'scopes': {
          'acct-a': {
            'todayFocusAreas': ['sleep'],
            'odd': 1,
            1: 'int key',
            '1': 'text key',
          },
          'acct-b': <String, Object?>{},
          'guest': 'not a map',
        },
        'userProfile': {'name': 'Invented'},
      });
      final r = await LegacyCopier(db).run([HiveBoxCopySource(meta)]);
      expect(r.equal, isTrue);
      final h = {
        for (final x in await holds())
          x['source_ref']! as String: '${x['owner_ref']}|${x['legacy_name']}',
      };
      expect(h, {
        'hive/app_meta/s:meta/"scopes"/"acct-a"/"todayFocusAreas"':
            'acct:acct-a|app_meta#scopes.todayFocusAreas',
        'hive/app_meta/s:meta/"scopes"/"acct-a"/"odd"':
            'acct:acct-a|app_meta#scopes.other',
        // An int key and its text form stay two values.
        'hive/app_meta/s:meta/"scopes"/"acct-a"/${legacyEncode(1)}':
            'acct:acct-a|app_meta#scopes.other',
        'hive/app_meta/s:meta/"scopes"/"acct-a"/"1"':
            'acct:acct-a|app_meta#scopes.other',
        // An empty slice is kept as one value.
        'hive/app_meta/s:meta/"scopes"/"acct-b"':
            'acct:acct-b|app_meta#scopes.other',
        'hive/app_meta/s:meta/"scopes"/"guest"': 'guest|app_meta#scopes.other',
        'hive/app_meta/s:meta/"userProfile"': '|app_meta#userProfile',
      });
    },
  );

  test('box parts: a key family finds its part, else #other', () {
    expect(
      legacyBoxEntry('health_v2_cache', 'acct-a::mood_list')!.name,
      'health_v2_cache#mood_list',
    );
    expect(
      legacyBoxEntry('health_v2_cache', 'acct-a::routine_2026_1_2')!.name,
      'health_v2_cache#routine_<y>_<m>_<d>',
    );
    expect(
      legacyBoxEntry('health_v2_cache', 'acct-a::zzz')!.name,
      'health_v2_cache#other',
    );
    expect(legacyBoxEntry('daily_log_entries', 'x')!.name, 'daily_log_entries');
    expect(legacyBoxEntry('no_such_box', 'x'), isNull);
    expect(legacyIsAsideKey('a::b::aside'), isTrue);
    expect(legacyIsAsideKey('a::aside'), isFalse);
  });

  test('typed values keep every field by index; enums their byte', () {
    legacyAdapterFor = (v) => v is _Typed ? _TypedAdapter() : null;
    addTearDown(() => legacyAdapterFor = (_) => null);
    final plain = legacyHivePlain(_Typed('x', 3)) as LegacyTyped;
    expect(plain.type, '_Typed');
    expect(plain.fields, {
      0: 'x',
      1: 3,
      7: Uint8List.fromList([1, 2]),
    });
    expect(legacyDecode(legacyEncode(plain)), plain);
    // No adapter: kept as is, so the codec refuses it and it is reported.
    expect(
      () => legacyEncode(legacyHivePlain(Object())),
      throwsA(isA<LegacyCodecRefused>()),
    );
  });

  test('an adapter write the recorder cannot follow is refused and '
      'reported; the run goes on', () async {
    legacyAdapterFor = (v) => v is _Odd ? _OddAdapter() : null;
    addTearDown(() => legacyAdapterFor = (_) => null);
    final r = await LegacyCopier(db).run([
      HiveBoxCopySource.snapshot('daily_log_entries', {
        'acct-a::odd': _Odd(),
        'acct-a::ok': {'note': 'kept'},
      }),
    ]);
    expect(r.sources.single.refused, 1);
    expect(r.sources.single.copied, 1);
    expect(r.sources.single.differences['acct:acct-a'], contains('refused'));
  });

  test('plan counts per store, name and owner without writing', () async {
    final counts = await LegacyCopyPlan.plan(sources(), limit: 5);
    final m = {for (final c in counts) '${c.name}/${c.ownerRef}': c.values};
    expect(m['daily_log_entries/acct:acct-a'], 8);
    expect(m['finance_daily_entries/'], 1);
    expect(await holds(), isEmpty);
  });
}

class _Typed {
  _Typed(this.a, this.b);
  final String a;
  final int b;
}

class _TypedAdapter extends TypeAdapter<_Typed> {
  @override
  final int typeId = 250;
  @override
  _Typed read(BinaryReader reader) => throw UnimplementedError();
  @override
  void write(BinaryWriter writer, _Typed obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.a)
      ..writeByte(1)
      ..write(obj.b)
      ..writeByte(7)
      ..writeByteList([1, 2]);
  }
}

class _ListSource implements LegacyCopySource {
  _ListSource(this.values);
  final List<LegacyCopyValue> values;
  @override
  String get store => 'hive';
  @override
  String get name => 'daily_log_entries';
  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async =>
      after == null
      ? LegacyCopyPage(values, 'end', done: true)
      : const LegacyCopyPage([], null, done: true);
}

class _Odd {}

class _OddAdapter extends TypeAdapter<_Odd> {
  @override
  final int typeId = 251;
  @override
  _Odd read(BinaryReader reader) => throw UnimplementedError();
  @override
  void write(BinaryWriter writer, _Odd obj) {
    writer.writeByte(1);
    // A writer method of a newer Hive the recorder does not know.
    // ignore: avoid_dynamic_calls
    (writer as dynamic).writeVarInt(1);
  }
}
