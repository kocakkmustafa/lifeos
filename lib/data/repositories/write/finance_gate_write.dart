/// L2-043 — one finance write through the gate of the main database
/// (contract `requests/L2-038.md` sections 0, 4 and 5).
///
/// With a bound gate the writer's Drift change, its journal row (owner, kind,
/// operation, sealed prior and written value) and nothing else run in ONE
/// SQLite transaction: a cut leaves all of it or none of it. Without a gate
/// (tests, very early start, failed bind) the change runs exactly as before.
/// Side effects (events, provider refreshes, Hive) belong AFTER this call.
library;

import 'package:uuid/uuid.dart';

import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// The gate refused or could not finish a write; nothing of it was stored.
final class FinanceGateWriteFailed implements Exception {
  const FinanceGateWriteFailed(this.status, this.reason);
  final WriteStatus status;
  final String? reason;
  @override
  String toString() => 'Finance write not stored (${status.name})';
}

/// The gate refused the write because the record names another owner
/// (before or after the change): nothing was stored, no journal row. Callers
/// answer it as their own owner check does (a denial, or a silent no-op).
final class FinanceForeignRecord implements Exception {
  const FinanceForeignRecord();
  @override
  String toString() => 'Finance record of another owner';
}

/// Reason the gate gives when the record names another owner
/// (`JournaledTransaction.run`); kept equal by a test of the family.
const kFinanceGateForeignOwnerReason = 'kayıt başka sahipte';

const _uuid = Uuid();

/// Runs [body] (Drift writes of the finance family only) behind the gate.
/// An error thrown by [body] reaches the caller unchanged, after the
/// transaction was rolled back.
Future<T> financeGateWrite<T>({
  required String kind,
  required WriteOp op,
  required String recordId,
  required String ownerRef,
  required Future<T> Function() body,
  WriteSource source = WriteSource.ui,
  String? idempotencyKey,
  DateTime? occurredAt,
}) async {
  final gate = JournaledWriters.current;
  if (gate == null) return body();
  late T out;
  Object? error;
  StackTrace? stack;
  final result = await gate.run(
    TxWrite(
      kind: kind,
      op: op,
      recordId: recordId,
      ownerRef: ownerRef,
      source: source,
      occurredAt: (occurredAt ?? DateTime.now()).toUtc().millisecondsSinceEpoch,
      idempotencyKey: idempotencyKey ?? 'fin-${_uuid.v4()}',
    ),
    () async {
      try {
        out = await body();
      } catch (e, s) {
        error = e;
        stack = s;
        rethrow;
      }
    },
  );
  final thrown = error;
  if (thrown != null) Error.throwWithStackTrace(thrown, stack!);
  if (!result.ok) {
    if (result.status == WriteStatus.rejected &&
        result.error == kFinanceGateForeignOwnerReason) {
      throw const FinanceForeignRecord();
    }
    throw FinanceGateWriteFailed(result.status, result.error);
  }
  // A duplicate key ran nothing now; the first run stored the same change.
  if (result.duplicate) return null as T;
  return out;
}
