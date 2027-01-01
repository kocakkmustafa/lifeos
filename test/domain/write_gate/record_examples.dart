// The shared examples of L2-230 as calls: a call goes in as JSON, the answer
// comes out as JSON. Rust answers the same calls in
// rust/crate/src/record_conflicts/tests.rs.
import 'dart:convert';

import 'package:lifeos/core/sync/record_seal.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';

typedef Json = Map<String, Object?>;

const kUnreadable = 'unreadable';

/// One text for one JSON value, keys in order; 5 and 5.0 stay two.
String exactText(Object? v) => jsonEncode(_sorted(v));

Object? _sorted(Object? v) => switch (v) {
  final Map m => {
    for (final k in [...m.keys.cast<String>()]..sort()) k: _sorted(m[k]),
  },
  final List l => [for (final x in l) _sorted(x)],
  _ => v,
};

Object? stateJson(RecordState? s) => switch (s) {
  null => null,
  final RecordVersion v => {'record': v.toMap()},
  // Beside the sealed content what stays on this phone.
  final DeletedRecord d => {
    'deleted': RecordSeal.write(d),
    if (d.localFields.isNotEmpty) 'local': d.localFields,
  },
  ErasedRecord(:final id) => {'erased': id},
};

RecordState? stateOf(Object? json) => switch (json) {
  null => null,
  {'record': final Json m} => RecordVersion.fromMap(m),
  {'deleted': final Json m} => withLocalFields(
    RecordSeal.read(
      recordType: 'tombstone',
      id: m['id']! as String,
      updatedAtMs: m['deletedAtEpochMs']! as int,
      deletedAtMs: m['deletedAtEpochMs']! as int,
      deviceId: m['deviceId']! as String,
      sealed: m,
    ).state!,
    json['local'] as Json? ?? const {},
  ),
  {'erased': final String id} => ErasedRecord(id),
  _ => throw ArgumentError.value(json, 'state'),
};

Lookup<RecordState> _lookup(Object? json) => switch (json) {
  null => const Lookup.absent(),
  kUnreadable => const Lookup.unreadable(),
  _ => Lookup.found(stateOf(json)!),
};

List<Json> _kept(List<KeptVersion> kept) => [
  for (final k in kept) {'part': k.part, 'version': k.version},
];

Json _decision(RecordDecision d) => {
  'action': d.action.name,
  'result': stateJson(d.result),
  'kept': _kept(d.kept),
  'carry': d.carry?.toMap(),
  'carryBase': d.carryBase?.toMap(),
};

Json _joined(TwinDecision d, {required bool same}) => {
  'same': same,
  'record': d.record?.toMap(),
  'deletions': [for (final x in d.deletions) stateJson(x)],
  'kept': _kept(d.kept),
};

/// The answer to one call.
Object? answer(Json c) {
  RecordVersion record([String name = 'record']) =>
      RecordVersion.fromMap(c[name]! as Json);
  RecordStamp stamp() =>
      RecordStamp(nowMs: c['now']! as int, deviceId: c['device']! as String);
  switch (c['call']) {
    case 'decide':
      return _decision(
        decideRecord(
          local: _lookup(c['local']),
          unsent: c['unsent']! as bool,
          base: stateOf(c['base']),
          sent: [for (final s in c['sent'] as List? ?? const []) stateOf(s)!],
          remote: _lookup(c['remote']),
          remoteMoved: c['moved']! as bool,
          stamp: stamp(),
        ),
      );
    case 'carried':
      final held = [for (final s in c['held']! as List) stateOf(s)!];
      final d = decideCarried(
        carry: record('carry'),
        from: stateOf(c['from'])! as DeletedRecord,
        base: stateOf(c['base']) as RecordVersion?,
        held: (id) => held.where((s) => s.id == id).firstOrNull,
        stamp: stamp(),
      );
      return {
        'id': d.id,
        'base': stateJson(d.base),
        'decision': _decision(d.decision),
      };
    case 'twins':
      final a = stateOf(c['a'])!, b = stateOf(c['b'])!;
      return _joined(decideTwins(a, b, stamp()), same: sameThing(a, b));
    case 'handOver':
      final from = stateOf(c['from'])! as DeletedRecord;
      return _joined(handOver(from, record('to')), same: true);
    case 'restore':
      final was = stateOf(c['was'])! as DeletedRecord;
      return restoredVersion(was, record(), stamp()).toMap();
    case 'choose':
      final v = record();
      final part = c['part']! as String;
      final side = v.open[part]!.sides[c['side']! as int];
      return chooseSide(v, part, side, stamp()).toMap();
    case 'edit':
      return editedVersion(
        record(),
        record('next'),
        stamp(),
        settles: {...(c['settles']! as List).cast<String>()},
      ).toMap();
    case 'delete':
      return stateJson(
        deletionOf(
          record(),
          nowMs: c['now']! as int,
          deviceId: c['device']! as String,
        ),
      );
    case 'follow':
      return followReferences(record(), (c['ids']! as Json).cast()).toMap();
    case 'ids':
      final id = c['id']! as String;
      final merged = (c['mergedInto']! as Json).cast<String, String>();
      return {
        'final': finalIdOf(id, merged),
        'erased': [...idsErasedWith(id, merged)]..sort(),
      };
    case 'content':
      final v = record();
      return {
        'text': contentTextOf(v),
        'key': contentKeyOf(v),
        'tag': contentTagOf(v),
        'counted': versionForTotals(v) != null,
      };
    case 'naturalKey':
      return naturalKeyOf(
        anyRecordFormNamed(c['form']! as String)!,
        localDay: c['localDay']! as String,
        payload: c['payload']! as Json,
      );
    case 'write':
      return RecordSeal.write(stateOf(c['state'])!);
    case 'read':
      final r = RecordSeal.read(
        recordType: c['recordType']! as String,
        id: c['id']! as String,
        updatedAtMs: c['updatedAt']! as int,
        deletedAtMs: c['deletedAt'] as int?,
        deviceId: c['deviceId']! as String,
        sealed: c['sealed']! as Json,
      );
      return {'state': stateJson(r.state), 'refusal': r.refusal?.name};
    case 'classify':
      return SyncRecordFormat.classify(
        recordType: c['recordType']! as String,
        schemaVersion: c['format']! as int,
        records: c['records']! as bool,
      )?.name;
    case 'writeFormat':
      return SyncRecordFormat.writeFormat(
        c['form']! as String,
        c['kindVersion']! as int,
        onServer: c['onServer'] as int?,
      );
    case 'deletionFormat':
      return SyncRecordFormat.deletionFormat(
        c['recordType']! as String,
        c['format']! as int,
      );
  }
  throw ArgumentError.value(c['call'], 'call');
}

/// The table of forms, both halves of it.
List<Json> formTable() => [
  for (final f in [...kRecordForms, ...kPlannedRecordForms])
    if (recordSyncFormOf(f.form) case final s?)
      {
        'form': f.form,
        'kind': f.kind,
        'kindVersion': f.kindVersion,
        'naturalKey': f.naturalKey,
        'otherKeys': [
          for (final k in f.otherKeys)
            {'fields': k.fields, 'onlyWith': k.onlyWith},
        ],
        'rule': s.rule.name,
        'formats': {for (final e in s.formats.entries) '${e.key}': e.value},
        'fields': s.fields,
        'references': s.references,
        'zeroIsUnsaid': s.zeroIsUnsaid,
        'beats': s.beats,
      },
];
