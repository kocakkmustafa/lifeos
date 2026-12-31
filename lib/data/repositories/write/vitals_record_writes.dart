/// L2-078 — pulse and blood pressure behind the write gate, in the store the
/// health screens read (`HealthRecordsStore`, box `health_v2_cache`): a pulse
/// is a reading of `bio_list_heart_rate` (or `bio_list_resting_hr` when the
/// person said it was at rest), a blood pressure is TWO readings, one of
/// `bio_list_systolic_bp` and one of `bio_list_diastolic_bp`, with one id and
/// one time (contract `requests/L2-038.md` sections 4 and 5).
///
/// - [VitalsRecordWrites.write]: ONE journaled write per reading (kind
///   [kVitalsRecordKind]), owner from the scope, taken once. The two numbers
///   of a blood pressure are two steps of that one write: written, changed
///   and undone together, never one without the other. The first number is
///   the upper one; a pair whose upper number is not above the lower one, or
///   a number out of the possible range, is refused and nothing is written
///   (never swapped or corrected here). Its undo puts both elements back
///   exactly as they were (or removes created ones).
/// - The elements are written by the body executor
///   (`BodyRecordHiveExecutor`), which keeps every other element as it was.
///   Never the old way: without a bound gate it writes nothing and answers
///   `no_gate`.
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Journal kind of one pulse or blood pressure reading (Hive; never a
/// `TxFamily` kind).
const kVitalsRecordKind = 'vitals_record';

/// The measures of the family, by the name the story gives them.
const kVitalsPulse = 'pulse';
const kVitalsRestingPulse = 'resting_pulse';
const kVitalsPressure = 'pressure';

/// The possible ranges: a value outside is refused, never saved.
const kPulseRange = (min: 20.0, max: 250.0);
const kSystolicRange = (min: 50.0, max: 260.0);
const kDiastolicRange = (min: 25.0, max: 160.0);

/// The list and the store key of a pulse measure; null for a pressure or any
/// other name.
(String list, String key)? pulsePlaceOf(String metric) => switch (metric) {
  kVitalsPulse => (kVitalsPulseList, 'heart_rate'),
  kVitalsRestingPulse => (kVitalsRestingPulseList, 'resting_hr'),
  _ => null,
};

/// The numbers [values] are a possible reading of [metric]: one pulse in its
/// range, or a pressure of two numbers in their ranges with the upper one
/// first and above the lower one.
bool vitalsValuesPossible(String metric, List<double> values) {
  bool inside(double v, ({double min, double max}) r) =>
      v.isFinite && v >= r.min && v <= r.max;
  if (pulsePlaceOf(metric) != null) {
    return values.length == 1 && inside(values.single, kPulseRange);
  }
  if (metric != kVitalsPressure || values.length != 2) return false;
  final [sys, dia] = values;
  return inside(sys, kSystolicRange) &&
      inside(dia, kDiastolicRange) &&
      sys > dia;
}

/// The readings of one pressure: the upper and the lower element of the two
/// lists that belong together, either one may be missing (a lone half
/// brought in from elsewhere).
typedef PressurePair = ({
  Map<String, Object?>? systolic,
  Map<String, Object?>? diastolic,
});

/// Pairs the elements of the two pressure lists: by one id first, then by one
/// time; an element is in one pair only. Elements without an id are left out.
List<PressurePair> pressurePairs(
  List<Map<String, Object?>> systolic,
  List<Map<String, Object?>> diastolic,
) {
  final dia = [
    for (final d in diastolic)
      if (d['id'] is String) d,
  ];
  final used = <int>{};
  final out = <PressurePair>[];
  int? find(bool Function(Map<String, Object?>) test) {
    for (var i = 0; i < dia.length; i++) {
      if (!used.contains(i) && test(dia[i])) return i;
    }
    return null;
  }

  final sys = [
    for (final s in systolic)
      if (s['id'] is String) s,
  ];
  // By id first for every upper element, then by time for the rest.
  final partner = <int, int>{};
  for (var i = 0; i < sys.length; i++) {
    final j = find((d) => d['id'] == sys[i]['id']);
    if (j != null) {
      used.add(j);
      partner[i] = j;
    }
  }
  for (var i = 0; i < sys.length; i++) {
    if (partner.containsKey(i)) continue;
    final t = sys[i]['timestamp'];
    final j = t is String ? find((d) => d['timestamp'] == t) : null;
    if (j != null) {
      used.add(j);
      partner[i] = j;
    }
  }
  for (var i = 0; i < sys.length; i++) {
    final j = partner[i];
    out.add((systolic: sys[i], diastolic: j == null ? null : dia[j]));
  }
  for (var j = 0; j < dia.length; j++) {
    if (!used.contains(j)) out.add((systolic: null, diastolic: dia[j]));
  }
  return out;
}

/// Either half of [p] has the id [recordId].
bool pressureHas(PressurePair p, String recordId) =>
    p.systolic?['id'] == recordId || p.diastolic?['id'] == recordId;

/// One gate write of a pulse or a blood pressure reading.
class VitalsRecordWrite {
  const VitalsRecordWrite({
    required this.ownerRef,
    required this.idempotencyKey,
    required this.op,
    required this.recordId,
    required this.source,
    required this.occurredAt,
    required this.metric,
    this.values = const [],
    this.day,
    this.correction = false,
  });

  /// `'guest'` or `'acct:<scope>'`; the active scope must be its.
  final String ownerRef;
  final String idempotencyKey;

  /// create (a new reading [recordId]), update (the saved reading
  /// [recordId], in place; for a pressure the id of either half) or delete.
  final WriteOp op;
  final String recordId;
  final WriteSource source;

  /// When the person said it; its time of day orders the readings of a day.
  final DateTime occurredAt;

  /// [kVitalsPulse], [kVitalsRestingPulse] or [kVitalsPressure].
  final String metric;

  /// Beats per minute (one number), or mmHg upper then lower (two numbers),
  /// in the order the person said them. Empty only for delete.
  final List<double> values;

  /// 'yyyy-MM-dd'. Null only for delete.
  final String? day;

  /// L2-080: a change asked in the history. An update then also moves the
  /// reading to [day], at its own time of day; a delete removes only what
  /// carries the id [recordId], never a half joined to it by its time.
  final bool correction;
}

class VitalsRecordWrites {
  VitalsRecordWrites({
    StoreExecutor? Function()? executor,
    String Function()? scope,
    DateTime Function()? clock,
    BodyListRead? read,
  }) : _executor = executor ?? (() => TrackerEntryGateWriter.executor),
       _scope = scope ?? ScopeService.currentScope,
       _clock = clock,
       _read = read ?? BodyRecordHiveExecutor.readList;

  final StoreExecutor? Function() _executor;
  final BodyListRead _read;
  final String Function() _scope;
  final DateTime Function()? _clock;

  static String _scopeOf(String ownerRef) => ownerRef == 'guest'
      ? ScopeService.guestScope
      : ownerRef.startsWith('acct:')
      ? ownerRef.substring('acct:'.length)
      : '';

  static const _rejected = WriteStatus.rejected;

  /// The local time of [w] on its day; null when the day is not a date.
  static DateTime? _when(VitalsRecordWrite w) {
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
  /// here; the targets carry it. Writes of one measure run one after the
  /// other, so a payload is never built from an element another write has
  /// changed meanwhile.
  Future<WriteResult> write(VitalsRecordWrite w) async {
    if (w.op != WriteOp.delete &&
        _executor() != null &&
        !await HealthValueConsent.given(_scope())) {
      return const WriteResult(
        status: _rejected,
        error: kHealthValueNotAllowed,
      );
    }
    final lane = pulsePlaceOf(w.metric)?.$1 ?? w.metric;
    return bodyListSerial('v/${_scope()}/$lane', () => _write(w));
  }

  Future<WriteResult> _write(VitalsRecordWrite w) async {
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
    final pulse = pulsePlaceOf(w.metric);
    if ((pulse == null && w.metric != kVitalsPressure) || w.recordId.isEmpty) {
      return const WriteResult(status: _rejected, error: 'metric');
    }
    DateTime? when;
    if (w.op != WriteOp.delete) {
      if (!vitalsValuesPossible(w.metric, w.values)) {
        return const WriteResult(status: _rejected, error: 'value');
      }
      when = _when(w);
      if (when == null) {
        return const WriteResult(status: _rejected, error: 'day');
      }
    }
    final steps = pulse != null
        ? await _pulseSteps(ex, scope, w, pulse, when)
        : await _pressureSteps(ex, scope, w, when);
    if (steps == null) {
      return const WriteResult(status: _rejected, error: 'not_found');
    }
    return GateWrites.steps(
      StepsWriteRequest(
        kind: kVitalsRecordKind,
        op: w.op,
        recordId: w.recordId,
        ownerRef: w.ownerRef,
        source: w.source,
        occurredAt: w.occurredAt.millisecondsSinceEpoch,
        idempotencyKey: w.idempotencyKey,
        steps: [
          for (var i = 0; i < steps.length; i++)
            WriteStep(
              stepNo: i,
              store: StoreKind.hive,
              op: steps[i].op,
              target: steps[i].target,
              payload: steps[i].payload,
            ),
        ],
      ),
      ex,
      clock: _clock,
    );
  }

  /// A new reading as the health screens read it (`BiometricReading`).
  static Map<String, Object?> _reading(
    String id,
    DateTime when,
    String key,
    double v,
    String unit,
  ) => {
    'id': id,
    'timestamp': when.toIso8601String(),
    'metricKey': key,
    'value': v,
    'unit': unit,
    // MetricDataSource.manual: the person said it.
    'source': 0,
  };

  /// A replace keeps the reading's other fields and its time; the value is
  /// now the person's own.
  static Map<String, Object?> _replaced(
    VitalsRecordWrite w,
    Map<String, Object?> saved,
    double v,
    String unit,
  ) => {
    ...saved,
    if (w.correction) 'timestamp': movedToDay(saved['timestamp'], w.day!),
    'value': v,
    'unit': unit,
    'source': 0,
  };

  Future<List<_Step>?> _pulseSteps(
    StoreExecutor ex,
    String scope,
    VitalsRecordWrite w,
    (String, String) place,
    DateTime? when,
  ) async {
    final (list, key) = place;
    final target = BodyRecordHiveExecutor.target(scope, list, w.recordId);
    final saved = w.op == WriteOp.create
        ? null
        : await ex.read(StoreKind.hive, target);
    if (w.op != WriteOp.create && saved == null) return null;
    return [
      _Step(w.op, target, switch (w.op) {
        WriteOp.delete => const {},
        WriteOp.create => _reading(
          w.recordId,
          when!,
          key,
          w.values.single,
          'bpm',
        ),
        _ => _replaced(w, saved!, w.values.single, 'bpm'),
      }),
    ];
  }

  Future<List<_Step>?> _pressureSteps(
    StoreExecutor ex,
    String scope,
    VitalsRecordWrite w,
    DateTime? when,
  ) async {
    String t(String list, String id) =>
        BodyRecordHiveExecutor.target(scope, list, id);
    if (w.op == WriteOp.create) {
      final [sys, dia] = w.values;
      return [
        _Step(
          WriteOp.create,
          t(kVitalsSystolicList, w.recordId),
          _reading(w.recordId, when!, 'systolic_bp', sys, 'mmHg'),
        ),
        _Step(
          WriteOp.create,
          t(kVitalsDiastolicList, w.recordId),
          _reading(w.recordId, when, 'diastolic_bp', dia, 'mmHg'),
        ),
      ];
    }
    // The saved pair of either half named by [w.recordId].
    final pair = pressurePairs(
      bodyListOf(await _read(scope, kVitalsSystolicList), kVitalsSystolicList),
      bodyListOf(
        await _read(scope, kVitalsDiastolicList),
        kVitalsDiastolicList,
      ),
    ).where((p) => pressureHas(p, w.recordId)).firstOrNull;
    if (pair == null) return null;
    // Each half read again through the gate's executor, by its own id.
    final sysId = (pair.systolic?['id'] as String?) ?? w.recordId;
    final diaId = (pair.diastolic?['id'] as String?) ?? w.recordId;
    final sysSaved = pair.systolic == null
        ? null
        : await ex.read(StoreKind.hive, t(kVitalsSystolicList, sysId));
    final diaSaved = pair.diastolic == null
        ? null
        : await ex.read(StoreKind.hive, t(kVitalsDiastolicList, diaId));
    if (sysSaved == null && diaSaved == null) return null;
    if (w.op == WriteOp.delete) {
      return [
        if (sysSaved != null && (!w.correction || sysId == w.recordId))
          _Step(WriteOp.delete, t(kVitalsSystolicList, sysId), const {}),
        if (diaSaved != null && (!w.correction || diaId == w.recordId))
          _Step(WriteOp.delete, t(kVitalsDiastolicList, diaId), const {}),
      ];
    }
    final [sys, dia] = w.values;
    // A missing half is written with the found half's id and time: the two
    // numbers of one reading stay one reading.
    final found = (sysSaved ?? diaSaved)!;
    final at = w.correction
        ? movedToDay(found['timestamp'], w.day!)
        : found['timestamp'];
    final stamp = DateTime.tryParse('$at') ?? when!;
    final pairId = '${found['id']}';
    return [
      sysSaved != null
          ? _Step(
              WriteOp.update,
              t(kVitalsSystolicList, sysId),
              _replaced(w, sysSaved, sys, 'mmHg'),
            )
          : _Step(
              WriteOp.create,
              t(kVitalsSystolicList, pairId),
              _reading(pairId, stamp, 'systolic_bp', sys, 'mmHg'),
            ),
      diaSaved != null
          ? _Step(
              WriteOp.update,
              t(kVitalsDiastolicList, diaId),
              _replaced(w, diaSaved, dia, 'mmHg'),
            )
          : _Step(
              WriteOp.create,
              t(kVitalsDiastolicList, pairId),
              _reading(pairId, stamp, 'diastolic_bp', dia, 'mmHg'),
            ),
    ];
  }
}

class _Step {
  const _Step(this.op, this.target, this.payload);
  final WriteOp op;
  final String target;
  final Map<String, Object?> payload;
}
