import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart'
    show FinanceOwnerMutationDenied;
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// L2-080: the changed movement [id] of [day], and which derived rows held it
/// before the change: the day's list, the day's spending in the brain.
final class FinanceFollowMark {
  const FinanceFollowMark({
    required this.id,
    required this.day,
    required this.inList,
    required this.inBrain,
  });
  final String id;
  final DateTime day;
  final bool inList;
  final bool inBrain;
}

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

  /// L2-080: written before a saved movement is changed from its list, taken
  /// away when the rows derived from it follow ([FinanceFollowMark]).
  Future<void> markFollow(FinanceFollowMark mark, FinanceOwner owner) =>
      _mark('$_followPrefix${mark.id}', {
        'kind': 'follow',
        'record': mark.id,
        'day': mark.day.toIso8601String(),
        'inList': mark.inList,
        'inBrain': mark.inBrain,
      }, owner);

  /// The one way a mark of work to finish is written: for [owner] or not at
  /// all, never over the mark of another owner, and on the disk before the
  /// work it names begins.
  Future<void> _mark(
    String key,
    Map<String, Object?> row,
    FinanceOwner owner,
  ) async {
    final box = await _box();
    final there = box.get(key);
    if (there != null && !FinanceOwnerEnvelope.owns(there, owner.ref)) {
      throw const FinanceOwnerMutationDenied();
    }
    owner.check();
    await box.put(key, FinanceOwnerEnvelope.stamp(row, owner.ref));
    await box.flush();
    owner.check();
  }

  Future<void> clearFollow(String id, FinanceOwner owner) =>
      remove('$_followPrefix$id', owner);

  /// This owner's changes whose derived rows may not follow yet.
  Future<List<FinanceFollowMark>> follows(FinanceOwner owner) async {
    // Asked at every start: a box that is not there is not made for it.
    if (!Hive.isBoxOpen(boxName) && !await Hive.boxExists(boxName)) return [];
    return [
      for (final row in (await _box()).values)
        if (row['kind'] == 'follow' &&
            FinanceOwnerEnvelope.owns(row, owner.ref))
          FinanceFollowMark(
            id: row['record'] as String,
            day: DateTime.parse(row['day'] as String),
            inList: row['inList'] == true,
            inBrain: row['inBrain'] == true,
          ),
    ];
  }

  static const _followPrefix = 'follow:';

  /// Written before the first row of the import run [batchId], taken away
  /// after its last amount ([openImports]). It names the run, no amount.
  /// A run that another owner has not finished yet keeps its mark.
  Future<void> beginImport(String batchId, FinanceOwner owner) =>
      _mark('$_importPrefix$batchId', {
        'kind': 'import',
        'batch': batchId,
        'ts': DateTime.now().millisecondsSinceEpoch,
      }, owner);

  Future<void> endImport(String batchId, FinanceOwner owner) =>
      remove('$_importPrefix$batchId', owner);

  /// This owner's import runs that are not finished, with their begin.
  Future<Map<String, DateTime>> openImports(FinanceOwner owner) async {
    // Asked at every start: a box that is not there is not made for it.
    if (!Hive.isBoxOpen(boxName) && !await Hive.boxExists(boxName)) return {};
    return {
      for (final row in (await _box()).values)
        if (row['kind'] == 'import' &&
            FinanceOwnerEnvelope.owns(row, owner.ref))
          row['batch'] as String: DateTime.fromMillisecondsSinceEpoch(
            (row['ts'] as num).toInt(),
          ),
    };
  }

  static const _importPrefix = 'import:';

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
