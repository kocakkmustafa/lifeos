import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// AD-06: durable record of one finance fan-out (Hive entry + Drift
/// transaction + Brain spending contribution), written and flushed BEFORE the
/// first sink side effect and completed only after every sink acknowledged.
/// A crash or failure in between leaves a `pending` row that the repair pass
/// finishes idempotently with the same mutation ID. Rows carry the finance
/// owner envelope; only the current owner's rows are listed or repaired.
class FinanceBridgeJournal {
  static const boxName = 'finance_bridge_journal';
  static const pending = 'pending';
  static const complete = 'complete';
  static const abandoned = 'abandoned';

  Future<Box<Map>> _box() async => Hive.isBoxOpen(boxName)
      ? Hive.box<Map>(boxName)
      : await EncryptedBoxOpener.open<Map>(boxName);

  Future<void> begin({
    required String mutationId,
    required FinanceOwner owner,
    required double amount,
    required DateTime day,
  }) async {
    final box = await _box();
    owner.check();
    if (box.containsKey(mutationId)) {
      throw StateError('Finance mutation ID already journaled');
    }
    await box.put(
      mutationId,
      FinanceOwnerEnvelope.stamp({
        'id': mutationId,
        'kind': 'spending',
        'amount': amount,
        'day': DateTime(day.year, day.month, day.day).toIso8601String(),
        'state': pending,
      }, owner.ref),
    );
    await box.flush();
    owner.check();
  }

  Future<void> finish(
    String mutationId,
    FinanceOwner owner,
    String state,
  ) async {
    final box = await _box();
    final row = box.get(mutationId);
    if (row == null || !FinanceOwnerEnvelope.owns(row, owner.ref)) return;
    owner.check();
    await box.put(
      mutationId,
      Map<dynamic, dynamic>.from(row)..['state'] = state,
    );
    await box.flush();
  }

  /// This owner's unfinished fan-outs, oldest first.
  Future<List<Map<dynamic, dynamic>>> pendingFor(FinanceOwner owner) async {
    final box = await _box();
    final ref = owner.ref;
    return [
      for (final row in box.values)
        if (FinanceOwnerEnvelope.owns(row, ref) && row['state'] == pending) row,
    ]..sort((a, b) => '${a['day']}'.compareTo('${b['day']}'));
  }

  /// LIFE-UI-11: removes this owner's row (record erased with all its traces).
  Future<void> remove(String mutationId, FinanceOwner owner) async {
    final box = await _box();
    final row = box.get(mutationId);
    if (row == null || !FinanceOwnerEnvelope.owns(row, owner.ref)) {
      // An interrupted removal may not have reached the disk yet.
      return box.flush();
    }
    owner.check();
    await box.delete(mutationId);
    await box.flush();
  }

  Future<Map<dynamic, dynamic>?> row(String mutationId) async =>
      (await _box()).get(mutationId);

  /// L2-043: time (journal `ts`) up to which this owner's story expenses
  /// were settled; 0 when never. Moved forward only after a finished settle.
  Future<int> settleMark(FinanceOwner owner) async {
    final row = (await _box()).get(_markKey(owner.ref));
    if (row == null || !FinanceOwnerEnvelope.owns(row, owner.ref)) return 0;
    return (row['ts'] as num?)?.toInt() ?? 0;
  }

  Future<void> moveSettleMark(FinanceOwner owner, int ts) async {
    final box = await _box();
    if (ts <= await settleMark(owner)) return;
    owner.check();
    await box.put(
      _markKey(owner.ref),
      FinanceOwnerEnvelope.stamp({'kind': 'settle_mark', 'ts': ts}, owner.ref),
    );
    await box.flush();
  }

  static String _markKey(String ref) => 'settle-mark:$ref';
}
