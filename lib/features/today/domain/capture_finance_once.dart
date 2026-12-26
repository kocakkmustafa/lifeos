import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/story_day_cells.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/finance_spending_fanout.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';

/// The finance entry of a capture key stands (written now or before), or was
/// refused (cancelled or changed since; left as it is).
enum CaptureFinanceState { stands, refused }

/// The movement store's row with a given id: none, live, or erased (a
/// tombstone). Of any owner.
enum CaptureMovement { none, live, erased }

/// L2-040 — the finance part of one capture, written once per capture key.
///
/// The key is the entry id (and the AD-06 mutation id of an expense), so
/// every step is repeatable: the durable manual intent resumes a cut entry
/// (Hive row, Drift movement, ACK) under the same id, the brain contribution
/// is keyed by it, and the journal row is begun only once. A retry with the
/// same key after a cut anywhere leaves one entry, one movement and one
/// contribution; nothing is taken back. Only for a service with durable
/// manual recovery ([durable]); the caller writes the old way otherwise.
final class CaptureFinanceOnce {
  CaptureFinanceOnce({
    required this._service,
    required this._journal,
    required this._brain,
    required this._movement,
  });

  final FinanceEntryService _service;
  final FinanceBridgeJournal _journal;
  final SpendingBrainIngest _brain;

  /// The movement store's row with this id, of any owner.
  final Future<CaptureMovement> Function(String id) _movement;

  bool get durable => _service.supportsManualRecovery;

  /// The entry of [key]: resumed when an earlier call left it, else written
  /// with the id [key]. An entry of [key] that was cancelled or changed since
  /// stays as it is ([CaptureFinanceState.refused]).
  Future<CaptureFinanceState> entry(
    String type,
    double amount,
    String? note,
    DateTime date,
    String key, {
    FinanceOwner? owner,
  }) async {
    // Bound before the first await: an account switch during the steps
    // below is refused, never written for the new owner.
    final bound = owner ?? FinanceOwner.capture();
    try {
      await _service.resumeManual(key);
      return CaptureFinanceState.stands;
    } on ManualFinanceConflict {
      // Not there, or cancelled: written below; a cancelled one refuses.
    }
    // An entry of [key] that was erased (its movement is a tombstone) or a
    // movement of another owner with this id: nothing is written, so no
    // pending entry comes back on the Today strip and no fan-out is left
    // pending for the restart repair to stall on.
    if (await _movement(key) != CaptureMovement.none) {
      return CaptureFinanceState.refused;
    }
    // Synchronously with the intent below (it binds the scope of now).
    bound.check();
    final base = _service
        .beginManual(type: type, amount: amount, date: date, note: note)
        .entry;
    final intent = ManualFinanceIntent.capture(
      DailyFinanceEntry(
        id: key,
        date: base.date,
        type: base.type,
        amount: base.amount,
        category: base.category,
        note: base.note,
        createdAt: base.createdAt,
      ),
    );
    try {
      await _service.saveManual(intent);
      return CaptureFinanceState.stands;
    } on ManualFinanceConflict {
      return CaptureFinanceState.refused;
    }
  }

  /// An expense of [key]: entry, movement, journal row and brain contribution
  /// under the one id [key] (the AD-06 fan-out with a given id). The state of
  /// the entry: refused when it was cancelled or erased since.
  Future<CaptureFinanceState> expense(
    double amount,
    String? note,
    DateTime date,
    String key,
  ) async {
    // Bound before the first await (see [entry]).
    final owner = FinanceOwner.capture();
    // Restart repair finishes this owner's interrupted fan-outs, this key's
    // own pending one too (same id, no second entry or contribution).
    await FinanceSpendingFanout(
      service: _service,
      journal: _journal,
      brain: _brain,
    ).repair();
    owner.check();
    final found = await _journal.row(key);
    // Every owner shares the journal box: a row of [key] that is not this
    // owner's is never read as this capture's state.
    if (found != null && !FinanceOwnerEnvelope.owns(found, owner.ref)) {
      return CaptureFinanceState.refused;
    }
    final row = found;
    if (row?['state'] == FinanceBridgeJournal.complete) {
      // Complete, but erased since (the eraser of the finance screen keeps
      // the journal row): no record stands for this capture.
      return await _movement(key) == CaptureMovement.erased
          ? CaptureFinanceState.refused
          : CaptureFinanceState.stands;
    }
    final day = DateTime(date.year, date.month, date.day);
    // Erased since (tombstone, journal row removed): refused before a
    // journal row is begun, nothing is written.
    if (row == null && await _movement(key) != CaptureMovement.none) {
      return CaptureFinanceState.refused;
    }
    owner.check();
    // An abandoned row (its entry was never stored) is written now.
    if (row == null) {
      await _journal.begin(
        mutationId: key,
        owner: owner,
        amount: amount,
        day: day,
      );
    }
    final state = await entry(
      FinanceEntryType.expense,
      amount,
      note,
      date,
      key,
      owner: owner,
    );
    owner.check();
    // A refused entry (cancelled since) gets no spending contribution.
    if (state == CaptureFinanceState.stands) await _brain(amount, day, key);
    owner.check();
    await _journal.finish(
      key,
      owner,
      state == CaptureFinanceState.stands
          ? FinanceBridgeJournal.complete
          : FinanceBridgeJournal.abandoned,
    );
    return state;
  }
}

