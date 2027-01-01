// L2-229: made-up lives of one phone. Guests, a first and a second account
// take turns; each saves, deletes, takes back, is handed over to the record
// store or back, is erased; the app starts again at any moment, and the move
// of what a guest wrote before the first account may fail for as long as it
// likes. After every step each person sees exactly what is theirs, and
// nothing that somebody still has is gone from the phone. The steps come from
// a seed: a failure names it.
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/di/life_plan_binding.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/owner_traces.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/repositories/read/life_read_repository_impl.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/life_plan_story_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/sources/old_tables_search_source.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';

const _guest = 'guest', _a = 'acct:user-a', _b = 'acct:user-b';
const _families = [SingleStoreFamily.things, SingleStoreFamily.lifePlans];

class _EmptyBrain implements LegacyCopySource {
  const _EmptyBrain(this.name);
  @override
  String get store => 'brain';
  @override
  final String name;
  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async =>
      const LegacyCopyPage([], null, done: true);
}

class _NoReminders extends Fake implements RoutineNotificationService {
  @override
  Future<bool> cancel(String routineId) async => true;
  @override
  Future<void> rehydrateAll() async {}
}

/// Something saved: a thing with a service, or a plan with a step.
typedef _Item = ({SingleStoreFamily family, String id, String name});

/// A write that can be taken back: what it did to whose things.
typedef _Done = ({String journal, _Item item, bool added});

/// One phone and what each person on it must see.
class _Phone {
  _Phone(this.db, this.gate, this.random);
  final AppDatabase db;
  final DriftJournaledWriter gate;
  final Random random;

  final steps = <String>[];
  String who = _guest;
  String? first;
  final has = <String, Set<_Item>>{_guest: {}, _a: {}, _b: {}};

  /// Written as records by the guest before [first], not moved yet.
  final waiting = {for (final f in _families) f: <_Item>{}};
  final done = <String, List<_Done>>{_guest: [], _a: [], _b: []};
  var _made = 0;

  T _one<T>(List<T> of) => of[random.nextInt(of.length)];
  bool _chance(int percent) => random.nextInt(100) < percent;

  static bool _moving = true;

  Future<void> start(String as) async {
    who = as;
    ScopeService.setCurrentUserId(
      as == _guest ? null : as.substring('acct:'.length),
    );
    if (first == null && as != _guest) {
      // From here on the earlier guest's things are the account's: at once
      // what stands in the old tables, later what has become records.
      first = as;
      for (final f in _families) {
        final records = await SingleStoreMarks.reasonOf(db, _guest, f) != null;
        final of = has[_guest]!.where((i) => i.family == f).toSet();
        (records ? waiting[f]! : has[as]!).addAll(of);
        has[_guest]!.removeAll(of);
      }
    }
    await AccountRowsFollow(
      db,
      _NoReminders(),
      settleMoved: OwnerTraces(
        db,
        cellKeys: (_) async => const {},
        brainHeldBy: (_, _) async => const {},
      ).settleMoved,
    ).run();
    if (first case final String first) {
      for (final f in _families) {
        final stuck =
            !_moving ||
            (has[first]!.any((i) => i.family == f && i.name == 'damaged') &&
                !await SingleStoreMarks.isOn(db, first, f));
        if (!stuck) {
          has[first]!.addAll(waiting[f]!);
          waiting[f]!.clear();
        }
      }
    }
  }

  Future<String> _lastJournal() async =>
      (await db
              .customSelect(
                'SELECT journal_id FROM write_journals ORDER BY ts DESC, '
                'rowid DESC LIMIT 1',
              )
              .getSingle())
          .read<String>('journal_id');

  LifePlanStoryWrite _told(String id) => LifePlanStoryWrite(
    gate: gate,
    owner: OwnerAtWrite.now(),
    key: 'k${_made++}',
    storyRecordId: id,
    source: WriteSource.chat,
    occurredAt: DateTime.utc(2026, 9, 9),
  );

