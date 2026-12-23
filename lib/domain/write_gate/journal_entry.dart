/// Yazım günlüğü satırı (Dayanak LIFE-099 §3). Düz meta DEĞER İÇERMEZ.
///
/// Önceki değer yalnız opak [inverseEnc] baytlarında durur. Bu dilimde
/// şifreleme yok (bayt = ham kodlama); AES-GCM sonraki dilimdedir. Drift
/// tablosu da sonraki dilimdedir.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:lifeos/domain/write_gate/write_types.dart';

/// `compensating`: telafi başladı, bitmedi; Recovery her zaman geri alır.
enum JournalStatus { intent, compensating, applied, rolledBack, failed }

class JournalEntry {
  final String journalId;
  final int ts;
  final WriteSource source;
  final WriteOrigin origin;
  final String kind;
  final WriteOp op;
  final String recordId;
  final int occurredAt;
  final JournalStatus status;
  final int stepCount;
  final int schemaVersion;

  /// Opak ters-bilgi (önceki değerler). Düz alanlara ASLA kopyalanmaz.
  final Uint8List inverseEnc;

  /// L2-038: owner key of the write (`'guest'`, `'acct:<scope>'`); `''` on
  /// rows from before schema 27. A plain column: never a value of the record.
  final String ownerRef;

  /// L2-039: on an undo row, the `journalId` it undid; null otherwise.
  final String? undoOf;

  const JournalEntry({
    required this.journalId,
    required this.ts,
    required this.source,
    required this.origin,
    required this.kind,
    required this.op,
    required this.recordId,
    required this.occurredAt,
    required this.status,
    required this.stepCount,
    required this.schemaVersion,
    required this.inverseEnc,
    this.ownerRef = '',
    this.undoOf,
  });

  static final Uint8List emptyInverse = Uint8List(0);

  JournalEntry copyWith({JournalStatus? status, Uint8List? inverseEnc}) =>
      JournalEntry(
        journalId: journalId,
        ts: ts,
        source: source,
        origin: origin,
        kind: kind,
        op: op,
        recordId: recordId,
        occurredAt: occurredAt,
        status: status ?? this.status,
        stepCount: stepCount,
        schemaVersion: schemaVersion,
        inverseEnc: inverseEnc ?? this.inverseEnc,
        ownerRef: ownerRef,
        undoOf: undoOf,
      );

  /// Yalnız düz meta (şifresiz sütunlar). Değer yok.
  Map<String, Object?> toFlatJson() => {
    'journalId': journalId,
    'ts': ts,
    'source': source.name,
    'origin': origin.name,
    'kind': kind,
    'op': op.name,
    'recordId': recordId,
    'occurredAt': occurredAt,
    'status': status.name,
    'stepCount': stepCount,
    'schemaVersion': schemaVersion,
    'ownerRef': ownerRef,
    'undoOf': undoOf,
  };

  Map<String, Object?> toJson() => {
    ...toFlatJson(),
    'inverseEnc': base64Encode(inverseEnc),
  };

  factory JournalEntry.fromJson(Map<String, Object?> j) {
    T by<T extends Enum>(List<T> values, Object? n) => values.firstWhere(
      (v) => v.name == n,
      orElse: () => throw FormatException('bilinmeyen değer: $n'),
    );
    return JournalEntry(
      journalId: j['journalId']! as String,
      ts: j['ts']! as int,
      source: by(WriteSource.values, j['source']),
      origin: by(WriteOrigin.values, j['origin']),
      kind: j['kind']! as String,
      op: by(WriteOp.values, j['op']),
      recordId: j['recordId']! as String,
      occurredAt: j['occurredAt']! as int,
      status: by(JournalStatus.values, j['status']),
      stepCount: j['stepCount']! as int,
      schemaVersion: j['schemaVersion']! as int,
      inverseEnc: base64Decode(j['inverseEnc']! as String),
      ownerRef: j['ownerRef'] as String? ?? '',
      undoOf: j['undoOf'] as String?,
    );
  }
}
