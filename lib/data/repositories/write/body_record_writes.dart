/// L2-077 — weight, body fat and circumferences behind the write gate, in
/// the store the health screens read today (`HealthRecordsStore`, box
/// `health_v2_cache`): weight and body fat are readings of the lists
/// `bio_list_weight` / `bio_list_body_fat`, a circumference is a field of one
/// record of `bodyMeasure_list` (contract `requests/L2-038.md` sections 4
/// and 5).
///
/// - [BodyRecordHiveExecutor]: the gate's data executor for targets
///   `health_v2_cache/<scope>/<list>:<id>`: ONE element of one list, found
///   by its `id`. A write replaces that element in place (or appends it), a
///   delete removes it; every other element stays exactly as it was, also
///   one the reader cannot parse. A list key that is not a list throws and
///   nothing is written. Other targets go to the next executor of the chain.
/// - [BodyRecordWrites.write]: ONE journaled step per measure (kind
///   [kBodyRecordKind]), owner from the scope, taken once; its undo puts the
///   element back exactly as it was (or removes a created one). Never the old
///   way: without a bound gate it writes nothing and answers `no_gate`.
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/hive_data_executor.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Journal kind of one body measure (Hive; never a `TxFamily` kind).
const kBodyRecordKind = 'body_record';

/// Error of a write refused because the active scope is not the owner's
/// (same text as `kHealthForeignOwner` of the story port).
const kBodyRecordForeignOwner = 'owner';

/// Error of a write refused because no gate is bound: nothing was written.
const kBodyRecordNoGate = 'no_gate';

/// List keys of the health records the family writes (the families
/// `bio_list_<metric>` and `bodyMeasure_list` of the store).
const kBodyWeightList = 'bio_list_weight';
const kBodyFatList = 'bio_list_body_fat';
const kBodyMeasureList = 'bodyMeasure_list';

/// L2-078: the lists of pulse and blood pressure readings (the family of
/// `vitals_record_writes.dart`); this executor writes one element of them the
/// same way.
const kVitalsPulseList = 'bio_list_heart_rate';
const kVitalsRestingPulseList = 'bio_list_resting_hr';
const kVitalsSystolicList = 'bio_list_systolic_bp';
const kVitalsDiastolicList = 'bio_list_diastolic_bp';

/// The list key and, for a circumference, the field of a measure named by
/// its store key ('weight', 'body_fat', 'waist', 'hips', 'chest', 'neck');
/// null for any other name.
(String list, String? field, String unit)? bodyPlaceOf(String metric) =>
    switch (metric) {
      'weight' => (kBodyWeightList, null, 'kg'),
      'body_fat' => (kBodyFatList, null, '%'),
      'waist' => (kBodyMeasureList, 'waistCm', 'cm'),
      'hips' => (kBodyMeasureList, 'hipsCm', 'cm'),
      'chest' => (kBodyMeasureList, 'chestCm', 'cm'),
      'neck' => (kBodyMeasureList, 'neckCm', 'cm'),
      _ => null,
    };

/// Every field a body measurement record holds (`BodyMeasurementRecord`).
const kBodyMeasureFields = [
  'chestCm',
  'waistCm',
  'hipsCm',
  'leftArmCm',
  'rightArmCm',
  'leftThighCm',
  'rightThighCm',
  'leftCalfCm',
  'rightCalfCm',
  'neckCm',
  'shouldersCm',
];

/// Reads the map stored under (scope, list key); null when there is none.
typedef BodyListRead = Future<Map?> Function(String scope, String list);

/// Writes the map under (scope, list key).
typedef BodyListWrite =
    Future<void> Function(String scope, String list, Map<String, dynamic> v);

Future<Map?> _storeRead(String scope, String list) async {
  final s = HealthRecordsStore.store;
  if (!await s.exists()) return null;
  await s.open();
  return s.get(scope, list);
}

Future<void> _storeWrite(
  String scope,
  String list,
  Map<String, dynamic> v,
) async {
  final s = HealthRecordsStore.store;
  await s.open();
  // The gate's own step: asked before the write began, an undo is free.
  await HealthValueConsent.kept(() => s.put(scope, list, v));
}

/// The elements of the list map [raw] as plain maps; empty when [raw] is
/// null. Throws when the key holds something that is not a list: the caller
/// must never write over it.
List<Map<String, Object?>> bodyListOf(Map? raw, String list) {
  if (raw == null) return [];
  final l = raw['list'];
  if (l is! List) {
    throw StateError('$list is not a list; nothing written');
  }
  return [
    for (final e in l)
      if (e is Map) plainBodyMap(e) else <String, Object?>{'__raw': e},
  ];
}