  Future<void> save() async {
    final family = _one(_families);
    final name = 'item${_made++}x';
    final String id;
    final now = DateTime.now().toUtc();
    if (family == SingleStoreFamily.things) {
      final things = AssetsRepository(db);
      id = await things.upsertAsset(name: name, kind: 'other');
      final made = await _lastJournal();
      done[who]!.add((
        journal: made,
        item: (family: family, id: id, name: name),
        added: true,
      ));
      // A thing with a service is not taken back in one go.
      if (_chance(60)) {
        done[who]!.removeLast();
        await things.insertRecord(
          assetId: id,
          type: 'other',
          date: DateTime(2026, 6, 7),
          note: 'of $name',
        );
      }
    } else {
      id = lifePlanIdOf(name);
      final r = await LifePlanStoryWrites(db).writePlan(
        _told(name),
        type: 'project',
        title: name,
        keyOf: (t) => t,
        horizon: '1Y',
        targetDate: '2027-09-09',
        now: now,
      );
      expect(r.ok, isTrue, reason: '$r');
      if (_chance(60)) {
        final s = await LifePlanStoryWrites(db).writeProgress(
          _told('step of $name'),
          goalId: id,
          percent: 10,
          day: '2026-09-09',
          now: now,
        );
        expect(s.ok, isTrue, reason: '$s');
      } else {
        done[who]!.add((
          journal: r.journalId!,
          item: (family: family, id: id, name: name),
          added: true,
        ));
      }
    }
    has[who]!.add((family: family, id: id, name: name));
  }

  Future<void> delete() async {
    final own = has[who]!.where((i) => i.name != 'damaged').toList();
    if (own.isEmpty) return;
    final item = _one(own);
    if (item.family == SingleStoreFamily.things) {
      await AssetsRepository(db).softDeleteAsset(item.id);
    } else {
      final r = await LifePlanStoryWrites(
        db,
      ).removePlan(_told(item.id), now: DateTime.now().toUtc());
      expect(r.ok, isTrue, reason: '$r');
    }
    has[who]!.remove(item);
    done[who]!.add((journal: await _lastJournal(), item: item, added: false));
  }

  Future<void> undo() async {
    if (done[who]!.isEmpty) return;
    final last = done[who]!.removeLast();
    final r = await gate.undo(last.journal, ownerRef: who);
    if (!r.ok) return;
    steps.add('  undone');
    if (last.added) {
      // Never one that has become somebody else's since.
      expect(has[who]!.remove(last.item), isTrue, reason: 'not theirs');
    } else {
      has[who]!.add(last.item);
    }
  }

  List<LegacyCopySource> get _sources => [
    for (final t in db.allTables)
      if (legacyDriftEntry(t.actualTableName) case final e?
          when e.outcome != LegacyOutcome.exempt)
        DriftTableCopySource(db, t.actualTableName, e),
    const _EmptyBrain('cells'),
    const _EmptyBrain('edges'),
  ];

  Future<void> handOver() async {
    final o = await LegacyHandover(
      db,
      enabled: true,
    ).switchFamily(who, _one(_families), _sources);
    steps.add('  ${o.step.name} ${o.reason}');
  }

  Future<void> wayBack() async {
    final o = await LegacyHandover(
      db,
      enabled: true,
    ).rollback(who, 'test', family: _one(_families));
    steps.add('  ${o.step.name}');
  }

  Future<void> erase() async {
    await OwnedRows.deleteOf(db, ScopeService.currentScope());
    has[who]!.clear();
    done[who]!.clear();
    if (who == first) {
      for (final w in waiting.values) {
        w.clear();
      }
    }
  }

  /// The move of the records fails from now on, or works again.
  Future<void> breakOrMend() async {
    _moving = !_moving;
    await db.customStatement(
      _moving
          ? 'DROP TRIGGER stuck'
          : 'CREATE TRIGGER stuck BEFORE UPDATE OF owner_ref ON records '
                "BEGIN SELECT RAISE(ABORT, 'stuck'); END",
    );
    steps.add('  moving: $_moving');
  }

