// L2-132: every kind that travels, written by the writers of the app on two
// phones of one account: add, change, delete, undo, a run that is cut, an
// older copy of the phone restored, and old rows both phones already had.
// A family may stand in `RecordSyncSwitch.families` only with its forms here.
// Real databases, handover and gate; invented values; the server is one in
// memory with the version rule of the real one, or the local stack
// (`supabase/local/lifeos-local-stack.sh records`).
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/record_sync_switch.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/repositories/record_sync_store.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/task_story_writes.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../support/record_phones_fixture.dart';

/// Row ids of the app are uuids or words of their own.
const _uuid = '30000000-0000-4000-8000-000000000001';
const _word = 'goal:story:1';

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

/// One table whose rows travel: what the app writes, as columns.
class _Kind {
  const _Kind(this.table, this.row, this.change, {this.parent, this.other});

  final String table;

  /// The columns of a new row, without id, owner and times.
  final Map<String, Object?> row;

  /// Two changes made one after the other.
  final List<Map<String, Object?>> change;

  /// Table and column of the row it hangs on.
  final (String, String)? parent;

  /// What a second row of the table has different (a natural key).
  final Map<String, Object?>? other;

  String get form => recordFormOfTable(table)!.form;
}

const _kinds = [
  _Kind(
    'finance_budgets',
    {'category': 'food', 'monthly_limit': 900.5, 'currency': 'TRY'},
    [
      {'monthly_limit': 1000.0},
      {'monthly_limit': 1100.25},
    ],
    other: {'category': 'books'},
  ),
  _Kind(
    'finance_goals',
    {
      'name': 'boat',
      'target_amount': 5000.0,
      'current_amount': 10.5,
      'monthly_contribution': 5.0,
      'target_date': '2027-01-01',
      'currency': 'TRY',
    },
    [
      {'current_amount': 250.0},
      {'name': 'small boat'},
    ],
  ),
  _Kind(
    'subscriptions',
    {
      'title': 'music',
      'amount': 59.99,
      'period': 'monthly',
      'category': 'fun',
      'next_charge_date': '2026-10-01',
      'currency': 'TRY',
      'kind': 'subscription',
      'tx_type': 'expense',
    },
    [
      {'amount': 69.99},
      {'next_charge_date': '2026-11-01'},
    ],
  ),
  _Kind(
    'assets',
    {
      'asset_name': 'gold',
      'asset_type': 'metal',
      'quantity': 3.5,
      'avg_price': 2000.0,
      'current_value_override': null,
    },
    [
      {'quantity': 4.0},
      {'current_value_override': 9000.0},
    ],
  ),
  _Kind(
    'physical_assets',
    {
      'name': 'bicycle',
      'kind': 'vehicle',
      'purchase_date': '2026-02-03',
      'purchase_cost': 1250.5,
      'currency': 'TRY',
      'mileage_km': 120.5,
    },
    [
      {'mileage_km': 200.0},
      {'name': 'old bicycle'},
    ],
  ),
  _Kind(
    'asset_maintenance_records',
    {
      'type': 'service',
      'amount': 40.25,
      'date': '2026-03-04',
      'odometer_km': 110.0,
      'note': 'chain',
    },
    [
      {'amount': 45.0},
      {'note': 'chain and oil'},
    ],
    parent: ('physical_assets', 'asset_id'),
  ),
  _Kind(
    'asset_reminders',
    {'kind': 'custom', 'title': 'new tyres', 'due_date': '2027-04-05'},
    [
      {'due_date': '2027-05-05'},
      {'title': 'winter tyres'},
    ],
    parent: ('physical_assets', 'asset_id'),
  ),
  _Kind(
    'long_term_goals',
    {
      'horizon': '1Y',
      'title': 'garden',
      'description': 'a garden with trees',
      'target_date': '2027-06-01',
      'linked_module': 'life',
      'milestones_json': '[]',
    },
    [
      {'title': 'big garden'},
      {'target_date': '2027-07-01'},
    ],
  ),
  _Kind(
    'goal_progress_logs',
    {'date': '2026-09-13', 'progress_percent': 10.0},
    [
      {'progress_percent': 20.0},
      {'progress_percent': 35.5},
    ],
    parent: ('long_term_goals', 'goal_id'),
    other: {'date': '2026-09-14'},
  ),
  _Kind(
    'program_enrollments',
    {
      'program_id': 'seed.sleep-reset-7',
      'start_date': '2026-09-10',
      'status': 'active',
      'completed_days_json': '[1]',
    },
    [
      {'completed_days_json': '[1,2]'},
      {'status': 'paused'},
    ],
  ),
];

