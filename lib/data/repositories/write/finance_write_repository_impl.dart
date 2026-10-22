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

/// Finance writes are bound to the finance owner captured at call time (A/1).
/// Creates stamp that owner; an existing ID may only be edited or deleted by
/// its own owner. A known ID of another owner or of the unclaimed legacy
/// archive is never overwritten (no cross-owner REPLACE).
class FinanceWriteRepositoryImpl
    implements FinanceWriteRepository, FinanceConditionalTransactionWriter {
  final AppDatabase db;

  /// v2 E4 (denetim 2026-07-29): L-056'nın kalan yarısı — bu repo olay veri
  /// yoluna hiç bağlı değildi; finans yazımları özet motorunun arka plan
  /// tazeliğine hiç girmiyordu (mimari tutarlılık: health/education ile aynı).
  final DomainEventBus? domainEventBus;
  final _uuid = const Uuid();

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
    // PK(owner_ref, user_id): REPLACE can only hit this owner's own profile.
    await db
        .into(db.financeProfiles)
        .insert(prepared, mode: InsertMode.replace);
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
        db.financeTransactions,
        prepared.id.value,
        prepared,
        check: () {
          token.check(transaction.id);
          owner.check();
        },
        ownerRef: owner.ref,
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
  Future<void> _upsertOwned<T extends Table, D>(
    TableInfo<T, D> table,
    String id,
    Insertable<D> row, {
    required void Function() check,
    required String ownerRef,
  }) => db.transaction(() async {
    check();
    final idColumn = table.columnsByName['id']! as GeneratedColumn<String>;
    final ownerColumn =
        table.columnsByName['owner_ref']! as GeneratedColumn<String>;
    final existing =
        await (db.selectOnly(table)
              ..addColumns([ownerColumn])
              ..where(idColumn.equals(id)))
            .getSingleOrNull();
    check();
    if (existing == null) {
      await db.into(table).insert(row);
    } else if (existing.read(ownerColumn) == ownerRef) {
      await (db.update(table)
            ..where((_) => idColumn.equals(id) & ownerColumn.equals(ownerRef)))
          .write(row);
    } else {
      throw const FinanceOwnerMutationDenied();
    }
    check();
  });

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
    await db.transaction(() async {
      token.check(transaction.id);
      final query = db.select(db.financeTransactions)
        ..where((row) => row.id.equals(transaction.id));
      final existing = await query.getSingleOrNull();
      token.check(transaction.id);
      owner.check();
      if (existing != null) {
        // Compare business payload; updatedAt may be a later sink timestamp.
        // Another owner's or an unclaimed row is a conflict, never a replay.
        if (existing.ownerRef != owner.ref ||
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
        return;
      }
      token.check(transaction.id);
      // No REPLACE / conflict-update: an existing edit/tombstone must survive.
      await db
          .into(db.financeTransactions)
          .insert(
            transaction.toCompanion().copyWith(ownerRef: Value(owner.ref)),
          );
      token.check(transaction.id);
      inserted = true;
    });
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
      await (db.update(
        db.financeTransactions,
      )..where((t) => t.id.equals(id) & t.ownerRef.equals(owner.ref))).write(
        FinanceTransactionsCompanion(
          deletedAt: Value(now),
          updatedAt: Value(now),
        ),
      );
      token.check(id);
    });
  }
}
