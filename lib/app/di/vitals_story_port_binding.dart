/// L2-078 — the pulse and blood pressure family behind the story's vitals
/// port: a pulse is a reading of the lists the health screens read, a blood
/// pressure two readings with one id and one time. Bound by
/// [bindVitalsStoryPort] at the write gate start whatever the release of the
/// kind says; without it the vitals kind answers noGate.
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:lifeos/application/story/kinds/vitals_kind.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart';
import 'package:lifeos/data/repositories/write/vitals_record_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class GateVitalsStoryPort implements VitalsStoryPort {
  GateVitalsStoryPort({
    VitalsRecordWrites? writes,
    BodyListRead? read,
    String Function()? scope,
  }) : _writes = writes ?? VitalsRecordWrites(),
       _read = read,
       _scope = scope ?? ScopeService.currentScope;
  final VitalsRecordWrites _writes;
  final BodyListRead? _read;
  final String Function() _scope;

  @override
  Future<WriteResult> writeVitalsEntry(KindWriteContext c, VitalsEntry e) =>
      _writes.write(
        VitalsRecordWrite(
          ownerRef: c.ownerRef,
          idempotencyKey: c.key,
          op: c.op,
          recordId: c.op == WriteOp.update ? (c.replaces ?? '') : c.recordId,
          source: c.source,
          occurredAt: c.occurredAt,
          metric: e.metric,
          values: [for (final v in e.values) ?v],
          day: e.day,
          correction: c.correction,
        ),
      );

  static DateTime? _at(Object? iso) {
    final t = iso is String ? DateTime.tryParse(iso) : null;
    if (t == null) return null;
    return t.isUtc ? t.toLocal() : t;
  }

  static String _dayOf(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${t.year.toString().padLeft(4, '0')}-${two(t.month)}-${two(t.day)}';
  }

  @override
  Future<List<VitalsEntry>> vitalsEntries(String ownerRef, String day) async {
    // The scope is read once; every list is read for it, and an account
    // switch while a list loads gives nothing rather than another's data.
    final scope = _scope();
    if (ownerRefForScope(scope) != ownerRef) return const [];
    final read = _read ?? BodyRecordHiveExecutor.readList;
    final found = <(DateTime, int, VitalsEntry)>[];
    var n = 0;
    for (final (list, metric) in [
      (kVitalsPulseList, kVitalsPulse),
      (kVitalsRestingPulseList, kVitalsRestingPulse),
    ]) {
      for (final e in bodyListOf(await read(scope, list), list)) {
        final v = e['value'], id = e['id'], at = _at(e['timestamp']);
        if (v is! num || id is! String || at == null || _dayOf(at) != day) {
          continue;
        }
        found.add((
          at,
          n++,
          VitalsEntry(
            recordId: id,
            metric: metric,
            values: [v.toDouble()],
            day: day,
          ),
        ));
      }
    }
    final pairs = pressurePairs(
      bodyListOf(await read(scope, kVitalsSystolicList), kVitalsSystolicList),
      bodyListOf(await read(scope, kVitalsDiastolicList), kVitalsDiastolicList),
    );
    for (final p in pairs) {
      final first = p.systolic ?? p.diastolic!;
      final at = _at(first['timestamp']);
      if (at == null || _dayOf(at) != day) continue;
      double? v(Map<String, Object?>? e) =>
          e?['value'] is num ? (e!['value']! as num).toDouble() : null;
      final up = v(p.systolic), low = v(p.diastolic);
      if (up == null && low == null) continue;
      found.add((
        at,
        n++,
        VitalsEntry(
          recordId: '${first['id']}',
          metric: kVitalsPressure,
          values: [up, low],
          day: day,
        ),
      ));
    }
    if (_scope() != scope) return const [];
    found.sort((a, b) {
      final t = a.$1.compareTo(b.$1);
      return t != 0 ? t : a.$2.compareTo(b.$2);
    });
    return [for (final f in found) f.$3];
  }
}

/// Binds the port once the gate is bound; leaves it null otherwise (the
/// vitals kind then answers noGate).
void bindVitalsStoryPort() {
  VitalsStoryPorts.current = GateVitalsStoryPort();
}

/// Drops the port (a new database, a test).
void unbindVitalsStoryPort() {
  VitalsStoryPorts.current = null;
}