_Kind _kindOf(String table) => _kinds.firstWhere((k) => k.table == table);

/// The columns as the writers hand them over.
class _Row extends Insertable<DataClass> {
  _Row(this.columns);
  final Map<String, Object?> columns;
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) => {
    for (final e in columns.entries) e.key: Variable<Object>(e.value),
  };
}

extension on RecordPhone {
  int get seconds => now ~/ 1000;

  SingleStoreRows<Table, DataClass> of(_Kind k) => SingleStoreRows(
    db,
    db.allTables.firstWhere((t) => t.actualTableName == k.table)
        as TableInfo<Table, DataClass>,
    nowMs: () => now,
  );

  /// Hands every family over, or [only] that one, as the start of the app does.
  Future<void> handOver([SingleStoreFamily? only]) async {
    for (final f in only == null ? SingleStoreFamily.values : [only]) {
      final o = await LegacyHandover(db, enabled: true)
          .switchFamily(kPhonesOwner, f, [
            for (final t in db.allTables)
              if (legacyDriftEntry(t.actualTableName) case final e?
                  when e.outcome != LegacyOutcome.exempt)
                DriftTableCopySource(db, t.actualTableName, e),
            const _EmptyBrain('cells'),
            const _EmptyBrain('edges'),
          ]);
      expect(o.step, LegacyHandoverStep.switched, reason: o.reason);
    }
  }

  Map<String, Object?> whole(_Kind k, String id) => {
    'id': id,
    if (k.parent == null) 'owner_ref': kPhonesOwner else k.parent!.$2: 'parent',
    ...k.row,
    'created_at': seconds,
    'updated_at': seconds,
  };

  Future<void> make(_Kind k, String id, [Map<String, Object?>? other]) async {
    if (k.parent case (final table, _)) {
      final p = _kindOf(table);
      if (await of(p).byId(kPhonesOwner, 'parent') == null) {
        await of(p).insert(kPhonesOwner, _Row(whole(p, 'parent')));
      }
    }
    await of(k).insert(kPhonesOwner, _Row({...whole(k, id), ...?other}));
  }

  Future<bool> change(_Kind k, String id, Map<String, Object?> to) =>
      of(k).update(kPhonesOwner, id, _Row({...to, 'updated_at': seconds}));

  Future<bool> remove(_Kind k, String id) =>
      change(k, id, {'deleted_at': seconds});

  /// What the screens of [k] get, each row as the table would hold it.
  Future<Map<String, Map<String, Object?>>> sees(_Kind k) async => {
    for (final r in await of(k).rawRows(kPhonesOwner))
      if (r['deleted_at'] == null) '${r['id']}': r,
  };
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();
  late RecordPhones home;
  late RecordPhone a, b;

  setUp(() async {
    home = RecordPhones(
      forms: {
        ...RecordSyncSwitch.alwaysRecords,
        for (final f in RecordSyncSwitch.families) ...f.forms,
      },
    );
    await home.start();
    a = home.phone('a');
    b = home.phone('b');
  });
  tearDown(() => home.stop());

  Future<void> tick(Future<Object?> Function() step) async {
    home.now += 60000;
    await step();
    home.now += 60000;
  }

