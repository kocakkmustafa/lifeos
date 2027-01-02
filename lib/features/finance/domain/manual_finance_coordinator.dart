import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/finance_entry_write_lock.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';

/// New manual quick-entry only. No automatic startup replay or legacy scan.
///
/// L2-229: for an owner whose entries are records there is one write in one
/// transaction and so no intent: a save that failed left nothing, and is
/// repeated from the handle of the caller.
final class ManualFinanceCoordinator {
  ManualFinanceCoordinator(
    this.repository,
    this.writer, {
    this.onLocalChanged,
  }) {
    if (!writer.manualDeleteGuardInstalled ||
        !writer.manualWriteGuardInstalled) {
      throw StateError('Manual finance needs its production delete guard');
    }
  }

  final FinanceRepository repository;
  final FinanceConditionalTransactionWriter writer;
  final void Function(DateTime date)? onLocalChanged;

  Future<String> save(ManualFinanceIntent intent) {
    intent.checkCurrent();
    final create = intent.claimInitialAttempt();
    return FinanceEntryWriteLock.run(intent.id, (token) async {
      intent.checkCurrent();
      if (await repository.entriesAreRecords()) {
        token.check(intent.id);
        // Repeated safely: the same entry again is found as it stands.
        await writer.ensureNewTransaction(intent.transaction, token);
        onLocalChanged?.call(intent.entry.date);
        token.check(intent.id);
        return intent.id;
      }
      token.check(intent.id);
      if (create) await repository.prepareManual(intent, token);
      token.check(intent.id);
      if (create) onLocalChanged?.call(intent.entry.date);
      token.check(intent.id);
      return _resumeLocked(intent.id, token, expected: intent.payload);
    });
  }

  Future<String> resume(String id) =>
      FinanceEntryWriteLock.run(id, (token) => _resumeLocked(id, token));

  Future<String> _resumeLocked(
    String id,
    FinanceEntryWriteToken token, {
    String? expected,
  }) async {
    token.check(id);
    if (await repository.entriesAreRecords()) {
      // Written whole or not at all: there is nothing to go on with.
      if (!await repository.recordStands(id)) {
        throw const ManualFinanceConflict();
      }
      token.check(id);
      return id;
    }
    token.check(id);
    final row = await repository.readManual(id, token);
    token.check(id);
    final intent = ManualFinanceIntent.decode(row, token.scope);
    if (expected != null && expected != intent.payload) {
      throw const ManualFinanceConflict();
    }
    final state = ManualFinanceIntent.state(row);
    if (state == 'cancelled' || state == 'superseded') {
      throw const ManualFinanceConflict();
    }
    if (state == 'complete') return id;
    if (ManualFinanceIntent.rowPayload(row) != intent.payload) {
      throw const ManualFinanceConflict();
    }
    // A previous flush/ACK may have failed. Flush the same persisted intent
    // before any new SQL action; no missing-row reconstruction is allowed.
    await repository.flushManual(id, token);
    token.check(id);
    await writer.ensureNewTransaction(intent.transaction, token);
    token.check(id);
    await repository.acknowledgeManual(intent, token);
    token.check(id);
    onLocalChanged?.call(intent.entry.date);
    token.check(id);
    return id;
  }

  Future<List<ManualFinanceIntent>> pending() {
    // The list has no side effects. Capture before its first opening await.
    final revision = BackupLifecycle.revision;
    final scope = ScopeService.currentScope();
    return repository.pendingManual(scope, revision).then((items) {
      if (BackupLifecycle.isWiping ||
          revision != BackupLifecycle.revision ||
          scope != ScopeService.currentScope()) {
        throw const BackupOperationCancelled();
      }
      return items;
    });
  }
}