/// Hive gives nested maps as `Map<dynamic, dynamic>`; the gate compares and
/// seals plain JSON.
Map<String, Object?> plainBodyMap(Map raw) => {
  for (final e in raw.entries) '${e.key}': _plainValue(e.value),
};

Object? _plainValue(Object? v) => switch (v) {
  final Map m => plainBodyMap(m),
  final List l => [for (final x in l) _plainValue(x)],
  _ => v,
};

/// Runs [body] after every earlier body of the same [key] (one list of one
/// scope): a read-modify-write of a list never meets another one.
final _tails = <String, Future<void>>{};
Future<T> bodyListSerial<T>(String key, Future<T> Function() body) =>
    _serial(key, body);
Future<T> _serial<T>(String key, Future<T> Function() body) {
  final next = (_tails[key] ?? Future<void>.value()).then((_) => body());
  final tail = next.then<void>((_) {}, onError: (Object _) {});
  _tails[key] = tail;
  tail.whenComplete(() {
    if (identical(_tails[key], tail)) _tails.remove(key);
  });
  return next;
}

class BodyRecordHiveExecutor implements StoreExecutor {
  BodyRecordHiveExecutor({
    required StoreExecutor others,
    BodyListRead? read,
    BodyListWrite? write,
  }) : _others = others,
       _read = read ?? _storeRead,
       _write = write ?? _storeWrite;

  final StoreExecutor _others;

  /// The next executor of the gate's chain (read by its composition test).
  StoreExecutor get others => _others;

  final BodyListRead _read;
  final BodyListWrite _write;

  static const box = HealthRecordsStore.boxName;

  /// The store's own reader of one list (what the health screens read).
  static const BodyListRead readList = _storeRead;

  static const lists = {
    kBodyWeightList,
    kBodyFatList,
    kBodyMeasureList,
    kVitalsPulseList,
    kVitalsRestingPulseList,
    kVitalsSystolicList,
    kVitalsDiastolicList,
  };

  /// Those of [ids] that are an element of the [lists] of [scope], and those
  /// in a list of anybody else. Opens nothing; a list of somebody else that
  /// cannot be read may hold any of them.
  static Future<({Set<String> mine, Set<String> theirs})> holders(
    String scope,
    Set<String> ids,
  ) async {
    final mine = <String>{};
    final theirs = <String>{};
    final store = HealthRecordsStore.store;
    if (!Hive.isBoxOpen(box)) {
      return (mine: mine, theirs: await store.exists() ? ids : theirs);
    }
    final records = store.openBox;
    for (final k in records.keys) {
      // `<list>`, `<scope>::<list>` or `<scope>::<list>::aside`.
      final parts = '$k'.split('::');
      final bare = parts.length == 1;
      if (!lists.contains(parts[bare ? 0 : 1])) continue;
      final own = bare ? OwnedBox.ownsBare(scope) : parts.first == scope;
      final list = records.get(k)?['list'];
      if (list is! List) {
        if (!own) theirs.addAll(ids);
        continue;
      }
      for (final e in list) {
        final id = e is Map ? e['id'] : null;
        if (ids.contains(id)) (own ? mine : theirs).add(id as String);
      }
    }
    return (mine: mine, theirs: theirs);
  }

  /// The gate's Hive target names `<box>/<scope>/<id>`: the list rides in
  /// the id part, before the first ':' (no list key holds one).
  static String target(String scope, String list, String id) =>
      '$box/$scope/$list:$id';