/// L2-040 — the Today entry of one capture, written once per capture key.
/// The entry id is derived from [key] and [trackerType]; an entry with that
/// id already in [repo] (an earlier call, also one cut before its brain
/// step) is not written again and not overwritten. True only when this call
/// wrote it. [add] is the writer the screens listen to.
Future<bool> captureHealthEntryOnce(
  DailyEntryRepository repo,
  Future<void> Function(DailyEntry entry) add, {
  required String trackerType,
  required double value,
  required String? unit,
  required DateTime date,
  required String key,
}) async {
  final day = DateTime(date.year, date.month, date.day);
  final id = '$key-$trackerType';
  final revision = BackupLifecycle.revision;
  await repo.ensureBoxOpen();
  // The entry is written under the scope of the moment: not after a switch.
  _checkRevision(revision);
  if (repo.listEntriesByDate(day).any((e) => e.id == id)) return false;
  await add(
    DailyEntry(
      id: id,
      date: day,
      trackerType: trackerType,
      value: value,
      unit: unit,
      source: 'quick_capture',
    ),
  );
  return true;
}

/// Entry sources whose amounts the water day cell sums: quick capture and
/// the onboarding's first water (it writes the cell the same way).
const captureWaterSources = {'quick_capture', 'onboarding_v2'};

/// L2-040 — the water day cell [cellId] after a capture's water entry
/// stands. A cell that is the quick-capture sum (the one the eraser keeps) or
/// no cell yet: recomputed from [quickEntries], so a cut between the entry
/// and the cell is finished by the retry and nothing counts twice. A cell of
/// another source: [amount] is added only when this call wrote the entry
/// ([fresh]), as before. Under the eraser's cell lock.
Future<void> captureWaterCellOnce({
  required String cellId,
  required double amount,
  required bool fresh,
  required Future<Cell?> Function(String id) cell,
  required Future<List<DailyEntry>> Function() quickEntries,
  required Future<void> Function(Cell cell) put,
  required Future<void> Function(double amount) add,
}) {
  final revision = BackupLifecycle.revision;
  return RecordErasureHook.guard<void>(['cell:$cellId'], () async {
    final c = await cell(cellId);
    _checkRevision(revision);
    if (c != null && c.data['source'] != 'quick_capture') {
      if (fresh) await add(amount);
      return;
    }
    // L2-100: what story entries added to the day stays.
    final sum =
        storyShareOf(c) +
        (await quickEntries()).fold<double>(0, (t, e) => t + e.value);
    _checkRevision(revision);
    if (c == null) {
      if (sum > 1e-6) await add(sum);
      return;
    }
    final now = (c.data['value'] as num?)?.toDouble() ?? 0;
    if ((sum - now).abs() < 1e-6) return;
    await put(c.copyWith(data: {...c.data, 'value': sum}));
  });
}

/// L2-040 — the sleep day cell after a capture's sleep entry stands: the
/// newly written entry sets it ([fresh], the day's latest declaration); a
/// retry (entry already there) recomputes it from the newest quick-capture
/// sleep entry, the eraser's rule, so an older draft confirmed again does
/// not set back a newer value and a cut before the cell is finished.
Future<void> captureSleepCellOnce({
  required double hours,
  required bool fresh,
  required Future<List<DailyEntry>> Function() quickEntries,
  required Future<void> Function(double hours) set,
}) async {
  if (fresh) return set(hours);
  final revision = BackupLifecycle.revision;
  final left = await quickEntries();
  _checkRevision(revision);
  if (left.isEmpty) return;
  final newest = left.reduce(
    (a, b) => b.createdAt.isBefore(a.createdAt) ? a : b,
  );
  await set(newest.value / 60);
}

void _checkRevision(int revision) {
  if (BackupLifecycle.isWiping || revision != BackupLifecycle.revision) {
    throw const BackupOperationCancelled();
  }
}
