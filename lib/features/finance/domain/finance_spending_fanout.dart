import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';

/// Brain sink for one spending mutation; must be idempotent per [mutationId].
typedef SpendingBrainIngest =
    Future<void> Function(double amount, DateTime day, String mutationId);

/// The same for a caller that fixed the [FinanceOwner] before: into that
/// owner's day or, after a change of account, refused.
typedef OwnedSpendingIngest =
    Future<void> Function(
      double amount,
      DateTime day,
      String mutationId,
      FinanceOwner owner,
    );

final class FanoutRepairReport {
  const FanoutRepairReport({this.repaired = 0, this.abandoned = 0});
  final int repaired;
  final int abandoned;
}

/// AD-06: one captured expense fans out to three sinks — the Hive entry, the
/// Drift transaction and the Brain spending series — under ONE mutation ID
/// that is durable before the first side effect:
///
///   journal(pending, flushed) → Hive pending intent (same put as the entry)
///   → idempotent Drift insert by ID → Hive ACK → Brain contribution keyed by
///   the ID → journal(complete)
///
/// A failure or restart anywhere leaves `pending`; [repair] finishes it with
/// the same ID (no second entry, no double Brain contribution). Two separate
/// captures of the same amount are two mutation IDs and stay separate.
final class FinanceSpendingFanout {
  FinanceSpendingFanout({
    required this._service,
    required this._journal,
    required this._brain,
  });

  final FinanceEntryService _service;
  final FinanceBridgeJournal _journal;
  final SpendingBrainIngest _brain;

  Future<String> record({
    required double amount,
    String? note,
    required DateTime date,
  }) async {
    if (!_service.supportsManualRecovery) {
      // Explicit legacy/injected-service compatibility, with NO durable
      // replay claim (same contract as FinanceEntryService.saveManual). The
      // Brain contribution is still keyed by the entry ID.
      final day = DateTime(date.year, date.month, date.day);
      final id = await _service.record(
        type: FinanceEntryType.expense,
        amount: amount,
        note: note,
        date: date,
      );
      await _brain(amount, day, id);
      return id;
    }
    final owner = FinanceOwner.capture();
    final intent = _service.beginManual(
      type: FinanceEntryType.expense,
      amount: amount,
      date: date,
      note: note,
    );
    final day = intent.entry.date;
    await _journal.begin(
      mutationId: intent.id,
      owner: owner,
      amount: intent.entry.amount,
      day: day,
    );
    await _service.saveManual(intent);
    owner.check();
    await _brain(intent.entry.amount, day, intent.id);
    owner.check();
    await _journal.finish(intent.id, owner, FinanceBridgeJournal.complete);
    return intent.id;
  }

  /// Finishes this owner's interrupted fan-outs. A mutation whose entry was
  /// never persisted (or was later cancelled) is marked abandoned without
  /// touching any sink; another owner's rows are never read.
  Future<FanoutRepairReport> repair() async {
    if (!_service.supportsManualRecovery) return const FanoutRepairReport();
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return const FanoutRepairReport();
    var repaired = 0;
    var abandoned = 0;
    for (final row in await _journal.pendingFor(owner)) {
      final id = row['id'] as String;
      try {
        await _service.resumeManual(id);
      } on ManualFinanceConflict {
        await _journal.finish(id, owner, FinanceBridgeJournal.abandoned);
        abandoned++;
        continue;
      }
      owner.check();
      await _brain(
        (row['amount'] as num).toDouble(),
        DateTime.parse(row['day'] as String),
        id,
      );
      owner.check();
      await _journal.finish(id, owner, FinanceBridgeJournal.complete);
      repaired++;
    }
    return FanoutRepairReport(repaired: repaired, abandoned: abandoned);
  }
}
