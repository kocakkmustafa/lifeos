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
    final now = DateTime.now().toUtc();
    final companion = profile.toCompanion();
    final prepared = companion.copyWith(
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db
        .into(db.financeProfiles)
        .insert(prepared, mode: InsertMode.replace);
  }

  @override
  Future<void> insertTransaction(FinanceTransaction transaction) =>
      FinanceEntryWriteLock.run(transaction.id, (token) async {
        token.check(transaction.id);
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
          createdAt: companion.createdAt.present
              ? companion.createdAt
              : Value(now),
          updatedAt: Value(now),
        );
        await db
            .into(db.financeTransactions)
            .insert(prepared, mode: InsertMode.replace);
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

  @override
  Future<void> ensureNewTransaction(
    FinanceTransaction transaction,
    FinanceEntryWriteToken token,
  ) async {
    token.check(transaction.id);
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
      if (existing != null) {
        // Compare business payload; updatedAt may be a later sink timestamp.
        if (existing.deletedAt != null ||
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
      await db.into(db.financeTransactions).insert(transaction.toCompanion());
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
    final now = DateTime.now().toUtc();
    final companion = asset.toCompanion();
    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(_uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db.into(db.assets).insert(prepared, mode: InsertMode.replace);
  }

  @override
  Future<void> softDeleteTransaction(String id) =>
      FinanceEntryWriteLock.run(id, (token) async {
        if (beforeTransactionDelete != null) {
          await beforeTransactionDelete!(id, token);
        }
        // The hook can await Hive IO. Never start SQL under a new account.
        token.check(id);
        final now = DateTime.now().toUtc();
        await (db.update(
          db.financeTransactions,
        )..where((t) => t.id.equals(id))).write(
          FinanceTransactionsCompanion(
            deletedAt: Value(now),
            updatedAt: Value(now),
          ),
        );
        token.check(id);
      });
}