  /// A row of an account that no record can hold, or it is mended.
  Future<void> damageOrMend() async {
    final family = _one(_families);
    final table = family.tables.first;
    final there = [
      for (final MapEntry(key: owner, value: items) in has.entries)
        for (final i in items)
          if (i.family == family && i.name == 'damaged') (owner, i),
    ];
    if (there.isNotEmpty) {
      await db.customStatement(
        "DELETE FROM $table WHERE id = '${there.single.$2.id}'",
      );
      has[there.single.$1]!.remove(there.single.$2);
      return;
    }
    final owner = _one([_a, _b]);
    if (await SingleStoreMarks.isOn(db, owner, family)) return;
    final id = 'damaged${_made++}';
    await db.customStatement(
      family == SingleStoreFamily.things
          ? 'INSERT INTO physical_assets (owner_ref, id, name, kind, '
                'currency, created_at, updated_at) VALUES '
                "('$owner', '$id', 'damaged', 'other', 'TRY', -5, 1)"
          : 'INSERT INTO long_term_goals (owner_ref, id, horizon, title, '
                'description, target_date, linked_module, created_at, '
                "updated_at) VALUES ('$owner', '$id', '1Y', 'damaged', 'd', "
                "'2027-01-01', 'project', -5, 1)",
    );
    has[owner]!.add((family: family, id: id, name: 'damaged'));
  }

  Future<void> step() async {
    final (name, act) = _one([
      for (var i = 0; i < 5; i++) ('save', save),
      for (var i = 0; i < 2; i++) ('delete', delete),
      for (var i = 0; i < 2; i++) ('undo', undo),
      for (var i = 0; i < 4; i++) ('hand over', handOver),
      ('way back', wayBack),
      for (var i = 0; i < 2; i++) ('start again', () => start(who)),
      for (var i = 0; i < 3; i++) ('a guest', () => start(_guest)),
      for (var i = 0; i < 2; i++) ('account a', () => start(_a)),
      ('account b', () => start(_b)),
      for (var i = 0; i < 2; i++) ('break or mend', breakOrMend),
      ('damage or mend', damageOrMend),
      if (_chance(40)) ('erase', erase),
    ]);
    steps.add('$who: $name');
    await act();
  }