  /// Both phones show [k] alike, and it is [expected].
  Future<void> bothSee(
    _Kind k,
    Map<String, Map<String, Object?>> expected,
  ) async {
    for (final p in [a, b]) {
      final seen = await p.sees(k);
      expect(seen.keys.toSet(), expected.keys.toSet(), reason: p.name);
      for (final e in expected.entries) {
        for (final c in e.value.entries) {
          expect(
            seen[e.key]![c.key],
            c.value,
            reason: '${p.name}: ${e.key}.${c.key}',
          );
        }
      }
    }
    expect(await a.sees(k), await b.sees(k));
  }

  test('every released family has its forms here, and no other travels', () {
    expect(
      {for (final k in _kinds) k.form},
      {for (final f in RecordSyncSwitch.families) ...f.forms},
    );
    expect(RecordSyncSwitch.alwaysRecords, {kTaskKind});
  });

  test('a family takes part only once its screens read the records', () async {
    expect(await RecordSyncStore(a.db, kPhonesOwner).takingPart(), {'task'});
    await a.handOver();
    expect(await RecordSyncStore(a.db, kPhonesOwner).takingPart(), home.forms);
    expect(await RecordSyncStore(a.db, 'acct:someone-else').takingPart(), {
      'task',
    });
  });

  for (final k in _kinds) {
    group(k.form, () {
      setUp(() async {
        await a.handOver();
        await b.handOver();
      });

      test('added, changed and deleted on either phone', () async {
        await tick(() => a.make(k, _uuid));
        await tick(() => b.make(k, _word, k.other));
        await home.settle();
        await bothSee(k, {
          _uuid: k.row,
          _word: {...k.row, ...?k.other},
        });
        await tick(() => b.change(k, _uuid, k.change[0]));
        await home.settle();
        await tick(() => a.change(k, _uuid, k.change[1]));
        await tick(() => a.remove(k, _word));
        await home.settle();
        await bothSee(k, {
          _uuid: {...k.row, ...k.change[0], ...k.change[1]},
        });
        // Nothing waits, nothing was set aside on the way.
        for (final p in [a, b]) {
          expect([
            for (final l in await p.lines())
              if (l.unsent || l.open) l.form,
          ], isEmpty);
        }
      });

      test('the undo of a change, of a deletion and of a creation', () async {
        await tick(() => a.make(k, _uuid));
        await home.settle();
        final before = (await a.sees(k))[_uuid]!;
        await tick(() => a.change(k, _uuid, k.change[0]));
        await home.settle();
        await tick(() => a.of(k).put(kPhonesOwner, _uuid, _Row(before)));
        await home.settle();
        await bothSee(k, {_uuid: k.row});
        await tick(() => b.remove(k, _uuid));
        await home.settle();
        await bothSee(k, {});
        await tick(() => b.of(k).put(kPhonesOwner, _uuid, _Row(before)));
        await home.settle();
        await bothSee(k, {_uuid: k.row});
        await tick(() => b.make(k, _word, k.other));
        await home.settle();
        await tick(() => b.of(k).put(kPhonesOwner, _word, null));
        await home.settle();
        await bothSee(k, {_uuid: k.row});
      });

      for (final how in Cut.values) {
        test('every run is cut once, before the $how', () async {
          Future<void> cutRun(RecordPhone p) async {
            var n = 0;
            home.server.cut = (r) => r.method != 'GET' && n++ == 0 ? how : null;
            await p.trySync();
            home.server.cut = null;
          }

          await tick(() => a.make(k, _uuid));
          await cutRun(a);
          await tick(() => a.change(k, _uuid, k.change[0]));
          await cutRun(a);
          await cutRun(b);
          await home.settle();
          await bothSee(k, {
            _uuid: {...k.row, ...k.change[0]},
          });
          await tick(() => b.change(k, _uuid, k.change[1]));
          await cutRun(b);
          await cutRun(a);
          await home.settle();
          await tick(() => a.remove(k, _uuid));
          await cutRun(a);
          await home.settle();
          await bothSee(k, {});
          expect(home.kept, isEmpty);
        });
      }

      test('an older copy of a phone brings nothing back and takes nothing '
          'away', () async {
        await tick(() => a.make(k, _uuid));
        await tick(() => a.make(k, _word, k.other));
        await home.settle();
        final copy = await a.copy();
        await tick(() => a.change(k, _uuid, k.change[0]));
        await tick(() => a.remove(k, _word));
        await home.settle();
        await a.goBackTo(copy);
        await home.settle();
        await bothSee(k, {
          _uuid: {...k.row, ...k.change[0]},
        });
      });

      test('both phones had the old rows: one of each stays, whatever its id, '
          'and a change reaches it', () async {
        a = home.phone('old-a');
        b = home.phone('old-b');
        home.phones
          ..remove('a')
          ..remove('b');
        for (final p in [a, b]) {
          Future<void> old(_Kind k, String id, [Map<String, Object?>? o]) {
            final row = {...p.whole(k, id), ...?o};
            return p.db.customStatement(
              'INSERT INTO ${k.table} (${row.keys.join(', ')}) '
              'VALUES (${List.filled(row.length, '?').join(', ')})',
              [...row.values],
            );
          }

          if (k.parent case (final table, _)) {
            await old(_kindOf(table), 'parent');
          }
          if (k.table == 'program_enrollments') {
            await p.db.customStatement(
              'INSERT INTO programs (id, name, description, duration_days, '
              "source, created_at, updated_at) VALUES ('seed.sleep-reset-7', "
              "'sleep', '', 7, 'seed', 1700000000, 1700000000)",
            );
          }
          await old(k, _uuid);
          await old(k, _word, k.other);
          await p.handOver();
        }
        await home.settle();
        await tick(() => b.change(k, _word, k.change[0]));
        await home.settle();
        await bothSee(k, {
          _uuid: k.row,
          _word: {...k.row, ...?k.other, ...k.change[0]},
        });
        expect(home.kept, isEmpty);
      });
    });
  }

