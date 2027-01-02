import 'package:lifeos/core/storage/finance_entry_write_lock.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/today/entities/domain_event_bus.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/data/mappers/finance/finance_mappers.dart';
import 'package:lifeos/domain/models/finance/finance_profile.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/models/finance/asset.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/data/repositories/money_entry_rows.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/finance_gate_write.dart';
import 'package:lifeos/data/write_families/families_043.dart' show FinanceKinds;
import 'package:lifeos/domain/write_gate/write_types.dart'
    show WriteOp, WriteSource;

/// Finance writes are bound to the finance owner captured at call time (A/1).
/// Creates stamp that owner; an existing ID may only be edited or deleted by
/// its own owner. A known ID of another owner or of the unclaimed legacy
/// archive is never overwritten (no cross-owner REPLACE).
///
/// L2-043: every write runs behind the write gate ([financeGateWrite]): the
/// row and its journal row (owner, kind, operation, sealed prior and written
/// value) in ONE transaction. Events are sent only after it committed.
class FinanceWriteRepositoryImpl
    implements
        FinanceWriteRepository,
        FinanceConditionalTransactionWriter,
        FinanceImportBatchWriter {
  final AppDatabase db;

  /// v2 E4 (denetim 2026-07-29): L-056'nın kalan yarısı — bu repo olay veri
  /// yoluna hiç bağlı değildi; finans yazımları özet motorunun arka plan
  /// tazeliğine hiç girmiyordu (mimari tutarlılık: health/education ile aynı).
  final DomainEventBus? domainEventBus;
  final _uuid = const Uuid();

  /// The money entries of the owner, in the store that counts (L2-229).
  late final _money = MoneyEntryRows(db);

  FinanceWriteRepositoryImpl(
    this.db, {
    this.domainEventBus,
    this.beforeTransactionDelete,
    this.beforeTransactionWrite,
  });

  final Future<void> Function(String id, FinanceEntryWriteToken token)?
  beforeTransactionDelete;

  final Future<bool> Function(
    FinanceTransaction tx,
    FinanceEntryWriteToken token,
  )?
  beforeTransactionWrite;

  @override
  bool get manualDeleteGuardInstalled => beforeTransactionDelete != null;
  @override
  bool get manualWriteGuardInstalled => beforeTransactionWrite != null;

  @override
  Future<void> insertFinanceProfile(FinanceProfile profile) async {
    final owner = FinanceOwner.capture();
    final now = DateTime.now().toUtc();
    final companion = profile.toCompanion();
    final prepared = companion.copyWith(
      ownerRef: Value(owner.ref),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    final key = FinanceKinds.profileId(owner.ref, profile.userId);
    final exists =
        await (db.selectOnly(db.financeProfiles)
              ..addColumns([db.financeProfiles.userId])
              ..where(
                db.financeProfiles.ownerRef.equals(owner.ref) &
                    db.financeProfiles.userId.equals(profile.userId),
              ))
            .getSingleOrNull() !=
        null;
    owner.check();
    // PK(owner_ref, user_id): REPLACE can only hit this owner's own profile.
    await financeGateWrite<void>(
      kind: FinanceKinds.profile,
      op: exists ? WriteOp.update : WriteOp.create,
      recordId: key,
      ownerRef: owner.ref,
      body: () async {
        owner.check();
        await db
            .into(db.financeProfiles)
            .insert(prepared, mode: InsertMode.replace);
      },
    );
    owner.check();
  }

  @override
  Future<void> insertTransaction(FinanceTransaction transaction) {
    // Captured before the queued lock wait: A's call never becomes B's write.
    final FinanceOwner owner;
    try {
      owner = FinanceOwner.capture();
    } catch (error, stack) {
      return Future<void>.error(error, stack);
    }
    return FinanceEntryWriteLock.run(transaction.id, (token) async {
      token.check(transaction.id);
      owner.check();
      final managed =
          await beforeTransactionWrite?.call(transaction, token) ?? false;
      token.check(transaction.id);
      if (managed) {
        await ensureNewTransaction(transaction, token);
        return;
      }
      final now = DateTime.now().toUtc();
      final companion = transaction.toCompanion();
      final prepared = companion.copyWith(
        id: companion.id.present ? companion.id : Value(_uuid.v4()),
        ownerRef: Value(owner.ref),
        createdAt: companion.createdAt.present
            ? companion.createdAt
            : Value(now),
        updatedAt: Value(now),
      );
      await _upsertOwned(
        FinanceKinds.transaction,
        db.financeTransactions,
        prepared.id.value,
        prepared,
        check: () {
          token.check(transaction.id);
          owner.check();
        },
        ownerRef: owner.ref,
        put: () => _money.put(
          owner.ref,
          prepared,
          targetAssetId: transaction.targetAssetId,
        ),
      );
      token.check(transaction.id);

      if (prepared.date.present && domainEventBus != null) {
        domainEventBus!.broadcast(
          LogChangedEvent(
            date: prepared.date.value,
            module: 'finance',
            entityType: 'transaction',
            change: ChangeType.created,
          ),
        );
      }
    });
  }

  /// Insert a new row for [ownerRef], or edit the row with the same ID only
  /// when that row already belongs to [ownerRef]. Any other existing row
  /// (other owner, unclaimed legacy) is denied with the same public result.
  /// L2-229: for an owner whose rows are records the row is one of those.
  /// [put] writes it instead, in the store that counts.
  Future<void> _upsertOwned<T extends Table, D>(
    String kind,
    TableInfo<T, D> table,
    String id,
    Insertable<D> row, {
    required void Function() check,
    required String ownerRef,
    Future<void> Function()? put,
  }) async {
    final idColumn = table.columnsByName['id']! as GeneratedColumn<String>;
    final ownerColumn =
        table.columnsByName['owner_ref']! as GeneratedColumn<String>;
    final moved = SingleStoreRows(db, table);
    Future<String?> ownerOfRow() async {
      final existing =
          await (db.selectOnly(table)
                ..addColumns([ownerColumn])
                ..where(idColumn.equals(id)))
              .getSingleOrNull();
      final inTable = existing == null
          ? null
          : (existing.read<String>(ownerColumn) ?? '');
      if (moved.family == null || (inTable ?? ownerRef) != ownerRef) {
        return inTable;
      }
      if (await moved.othersHold(ownerRef, id)) return '';
      if (!await moved.holds(ownerRef)) return inTable;
      return await moved.byId(ownerRef, id) == null ? null : ownerRef;
    }

    // The journal's operation; the decision itself is taken again inside.
    final before = await ownerOfRow();
    check();
    if (before != null && before != ownerRef) {
      throw const FinanceOwnerMutationDenied();
    }
    try {
      await financeGateWrite<void>(
        kind: kind,
        op: before == null ? WriteOp.create : WriteOp.update,
        recordId: id,
        ownerRef: ownerRef,
        body: () => db.transaction(() async {
          check();
          final existing = await ownerOfRow();
          check();
          if (existing != null && existing != ownerRef) {
            throw const FinanceOwnerMutationDenied();
          }
          if (put != null) {
            await put();
          } else if (await moved.holds(ownerRef)) {
            await moved.replace(ownerRef, row);
          } else if (existing == null) {
            await db.into(table).insert(row);
          } else {
            await (db.update(table)..where(
                  (_) => idColumn.equals(id) & ownerColumn.equals(ownerRef),
                ))
                .write(row);
          }
          check();
        }),
      );
    } on FinanceForeignRecord {
      // The gate saw another owner's record: the same public denial.
      throw const FinanceOwnerMutationDenied();
    }
  }

  @override
  Future<void> ensureNewTransaction(
    FinanceTransaction transaction,
    FinanceEntryWriteToken token,
  ) async {
    token.check(transaction.id);
    final owner = FinanceOwner.capture();
    if (!transaction.amount.isFinite || transaction.deletedAt != null) {
      throw const FinanceTransactionConflict();
    }
    var inserted = false;
    try {
      await financeGateWrite<void>(
        kind: FinanceKinds.transaction,
        op: WriteOp.create,
        recordId: transaction.id,
        ownerRef: owner.ref,
        body: () => db.transaction(() async {
          token.check(transaction.id);
          final there = await _money.taken(owner.ref, transaction.id);
          final existing = there?.row;
          token.check(transaction.id);
          owner.check();
          if (there != null) {
            // Compare business payload; updatedAt may be a later sink timestamp.
            // Another owner's or an unclaimed row is a conflict, never a replay.
            if (existing == null ||
                existing.deletedAt != null ||
                existing.date != transaction.date ||
                existing.type != transaction.type ||
                existing.amount != transaction.amount ||
                existing.category != transaction.category ||
                existing.note != transaction.note ||
                // Drift's integer DateTime mapping stores Unix seconds.
                existing.createdAt.millisecondsSinceEpoch ~/ 1000 !=
                    transaction.createdAt.millisecondsSinceEpoch ~/ 1000) {
              throw const FinanceTransactionConflict();
            }
            // Same row already stored: roll back, leave no journal row.
            throw const _AlreadyStored();
          }
          token.check(transaction.id);
          // No REPLACE / conflict-update: an existing edit/tombstone must survive.
          await _money.insert(
            owner.ref,
            transaction.toCompanion(),
            targetAssetId: transaction.targetAssetId,
          );
          token.check(transaction.id);
          inserted = true;
        }),
      );
    } on _AlreadyStored {
      inserted = false;
    }
    token.check(transaction.id);
    if (inserted && domainEventBus != null) {
      domainEventBus!.broadcast(
        LogChangedEvent(
          date: transaction.date,
          module: 'finance',
          entityType: 'transaction',
          change: ChangeType.created,
        ),
      );
    }
  }

  @override
  Future<void> insertAsset(Asset asset) async {
    final owner = FinanceOwner.capture();
    final now = DateTime.now().toUtc();
    final companion = asset.toCompanion();
    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(_uuid.v4()),
      ownerRef: Value(owner.ref),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await _upsertOwned(
      FinanceKinds.asset,
      db.assets,
      prepared.id.value,
      prepared,
      check: owner.check,
      ownerRef: owner.ref,
    );
  }

  /// A missing, foreign or unclaimed ID is the same silent no-op: the result
  /// never reveals whether another owner holds that ID.
  @override
  Future<void> softDeleteTransaction(String id) {
    final FinanceOwner owner;
    try {
      owner = FinanceOwner.capture();
    } catch (error, stack) {
      return Future<void>.error(error, stack);
    }
    return FinanceEntryWriteLock.run(id, (token) async {
      owner.check();
      if (beforeTransactionDelete != null) {
        await beforeTransactionDelete!(id, token);
      }
      // The hook can await Hive IO. Never start SQL under a new account.
      token.check(id);
      owner.check();
      final now = DateTime.now().toUtc();
      try {
        await financeGateWrite<void>(
          kind: FinanceKinds.transaction,
          op: WriteOp.delete,
          recordId: id,
          ownerRef: owner.ref,
          body: () async {
            token.check(id);
            final changed = await _money.change(
              owner.ref,
              id,
              FinanceTransactionsCompanion(
                // The words leave the row with the delete; an undo
                // brings them back from the sealed journal.
                note: const Value(''),
                deletedAt: Value(now),
                updatedAt: Value(now),
              ),
              deletedToo: true,
              dayToo: true,
            );
            // Missing, foreign or unclaimed: no change and no journal row.
            if (!changed) throw const _AlreadyStored();
          },
        );
      } on _AlreadyStored {
        // Silent no-op, as before.
      } on FinanceForeignRecord {
        // The gate saw another owner's row: the same silent no-op.
      }
      token.check(id);
    });
  }

  /// One gate write for the whole run (kind `finance_import`): every new row
  /// is inserted for the captured owner in one transaction with one journal
  /// row, or nothing is. A row of the run that already exists must be this
  /// owner's identical row (a repeated run); anything else is a conflict and
  /// nothing of the run is stored. A repeat that adds nothing leaves no
  /// journal row.
  @override
  Future<void> insertImportBatch(
    String batchId,
    List<FinanceTransaction> transactions,
  ) async {
    if (transactions.isEmpty) return;
    final owner = FinanceOwner.capture();
    for (final t in transactions) {
      if (!t.amount.isFinite || t.deletedAt != null) {
        throw const FinanceTransactionConflict();
      }
    }
    final rows = List<FinanceTransaction>.unmodifiable(transactions);
    try {
      await financeGateWrite<void>(
        kind: FinanceKinds.importBatch,
        op: WriteOp.create,
        recordId: FinanceKinds.importId(owner.ref, batchId),
        ownerRef: owner.ref,
        source: WriteSource.import,
        body: () => db.transaction(() async {
          owner.check();
          var inserted = 0;
          for (final t in rows) {
            final there = await _money.taken(owner.ref, t.id);
            if (there != null) {
              final existing = there.row;
              if (existing == null ||
                  existing.deletedAt != null ||
                  existing.amount != t.amount ||
                  existing.type != t.type ||
                  existing.date != t.date) {
                throw const FinanceTransactionConflict();
              }
              continue;
            }
            await _money.insert(owner.ref, t.toCompanion());
            inserted++;
          }
          owner.check();
          if (inserted == 0) throw const _AlreadyStored();
        }),
      );
    } on _AlreadyStored {
      owner.check();
      return;
    }
    owner.check();
    final bus = domainEventBus;
    if (bus == null) return;
    for (final date in {for (final t in rows) t.date}) {
      bus.broadcast(
        LogChangedEvent(
          date: date,
          module: 'finance',
          entityType: 'transaction',
          change: ChangeType.created,
        ),
      );
    }
  }

  @override
  Future<List<FinanceTransaction>> importedOn(String day) async {
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return const [];
    final rows = await _money.movements(owner.ref, from: day, to: day);
    owner.check();
    return [
      for (final r in rows)
        if (isFinanceImportTxId(r.id)) FinanceTransactionMapper.fromData(r),
    ];
  }

  @override
  Future<Set<String>> importIdsTakenBack(Set<String> ids) async {
    if (ids.isEmpty) return const {};
    final owner = FinanceOwner.capture();
    final stored = {
      for (final id in ids)
        if (await _money.movement(owner.ref, id) != null) id,
    };
    owner.check();
    final out = <String>{};
    final undone = <String, bool>{};
    final runUndone = <String, bool>{};
    for (final id in ids) {
      if (stored.contains(id)) continue;
      final keyed = FinanceImportRuns.parseTxId(id);
      if (keyed != null) {
        final batch = keyed.$1;
        final taken = runUndone[batch] ??= await _runTakenBack(
          owner.ref,
          batch,
          recordId: FinanceImportRuns.runId(owner.ref, batch),
          kind: FinanceImportRuns.kind,
        );
        owner.check();
        if (taken) out.add(id);
        continue;
      }
      if (!id.startsWith(financeImportIdPrefix)) continue;
      final cut = id.lastIndexOf('-');
      if (cut <= financeImportIdPrefix.length) continue;
      final batch = id.substring(financeImportIdPrefix.length, cut);
      final taken = undone[batch] ??= await _runTakenBack(owner.ref, batch);
      owner.check();
      if (taken) out.add(id);
    }
    return out;
  }

  /// True when a journal row of this owner's run [batch] was undone.
  Future<bool> _runTakenBack(
    String ownerRef,
    String batch, {
    String? recordId,
    String kind = FinanceKinds.importBatch,
  }) async {
    final row = await db
        .customSelect(
          'SELECT 1 FROM write_journals j JOIN write_journals u '
          'ON u.undo_of = j.journal_id '
          'WHERE j.record_id = ?1 AND j.owner_ref = ?2 AND j.kind = ?3 '
          'LIMIT 1',
          variables: [
            Variable.withString(
              recordId ?? FinanceKinds.importId(ownerRef, batch),
            ),
            Variable.withString(ownerRef),
            Variable.withString(kind),
          ],
          readsFrom: {db.writeJournals},
        )
        .getSingleOrNull();
    return row != null;
  }
}

/// Nothing to write (row already there, or not this owner's): rolls the
/// gate's transaction back so that no journal row is left.
final class _AlreadyStored implements Exception {
  const _AlreadyStored();
}
