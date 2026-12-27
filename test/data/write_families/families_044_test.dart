// L2-044: the remaining Drift writes of a day (day closure, AI entries)
// behind the write gate (contract requests/L2-038.md section 6). In-memory
// SQLite; synthetic values only.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/day_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/data/write_families/families_043.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/write_gate/confirmed_entry_hook.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

const _secret = 'zz-secret-zz';
const _a = 'synthetic-a';
const _b = 'synthetic-b';
const _day = '2026-12-24';

late AppDatabase db;
final _now = DateTime.utc(2026, 12, 24, 9);

const _tables = [
  'daily_entries',
  'daily_alignment_logs',
  'daily_status',
  'health_daily_logs',
  'finance_transactions',
];

Future<List<Map<String, Object?>>> _rows(
  String table, [
  String where = '',
]) async => [
  for (final r in await db.customSelect('SELECT * FROM $table $where').get())
    r.data,
];

Future<Map<String, List<Map<String, Object?>>>> _snapshot() async => {
  for (final t in _tables) t: await _rows(t, 'ORDER BY rowid'),
};

Future<List<Map<String, Object?>>> _journal() =>
    _rows('write_journals', 'ORDER BY ts, rowid');

DriftJournaledWriter _bind({void Function(TxStep)? cut}) {
  final g = DriftJournaledWriter(db, families: writeFamilies(db), cutAt: cut);
  JournaledWriters.current = g;
  return g;
}

String _owner([String scope = _a]) => FinanceOwnerRefs.forScope(scope);

HealthDailyLogsCompanion _health(HealthDailyLogData? s, {int water = 500}) =>
    HealthDailyLogsCompanion.insert(
      id: s?.id ?? 'h-1',
      date: _day,
      caloriesConsumed: 0,
      protein: 0,
      carbs: 0,
      fats: 0,
      waterMl: water,
      sleepHours: 0,
      workoutCompleted: false,
      cardioMinutes: 0,
      stretchCompleted: false,
      createdAt: s?.createdAt ?? _now,
      updatedAt: _now,
    );

FinanceTransactionsCompanion _tx(String id) =>
    FinanceTransactionsCompanion.insert(
      id: id,
      date: _day,
      type: 'expense',
      amount: 42,
      category: _secret,
      createdAt: _now,
      updatedAt: _now,
    );

/// One write of each kind, owner [scope].
Future<void> _writeAll(String scope) async {
  final w = _w();
  final o = OwnerAtWrite(scope);
  await w.ensureDailyEntry(o, _day, _now, health: true);
  await w.upsertAlignment(o, _day, 77.25, _now);
  await w.closeDay(o, _day, true, _now);
  await w.upsertHealthDay(o, _day, (s) => _health(s));
  await w.insertFinanceTx(_owner(scope), _tx);
}

/// A owns the rows without an owner column (the day status) on this device.
DayWrites _w() => DayWrites(db, ownsBare: (scope) => scope == _a);