  test('a family that holds what another phone sent has no way back', () async {
    // The other phone had the old row, this one never had it.
    final k = _kindOf('finance_goals');
    final row = a.whole(k, _uuid);
    await a.db.customStatement(
      'INSERT INTO ${k.table} (${row.keys.join(', ')}) '
      'VALUES (${List.filled(row.length, '?').join(', ')})',
      [...row.values],
    );
    await a.handOver();
    await b.handOver();
    await home.settle();
    final back = await LegacyHandover(
      b.db,
      enabled: true,
    ).rollback(kPhonesOwner, 'asked', family: SingleStoreFamily.moneyPlans);
    expect(back.step, LegacyHandoverStep.refused);
    await bothSee(k, {_uuid: k.row});
  });

  group('two clocks that disagree by days', () {
    const day = 86400000;
    for (final ahead in [-3 * day, 3 * day]) {
      test(
        '${ahead ~/ day} days: a change after the other was seen counts, and '
        'a deletion stays one',
        () async {
          final k = _kindOf('finance_goals');
          await a.handOver();
          await b.handOver();
          a.clock = ahead;
          await tick(() => a.make(k, _uuid));
          await tick(() => b.make(k, _word));
          await home.settle();
          for (final (p, name) in [(a, 'one'), (b, 'two'), (a, 'three')]) {
            await tick(() => p.change(k, _uuid, {'name': name}));
            await home.settle();
            await bothSee(k, {
              _uuid: {...k.row, 'name': name},
              _word: k.row,
            });
          }
          await tick(() => b.remove(k, _uuid));
          await tick(() => a.remove(k, _word));
          await home.settle();
          await bothSee(k, {});
        },
      );
    }
  });

  test('erased for good on one phone, edited offline on the other: gone '
      'everywhere, and it stays so', () async {
    final k = _kindOf('finance_goals');
    await a.handOver();
    await b.handOver();
    await tick(() => a.make(k, _uuid));
    await tick(() => a.make(k, _word));
    await home.settle();
    final before = (await b.sees(k))[_uuid]!;
    await tick(() => b.change(k, _uuid, k.change[0]));
    await a.engine().erase(_uuid);
    await home.settle();
    await bothSee(k, {_word: k.row});
    expect(await home.there(), hasLength(1));
    // A late writer puts the row back.
    await tick(() => b.of(k).put(kPhonesOwner, _uuid, _Row(before)));
    await home.settle();
    await bothSee(k, {_word: k.row});
    expect(await home.there(), hasLength(1));
  });

