// L2-047: double read and handover mark (roadmap 5.1 stages 4 and 5).
// Invented data only.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';
import 'package:lifeos/domain/registry/record_forms.dart';

const _a = 'acct:acct-a';
const _b = 'acct:acct-b';
const _u1 = '11111111-1111-4111-8111-111111111111';
const _u2 = '22222222-2222-4222-8222-222222222222';
const _u3 = '33333333-3333-4333-8333-333333333333';
const _r1 = '44444444-4444-4444-8444-444444444444';
const _l1 = '55555555-5555-4555-8555-555555555555';
const _now = 1800000000000;

/// A brain source with nothing in it (the copy must name the brain).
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

/// A hive source with one value of [owner] the codec refuses.
class _RefusedSource implements LegacyCopySource {
  const _RefusedSource(this.owner);
  final String owner;
  @override
  String get store => 'hive';
  @override
  String get name => 'odd_box';
  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async =>
      LegacyCopyPage(
        [
          LegacyCopyValue(
            sourceRef: 'hive/odd_box/k',
            entry: kLegacyKindMap.firstWhere(
              (x) => x.outcome == LegacyOutcome.protectedArea,
            ),
            ownerRef: owner,
            value: Object(),
          ),
        ],
        null,
        done: true,
      );
}

/// Another copy opens a run between the handover's check and the copier's
/// start: the copier continues that older run.
class _RaceInterceptor extends QueryInterceptor {
  bool fired = false;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    if (!fired && statement.startsWith('SELECT run_id FROM legacy_copy_runs')) {
      fired = true;
      await executor.runCustom(
        'INSERT INTO legacy_copy_runs (id, run_id, store, name, owner_ref, '
        "codec_version) VALUES ('r1|*|*|*', 'r1', '*', '*', '*', 1)",
      );
    }
    return executor.runSelect(statement, args);
  }
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.customStatement(
      'INSERT INTO finance_transactions (owner_ref, id, date, type, amount, '
      'category, note, created_at, updated_at, deleted_at) VALUES '
      "('$_a', '$_u1', '2026-01-02', 'expense', 10.5, 'food', '', 1700000000, "
      '1700000100, NULL), '
      "('$_a', '$_u2', '2026-01-03', 'income', 3, 'pay', 'x', 1700000000, "
      '1700000100, 1700000200), '
      "('$_a', 'tx-old', '2026-01-04', 'expense', 1, 'food', '', 1700000000, "
      '1700000100, NULL), '
      "('$_b', '$_u3', '2026-01-02', 'expense', 7, 'food', '', 1700000000, "
      '1700000100, NULL)',
    );
    await db.customStatement(
      'INSERT INTO routines (id, owner_ref, module_type, name, frequency, '
      "created_at, updated_at) VALUES ('$_r1', '$_a', 'life', 'walk', "
      "'daily', 1700000000, 1700000100)",
    );
    await db.customStatement(
      'INSERT INTO routine_logs (id, routine_id, date, completed, skipped, '
      "created_at, updated_at) VALUES ('$_l1', '$_r1', '2026-01-02', 1, 0, "
      '1700000000, 1700000100)',
    );
  });

  tearDown(() => db.close());

  /// Every Drift table the map copies, and the brain.
  List<LegacyCopySource> sources({bool brain = true, String? without}) => [
    for (final t in db.allTables)
      if (legacyDriftEntry(t.actualTableName) case final e?
          when e.outcome != LegacyOutcome.exempt &&
              t.actualTableName != without)
        DriftTableCopySource(db, t.actualTableName, e),
    if (brain) ...[const _EmptyBrain('cells'), const _EmptyBrain('edges')],
  ];

  LegacyHandover handover({bool enabled = true}) => LegacyHandover(
    db,
    enabled: enabled,
    nowMs: () => _now,
    moneyOf: legacyCopyMoney,
  );

  Future<List<Map<String, Object?>>> records([String? owner]) async => [
    for (final r
        in await db
            .customSelect(
              'SELECT * FROM records ${owner == null ? '' : 'WHERE owner_ref = ?'} '
              'ORDER BY source_ref',
              variables: [if (owner != null) Variable.withString(owner)],
            )
            .get())
      r.data,
  ];

  Future<int> count(String table) async =>
      (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle())
          .read<int>('n');

  test(
    'every mapped table has exactly the columns its map entry names',
    () async {
      for (final e in legacyMappedDriftEntries) {
        final table = legacyColumnOf(e.name);
        final cols = {
          for (final c
              in await db.customSelect('PRAGMA table_info("$table")').get())
            c.read<String>('name'),
        };
        expect(cols, {
          for (final k in e.carries.keys) legacyColumnOf(k),
        }, reason: table);
      }
    },
  );

  test('switched off: nothing is read, nothing is written', () async {
    final o = await handover(enabled: false).switchOwner(_a, sources());
    expect(o.step, LegacyHandoverStep.refused);
    expect(o.reason, 'switched off');
    expect(await count('records'), 0);
    expect(await count('legacy_copy_runs'), 0);
    expect(await count('legacy_holds'), 0);
    // The build's switch is off by default.
    expect(kLegacyHandoverEnabled, isFalse);
    expect(legacyHandover(db).enabled, isFalse);
  });

  test(
    'L2-093: the start\'s caller is switched off by default: nothing read '
    'or written; switched on it hands the signed-in owner over once',
    () async {
      expect(
        await startLegacyHandoverRuntime(
          db,
          owner: () => _a,
          sources: sources(),
        ),
        isNull,
      );
      expect(await count('records'), 0);
      expect(await count('legacy_copy_runs'), 0);
      expect(await count('legacy_holds'), 0);
      final rows = await count('finance_transactions');
      final o = await startLegacyHandoverRuntime(
        db,
        enabled: true,
        owner: () => _a,
        sources: sources(),
      );
      expect(o!.step, LegacyHandoverStep.switched, reason: o.reason);
      // L2-229: family by family; the mark screens and writers go by.
      for (final f in SingleStoreFamily.values) {
        final h = legacyHandover(db, enabled: true);
        expect(await h.isOn(_a, family: f), isTrue, reason: f.name);
        expect(await h.isOn(_b, family: f), isFalse, reason: f.name);
      }
      // Already handed over: not again. No old row was deleted or moved.
      expect(
        await startLegacyHandoverRuntime(
          db,
          enabled: true,
          owner: () => _a,
          sources: sources(),
        ),
        isNull,
      );
      expect(await count('finance_transactions'), rows);
    },
  );

  test('L2-093: the start calls the handover after the copy', () {
    final boot = File(
      'lib/features/system/recovery/boot_screen.dart',
    ).readAsStringSync();
    final copy = boot.indexOf('await startLegacyCopyRuntime(db');
    final hand = boot.indexOf('await startLegacyHandoverRuntime(db');
    expect(copy, greaterThan(0));
    expect(hand, greaterThan(copy));
  });

  test('an equal owner is handed over: records of that owner only, every '
      'value equal, the non-uuid row named as a hold', () async {
    final h = handover();
    final o = await h.switchOwner(_a, sources());
    expect(o.step, LegacyHandoverStep.switched, reason: o.reason);
    expect(await h.isOn(_a), isTrue);
    expect(await h.isOn(_b), isFalse);
    final mine = await records(_a);
    expect(
      [for (final r in mine) r['source_ref']],
      [
        'drift/finance_transactions/["$_u1"]',
        'drift/finance_transactions/["$_u2"]',
        'drift/routine_logs/["$_l1"]',
        'drift/routines/["$_r1"]',
      ],
    );
    expect(await records(_b), isEmpty);
    expect(await records(''), isEmpty);
    final ft = o.checks.singleWhere((c) => c.table == 'finance_transactions');
    expect(ft.equal, 2);
    expect(ft.held, {
      'drift/finance_transactions/["tx-old"]': 'id is not a uuid',
    });
    expect(ft.differences, isEmpty);
    // Values as the record holds them.
    final tx = mine.first;
    expect(tx['id'], _u1);
    expect((tx['kind'], tx['kind_version']), ('movement', 2));
    expect(tx['local_day'], '2026-01-02');
    expect(tx['recorded_at'], 1700000000000);
    expect(jsonDecode(tx['payload']! as String), {
      'txType': 'expense',
      'amount': 10.5,
      'category': 'food',
      'note': '',
      'updatedAt': 1700000100000,
    });
    final deleted = mine[1];
    expect(deleted['deleted'], 1);
    final log = jsonDecode(mine[2]['payload']! as String) as Map;
    expect(log['completed'], isTrue);
    expect(log['skipped'], isFalse);
    expect(log['routineId'], _r1);
    // The log holds one line, named.
    final l = await h.log(_a);
    expect(l, hasLength(1));
    expect(l.single.on, isTrue);
    expect(l.single.reason, 'equal; rows kept as holds: 1');
    // The fresh copy ran: every value is held as well.
    expect(await count('legacy_holds'), 6); // 5 money rows, 1 routine, 1 log
  });

  test(
    'the run must be full: the brain and every copied Drift table',
    () async {
      final o = await handover().switchOwner(_a, sources(brain: false));
      expect(o.reason, 'the run does not read the brain');
      final p = await handover().switchOwner(
        _a,
        sources(without: 'diet_targets'),
      );
      expect(p.reason, 'the run does not read drift/diet_targets');
      expect(await count('records'), 0);
      expect(await count('legacy_copy_runs'), 0);
    },
  );

  test('an unclaimed row of a mapped table blocks every owner; it waits '
      'for a claim and is never given to anyone', () async {
    await db.customStatement(
      'INSERT INTO finance_transactions (owner_ref, id, date, type, amount, '
      "category, note, created_at, updated_at) VALUES ('', "
      "'66666666-6666-4666-8666-666666666666', '2026-01-02', 'expense', 1, "
      "'food', '', 1700000000, 1700000100)",
    );
    final o = await handover().switchOwner(_a, sources());
    expect(o.step, LegacyHandoverStep.refused);
    expect(o.reason, 'unclaimed rows of finance_transactions wait for a claim');
    expect(await records(), isEmpty);
    expect(await handover().log(_a), isEmpty);
  });

  test('a marked row that nothing brings back has left the copy and is no '
      'difference; one that can still come back must be held', () async {
    await db.customStatement(
      "UPDATE finance_transactions SET deleted_at = 1700000200 WHERE id = "
      "'tx-old'",
    );
    final over = [
      for (final s in sources())
        s is DriftTableCopySource
            ? DriftTableCopySource(db, s.table, s.entry, withoutOver: true)
            : s,
    ];
    final o = await handover().switchOwner(_a, over);
    expect(o.reason, 'equal');
    const ref = 'drift/finance_transactions/["tx-old"]';
    expect(
      await db
          .customSelect("SELECT 1 FROM legacy_holds WHERE source_ref = '$ref'")
          .get(),
      isEmpty,
    );
    await db.customStatement(
      'INSERT INTO write_journals (journal_id, ts, source, origin, kind, op, '
      'record_id, occurred_at, status, step_count, schema_version, '
      "inverse_enc, owner_ref) VALUES ('j-1', 1, 'ui', 'manual', 'x', "
      "'delete', 'tx-old', 1, 'applied', 1, 1, x'01', '$_a')",
    );
    final ft = (await LegacyDoubleRead(
      db,
      nowMs: () => _now,
    ).check(_a)).singleWhere((c) => c.table == 'finance_transactions');
    expect(ft.differences, {ref: 'held row not in the protected area'});
  });

  test('a held row added or changed after the copy run is not in the '
      'protected area: a difference', () async {
    final read = LegacyDoubleRead(db, nowMs: () => _now);
    await LegacyCopier(db, nowMs: () => _now).run(sources());
    await db.customStatement(
      'INSERT INTO finance_transactions (owner_ref, id, date, type, amount, '
      "category, note, created_at, updated_at) VALUES ('$_a', 'tx-late', "
      "'2026-01-05', 'expense', 2, 'food', '', 1700000000, 1700000100)",
    );
    await db.customStatement(
      "UPDATE finance_transactions SET note = 'later' WHERE id = 'tx-old'",
    );
    await read.fill(_a);
    final ft = (await read.check(
      _a,
    )).singleWhere((c) => c.table == 'finance_transactions');
    expect(ft.differences, {
      'drift/finance_transactions/["tx-late"]':
          'held row not in the protected area',
      'drift/finance_transactions/["tx-old"]':
          'held row changed since the copy',
    });
    expect(ft.held, isEmpty);
  });

  test(
    'the newest mark is the last one written, whatever the clock says',
    () async {
      var now = _now;
      final h = LegacyHandover(db, enabled: true, nowMs: () => now);
      expect(
        (await h.switchOwner(_a, sources())).step,
        LegacyHandoverStep.switched,
      );
      now = _now - 3600000; // clock set back
      expect(
        (await h.rollback(_a, 'back')).step,
        LegacyHandoverStep.rolledBack,
      );
      expect(await h.isOn(_a), isFalse);
      expect([for (final m in await h.log(_a)) m.on], [true, false]);
    },
  );

  test('a cut copy run still open is not fresh', () async {
    await db.customStatement(
      'INSERT INTO legacy_copy_runs (id, run_id, store, name, owner_ref, '
      "codec_version) VALUES ('r0|*|*|*', 'r0', '*', '*', '*', 1)",
    );
    final o = await handover().switchOwner(_a, sources());
    expect(o.reason, 'a cut copy run is still open');
    expect(await count('records'), 0);
  });

  test('an unreadable source blocks every owner, nothing is filled', () async {
    final o = await handover().switchOwner(_a, [
      ...sources(),
      const LegacyUnreadableSource('hive', 'x_box', 'not readable'),
    ]);
    expect(o.step, LegacyHandoverStep.refused);
    expect(o.reason, 'copy differs in hive/x_box');
    expect(await count('records'), 0);
    expect(await handover().isOn(_a), isFalse);
  });

  test('a record the copy may not replace makes the double read differ; '
      'the whole fill is undone and no mark is written', () async {
    await db.customStatement(
      'INSERT INTO records (id, owner_ref, source_ref, kind, kind_version, '
      'occurred_at, recorded_at, local_day, utc_offset_minutes, source, '
      "revision, deleted, payload) VALUES ('$_u1', '$_a', "
      '\'drift/finance_transactions/["$_u1"]\', \'movement\', 2, 0, 0, '
      "'1970-01-01', 0, 'deterministic', 2, 0, '{}')",
    );
    final o = await handover().switchOwner(_a, sources());
    expect(o.step, LegacyHandoverStep.refused);
    expect(o.reason, contains('double read differs'));
    expect(o.reason, contains(_u1));
    expect(o.reason, isNot(contains('food')));
    expect(await records(_a), hasLength(1));
    expect(await handover().log(_a), isEmpty);
  });

  test('an id another owner already uses is never taken over: both owners '
      'keep a record of their own', () async {
    await db.customStatement(
      'INSERT INTO records (id, owner_ref, source_ref, kind, kind_version, '
      'occurred_at, recorded_at, local_day, utc_offset_minutes, source, '
      "revision, deleted, payload) VALUES ('$_u1', '$_b', 'new/x', 'event', "
      "1, 0, 0, '1970-01-01', 0, 'userStated', 1, 0, '{\"title\":\"x\"}')",
    );
    final before = await records(_b);
    // Schema 30: the key is owner and id, so the other's id is in nobody's
    // way (before, it blocked the handover for good).
    final o = await handover().switchOwner(_a, sources());
    expect(o.step, LegacyHandoverStep.switched, reason: o.reason);
    expect(before.single['source_ref'], 'new/x');
    expect(await records(_b), before);
    expect(
      (await records(_a)).where((r) => r['id'] == _u1).single['source_ref'],
      'drift/finance_transactions/["$_u1"]',
    );
  });

  test(
    'a value changed in the record after the fill is a difference',
    () async {
      final read = LegacyDoubleRead(db, nowMs: () => _now);
      await LegacyCopier(db, nowMs: () => _now).run(sources());
      await read.fill(_a);
      expect((await read.check(_a)).expand((c) => c.differences.keys), isEmpty);
      await db.customStatement(
        "UPDATE records SET payload = replace(payload, '10.5', '10.25') "
        'WHERE id = ?',
        [_u1],
      );
      final ft = (await read.check(
        _a,
      )).singleWhere((c) => c.table == 'finance_transactions');
      expect(ft.differences, {
        'drift/finance_transactions/["$_u1"]': 'columns differ: amount',
      });
      // An old row gone after the fill: its record has no old row.
      await db.customStatement('DELETE FROM routine_logs WHERE id = ?', [_l1]);
      final rl = (await read.check(
        _a,
      )).singleWhere((c) => c.table == 'routine_logs');
      expect(rl.differences.values, ['record without an old row']);
    },
  );

  test('the way back: free before the first new write, kept in the log; '
      'refused after it', () async {
    final h = handover();
    expect(
      (await h.switchOwner(_a, sources())).step,
      LegacyHandoverStep.switched,
    );
    final back = await h.rollback(_a, 'test way back');
    expect(back.step, LegacyHandoverStep.rolledBack);
    expect(await h.isOn(_a), isFalse);
    expect([for (final m in await h.log(_a)) m.on], [true, false]);
    // Handed over again: the untouched copies are refilled, still equal.
    expect(
      (await h.switchOwner(_a, sources())).step,
      LegacyHandoverStep.switched,
    );
    expect(await records(_a), hasLength(4));
    // A new write of the owner: no blind return, the mark stays.
    await db.customStatement(
      'INSERT INTO records (id, owner_ref, source_ref, kind, kind_version, '
      'occurred_at, recorded_at, local_day, utc_offset_minutes, source, '
      "revision, deleted, payload) VALUES ('77777777-7777-4777-8777-777777777777', "
      "'$_a', 'new/77777777-7777-4777-8777-777777777777', 'event', 1, 0, 0, "
      "'1970-01-01', 0, 'userStated', 1, 0, '{\"title\":\"x\"}')",
    );
    final refused = await h.rollback(_a, 'again');
    expect(refused.step, LegacyHandoverStep.refused);
    expect(refused.reason, contains('no blind return'));
    expect(await h.isOn(_a), isTrue);
    expect([for (final m in await h.log(_a)) m.on], [true, false, true]);
    expect((await h.rollback(_b, 'x')).reason, 'not handed over');
    expect((await h.switchOwner(_a, sources())).reason, 'already handed over');
  });

  test('an unclaimed owner is never handed over', () async {
    for (final o in ['', 'acct:']) {
      final r = await handover().switchOwner(o, sources());
      expect(r.reason, 'no claimed owner', reason: o);
    }
    expect(await count('legacy_copy_runs'), 0);
  });
  test('without a given clock the read and the handover take the device '
      'clock', () async {
    final before = (await LegacyDoubleRead(
      db,
    ).check(_a)).singleWhere((c) => c.table == 'finance_transactions');
    expect(before.differences, {
      'drift/finance_transactions/["$_u1"]': 'no record',
      'drift/finance_transactions/["$_u2"]': 'no record',
      'drift/finance_transactions/["tx-old"]':
          'held row not in the protected area',
    });
    final h = LegacyHandover(db, enabled: true, moneyOf: legacyCopyMoney);
    final o = await h.switchOwner(_a, sources());
    expect(o.step, LegacyHandoverStep.switched, reason: o.reason);
    expect(await h.isOn(_a), isTrue);
  });

  test('more old rows than one page are all read and compared', () async {
    await db.customStatement(
      'WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i + 1 FROM n '
      'WHERE i < 600) INSERT INTO finance_transactions (owner_ref, id, date, '
      'type, amount, category, note, created_at, updated_at) '
      "SELECT '$_a', printf('%08d-0000-4000-8000-000000000000', i), "
      "'2026-01-02', 'expense', i, 'food', '', 1700000000, 1700000100 FROM n",
    );
    final o = await handover().switchOwner(_a, sources());
    expect(o.step, LegacyHandoverStep.switched, reason: o.reason);
    final ft = o.checks.singleWhere((c) => c.table == 'finance_transactions');
    expect(ft.equal, 602);
    expect(ft.differences, isEmpty);
    expect(await records(_a), hasLength(604));
  });

  test('a record for a row that stays held is a difference', () async {
    final read = LegacyDoubleRead(db, nowMs: () => _now);
    await LegacyCopier(db, nowMs: () => _now).run(sources());
    await read.fill(_a);
    await db.customStatement(
      'INSERT INTO records (id, owner_ref, source_ref, kind, kind_version, '
      'occurred_at, recorded_at, local_day, utc_offset_minutes, source, '
      "revision, deleted, payload) VALUES ('88888888-8888-4888-8888-888888888888', "
      '\'$_a\', \'drift/finance_transactions/["tx-old"]\', \'movement\', 2, 0, '
      "0, '1970-01-01', 0, 'deterministic', 1, 0, '{}')",
    );
    final ft = (await read.check(
      _a,
    )).singleWhere((c) => c.table == 'finance_transactions');
    expect(ft.differences, {
      'drift/finance_transactions/["tx-old"]':
          'record for a row that stays held',
    });
    expect(ft.held, isEmpty);
  });

  test(
    'a record whose payload is not a readable map is a difference',
    () async {
      final read = LegacyDoubleRead(db, nowMs: () => _now);
      await LegacyCopier(db, nowMs: () => _now).run(sources());
      await read.fill(_a);
      for (final bad in ['{', '[1]']) {
        await db.customStatement(
          'UPDATE records SET payload = ? WHERE id = ?',
          [bad, _u1],
        );
        final ft = (await read.check(
          _a,
        )).singleWhere((c) => c.table == 'finance_transactions');
        expect(ft.differences, {
          'drift/finance_transactions/["$_u1"]': 'payload not readable',
        }, reason: bad);
      }
    },
  );

  test('a copy run another copy opened meanwhile is not fresh', () async {
    await db.close();
    final race = _RaceInterceptor();
    db = AppDatabase.forTesting(NativeDatabase.memory().interceptWith(race));
    final o = await handover().switchOwner(_a, sources());
    expect(race.fired, isTrue);
    expect(o.step, LegacyHandoverStep.refused);
    expect(o.reason, 'the copy run was not fresh');
    expect(await count('records'), 0);
    expect(await handover().log(_a), isEmpty);
  });

  test('a value the copy refuses blocks the handover, also when it is '
      'another owner\'s', () async {
    final mine = await handover().switchOwner(_a, [
      ...sources(),
      const _RefusedSource(_a),
    ]);
    expect(mine.reason, 'copy differs in hive/odd_box');
    final theirs = await handover().switchOwner(_a, [
      ...sources(),
      const _RefusedSource(_b),
    ]);
    expect(theirs.step, LegacyHandoverStep.refused);
    expect(theirs.reason, 'copy refused values of hive/odd_box');
    expect(await count('records'), 0);
    expect(await handover().isOn(_a), isFalse);
  });
}