  /// (scope, list, id) of a body target; null for any other target. A body
  /// target with an empty part, another list or a '::' throws.
  static (String, String, String)? route(StoreKind store, String target) {
    if (store != StoreKind.hive) return null;
    final (b, key) = HiveDataExecutor.parseTarget(target);
    if (b != box) return null;
    final parts = key.split('/');
    final c = parts.length == 2 ? parts[1].indexOf(':') : -1;
    final list = c > 0 ? parts[1].substring(0, c) : '';
    final id = c > 0 ? parts[1].substring(c + 1) : '';
    if (c <= 0 ||
        parts[0].isEmpty ||
        id.isEmpty ||
        parts.any((p) => p.contains('::')) ||
        !lists.contains(list)) {
      throw FormatException('body target must be box/scope/list:id: $target');
    }
    return (parts[0], list, id);
  }

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) async {
    final r = route(store, target);
    if (r == null) return _others.read(store, target);
    final (scope, list, id) = r;
    for (final e in bodyListOf(await _read(scope, list), list)) {
      if (e['id'] == id) return e;
    }
    return null;
  }

  @override
  Future<void> write(
    StoreKind store,
    String target,
    Map<String, Object?> payload,
  ) async {
    final r = route(store, target);
    if (r == null) return _others.write(store, target, payload);
    final (scope, list, id) = r;
    await _serial('x/$scope/$list', () async {
      final all = bodyListOf(await _read(scope, list), list);
      final element = <String, Object?>{...payload, 'id': id};
      final i = all.indexWhere((e) => e['id'] == id);
      if (i >= 0) {
        all[i] = element;
      } else {
        all.add(element);
      }
      await _write(scope, list, {'list': _unwrap(all)});
    });
  }

  @override
  Future<void> delete(StoreKind store, String target) async {
    final r = route(store, target);
    if (r == null) return _others.delete(store, target);
    final (scope, list, id) = r;
    await _serial('x/$scope/$list', () async {
      final raw = await _read(scope, list);
      if (raw == null) return;
      final all = bodyListOf(raw, list);
      final kept = all.where((e) => e['id'] != id).toList();
      if (kept.length == all.length) return;
      await _write(scope, list, {'list': _unwrap(kept)});
    });
  }

  /// An element that was not a map goes back as it was.
  static List<Object?> _unwrap(List<Map<String, Object?>> all) => [
    for (final e in all)
      if (e.length == 1 && e.containsKey('__raw')) e['__raw'] else e,
  ];

  @override
  Future<void> putJournal(JournalEntry entry) => _others.putJournal(entry);
  @override
  Future<JournalEntry?> getJournal(String journalId) =>
      _others.getJournal(journalId);
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus status) =>
      _others.journalByStatus(status);
  @override
  Future<bool> isStepDone(String idempotencyKey, int stepNo) =>
      _others.isStepDone(idempotencyKey, stepNo);
  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      _others.markStepDone(idempotencyKey, stepNo);
}

/// One gate write of a body measure.
class BodyRecordWrite {
  const BodyRecordWrite({
    required this.ownerRef,
    required this.idempotencyKey,
    required this.op,
    required this.recordId,
    required this.source,
    required this.occurredAt,
    required this.metric,
    this.value,
    this.unit,
    this.day,
    this.correction = false,
  });

  /// `'guest'` or `'acct:<scope>'`; the active scope must be its.
  final String ownerRef;
  final String idempotencyKey;

  /// create (a new element [recordId]), update (the saved element
  /// [recordId], in place) or delete.
  final WriteOp op;
  final String recordId;
  final WriteSource source;

  /// When the person said it; its time of day orders the measures of a day.
  final DateTime occurredAt;

  /// Store key of the measure ([bodyPlaceOf]).
  final String metric;

  /// In [unit], which must be the measure's own unit. Null only for delete.
  final double? value;
  final String? unit;

  /// 'yyyy-MM-dd'. Null only for delete.
  final String? day;

  /// L2-080: a change asked in the history. An update then also moves the
  /// record to [day], at its own time of day.
  final bool correction;
}

/// The saved time [iso] at the same time of day on [day] ('yyyy-MM-dd'); as
/// it was when it is on that day already or cannot be read.
Object? movedToDay(Object? iso, String day) {
  final t = iso is String ? DateTime.tryParse(iso)?.toLocal() : null;
  final d = DateTime.tryParse(day);
  if (t == null ||
      d == null ||
      (t.year == d.year && t.month == d.month && t.day == d.day)) {
    return iso;
  }
  return DateTime(
    d.year,
    d.month,
    d.day,
    t.hour,
    t.minute,
    t.second,
    t.millisecond,
    t.microsecond,
  ).toIso8601String();
}

class BodyRecordWrites {
  BodyRecordWrites({
    StoreExecutor? Function()? executor,
    String Function()? scope,
    DateTime Function()? clock,
  }) : _executor = executor ?? (() => TrackerEntryGateWriter.executor),
       _scope = scope ?? ScopeService.currentScope,
       _clock = clock;

  final StoreExecutor? Function() _executor;
  final String Function() _scope;
  final DateTime Function()? _clock;

  static String _scopeOf(String ownerRef) => ownerRef == 'guest'
      ? ScopeService.guestScope
      : ownerRef.startsWith('acct:')
      ? ownerRef.substring('acct:'.length)
      : '';

  static const _rejected = WriteStatus.rejected;