void main() {
  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    ScopeService.setCurrentUserId(_a);
  });
  tearDown(() async {
    JournaledWriters.current = null;
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  test('every kind leaves one applied row of the owner, kind and op, no '
      'value in a plain column', () async {
    _bind();
    await _writeAll(_a);
    final j = await _journal();
    expect(j.map((r) => (r['kind'], r['status'], r['owner_ref'])).toList(), [
      (Kinds044.dailyEntry, 'applied', _owner()),
      (Kinds044.dailyAlignment, 'applied', _owner()),
      (Kinds044.dailyStatus, 'applied', _owner()),
      (Kinds042.healthDay, 'applied', _owner()),
      (FinanceKinds.transaction, 'applied', _owner()),
    ]);
    for (final r in j) {
      for (final c in ['journal_id', 'kind', 'op', 'record_id', 'source']) {
        expect('${r[c]}'.contains(_secret), isFalse);
        expect('${r[c]}'.contains('77.25'), isFalse);
      }
    }
    final rows = await _rows('daily_alignment_logs');
    expect(rows.single['owner_ref'], _owner());
    expect(rows.single['alignment_score'], 77.25);
  });

  test('a second alignment of the day replaces the first (one row per '
      'owner and day); a second closure updates the day', () async {
    _bind();
    final w = _w();
    final o = OwnerAtWrite(_a);
    await w.upsertAlignment(o, _day, 10, _now);
    final first = (await _rows('daily_alignment_logs')).single;
    await w.upsertAlignment(o, _day, 90, _now.add(const Duration(hours: 1)));
    final second = (await _rows('daily_alignment_logs')).single;
    expect(second['id'], first['id']);
    expect(second['created_at'], first['created_at']);
    expect(second['alignment_score'], 90);
    await w.closeDay(o, _day, false, _now);
    await w.closeDay(o, _day, true, _now);
    expect((await _rows('daily_status')).single['day_aligned'], 1);
    // An existing day summary stays as it is.
    expect(await w.ensureDailyEntry(o, _day, _now, life: true), isTrue);
    expect(await w.ensureDailyEntry(o, _day, _now, finance: true), isFalse);
    expect((await _rows('daily_entries')).single['has_life_entry'], 1);
  });

  test('the day row the app makes itself is no entry of the person '
      '(L2-220a)', () async {
    _bind();
    var heard = 0;
    ConfirmedEntryHook.onCreated = () => heard++;
    addTearDown(() => ConfirmedEntryHook.onCreated = null);
    expect(await _w().ensureDailyEntry(OwnerAtWrite(_a), _day, _now), isTrue);
    expect(heard, 0);
    await _w().insertFinanceTx(_owner(_a), _tx);
    expect(heard, 1);
  });

  for (final step in [TxStep.afterApply, TxStep.afterJournal]) {
    test('a cut at ${step.name} leaves every table and the journal as '
        'before', () async {
      _bind();
      await _writeAll(_a);
      final before = await _snapshot();
      final jBefore = await _journal();
      _bind(
        cut: (s) {
          if (s == step) throw StateError('cut');
        },
      );
      final w = _w();
      final o = OwnerAtWrite(_a);
      for (final write in <Future<Object?> Function()>[
        () => w.upsertAlignment(o, _day, 5, _now),
        () => w.closeDay(o, _day, false, _now),
        () => w.upsertHealthDay(o, _day, (s) => _health(s, water: 9)),
        () => w.insertFinanceTx(_owner(), _tx),
        () => w.ensureDailyEntry(o, '2026-12-25', _now),
      ]) {
        await expectLater(write(), throwsA(anything));
      }
      expect(await _snapshot(), before);
      expect(await _journal(), jBefore);
    });
  }

  test('undo by the owner restores exactly; another owner is refused; a '
      'second undo is a duplicate', () async {
    final g = _bind();
    final w = _w();
    final o = OwnerAtWrite(_a);
    await w.upsertAlignment(o, _day, 10, _now);
    await w.closeDay(o, _day, false, _now);
    final before = await _snapshot();
    await w.upsertAlignment(o, _day, 60, _now);
    await w.closeDay(o, _day, true, _now);
    final j = await _journal();
    final ids = [j[2]['journal_id']! as String, j[3]['journal_id']! as String];
    for (final id in ids.reversed) {
      expect(
        (await g.undo(id, ownerRef: _owner(_b))).status,
        UndoStatus.foreignOwner,
      );
      expect((await g.undo(id, ownerRef: _owner())).status, UndoStatus.undone);
      expect(
        (await g.undo(id, ownerRef: _owner())).status,
        UndoStatus.duplicate,
      );
    }
    expect(await _snapshot(), before);
  });

  test('two accounts: B writes its own rows of the same day; nothing of A '
      'changes, every journal row names its writer', () async {
    _bind();
    await _writeAll(_a);
    final aRows = {
      for (final t in ['daily_entries', 'daily_alignment_logs'])
        t: await _rows(t, "WHERE owner_ref = '${_owner()}'"),
    };
    ScopeService.setCurrentUserId(_b);
    final w = _w();
    final o = OwnerAtWrite(_b);
    await w.ensureDailyEntry(o, _day, _now, education: true);
    await w.upsertAlignment(o, _day, 3, _now);
    for (final t in aRows.keys) {
      expect(await _rows(t, "WHERE owner_ref = '${_owner()}'"), aRows[t]);
      expect(await _rows(t, "WHERE owner_ref = '${_owner(_b)}'"), hasLength(1));
    }
    final j = await _journal();
    expect(j.skip(5).map((r) => r['owner_ref']), [_owner(_b), _owner(_b)]);
  });

  test('a closure by an owner who does not own the day status of the device '
      'writes nothing there and leaves no journal row', () async {
    _bind();
    final o = OwnerAtWrite(_a);
    expect(await _w().closeDay(o, _day, true, _now), isTrue);
    final status = await _rows('daily_status');
    final j = await _journal();
    ScopeService.setCurrentUserId(_b);
    expect(await _w().closeDay(OwnerAtWrite(_b), _day, false, _now), isFalse);
    expect(await _rows('daily_status'), status);
    expect(await _journal(), j);
  });

  test('the owner taken at the start holds when the account changes inside '
      'the write', () async {
    _bind();
    final o = OwnerAtWrite(_a);
    await _w().upsertHealthDay(o, _day, (s) {
      ScopeService.setCurrentUserId(_b);
      return _health(s);
    });
    expect((await _rows('health_daily_logs')).single['owner_ref'], _owner());
    expect((await _journal()).single['owner_ref'], _owner());
  });

  test('no gate: the old way writes the same rows, no journal row', () async {
    JournaledWriters.current = null;
    await _writeAll(_a);
    for (final t in _tables) {
      expect(await _rows(t), hasLength(1), reason: t);
    }
    expect(await _journal(), isEmpty);
  });

  test('ids of the kinds are unique per owner and day and parse back', () {
    expect(
      Kinds044.dailyEntryId('a/b', _day),
      isNot(Kinds044.dailyEntryId('a', 'b/$_day')),
    );
    expect(Value(Kinds044.dailyStatusId(_day)).value, 'daily_status:$_day');
  });
}