  for (final id in [_uuid, _word]) {
    for (final between in [true, false]) {
      test('a family that went back and was handed over again shows its rows '
          'on both phones, $id, ${between ? 'with' : 'without'} a run in '
          'between', () async {
        final k = _kindOf('finance_goals');
        final row = a.whole(k, id);
        await a.db.customStatement(
          'INSERT INTO ${k.table} (${row.keys.join(', ')}) '
          'VALUES (${List.filled(row.length, '?').join(', ')})',
          [...row.values],
        );
        await a.handOver();
        await b.handOver();
        await a.sync();
        final back = await LegacyHandover(
          a.db,
          enabled: true,
        ).rollback(kPhonesOwner, 'asked', family: SingleStoreFamily.moneyPlans);
        expect(back.step, LegacyHandoverStep.rolledBack);
        expect(await a.lines(), isEmpty);
        if (between) {
          home.now += 60000;
          await a.engine(forms: {kTaskKind}).run();
        }
        home.now += 60000;
        await a.handOver(SingleStoreFamily.moneyPlans);
        await home.settle();
        await bothSee(k, {id: k.row});
      });
    }
  }

  for (final what in ['erased', 'erased, cut after the mark', 'undone']) {
    for (final between in [true, false]) {
      test('a record $what offline goes from the server too when its family '
          'goes back ${between ? 'after' : 'before'} the next run', () async {
        final k = _kindOf('finance_goals');
        final row = a.whole(k, _uuid);
        await a.db.customStatement(
          'INSERT INTO ${k.table} (${row.keys.join(', ')}) '
          'VALUES (${List.filled(row.length, '?').join(', ')})',
          [...row.values],
        );
        await a.handOver();
        await b.handOver();
        final made = what == 'undone';
        if (made) await tick(() => a.make(k, _word));
        await home.settle();
        expect(await home.there(), hasLength(made ? 2 : 1));
        final id = !made
            ? _uuid
            : (await a.db
                      .customSelect(
                        "SELECT id FROM records WHERE substr(source_ref, 1, 4) = 'new/'",
                      )
                      .getSingle())
                  .read<String>('id');
        switch (what) {
          case 'erased':
            await a.engine().erase(id);
          case 'undone':
            // The undo of a creation takes the row away.
            await a.db.customStatement('DELETE FROM records WHERE id = ?', [
              id,
            ]);
          default:
            await HiveService.writePermanentErasures({id: 'record'});
        }
        if (between) await a.sync();
        final back = await LegacyHandover(
          a.db,
          enabled: true,
        ).rollback(kPhonesOwner, 'asked', family: SingleStoreFamily.moneyPlans);
        expect(back.step, LegacyHandoverStep.rolledBack);
        home.now += 60000;
        await a.engine(forms: {kTaskKind}).run();
        await a.handOver(SingleStoreFamily.moneyPlans);
        // This phone alone: the two share the list of what was erased here.
        for (var i = 0; i < 2; i++) {
          home.now += 8 * 86400000;
          await a.sync();
        }
        if (!made) expect(await home.there(), isEmpty);
        await home.settle();
        await bothSee(k, {if (made) _uuid: k.row});
      });
    }
  }