  /// The local time of [w] on its day; null when the day is not a date.
  static DateTime? _when(BodyRecordWrite w) {
    final d = w.day;
    if (d == null || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(d)) return null;
    final p = DateTime.tryParse(d);
    if (p == null || p.toIso8601String().substring(0, 10) != d) return null;
    final t = w.occurredAt.toLocal();
    return DateTime(
      p.year,
      p.month,
      p.day,
      t.hour,
      t.minute,
      t.second,
      t.millisecond,
    );
  }

  /// ONE journaled write of [w] (see the file head). The scope is taken once,
  /// here; the target carries it.
  Future<WriteResult> write(BodyRecordWrite w) async {
    if (!await _allowed(w.op)) {
      return const WriteResult(
        status: _rejected,
        error: kHealthValueNotAllowed,
      );
    }
    final place = bodyPlaceOf(w.metric);
    // The saved element is read and the write committed one after the other
    // per list, so a payload is never built from a value another write of
    // the family has changed meanwhile.
    return _serial('w/${_scope()}/${place?.$1}', () => _write(w));
  }

  /// A new or changed value needs the consent; asked before the list waits.
  /// Without a bound gate nothing is written, so nothing is asked.
  Future<bool> _allowed(WriteOp op) async =>
      op == WriteOp.delete ||
      _executor() == null ||
      await HealthValueConsent.given(_scope());

  Future<WriteResult> _write(BodyRecordWrite w) async {
    final ex = _executor();
    if (ex == null || JournaledWriters.current == null) {
      return const WriteResult(status: _rejected, error: kBodyRecordNoGate);
    }
    final scope = _scope();
    if (ownerRefForScope(scope) != w.ownerRef ||
        _scopeOf(w.ownerRef) != scope) {
      return const WriteResult(
        status: _rejected,
        error: kBodyRecordForeignOwner,
      );
    }
    final place = bodyPlaceOf(w.metric);
    if (place == null || w.recordId.isEmpty) {
      return const WriteResult(status: _rejected, error: 'metric');
    }
    final (list, field, unit) = place;
    final target = BodyRecordHiveExecutor.target(scope, list, w.recordId);
    final saved = w.op == WriteOp.create
        ? null
        : await ex.read(StoreKind.hive, target);
    if (w.op != WriteOp.create && saved == null) {
      return const WriteResult(status: _rejected, error: 'not_found');
    }
    final Map<String, Object?> payload;
    if (w.op == WriteOp.delete) {
      // A measurement record that holds other measures is never deleted for
      // one of them.
      if (field != null &&
          kBodyMeasureFields.any((f) => f != field && saved![f] != null)) {
        return const WriteResult(status: _rejected, error: 'shared');
      }
      payload = const {};
    } else {
      final v = w.value;
      final when = _when(w);
      if (v == null || !v.isFinite || w.unit != unit) {
        return const WriteResult(status: _rejected, error: 'value');
      }
      if (when == null) {
        return const WriteResult(status: _rejected, error: 'day');
      }
      if (w.correction && saved != null && field != null) {
        // A record with other measures keeps its measure and its day.
        if (saved[field] == null ||
            kBodyMeasureFields.any((f) => f != field && saved[f] != null)) {
          return const WriteResult(status: _rejected, error: 'shared');
        }
      }
      if (field == null && saved != null) {
        // A replace keeps the reading's other fields and its time; the value
        // is now the person's own.
        payload = {
          ...saved,
          if (w.correction) 'timestamp': movedToDay(saved['timestamp'], w.day!),
          'value': v,
          'unit': unit,
          'source': 0,
        };
      } else if (field == null) {
        payload = {
          'id': w.recordId,
          'timestamp': when.toIso8601String(),
          'metricKey': w.metric,
          'value': v,
          'unit': unit,
          // MetricDataSource.manual: the person said it.
          'source': 0,
        };
      } else if (saved == null) {
        payload = {
          'id': w.recordId,
          'date': when.toIso8601String(),
          for (final f in kBodyMeasureFields) f: f == field ? v : null,
        };
      } else {
        payload = {
          ...saved,
          if (w.correction) 'date': movedToDay(saved['date'], w.day!),
          field: v,
        };
      }
    }
    return GateWrites.steps(
      StepsWriteRequest(
        kind: kBodyRecordKind,
        op: w.op,
        recordId: w.recordId,
        ownerRef: w.ownerRef,
        source: w.source,
        occurredAt: w.occurredAt.millisecondsSinceEpoch,
        idempotencyKey: w.idempotencyKey,
        steps: [
          WriteStep(
            stepNo: 0,
            store: StoreKind.hive,
            op: w.op,
            target: target,
            payload: payload,
          ),
        ],
      ),
      ex,
      clock: _clock,
    );
  }
}
