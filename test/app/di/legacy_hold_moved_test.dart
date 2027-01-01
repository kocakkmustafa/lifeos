// A record keeps its copies wherever it went: a guest's record that became an
// account's, an import done again under a new id, a record the sync joined.
// Erased for good, all of its copies go; copies of other records stay
// (L2-031, L2-045). Real gate, real boxes, the real moves and the real copy;
// invented data only.

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/di/guest_memory_move.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/app/di/legacy_hold_erasure_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_boxes.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/data/repositories/tracker_sync_gate_writer.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _a = 'acct-a';
const _mood = 'mood:2026-12-01';
final _now = DateTime(2026, 12, 1, 9);

class _Reminders extends Fake implements RoutineNotificationService {
  @override
  Future<bool> cancel(String routineId) async => true;
  @override
  Future<void> rehydrateAll() async {}
}

Cell _cell(String id, String label, {Map<String, Object?>? data}) => Cell(
  id: id,
  family: CellFamily.event,
  domain: LifeDomain.life,
  kind: id.split(':').first,
  label: label,
  occurredAt: _now,
  recordedAt: _now,
  provenance: Provenance.userStated,
  data: data ?? const {'value': 3},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256));
  late Directory dir;
  late AppDatabase db;
  late BrainDatabase brain;
  late BrainPersistenceOwner open;
  late ProviderContainer container;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferences.setMockInitialValues({});
    WriteGateRuntime.resetForTest();
    dir = await Directory.systemTemp.createTemp('legacy_moved_');
    ScopeService.setCurrentUserId(null);
    BackupLifecycle.debugResetForTesting();
    FlutterSecureStorage.setMockInitialValues({'lifeos_device_id': 'fixture'});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    await EncryptionKeyManager.getOrGenerateKeyFromStorage();
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(dir.path, cipher: cipher);
    // An app that ran before: its device-wide marks are there.
    await HiveService.writeAppMeta({'schemaVersion': 1});
    db = AppDatabase.forTesting(NativeDatabase.memory());
    brain = BrainDatabase(NativeDatabase.memory());
    open = BrainPersistenceOwner(brain, BrainStorageMode.encrypted, null);
    LegacyLiveValues.brain = () => open;
    container = ProviderContainer(
      overrides: [
        ...persistentBrainOverrides(brain, mode: BrainStorageMode.encrypted),
        appDatabaseProvider.overrideWithValue(db),
        routineNotificationServiceProvider.overrideWithValue(_Reminders()),
      ],
    );
    container.read(brainStoreProvider);
    await startWriteGateRuntime(db, diag: (_) {});
  });

  tearDown(() async {
    LegacyLiveValues.brain = null;
    container.dispose();
    WriteGateRuntime.resetForTest();
    await brain.close();
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    GuestLegacyRows.debugReset();
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    ScopeService.setCurrentUserId(null);
    await dir.delete(recursive: true);
  });

  Future<void> copy() async => LegacyCopier(
    db,
    moneyOf: legacyCopyMoney,
  ).run(await legacyCopySources(db, brain: () => open));

  Future<Map<String, String>> held() async => {
    for (final r
        in await db
            .customSelect(
              'SELECT owner_ref, source_ref, payload FROM legacy_holds',
            )
            .get())
      '${r.read<String>('owner_ref')} ${r.read<String>('source_ref')}': r
          .read<String>('payload'),
  };

  /// The holds that still carry [words].
  Future<List<String>> carrying(String words) async => [
    for (final e in (await held()).entries)
      if (e.value.contains(words)) e.key,
  ];

  /// [user] is active and every start-up move has run.
  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await container.read(accountRowsFollowProvider).run();
  }

  /// "Yes" to the question about the guest's memory.
  Future<void> takeMemory(String user) async => expect(
    await container.read(guestMemoryMoveProvider).accept(user),
    GuestMemoryMoveResult.moved,
  );

  dynamic boxOf(String name) =>
      OwnedBoxes.byName(name)?.openBox ??
      (name == 'user_profile' || name == 'lifeos'
          ? Hive.box<dynamic>(name)
          : Hive.box<Map>(name));

  /// The boxes whose records go from the guest to the first account and that
  /// the copy holds.
  final moving =
      {
          ...OwnedBoxes.names,
          'health_daily_entries',
          'streak_day_statuses',
          'streak_user_status',
        }.where((n) {
          final e = lookupLegacyKind(LegacyStore.box, n);
          return e != null && e.outcome != LegacyOutcome.exempt;
        }).toList()
        ..sort();

  group('a guest record that became the first account\'s', () {
    for (final again in [false, true]) {
      test('in every box whose records move'
          '${again ? ', copied again after the move' : ''}', () async {
        expect(moving, hasLength(greaterThan(12)));
        final tried = <String>[];
        for (final (i, name) in moving.indexed) {
          final store = OwnedBoxes.byName(name);
          if (store != null) await store.open();
          final box = boxOf(name);
          if (box is Box<Map> == false &&
              box is Box<String> == false &&
              box is Box<dynamic> == false) {
            continue;
          }
          final row = {'id': 'rec-$i', 'note': 'Words $i.'};
          try {
            await box.put(
              'guest::rec-$i',
              box is Box<String> ? jsonEncode(row) : row,
            );
          } on Object {
            continue; // typed objects: computed, not held by its key
          }
          tried.add(name);
        }
        expect(tried, hasLength(greaterThan(12)));
        await copy();
        await use(_a);
        for (final (i, name) in moving.indexed) {
          if (!tried.contains(name)) continue;
          expect(boxOf(name).containsKey('guest::rec-$i'), isFalse);
          expect(boxOf(name).containsKey('$_a::rec-$i'), isTrue, reason: name);
        }
        if (again) await copy();
        final left = <String>[];
        for (final (i, name) in moving.indexed) {
          if (!tried.contains(name)) continue;
          expect(await carrying('Words $i.'), isNotEmpty, reason: name);
          await boxOf(name).delete('$_a::rec-$i');
          await RecordErasureHook.erased('rec-$i');
          left.addAll(await carrying('Words $i.'));
        }
        expect(left, isEmpty);
      });
    }

    test('a journal entry; the others of the list stay', () async {
      await putJournalListInScope('guest', [
        {'id': 'j1', 'text': 'First words'},
        {'id': 'j2', 'text': 'Second words'},
      ]);
      await copy();
      await use(_a);
      expect(
        Hive.box<dynamic>('lifeos').containsKey('guest::journal_entries'),
        isFalse,
      );
      // The guest writes a diary of their own later.
      await putJournalListInScope('guest', [
        {'id': 'j3', 'text': 'Third words'},
      ]);
      await JournalGateWriter.erase(_a, (e) => e['id'] == 'j1');
      expect(await carrying('First words'), isEmpty);
      expect(await carrying('Second words'), isNotEmpty);
    });

    test('an entry of a list in the personal box, and the words a record was '
        'told in', () async {
      final box = Hive.box<dynamic>('app_meta_personal');
      await box.put('guest::reminders', [
        {'id': 'rem-1', 'title': 'Call at nine'},
        {'id': 'rem-2', 'title': 'Call at ten'},
      ]);
      Map<String, Object?> ref(String input, String record) => {
        'input': input,
        'item': 'i',
        'kind': 'journal',
        'origin': 'confirmed',
        'span': [0, 1],
        'record': record,
      };
      await box.put('guest::story_origins', {
        's:in-1': 'Told in one story',
        's:in-2': 'Told in another',
        'r:j-1': ref('in-1', 'rec-1'),
        'r:j-2': ref('in-2', 'rec-2'),
      });
      await copy();
      await use(_a);
      expect(box.containsKey('guest::story_origins'), isFalse);
      await RecordErasureHook.erased('rem-1');
      await RecordErasureHook.erased('rec-1');
      expect(await carrying('Call at nine'), isEmpty);
      expect(await carrying('Call at ten'), isNotEmpty);
      expect(await carrying('Told in one story'), isEmpty);
      expect(await carrying('Told in another'), isNotEmpty);
    });

    test('a row of the main database without a named owner', () async {
      await db.customStatement(
        'INSERT INTO routines (id, owner_ref, module_type, name, frequency, '
        "created_at, updated_at) VALUES ('r-1', '', 'life', 'Read daily', "
        "'daily', '2026-12-01T09:00:00.000Z', '2026-12-01T09:00:00.000Z')",
      );
      await copy();
      expect(await carrying('Read daily'), isNotEmpty);
      await use(_a);
      await copy();
      await db.customStatement("DELETE FROM routines WHERE id = 'r-1'");
      await RecordErasureHook.erased('r-1');
      expect(await carrying('Read daily'), isEmpty);
    });

    test('a memory fact and a person', () async {
      final facts = container.read(memoryFactsServiceProvider);
      final fact = await facts.add(content: 'Remembered words');
      await facts.add(content: 'Kept words');
      await Hive.box<dynamic>('lifeos').put(PeopleCardKeys.keyOf('guest'), [
        {
          'id': 'c-1',
          'name': 'Invented One',
          'createdAt': '2026-12-01T09:00:00Z',
        },
        {
          'id': 'c-2',
          'name': 'Invented Two',
          'createdAt': '2026-12-01T09:00:00Z',
        },
      ]);
      await copy();
      await use(_a);
      await takeMemory(_a);
      final box = HiveService.aiMemoryFactsBox()!;
      final key = '$_a::${fact.id}';
      await box.put(key, {
        ...box.get(key)!,
        'deleted': true,
        'deletedAt': DateTime.now()
            .subtract(const Duration(days: 60))
            .toIso8601String(),
      });
      expect(await facts.purgeExpiredDeletions(), 1);
      expect(await carrying('Remembered words'), isEmpty);
      expect(await carrying('Kept words'), isNotEmpty);

      await const PeopleStore().remove('c-1');
      expect(await carrying('Invented One'), isEmpty);
      expect(await carrying('Invented Two'), isNotEmpty);
    });
  });

  group('the guest\'s brain', () {
    dynamic repo() => container.read(brainStoreProvider).session.repository;

    Future<void> guestDay() async {
      await repo().upsertCell(_cell(_mood, 'Guest mood'));
      await repo().upsertCell(_cell('note:1', 'Guest note'));
      await repo().upsertEdge(
        Edge(
          id: 'edge-1',
          fromCellId: _mood,
          toCellId: 'note:1',
          type: EdgeType.values.first,
          provenance: Provenance.userStated,
          validFrom: _now,
        ),
      );
    }

    Future<List<String>> edges() async => [
      ...(await held()).keys.where((k) => k.contains('edge-1')),
    ];

    for (final other in [false, true]) {
      test('a moved cell takes its copy and that of its relation'
          '${other ? ', stored under a scoped id' : ''}', () async {
        if (other) {
          // Somebody else has the plain id already.
          ScopeService.setCurrentUserId('acct-b');
          await repo().upsertCell(_cell(_mood, 'Mood of b'));
          ScopeService.setCurrentUserId(null);
          await HiveService.writeAppMeta({
            ...HiveService.readAppMeta()!,
            GuestDataClaim.metaKey: {'owner': _a},
          });
        }
        await guestDay();
        await copy();
        expect(await edges(), hasLength(1));
        await use(_a);
        await takeMemory(_a);
        await repo().removeCell(_mood);
        expect(await carrying('Guest mood'), isEmpty);
        expect(await edges(), isEmpty);
        expect(await carrying('Guest note'), isNotEmpty);
        if (other) expect(await carrying('Mood of b'), isNotEmpty);
      });
    }

    test('a day joined with the account\'s own: the move keeps the copy, the '
        'erasure takes both', () async {
      const water = 'water:2026-12-01';
      await repo().upsertCell(
        _cell(water, 'Guest water', data: {'value': 250}),
      );
      ScopeService.setCurrentUserId(_a);
      await repo().upsertCell(
        _cell(
          water,
          'Account water',
          data: {
            'value': 300,
            'story': {'s-2': 300},
          },
        ),
      );
      await copy();
      await use(_a);
      await takeMemory(_a);
      expect(await carrying('Guest water'), isNotEmpty);
      // Nothing of the move is written down as an erasure still to finish.
      await finishLegacyHoldErasures(db);
      expect(await carrying('Guest water'), isNotEmpty);
      await repo().removeCell(water);
      expect(await carrying('water'), isEmpty);
    });

    for (final yes in [true, false]) {
      test(
        'a cell from before owners were noted, which is the guest\'s: '
        '${yes ? 'moved, its copy goes' : 'kept apart, its copy stays'}',
        () async {
          await HiveService.writeAppMeta({
            ...HiveService.readAppMeta()!,
            GuestDataClaim.brainLegacyMetaKey: {'owner': 'guest'},
          });
          final raw = DriftBrainRepository(brain);
          await raw.upsertCell(_cell(_mood, 'Old mood'));
          await raw.upsertCell(_cell('note:1', 'Old note'));
          await copy();
          expect(await carrying('Old mood'), [' brain/cells/$_mood']);
          await use(_a);
          if (yes) {
            // The account has a note of its own: the old one stays the guest's, and
            // with it the rule for cells that name nobody.
            await repo().upsertCell(_cell('note:1', 'Account note'));
            await takeMemory(_a);
          } else {
            await raw.removeCell(_mood); // the guest's own deletion
            await repo().upsertCell(_cell(_mood, 'Account mood'));
          }
          await repo().removeCell(_mood);
          expect(await carrying('Old mood'), hasLength(yes ? 0 : 1));
          expect(await carrying('Old note'), isNotEmpty);
        },
      );
    }

    test('a move cut before the copy knew of it is told again', () async {
      await guestDay();
      await copy();
      await use(_a);
      final tell = guestCellsWent;
      guestCellsWent = (_, _) async => throw StateError('cut');
      final move = container.read(guestMemoryMoveProvider);
      expect(await move.accept(_a), GuestMemoryMoveResult.unfinished);
      guestCellsWent = tell;
      await move.resume();
      await repo().removeCell(_mood);
      expect(await carrying('Guest mood'), isEmpty);
      expect(await carrying('Guest note'), isNotEmpty);
    });

    test('what the guest writes on that day later stays the guest\'s; the '
        'moved words go from its copy too', () async {
      await guestDay();
      await copy();
      await use(_a);
      await takeMemory(_a);
      await use(null);
      await repo().upsertCell(_cell(_mood, 'Later guest mood'));
      await use(_a);
      await repo().removeCell(_mood);
      expect(await carrying('Guest mood'), isEmpty);
      expect(await carrying('Later guest mood'), hasLength(1));
      // Copied anew it is a copy of the guest's own record.
      await use(null);
      await repo().upsertCell(_cell(_mood, 'Latest guest mood'));
      await copy();
      await brain.customStatement('DELETE FROM cells');
      await use(_a);
      await repo().upsertCell(_cell(_mood, 'Account mood'));
      await repo().removeCell(_mood);
      expect(await carrying('Latest guest mood'), hasLength(1));
    });

    test('kept apart, or deleted by the guest before the move: the copy '
        'stays when the account erases its own record of that day', () async {
      await guestDay();
      await copy();
      await brain.customStatement('DELETE FROM cells WHERE label = ?', [
        'Guest mood',
      ]);
      await use(_a);
      await takeMemory(_a);
      await repo().upsertCell(_cell(_mood, 'Account mood'));
      await repo().removeCell(_mood);
      expect(await carrying('Guest mood'), hasLength(1));
    });
  });

  test('a person of a later account, held under its key alone; those of the '
      'first account stay', () async {
    Map<String, Object?> card(String id, String name) => {
      'id': id,
      'name': name,
      'createdAt': '2026-12-01T09:00:00Z',
    };
    await use(_a);
    final main = Hive.box<dynamic>('lifeos');
    await main.put(PeopleCardKeys.keyOf(_a), [card('c-1', 'Invented One')]);
    await main.put(PeopleCardKeys.keyOf('acct-b'), [
      card('c-1', 'Invented Two'),
      card('c-3', 'Invented Three'),
    ]);
    await copy();
    ScopeService.setCurrentUserId('acct-b');
    await const PeopleStore().remove('c-1');
    expect(await carrying('Invented One'), hasLength(1));
    expect(await carrying('Invented Two'), isEmpty);
    expect(await carrying('Invented Three'), hasLength(1));
  });

  group('copies of other records stay', () {
    Box<Map> health() => Hive.box<Map>('health_daily_entries');

    test('an account with its own records: nothing moved to it, a like id is '
        'another record', () async {
      await health().put('guest::ext-1', {'id': 'ext-1', 'note': 'Of guest'});
      await copy();
      await health().delete('guest::ext-1');
      await health().put('$_a::own', {'id': 'own', 'note': 'Own'});
      await use(_a);
      final meta = HiveService.readAppMeta()![GuestDataClaim.metaKey] as Map;
      expect(meta[GuestDataClaim.decisionField], GuestDataClaim.keep);
      await RecordErasureHook.erased('ext-1');
      expect(await carrying('Of guest'), hasLength(1));
    });

    test('a later account never reaches a guest copy; the guest\'s standing '
        'record keeps its own', () async {
      await health().put('guest::ext-1', {'id': 'ext-1', 'note': 'Of guest'});
      await copy();
      await use(_a);
      await use('acct-b');
      await RecordErasureHook.erased('ext-1');
      expect(await carrying('Of guest'), hasLength(1));

      await health().put('guest::ext-1', {'id': 'ext-1', 'note': 'Of guest'});
      ScopeService.setCurrentUserId(_a);
      await RecordErasureHook.erased('ext-1');
      expect(await carrying('Of guest'), hasLength(1));
    });

    test('what the guest wrote after the move', () async {
      await use(_a);
      // The move was settled an hour ago.
      final meta = HiveService.readAppMeta()!;
      await HiveService.writeAppMeta({
        ...meta,
        GuestDataClaim.claimedAtKey: {
          for (final e in (meta[GuestDataClaim.claimedAtKey] as Map).entries)
            '${e.key}': (e.value as int) - 3600000,
        },
      });
      await use(null);
      await health().put('guest::ext-1', {'id': 'ext-1', 'note': 'Of guest'});
      await copy();
      await health().delete('guest::ext-1');
      await use(_a);
      await RecordErasureHook.erased('ext-1');
      expect(await carrying('Of guest'), hasLength(1));
    });

    test('trackers of the guest never move: the same id of the account is '
        'another tracker', () async {
      final box = Hive.box<Map>('lifeos_categories');
      await box.put('guest::water', {'id': 'water', 'title': 'Guest title'});
      await copy();
      await box.delete('guest::water');
      await use(_a);
      await RecordErasureHook.erased('water');
      expect(await carrying('Guest title'), hasLength(1));
    });
  });

  group('a record under a new id', () {
    Future<void> health(String id, String note) => Hive.box<Map>(
      'health_daily_entries',
    ).put('$_a::$id', {'id': id, 'note': note});

    test('an import undone and done again: the copy of the first time goes '
        'with it, the other rows stay', () async {
      await use(_a);
      String id(String ext, int n) => 'journal:src:acct:$_a:dayone:$ext:$n';
      Future<void> put(List<(String, String)> rows) =>
          putJournalListInScope(_a, [
            for (final (id, text) in rows) {'id': id, 'text': text},
          ]);
      await put([
        (id('U-1', 1), 'Quiet evening'),
        (id('U-2', 1), 'Early start'),
      ]);
      await health(id('U-9', 1), 'Slept well');
      await copy();
      // Undone, then chosen again: the next attempt, a new id. The list hold
      // is copied anew, the entry of a box keeps its first copy.
      await put([(id('U-1', 2), 'Quiet evening')]);
      await Hive.box<Map>('health_daily_entries').clear();
      await health(id('U-9', 3), 'Slept well');
      await health(id('U-8', 1), 'Slept badly');
      await copy();
      expect(await carrying('Slept well'), hasLength(2));
      await Hive.box<Map>(
        'health_daily_entries',
      ).delete('$_a::${id('U-9', 3)}');
      await RecordErasureHook.erased(id('U-9', 3));
      expect(await carrying('Slept well'), isEmpty);
      expect(await carrying('Slept badly'), hasLength(1));
      await JournalGateWriter.erase(_a, (e) => e['id'] == id('U-1', 2));
      expect(await carrying('Quiet evening'), isEmpty);
    });

    test('ids made of the write key (a tracker, a person)', () async {
      await use(_a);
      const key = 'story:in-1:i-1';
      Future<void> journal(int n) => db.customStatement(
        'INSERT INTO write_journals (journal_id, ts, source, origin, kind, '
        'op, record_id, occurred_at, status, step_count, schema_version, '
        "inverse_enc, owner_ref) VALUES (?, 1, 'ui', 'confirmed', 'tracker', "
        "'create', '', 0, 'applied', 1, 1, x'', 'acct:$_a')",
        ['j-$key:$n'],
      );
      await journal(1);
      await journal(2);
      final trackers = Hive.box<Map>('lifeos_categories');
      final first = trackerIdOf('tracker:$key:1');
      final second = trackerIdOf('tracker:$key:2');
      await trackers.put('$_a::$first', {'id': first, 'title': 'Pages read'});
      final main = Hive.box<dynamic>('lifeos');
      await main.put(PeopleCardKeys.keyOf(_a), [
        {'id': personCardIdOf('person:$key:1'), 'name': 'Invented One'},
        {'id': 'c-2', 'name': 'Invented Two'},
      ]);
      await copy();
      await trackers.delete('$_a::$first');
      await main.put(PeopleCardKeys.keyOf(_a), [
        {'id': 'c-2', 'name': 'Invented Two'},
      ]);
      await RecordErasureHook.erased(second);
      expect(await carrying('Pages read'), isEmpty);
      await RecordErasureHook.erased(personCardIdOf('person:$key:2'));
      expect(await carrying('Invented One'), isEmpty);
      expect(await carrying('Invented Two'), hasLength(1));
    });
  });

  test('a record the sync joined with the other phone\'s version keeps one '
      'id: erased, no version of it stays', () async {
    await use(_a);
    final box = Hive.box<Map>('lifeos_category_entries');
    await box.put('$_a::e-1', {
      'id': 'e-1',
      'trackerId': 't-1',
      'note': 'Version here',
      'updatedAtEpochMs': 1,
    });
    await copy();
    await TrackerSyncGateWriter.apply(
      TrackerSyncGateWriter.entries,
      'e-1',
      verify: () {},
      decide: (local) => {
        ...?local,
        'note': 'Version there',
        'updatedAtEpochMs': 2,
      },
    );
    await copy();
    await box.delete('$_a::e-1');
    await RecordErasureHook.erased('e-1');
    expect(await carrying('Version'), isEmpty);
  });
}
