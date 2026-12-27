// L2-022: the guest area's memory moves to one account, on request, once.
//
// Real files: encrypted Hive boxes and a brain database on disk; "restart"
// closes both, drops the provider container and opens them again. Synthetic
// data only.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/guest_memory_move.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/guest_memory_job.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/user_profile_store.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_export_filter.dart';
import 'package:lifeos/features/brain/data/brain_legacy_claim.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/people_store.dart';
import 'package:lifeos/features/brain/domain/people_suggest.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/story_day_cells.dart' show kStorySumKinds;

final _day = DateTime.utc(2026, 12, 1, 9);

Cell _cell(
  String id, {
  String kind = 'habit',
  Map<String, Object?> data = const {'value': 1},
  DateTime? recordedAt,
}) => Cell(
  id: id,
  family: CellFamily.event,
  domain: LifeDomain.life,
  kind: kind,
  label: id,
  occurredAt: _day,
  recordedAt: recordedAt ?? _day,
  provenance: Provenance.userStated,
  data: data,
);

const _insight = MemoryFact(
  id: 'derived:sleep-mood',
  content: 'More sleep goes with a better mood.',
  addedAt: '2026-12-01T09:00:00.000',
  derivedKey: 'sleep-mood',
  sourceRefs: ['sleep', 'mood'],
);

class _Died implements Exception {
  const _Died();
}

/// The real box, until the "process" dies at step [dieAt]: from then on no
/// write arrives.
class _DyingBox extends Fake implements Box<Map> {
  _DyingBox(this.real);
  final Box<Map> real;
  int? dieAt;
  int steps = 0;
  bool dead = false;

  /// Listing the rows fails as soon as a finished move is on record.
  bool failOnceMoved = false;

  void _tick() {
    if (dead || steps == dieAt) {
      dead = true;
      throw const _Died();
    }
    steps++;
  }

  @override
  bool get isOpen => real.isOpen;
  @override
  Iterable<dynamic> get keys =>
      failOnceMoved && real.values.any((row) => row['answer'] == 'moved')
      ? throw const _Died()
      : real.keys;
  @override
  bool containsKey(dynamic key) => real.containsKey(key);
  @override
  Map? get(dynamic key, {Map? defaultValue}) => real.get(key);
  @override
  Future<void> put(dynamic key, Map value) async {
    _tick();
    await real.put(key, value);
  }

  @override
  Future<void> delete(dynamic key) async {
    _tick();
    await real.delete(key);
  }