  group('a task told in a story', () {
    late TaskOwner owner;
    setUp(() => owner = TaskOwner(kPhonesAccount));
    DriftJournaledWriter gate(RecordPhone p) =>
        DriftJournaledWriter(p.db, families: writeFamilies(p.db));
    TaskStoryWrite told(RecordPhone p, String key, {String? of}) =>
        TaskStoryWrite(
          gate: gate(p),
          owner: owner,
          key: key,
          storyRecordId: of ?? key,
          source: WriteSource.ui,
          occurredAt: DateTime.fromMillisecondsSinceEpoch(p.now),
        );
    Future<List<(String, bool)>> sees(RecordPhone p) async => [
      for (final t in await TaskStoryWrites(p.db).tasks(owner))
        (t.title, t.done),
    ]..sort((x, y) => x.$1.compareTo(y.$1));
    Future<void> both(List<(String, bool)> expected) async {
      await home.settle();
      expect(await sees(a), expected);
      expect(await sees(b), expected);
    }

    DateTime at(RecordPhone p) => DateTime.fromMillisecondsSinceEpoch(p.now);

    test(
      'the later one counts, also when the other came online last',
      () async {
        Future<void> name(RecordPhone p, String key, String title) async {
          home.now += 3600000;
          final done = await TaskStoryWrites(p.db).rewrite(
            told(p, key),
            taskId: taskRecordIdOf('s1'),
            title: title,
            done: false,
            day: '2026-09-14',
            now: at(p),
          );
          expect(done.ok, isTrue);
        }

        await TaskStoryWrites(a.db).create(
          told(a, 's1'),
          title: 'bank',
          done: false,
          day: '2026-09-14',
          now: at(a),
        );
        await home.settle();
        await name(a, 's2', 'earlier');
        await name(b, 's3', 'later');
        await b.sync();
        home.now += 3600000;
        await a.sync();
        await both([('later', false)]);
      },
    );

    test('told, closed, corrected, deleted, each undone', () async {
      Future<WriteResult> ok(Future<WriteResult> r) async {
        home.now += 60000;
        final done = await r;
        expect(done.ok, isTrue, reason: '${done.error}');
        return done;
      }

      final on = {
        for (final p in [a, b]) p: TaskStoryWrites(p.db),
      };
      final made = await ok(
        on[a]!.create(
          told(a, 's1'),
          title: 'call the bank',
          done: false,
          day: '2026-09-14',
          now: at(a),
        ),
      );
      final id = taskRecordIdOf('s1');
      await both([('call the bank', false)]);
      final closed = await ok(
        on[b]!.close(told(b, 's2'), taskId: id, day: '2026-09-13', now: at(b)),
      );
      await both([('call the bank', true)]);
      home.now += 60000;
      expect(
        (await gate(b).undo(closed.journalId!, ownerRef: kPhonesOwner)).ok,
        isTrue,
      );
      await both([('call the bank', false)]);
      final gone = await ok(on[b]!.remove(told(b, 's3'), taskId: id));
      await both([]);
      home.now += 60000;
      expect(
        (await gate(b).undo(gone.journalId!, ownerRef: kPhonesOwner)).ok,
        isTrue,
      );
      await both([('call the bank', false)]);
      await ok(
        on[a]!.create(
          told(a, 's4'),
          title: 'buy soil',
          done: false,
          day: '2026-09-15',
          now: at(a),
        ),
      );
      await both([('buy soil', false), ('call the bank', false)]);
      // The first story on phone a is undone although phone b changed it:
      // whatever the gate answers, both phones show the same.
      await gate(a).undo(made.journalId!, ownerRef: kPhonesOwner);
      await home.settle();
      expect(await sees(a), await sees(b));
      expect(await sees(a), contains(('buy soil', false)));
    });

    test('closed on one phone and corrected later on the other: the later '
        'one counts whole, the closing stays readable', () async {
      await TaskStoryWrites(a.db).create(
        told(a, 's1'),
        title: 'call the bank',
        done: false,
        day: '2026-09-14',
        now: at(a),
      );
      await home.settle();
      final id = taskRecordIdOf('s1');
      home.now += 60000;
      await TaskStoryWrites(
        a.db,
      ).close(told(a, 's2'), taskId: id, day: '2026-09-13', now: at(a));
      home.now += 60000;
      await TaskStoryWrites(b.db).amend(
        told(b, 's3'),
        taskId: id,
        title: 'call the new bank',
        done: false,
        day: '2026-09-14',
        same: (_) => false,
      );
      await both([('call the new bank', false)]);
      expect('${home.kept}', allOf(contains('done'), contains('2026-09-13')));
    });
  });
}
