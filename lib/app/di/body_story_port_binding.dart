/// L2-077 — the body measure family behind the story's body port: a weight
/// or a body fat is a reading of the lists the health screens read, a
/// circumference a field of a body measurement record. Bound by
/// [bindBodyStoryPort] at the write gate start whatever the release of the
/// kind says; without it the body kind answers noGate.
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/repositories/write/body_record_writes.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class GateBodyStoryPort implements BodyStoryPort {
  GateBodyStoryPort({
    BodyRecordWrites? writes,
    BodyListRead? read,
    String Function()? scope,
  }) : _writes = writes ?? BodyRecordWrites(),
       _read = read,
       _scope = scope ?? ScopeService.currentScope;
  final BodyRecordWrites _writes;
  final BodyListRead? _read;
  final String Function() _scope;

  @override
  Future<WriteResult> writeBodyEntry(KindWriteContext c, BodyEntry e) =>
      _writes.write(
        BodyRecordWrite(
          ownerRef: c.ownerRef,
          idempotencyKey: c.key,
          op: c.op,
          recordId: c.op == WriteOp.update ? (c.replaces ?? '') : c.recordId,
          source: c.source,
          occurredAt: c.occurredAt,
          metric: e.metric,
          value: e.value,
          unit: e.unit,
          day: e.day,
          correction: c.correction,
        ),
      );

  static String _dayOf(Object? iso) {
    final t = iso is String ? DateTime.tryParse(iso) : null;
    if (t == null) return '';
    final l = t.isUtc ? t.toLocal() : t;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${l.year.toString().padLeft(4, '0')}-${two(l.month)}-${two(l.day)}';
  }

  @override
  Future<List<BodyEntry>> bodyEntries(String ownerRef, String day) async {
    // The scope is read once; every list is read for it, and an account
    // switch while a list loads gives nothing rather than another's data.
    final scope = _scope();
    if (ownerRefForScope(scope) != ownerRef) return const [];
    final read = _read ?? BodyRecordHiveExecutor.readList;
    final found = <(String, int, BodyEntry)>[];
    var n = 0;
    for (final list in [kBodyWeightList, kBodyFatList]) {
      for (final e in bodyListOf(await read(scope, list), list)) {
        final v = e['value'];
        final id = e['id'];
        final at = e['timestamp'];
        if (v is! num || id is! String || _dayOf(at) != day) continue;
        found.add((
          at! as String,
          n++,
          BodyEntry(
            recordId: id,
            metric: list == kBodyWeightList ? 'weight' : 'body_fat',
            value: v.toDouble(),
            unit: '${e['unit'] ?? ''}',
            day: day,
          ),
        ));
      }
    }
    for (final e in bodyListOf(
      await read(scope, kBodyMeasureList),
      kBodyMeasureList,
    )) {
      final id = e['id'];
      final at = e['date'];
      if (id is! String || _dayOf(at) != day) continue;
      for (final metric in ['waist', 'hips', 'chest', 'neck']) {
        final v = e[bodyPlaceOf(metric)!.$2];
        if (v is! num) continue;
        found.add((
          at! as String,
          n++,
          BodyEntry(
            recordId: id,
            metric: metric,
            value: v.toDouble(),
            unit: 'cm',
            day: day,
          ),
        ));
      }
    }
    if (_scope() != scope) return const [];
    found.sort((a, b) {
      final t = DateTime.parse(a.$1).compareTo(DateTime.parse(b.$1));
      return t != 0 ? t : a.$2.compareTo(b.$2);
    });
    return [for (final f in found) f.$3];
  }
}

/// Binds the port once the gate is bound; leaves it null otherwise (the body
/// kind then answers noGate).
void bindBodyStoryPort() {
  BodyStoryPorts.current = GateBodyStoryPort();
}

/// Drops the port (a new database, a test).
void unbindBodyStoryPort() {
  BodyStoryPorts.current = null;
}