  @override
  Future<void> flush() async {
    _tick();
    await real.flush();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = List<int>.generate(32, (i) => (i * 5 + 3) % 256);
  late Directory dir;
  late ProviderContainer container;
  late BrainDatabase db;
  late _DyingBox box;

  Future<void> boot({
    BrainStorageMode mode = BrainStorageMode.encrypted,
  }) async {
    await HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));
    db = BrainDatabase(NativeDatabase(File('${dir.path}/brain.sqlite')));
    box = _DyingBox(HiveService.aiMemoryFactsBox()!);
    container = ProviderContainer(
      overrides: [
        ...persistentBrainOverrides(db, mode: mode),
        memoryFactsServiceProvider.overrideWith(
          (_) => MemoryFactsService.forTesting(() => box),
        ),
      ],
    );
  }

  Future<void> shutDown() async {
    container.dispose();
    await db.close();
    await Hive.close();
  }

  Future<void> restart() async {
    await shutDown();
    await boot();
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_022_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    BackupLifecycle.debugResetForTesting();
    await boot();
  });

  tearDown(() async {
    await shutDown();
    GuestLegacyRows.debugReset();
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    EncryptedBoxOpener.debugCipherProvider = null;
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  GuestMemoryMove move() => container.read(guestMemoryMoveProvider);
  MemoryFactsService facts() => container.read(memoryFactsServiceProvider);

  Future<Set<String>> cellsOf(String? user) async {
    ScopeService.setCurrentUserId(user);
    final session = container.read(brainStoreProvider).session;
    return {for (final c in await session.repository.queryCells()) c.id};
  }

  Set<String> factsOf(String? user) {
    ScopeService.setCurrentUserId(user);
    return {for (final f in facts().all()) f.content};
  }

  Future<GuestMemoryOffer?> signIn(String user) {
    ScopeService.setCurrentUserId(user);
    return move().offer();
  }

  /// Two linked cells, two facts, one insight and one rejected insight.
  Future<void> seedGuest() async {
    ScopeService.setCurrentUserId(null);
    final brain = container.read(brainStoreProvider).session.repository;
    await brain.upsertCell(_cell('habit:1'));
    await brain.upsertCell(_cell('goal:1', kind: 'goal'));
    await brain.upsertEdge(
      const Edge(
        id: 'e1',
        fromCellId: 'habit:1',
        toCellId: 'goal:1',
        type: EdgeType.temporal,
        provenance: Provenance.deterministic,
      ),
    );
    await facts().syncDerived([
      _insight,
      MemoryFact.fromMap({
        ..._insight.toMap(),
        'id': 'derived:rejected',
        'derivedKey': 'rejected',
        'content': 'Rejected insight.',
      }),
    ]);
    expect(await facts().delete('derived:rejected'), isTrue);
    // L2-099: a derived relation is memory only after the person's yes; the
    // guest kept this one.
    expect(await facts().approveDerived(_insight.id), isTrue);
    await facts().add(content: 'Likes tea');
    await facts().add(content: 'Runs on Sundays');
  }

  const guestCells = {'habit:1', 'goal:1'};
  final guestFacts = {'Likes tea', 'Runs on Sundays', _insight.content};

  Future<void> expectAllWith(String user) async {
    expect(await cellsOf(user), guestCells);
    expect(factsOf(user), guestFacts);
    final repo = container.read(brainStoreProvider).session.repository;
    expect(await repo.edgesOf('habit:1'), hasLength(1));
    expect(await cellsOf(null), isEmpty);
    expect(factsOf(null), isEmpty);
    expect(
      box.real.keys.where(
        (k) => '$k'.startsWith('guest::') || !'$k'.contains('::'),
      ),
      isEmpty,
    );
    expect(await db.select(db.cells).get(), hasLength(2));
  }

  test('signing in asks and moves nothing; no keeps it apart; a later yes '
      'moves everything', () async {
    await seedGuest();
    final offer = (await signIn('a'))!;
    expect((offer.cells, offer.facts, offer.answered), (2, 3, false));
    expect(await cellsOf('a'), isEmpty);
    expect(factsOf('a'), isEmpty);

    await move().decline('a');
    await restart();
    expect(await cellsOf('a'), isEmpty);
    expect(factsOf('a'), isEmpty);
    final later = (await move().offer())!;
    expect((later.total, later.answered), (5, true));
    expect(await cellsOf(null), guestCells);
    expect(factsOf(null), guestFacts);

    ScopeService.setCurrentUserId('a');
    expect(await move().accept('a'), GuestMemoryMoveResult.moved);
    await expectAllWith('a');
    // The rejected insight stays rejected in the account.
    ScopeService.setCurrentUserId('a');
    await facts().syncDerived([
      MemoryFact.fromMap({..._insight.toMap(), 'id': 'derived:rejected'}),
    ]);
    expect(factsOf('a'), isNot(contains('Rejected insight.')));
    expect(await move().offer(), isNull);
  });

  test(
    'closing the app without an answer moves nothing and asks again',
    () async {
      await seedGuest();
      await signIn('a');
      await restart();
      final offer = (await signIn('a'))!;
      expect((offer.total, offer.answered), (5, false));
      expect(await cellsOf('a'), isEmpty);
    },
  );

  test('a repeated tap moves once', () async {
    await seedGuest();
    await signIn('a');
    final results = await Future.wait([
      move().accept('a'),
      move().accept('a'),
      move().accept('a'),
    ]);
    expect(results.toSet(), {GuestMemoryMoveResult.moved});
    await expectAllWith('a');
  });

  test(
    'a yes for an account that is no longer signed in moves nothing',
    () async {
      await seedGuest();
      await signIn('a');
      ScopeService.setCurrentUserId('b');
      expect(await move().accept('a'), GuestMemoryMoveResult.notStarted);
      expect(await cellsOf(null), guestCells);
      expect(factsOf(null), guestFacts);
      expect(box.real.keys.where((k) => '$k'.contains('~guest')), isEmpty);
    },
  );

  test('a second account of the phone gets nothing once the first took it, and '
      'sees none of it', () async {
    await seedGuest();
    await signIn('a');
    await move().accept('a');
    expect(await signIn('b'), isNull);
    expect(await move().accept('b'), GuestMemoryMoveResult.notStarted);
    expect(await cellsOf('b'), isEmpty);
    expect(factsOf('b'), isEmpty);
    await expectAllWith('a');
  });

  for (final answered in [true, false]) {
    test('a later account is never asked and cannot take it, the first still '
        'can (${answered ? 'after its no' : 'without an answer'})', () async {
      await seedGuest();
      final first = (await signIn('a'))!;
      expect(first.tookGuestRecords, isNull, reason: 'there are none');
      if (answered) await move().decline('a');
      ScopeService.setCurrentUserId(null);
      await restart();
      expect(await signIn('b'), isNull);
      expect(await move().accept('b'), GuestMemoryMoveResult.notStarted);
      expect(await cellsOf('b'), isEmpty);
      expect(factsOf('b'), isEmpty);
      expect(await cellsOf(null), guestCells);
      expect(factsOf(null), guestFacts);
      expect(GuestMemoryJob.read(box.real, 'b'), isNull);
      final later = (await signIn('a'))!;
      expect((later.total, later.answered), (5, answered));
      expect(await move().accept('a'), GuestMemoryMoveResult.moved);
      await expectAllWith('a');
    });
  }

  test('while the first account is not known nobody is asked', () async {
    await seedGuest();
    ScopeService.setCurrentUserId('a');
    expect(GuestDataClaim.ownerOf(HiveService.readAppMeta() ?? {}), isNull);
    expect(await move().accept('a'), GuestMemoryMoveResult.notStarted);
    expect(await cellsOf(null), guestCells);
    expect(factsOf(null), guestFacts);
  });

  test('says "already yours" about the other guest records only while none is '
      'left in the guest area', () async {
    Future<void> record(String id) async {
      ScopeService.setCurrentUserId(null);
      await Hive.box<Map>('health_daily_entries').put('guest::$id', {
        'id': id,
        'trackerType': 'steps',
        'value': 10.0,
        'date': '2026-12-01T00:00:00.000',
      });
    }

    await seedGuest();
    await record('before');
    final first = (await signIn('a'))!;
    expect(Hive.box<Map>('health_daily_entries').keys, ['a::before']);
    expect((first.tookGuestRecords, first.staying), (true, 0));

    // Signed out, the guest writes on; the claim does not run again.
    await record('after');
    expect((await signIn('a'))!.tookGuestRecords, isFalse);
    expect(
      Hive.box<Map>('health_daily_entries').keys,
      unorderedEquals(['a::before', 'guest::after']),
    );
    await Hive.box<Map>('health_daily_entries').delete('guest::after');
    expect((await move().offer())!.tookGuestRecords, isTrue);

    ScopeService.setCurrentUserId(null);
    await HiveService.writeBox('guest::journal_entries', [
      {'date': '2026-12-02', 'content': 'later'},
    ]);
    expect((await signIn('a'))!.tookGuestRecords, isFalse);
    await HiveService.writeBox('guest::journal_entries', []);
    expect((await signIn('a'))!.tookGuestRecords, isTrue);

    final profiles = await UserProfileStore.open();
    await profiles.put('guest::profile', {'name': 'x'});
    expect((await signIn('a'))!.tookGuestRecords, isFalse);
    await profiles.delete('guest::profile');

    await record('third');
    expect((await signIn('a'))!.tookGuestRecords, isFalse);
    // An unfinished erase leaves copies behind: say nothing.
    await const CaptureEraseIntents().begin(
      'guest',
      const CaptureEraseIntent(
        kind: 'water',
        day: '2026-12-01',
        entryId: 'gone',
      ),
    );
    expect((await signIn('a'))!.tookGuestRecords, isNull);
  });

  test('an account with its own records: those of the guest stay', () async {
    await seedGuest();
    final health = Hive.box<Map>('health_daily_entries');
    await health.put('a::own', {'id': 'own'});
    expect((await signIn('a'))!.tookGuestRecords, isNull);
    await health.put('guest::g', {'id': 'g'});
    expect((await move().offer())!.tookGuestRecords, isFalse);
  });

  test('an answer whose write reported an error is not called "nothing '
      'moved"', () async {
    await seedGuest();
    await signIn('a');
    box
      ..steps = 0
      ..dieAt = 1; // the answer is put, its flush fails
    expect(await move().accept('a'), GuestMemoryMoveResult.unfinished);
  });

  test('a finished move is called moved, also when what follows it '
      'fails', () async {
    await seedGuest();
    await signIn('a');
    box.failOnceMoved = true;
    expect(await move().accept('a'), GuestMemoryMoveResult.moved);
    box.failOnceMoved = false;
    await expectAllWith('a');
  });

  test('a day report written after the yes stays with the guest, although it '
      'is dated to the start of its day', () async {
    await seedGuest();
    await signIn('a');
    box
      ..steps = 0
      ..dieAt = 1; // the answer is put, the brain has not moved
    expect(await move().accept('a'), GuestMemoryMoveResult.unfinished);
    await restart();
    ScopeService.setCurrentUserId(null);
    final brain = container.read(brainStoreProvider).session.repository;
    await brain.upsertCell(_cell('zr:2026-12-01:sleep')); // recorded: _day
    ScopeService.setCurrentUserId('b');
    await move().resume();
    expect(await cellsOf('a'), guestCells);
    expect(await cellsOf(null), {'zr:2026-12-01:sleep'});
    expect(GuestMemoryJob.read(box.real, 'a')!.cells, isNull);
  });

  group('a day report the answer was about', () {
    const report = 'zr:2026-12-01:sleep';
    const old = {'value': 6, 'note': 'short night'};

    /// The yes is stored, nothing has moved; the app starts as a guest.
    Future<void> cutAfterYes() async {
      await seedGuest();
      final brain = container.read(brainStoreProvider).session.repository;
      await brain.upsertCell(_cell(report, data: old));
      expect((await signIn('a'))!.cells, 3);
      box
        ..steps = 0
        ..dieAt = 1;
      expect(await move().accept('a'), GuestMemoryMoveResult.unfinished);
      await restart();
      ScopeService.setCurrentUserId(null);
    }

    Future<void> write(Map<String, Object?> data) => container
        .read(brainStoreProvider)
        .session
        .repository
        .upsertCell(_cell(report, data: data)); // same id, same dates

    Future<Object?> valueFor(String? user) async {
      ScopeService.setCurrentUserId(user);
      final repo = container.read(brainStoreProvider).session.repository;
      return (await repo.cellById(report))?.data['value'];
    }

    test('stays with the guest when it was written again after the yes; the '
        'account can still take it with a new yes', () async {
      await cutAfterYes();
      await write(const {'value': 8, 'note': 'slept in'});
      ScopeService.setCurrentUserId('b');
      await move().resume();
      expect(await cellsOf('a'), guestCells);
      expect(await cellsOf(null), {report});
      expect(await valueFor(null), 8);
      expect(factsOf('a'), guestFacts);

      final offer = (await signIn('a'))!;
      expect((offer.cells, offer.answered, offer.unfinished), (1, true, false));
      expect(await move().accept('a'), GuestMemoryMoveResult.moved);
      expect(await valueFor('a'), 8);
      expect(await cellsOf(null), isEmpty);
    });

    test('stays also when the account itself repeats the yes', () async {
      await cutAfterYes();
      await write(const {'value': 8});
      await signIn('a');
      expect(await move().accept('a'), GuestMemoryMoveResult.moved);
      expect(await cellsOf('a'), guestCells);
      expect(await valueFor(null), 8);
    });

    for (final kind in kStorySumKinds) {
      test("L2-100, L2-156: a day of $kind joins the account's day of stories "
          'under its lock, also when the move was cut', () async {
        final water = '$kind:2026-12-01';
        final locked = <String>{};
        final before = RecordErasureHook.locker;
        addTearDown(() => RecordErasureHook.locker = before);
        RecordErasureHook.locker = <T>(ids, body) {
          locked.addAll(ids);
          return before == null ? body() : before<T>(ids, body);
        };
        for (final cut in [false, true]) {
          ScopeService.setCurrentUserId(null);
          Future<void> put(num value, [Map<String, num>? story]) => container
              .read(brainStoreProvider)
              .session
              .repository
              .upsertCell(
                _cell(
                  water,
                  kind: kind,
                  data: {'value': value, 'story': ?story},
                ),
              );
          await put(250);
          ScopeService.setCurrentUserId('a');
          await put(300, {'s-2': 300});
          expect((await move().offer())!.cells, 1);
          if (cut) {
            box
              ..steps = 0
              ..dieAt = 1;
            expect(await move().accept('a'), GuestMemoryMoveResult.unfinished);
            await restart();
            ScopeService.setCurrentUserId('b');
            await move().resume();
          } else {
            expect(await move().accept('a'), GuestMemoryMoveResult.moved);
          }
          expect(await cellsOf(null), isEmpty);
          ScopeService.setCurrentUserId('a');
          final repo = container.read(brainStoreProvider).session.repository;
          final cell = (await repo.cellById(water))!;
          expect(cell.data['value'], 550);
          expect(cell.data['story'], {'s-2': 300});
          await repo.removeCell(water);
        }
        expect(locked, contains('cell:$water'));
      });
    }

    test('moves when nobody touched it, or it was saved unchanged', () async {
      await cutAfterYes();
      await write({'note': old['note'], 'value': 6.0});
      ScopeService.setCurrentUserId('b');
      await move().resume();
      expect(await cellsOf('a'), {...guestCells, report});
      expect(await valueFor('a'), 6);
      expect(await cellsOf(null), isEmpty);
    });
  });

  test(
    'a goal that starts later moves as well when the move was cut',
    () async {
      await seedGuest();
      final start = DateTime.now().add(const Duration(days: 30));
      final brain = container.read(brainStoreProvider).session.repository;
      await brain.upsertCell(_cell('goal:2', kind: 'goal', recordedAt: start));
      await signIn('a');
      box
        ..steps = 0
        ..dieAt = 1;
      expect(await move().accept('a'), GuestMemoryMoveResult.unfinished);
      await restart();
      ScopeService.setCurrentUserId('b');
      await move().resume();
      expect(await cellsOf('a'), {...guestCells, 'goal:2'});
      expect(await cellsOf(null), isEmpty);
    },
  );

  test('in the guest area an interrupted move waits: the guest may be '
      'writing or erasing the same cells', () async {
    await seedGuest();
    await signIn('a');
    await facts().beginGuestMove('a');
    ScopeService.setCurrentUserId(null);
    await move().resume();
    expect(await cellsOf(null), guestCells);
    expect(await cellsOf('a'), isEmpty);
    ScopeService.setCurrentUserId('b');
    await move().resume();
    await expectAllWith('a');
  });

  test('main.dart settles old rows before anybody can sign in', () {
    final main = File('lib/main.dart').readAsStringSync();
    final call = main.indexOf('GuestLegacyRows.listen(');
    expect(call, greaterThan(0));
    expect(main.indexOf('runApp(', call), greaterThan(call));
    expect(
      main.indexOf('authEvents: container.read(authServiceProvider)', call),
      greaterThan(call),
    );
    expect(main.indexOf('GuestLegacyRows.listen(', call + 1), -1);
    // Not after the app has started: the only start of the full app follows.
    expect(
      main.lastIndexOf("StartupTracker.mark('T4: before runApp')"),
      greaterThan(call),
    );
  });

  test('cut at every step, the move ends complete after a restart, and no '
      'row is ever in two accounts or in none', () async {
    // How many durable steps does a whole move take?
    await seedGuest();
    await signIn('a');
    box.steps = 0;
    await move().accept('a');
    final steps = box.steps;
    expect(steps, greaterThan(10));

    for (var dieAt = 0; dieAt < steps; dieAt++) {
      await shutDown();
      await dir.delete(recursive: true);
      await dir.create();
      ScopeService.setCurrentUserId(null);
      await boot();
      await seedGuest();
      await signIn('a');
      box
        ..steps = 0
        ..dieAt = dieAt;
      final result = await move().accept('a');
      expect(result, isNot(GuestMemoryMoveResult.moved), reason: '$dieAt');

      // The very next look, before anything is finished.
      Future<void> once() async {
        final a = await cellsOf('a');
        final g = await cellsOf(null);
        expect(a.intersection(g), isEmpty, reason: '$dieAt');
        expect(a.union(g), guestCells, reason: '$dieAt');
        final fa = factsOf('a');
        final fg = factsOf(null);
        expect(fa.intersection(fg), isEmpty, reason: '$dieAt');
        expect(fa.union(fg), guestFacts, reason: '$dieAt');
      }

      await once();
      await restart();
      await once();
      final begun = GuestMemoryJob.read(box.real, 'a') != null;
      // Somebody else is signed in at the next start.
      ScopeService.setCurrentUserId('b');
      await move().resume();
      expect(await cellsOf('b'), isEmpty);
      expect(factsOf('b'), isEmpty);
      if (begun) {
        await expectAllWith('a');
      } else {
        // The answer itself never reached the disk: nothing moved.
        expect(await cellsOf(null), guestCells, reason: '$dieAt');
        ScopeService.setCurrentUserId('a');
        await move().accept('a');
        await expectAllWith('a');
      }
    }
  }, timeout: const Timeout(Duration(minutes: 5)));

  test(
    'while a move is unfinished no other account is offered the rest',
    () async {
      await seedGuest();
      await signIn('a');
      box
        ..steps = 0
        ..dieAt = 8;
      await move().accept('a');
      box.dieAt = null;
      expect(await signIn('b'), isNull);
      expect(await move().accept('b'), GuestMemoryMoveResult.notStarted);
    },
  );

  test('a guest who edits after a cut move finishes it first', () async {
    await seedGuest();
    await signIn('a');
    box
      ..steps = 0
      ..dieAt = 8;
    await move().accept('a');
    await restart();
    ScopeService.setCurrentUserId(null);
    await facts().add(content: 'New guest fact');
    expect(factsOf(null), {'New guest fact'});
    expect(factsOf('a'), guestFacts);
    await move().resume();
    expect(factsOf(null), {'New guest fact'});
  });

  test('what the guest records after the yes is not part of a resumed '
      'move', () async {
    await seedGuest();
    await signIn('a');
    // Only the answer is on disk.
    await facts().beginGuestMove('a');
    await restart();
    ScopeService.setCurrentUserId(null);
    final later = _cell('habit:later');
    await container
        .read(brainStoreProvider)
        .session
        .repository
        .upsertCell(
          Cell(
            id: later.id,
            family: later.family,
            domain: later.domain,
            kind: later.kind,
            label: later.label,
            occurredAt: later.occurredAt,
            recordedAt: DateTime.now().add(const Duration(seconds: 5)),
            provenance: later.provenance,
          ),
        );
    // In the guest area the move waits; it goes on at the next sign-in.
    ScopeService.setCurrentUserId('b');
    await move().resume();
    expect(await cellsOf(null), {'habit:later'});
    expect(await cellsOf('a'), guestCells);
  });

  test('the account keeps its own rows; the rest of the guest stays', () async {
    ScopeService.setCurrentUserId('a');
    await container
        .read(brainStoreProvider)
        .session
        .repository
        .upsertCell(_cell('habit:1', data: const {'value': 9}));
    await facts().add(content: 'Likes tea');
    for (var i = 0; i < MemoryFactsService.maxFacts - 2; i++) {
      await facts().add(content: 'own $i');
    }
    await seedGuest();
    final offer = (await signIn('a'))!;
    expect((offer.cells, offer.facts), (1, 1), reason: 'room for one fact');
    expect(offer.staying, 3, reason: 'habit:1, "Likes tea" and the insight');
    await move().accept('a');
    expect(factsOf('a'), hasLength(MemoryFactsService.maxFacts));
    expect(factsOf('a'), contains('Runs on Sundays'));
    expect(factsOf(null), {'Likes tea', _insight.content});
    expect(await cellsOf(null), {'habit:1'});
    ScopeService.setCurrentUserId('a');
    final repo = container.read(brainStoreProvider).session.repository;
    expect((await repo.cellById('habit:1'))!.data['value'], 9);
  });

  group('an unfinished erase of the guest', () {
    const quick = 'quick_capture';
    const today = '2026-12-01';

    Future<void> seedErase() async {
      ScopeService.setCurrentUserId(null);
      final brain = container.read(brainStoreProvider).session.repository;
      await brain.upsertCell(
        _cell('mood:$today', data: const {'value': 3, 'source': quick}),
      );
      await brain.upsertCell(
        _cell('water:$today', data: const {'value': 700, 'source': quick}),
      );
      await brain.upsertCell(
        _cell('sleep:$today', data: const {'value': 7, 'source': quick}),
      );
      final health = Hive.box<Map>('health_daily_entries');
      Map<String, Object> row(String id, String type, double value) => {
        'id': id,
        'trackerType': type,
        'value': value,
        'source': quick,
        'date': '${today}T00:00:00.000',
        'createdAt': '${today}T09:00:00.000',
      };
      await health.put('guest::w1', row('w1', 'hydration_ml', 500));
      await health.put('guest::w2', row('w2', 'hydration_ml', 200));
      await health.put('guest::s1', row('s1', 'sleep_tst_min', 420));
      const intents = CaptureEraseIntents();
      await intents.begin(
        'guest',
        CaptureEraseIntent(
          kind: 'mood',
          day: today,
          cellRev: _day.millisecondsSinceEpoch,
        ),
      );
      await intents.begin(
        'guest',
        const CaptureEraseIntent(kind: 'water', day: today, entryId: 'w1'),
      );
      await intents.begin(
        'guest',
        const CaptureEraseIntent(kind: 'sleep', day: today, entryId: 's1'),
      );
    }

    test('is applied first: erased rows do not come back', () async {
      await seedErase();
      final offer = (await signIn('a'))!;
      expect(offer.cells, 1);
      await move().accept('a');
      expect(await cellsOf('a'), {'water:$today'});
      final a = container.read(brainStoreProvider).session.repository;
      ScopeService.setCurrentUserId('a');
      expect(a, isNotNull);
      final cells = await DriftBrainRepository(db).queryCells();
      expect(cells.single.data['value'], 200);
      expect(await cellsOf(null), isEmpty);
      expect(CaptureEraseIntents.hasPending('guest'), isTrue);
    });

    test('does not hold back a corrected cell when the move was cut', () async {
      await seedErase();
      await signIn('a');
      box
        ..steps = 0
        ..dieAt = 1;
      expect(await move().accept('a'), GuestMemoryMoveResult.unfinished);
      await restart();
      ScopeService.setCurrentUserId('b');
      await move().resume();
      expect(await cellsOf('a'), {'water:$today'});
      final cells = await DriftBrainRepository(db).queryCells();
      expect(cells.single.data['value'], 200);
      expect(await cellsOf(null), isEmpty);
    });

    test('that cannot be read stops everything', () async {
      await seedErase();
      await Hive.box<dynamic>(
        'secure_settings',
      ).put('capture_erase_v1::guest::9', {'v': 99});
      expect(await signIn('a'), isNull);
      expect(await move().accept('a'), GuestMemoryMoveResult.notStarted);
      expect(await cellsOf(null), hasLength(3));
    });
  });

  test(
    'a brain that does not last, or closed boxes: no question, no move',
    () async {
      await seedGuest();
      await shutDown();
      await boot(mode: BrainStorageMode.inMemoryFallback);
      expect(await signIn('a'), isNull);
      expect(await move().accept('a'), GuestMemoryMoveResult.notStarted);
      await restart();
      ScopeService.setCurrentUserId('a');
      await Hive.box<dynamic>('secure_settings').close();
      expect(await move().offer(), isNull);
      expect(await move().accept('a'), GuestMemoryMoveResult.notStarted);
      await restart();
      ScopeService.setCurrentUserId('a');
      await box.real.close();
      expect(await move().offer(), isNull);
      expect(await move().accept('a'), GuestMemoryMoveResult.notStarted);
      await restart();
      expect(await cellsOf(null), guestCells);
      expect(factsOf(null), guestFacts);
    },
  );

  test('erasure and export see the moved rows under the new owner', () async {
    await seedGuest();
    await signIn('a');
    await move().accept('a');
    ScopeService.setCurrentUserId('a');
    expect(await visibleBrainCellIds(db), hasLength(2));
    ScopeService.setCurrentUserId(null);
    expect(await visibleBrainCellIds(db), isEmpty);
    expect(await container.read(brainStoreProvider).purgeOwner('acct:a'), 2);
    await HiveService.clearScopeData('a');
    expect(box.real.keys, isEmpty, reason: 'the answer goes too');
  });

  test('an unfinished move dies with a deleted account', () async {
    await seedGuest();
    await signIn('a');
    await facts().beginGuestMove('a');
    await HiveService.clearScopeData('a');
    await move().resume();
    expect(factsOf(null), guestFacts);
    expect(await cellsOf(null), guestCells);
  });

  test('a finished job is told apart from other rows of the box', () async {
    await signIn('a');
    await facts().declineGuestMove('a');
    expect(factsOf('a'), isEmpty);
    expect(await facts().purgeExpiredDeletions(), 0);
    expect(GuestMemoryJob.read(box.real, 'a')!.answer.name, 'separate');
  });

  group('rows from before per-account stamping on a guest phone', () {
    Future<void> seedOld() async {
      ScopeService.setCurrentUserId(null);
      // Every real start has written this before anybody signs in.
      await HiveService.writeAppMeta({
        ...?HiveService.readAppMeta(),
        'schemaVersion': 1,
      });
      await DriftBrainRepository(db).upsertCell(_cell('old:1'));
      await box.real.put('old-fact', {
        'id': 'old-fact',
        'content': 'Old fact',
        'addedAt': '2026-01-01T00:00:00.000',
      });
    }

    String? owner(String key) =>
        (HiveService.readAppMeta()?[key] as Map?)?['owner'] as String?;

    test('do not go to the account without the question', () async {
      await seedOld();
      GuestLegacyRows.listen();
      ScopeService.setCurrentUserId('a');
      expect(BrainLegacyClaim.resolve('acct:a'), 'guest');
      expect(await cellsOf('a'), isEmpty);
      expect(factsOf('a'), isEmpty);
      final offer = (await move().offer())!;
      expect((offer.cells, offer.facts), (1, 1));
      expect(await cellsOf(null), {'old:1'});
      expect(factsOf(null), {'Old fact'});

      ScopeService.setCurrentUserId('a');
      await move().accept('a');
      expect(await cellsOf('a'), {'old:1'});
      expect(factsOf('a'), {'Old fact'});
      expect(factsOf(null), isEmpty);
      expect(await cellsOf('b'), isEmpty);
      // Nothing old is left: the usual rule again.
      expect(owner(GuestDataClaim.brainLegacyMetaKey), 'acct:a');
      expect(owner(GuestDataClaim.memoryLegacyMetaKey), 'a');
    });

    // A confirmation link starts the app: the sign-in is there before storage
    // is, and the first-account claim runs right after it opened.
    // [events]: (restored, account) as the auth service reports them.
    Future<void> signInWhileClosed(List<(bool, String?)> events) async {
      await seedOld();
      await shutDown();
      HiveService.debugResetInitializedForTesting();
      expect(HiveService.readAppMeta(), isNull);
      final auth = StreamController<AuthUser?>(sync: true);
      addTearDown(auth.close);
      GuestLegacyRows.listen(authEvents: auth.stream);
      for (final (restored, id) in events) {
        ScopeService.setSessionRestoredOnly(restored);
        auth.add(id == null ? null : AuthUser(id: id, email: ''));
      }
      ScopeService.setCurrentUserId('a');
      await boot();
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    }

    test('nor when the sign-in came before storage was open', () async {
      await signInWhileClosed([(true, null), (false, 'a')]);
      expect(await cellsOf('a'), isEmpty);
      expect(factsOf('a'), isEmpty);
      final offer = (await move().offer())!;
      expect((offer.cells, offer.facts), (1, 1));
      expect(await cellsOf(null), {'old:1'});
      expect(factsOf(null), {'Old fact'});
    });

    for (final (name, events) in <(String, List<(bool, String?)>)>[
      ('no event yet', []),
      ('restored', [(true, 'a')]),
      ('restored, then its token refreshed', [(true, 'a'), (false, 'a')]),
    ]) {
      test('a stored session at a normal start still owns them '
          '($name)', () async {
        await signInWhileClosed(events);
        expect(await cellsOf('a'), {'old:1'});
        expect(factsOf('a'), {'Old fact'});
      });
    }

    test('a guest phone without such rows keeps the usual rule', () async {
      GuestLegacyRows.listen();
      expect(await signIn('a'), isNull);
      expect(owner(GuestDataClaim.brainLegacyMetaKey), 'acct:a');
      expect(owner(GuestDataClaim.memoryLegacyMetaKey), 'a');
    });

    test(
      'a restored session (same person after an update) still owns them',
      () async {
        await seedOld();
        GuestLegacyRows.listen();
        ScopeService.setSessionRestoredOnly(true);
        ScopeService.setCurrentUserId('a');
        expect(await cellsOf('a'), {'old:1'});
        expect(factsOf('a'), {'Old fact'});
      },
    );

    test('a phone that already had an account is not touched', () async {
      ScopeService.setCurrentUserId('a');
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      await seedOld();
      GuestLegacyRows.listen();
      ScopeService.setCurrentUserId('b');
      expect(BrainLegacyClaim.resolve('acct:b'), isNot('guest'));
      expect(await cellsOf('b'), isEmpty);
    });
  });

  test('the offer provider finishes a cut move by itself', () async {
    await seedGuest();
    await signIn('a');
    await facts().beginGuestMove('a');
    await restart();
    ScopeService.setCurrentUserId('b');
    final sub = container.listen(guestMemoryOfferProvider, (_, _) {});
    addTearDown(sub.close);
    expect(await container.read(guestMemoryOfferProvider.future), isNull);
    await expectAllWith('a');
  });

  test('stamps after the move', () async {
    await seedGuest();
    await signIn('a');
    await move().accept('a');
    final cells = await DriftBrainRepository(db).queryCells();
    expect(cells.map(BrainCellOwnership.stampOf).toSet(), {'acct:a'});
  });

  group('L2-083: people cards', () {
    Map<String, Object?> v161(String id, String name) => {
      'id': id,
      'name': name,
      'isRole': false,
      'createdAt': '2026-10-01T00:00:00.000Z',
      'mentions': [
        {'date': '2026-10-01', 'snippet': '$name ile kahve'},
      ],
    };

    List<String> namesOf(String? user) {
      ScopeService.setCurrentUserId(user);
      return [for (final c in const PeopleStore().list()) c.name];
    }

    Future<void> guestCards() async {
      ScopeService.setCurrentUserId(null);
      const store = PeopleStore();
      await store.link(
        {const PersonSuggestion(name: 'Ayşe', isRole: false)},
        date: DateTime(2026, 12, 1),
        text: 'Ayşe ile kahve',
      );
      // Another Ayşe: her own card.
      await store.link(
        {const PersonSuggestion(name: 'Ayşe', isRole: false)},
        date: DateTime(2026, 12, 2),
        text: 'Ayşe ile yürüyüş',
      );
    }

    test(
      'the guest\'s cards move only after the yes, to the first account; '
      'two cards of one name stay two; after a no they stay with the guest',
      () async {
        await guestCards();
        final offer = (await signIn('a'))!;
        expect(offer.people, 2);
        expect(namesOf('a'), isEmpty);
        await move().decline('a');
        await restart();
        expect(namesOf('a'), isEmpty);
        expect(namesOf(null), ['Ayşe', 'Ayşe']);

        expect(await signIn('b'), isNull);
        expect(namesOf('b'), isEmpty);

        ScopeService.setCurrentUserId('a');
        expect(await move().accept('a'), GuestMemoryMoveResult.moved);
        expect(namesOf('a'), ['Ayşe', 'Ayşe']);
        expect(namesOf(null), isEmpty);
        expect(namesOf('b'), isEmpty);
      },
    );

    test('a card the guest makes after the yes stays with the guest when a '
        'cut move is finished', () async {
      await guestCards();
      await signIn('a');
      final ids = PeopleCardKeys.guestCardsFor(
        Hive.box<dynamic>('lifeos'),
        'a',
      ).toList();
      // The yes is written; the app dies before anything moved.
      await facts().beginGuestMove('a', people: ids);
      await restart();
      ScopeService.setCurrentUserId(null);
      await const PeopleStore().link(
        {const PersonSuggestion(name: 'Mert', isRole: false)},
        date: DateTime(2026, 12, 3),
        text: 'Mert aradı',
      );
      ScopeService.setCurrentUserId('a');
      await move().resume();
      expect(namesOf('a'), ['Ayşe', 'Ayşe']);
      expect(namesOf(null), ['Mert']);
    });

    group('written by 1.6.1 under the one bare key', () {
      Future<void> seed161() async {
        ScopeService.setCurrentUserId(null);
        await HiveService.writeAppMeta({
          ...?HiveService.readAppMeta(),
          'schemaVersion': 1,
        });
        await Hive.box<dynamic>('lifeos').put(PeopleCardKeys.legacyKey, [
          v161('c1', 'Ayşe'),
          v161('c2', 'Ayşe'),
        ]);
      }

      String? owner() =>
          (HiveService.readAppMeta()?[GuestDataClaim.memoryLegacyMetaKey]
                  as Map?)?['owner']
              as String?;

      test('the person signed in before the update sees them and takes them '
          'over at the first change; a second account never', () async {
        await seed161();
        GuestLegacyRows.listen();
        ScopeService.setSessionRestoredOnly(true);
        ScopeService.setCurrentUserId('a');
        expect(namesOf('a'), ['Ayşe', 'Ayşe']);
        await const PeopleStore().link(
          {const PersonSuggestion(name: 'Mert', isRole: false)},
          date: DateTime(2026, 12, 3),
          text: 'Mert',
        );
        expect(
          Hive.box<dynamic>('lifeos').containsKey(PeopleCardKeys.legacyKey),
          isFalse,
        );
        expect(namesOf('a'), ['Ayşe', 'Ayşe', 'Mert']);
        ScopeService.setSessionRestoredOnly(false);
        expect(namesOf('b'), isEmpty);
        expect(namesOf(null), isEmpty);
        await restart();
        expect(namesOf('a'), ['Ayşe', 'Ayşe', 'Mert']);
      });

      test('on a guest phone they stay the guest\'s until the yes; a no keeps '
          'them with the guest also after the question', () async {
        await seed161();
        GuestLegacyRows.listen();
        ScopeService.setCurrentUserId('a');
        expect(namesOf('a'), isEmpty);
        final offer = (await move().offer())!;
        expect(offer.people, 2);
        expect(namesOf(null), ['Ayşe', 'Ayşe']);
        expect(owner(), 'guest');

        ScopeService.setCurrentUserId('a');
        await move().decline('a');
        await restart();
        ScopeService.setCurrentUserId('a');
        await move().offer();
        expect(namesOf('a'), isEmpty);
        expect(namesOf(null), ['Ayşe', 'Ayşe']);
        expect(owner(), 'guest');

        ScopeService.setCurrentUserId('a');
        expect(await move().accept('a'), GuestMemoryMoveResult.moved);
        expect(namesOf('a'), ['Ayşe', 'Ayşe']);
        expect(namesOf(null), isEmpty);
        expect(namesOf('b'), isEmpty);
        expect(owner(), 'a');
      });
    });
  });
}