  /// What the screens, the chat and the search show whoever is signed in.
  Future<void> check() async {
    final mine = has[who]!;
    final things = AssetsRepository(db);
    final seen = <String>{};
    for (final t in await things.getAssets()) {
      seen.add(t.name);
      for (final r in await things.getRecords(t.id)) {
        expect(r.note, 'of ${t.name}');
      }
    }
    final life = LifeReadRepositoryImpl(db);
    final goals = await life.getLongTermGoals();
    seen.addAll([for (final g in goals) g.title]);
    expect(seen, {for (final i in mine) i.name}, reason: '$who sees');

    final others = {
      for (final MapEntry(:key, :value) in has.entries)
        if (key != who) ...value,
      for (final w in waiting.values) ...w,
    }.difference(mine);
    final found = [
      for (final r in await WithOldRecords(
        DatabaseSearchRecordSource(db),
        old: () => OldTablesSearchSource(db),
      ).recordsOf(who))
        r.payload,
    ].join(' ');
    // A row without a readable day is not searched.
    for (final i in mine.where((i) => i.name != 'damaged')) {
      expect(found, contains(i.name), reason: '$who finds');
    }
    for (final i in others.where((i) => i.name != 'damaged')) {
      expect(found, isNot(contains(i.name)), reason: '$who must not find');
      // Nor by its id.
      expect(await things.getAsset(i.id), isNull);
      expect(goals.any((g) => g.id == i.id), isFalse);
    }

    // Whoever it is for, nothing that stands is gone.
    final kept = [
      for (final sql in [
        'SELECT payload AS v FROM records WHERE deleted = 0',
        'SELECT name AS v FROM physical_assets WHERE deleted_at IS NULL',
        'SELECT title AS v FROM long_term_goals WHERE deleted_at IS NULL',
      ])
        for (final r in await db.customSelect(sql).get()) r.data['v'],
    ].join(' ');
    for (final i in [...mine, ...others]) {
      expect(kept, contains(i.name), reason: 'still on the phone');
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> onPhone(int seed, Future<void> Function(_Phone) body) async {
    final dir = await Directory.systemTemp.createTemp('single_store_guests_');
    ScopeService.setCurrentUserId(null);
    await HiveService.initForTesting(
      dir.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final gate = DriftJournaledWriter(
      db,
      families: {
        ...writeFamilies(db),
        for (final f in lifePlanFamilies(db)) f.kind: f,
      },
    );
    JournaledWriters.current = gate;
    _Phone._moving = true;
    final printed = debugPrint;
    debugPrint = (_, {wrapWidth}) {}; // the moves that were put off
    final phone = _Phone(db, gate, Random(seed));
    try {
      await body(phone);
    } catch (_) {
      // The steps of a failed life belong in the log of the run.
      // ignore: avoid_print
      print('seed $seed\n${phone.steps.join('\n')}');
      rethrow;
    } finally {
      debugPrint = printed;
      JournaledWriters.current = null;
      ScopeService.setCurrentUserId(null);
      await db.close();
      HiveService.debugClearOnDataChangedForTesting();
      await Hive.close();
      await dir.delete(recursive: true);
    }
  }

  final seeds = int.tryParse(Platform.environment['SEEDS'] ?? '') ?? 32;
  test('$seeds made-up lives of a phone', () async {
    var waited = 0, went = 0, records = 0;
    for (var seed = 1; seed <= seeds; seed++) {
      await onPhone(seed, (phone) async {
        await phone.start(_guest);
        // Half of them begin with a guest who is handed over and saves.
        if (seed.isEven) {
          for (final f in _families) {
            await LegacyHandover(
              phone.db,
              enabled: true,
            ).switchFamily(_guest, f, phone._sources);
          }
          await phone.save();
          await phone.save();
          if (seed % 4 == 0) await phone.breakOrMend();
        }
        var wait = false;
        for (var i = 0; i < 25; i++) {
          final before = phone.waiting.values.any((w) => w.isNotEmpty);
          await phone.step();
          await phone.check();
          final after = phone.waiting.values.any((w) => w.isNotEmpty);
          wait = wait || after;
          if (before && !after && phone.has[phone.first]!.isNotEmpty) went++;
        }
        if (wait) waited++;
        // In the end the cause is gone: everybody has what is theirs.
        if (!_Phone._moving) await phone.breakOrMend();
        for (final who in [_a, _guest, _b]) {
          await phone.start(who);
          await phone.check();
        }
        records += (await phone.db.select(phone.db.records).get()).length;
      });
    }
    // The lives did meet what they are made for.
    expect(waited, greaterThan(seeds ~/ 10));
    expect(went, greaterThan(0));
    expect(records, greaterThan(seeds));
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('while it cannot be read whose the phone is, a guest\'s records are '
      'shown to nobody and nothing is written beside them', () async {
    await onPhone(1, (phone) async {
      await phone.start(_guest);
      for (final f in _families) {
        await LegacyHandover(
          phone.db,
          enabled: true,
        ).switchFamily(_guest, f, phone._sources);
      }
      await phone.save();
      await phone.save();
      await Hive.close();
      final was = await phone.db.select(phone.db.records).get();
      final things = AssetsRepository(phone.db);
      await expectLater(() async => things.getAssets(), throwsA(anything));
      await expectLater(
        () async => things.upsertAsset(name: 'x', kind: 'other'),
        throwsA(anything),
      );
      expect(await phone.db.select(phone.db.records).get(), was);
      expect(await phone.db.select(phone.db.physicalAssets).get(), isEmpty);
    });
  });
}
