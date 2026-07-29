import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/today/entities/domain_event_bus.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/data/mappers/finance/finance_mappers.dart';
import 'package:lifeos/domain/models/finance/finance_profile.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/models/finance/asset.dart';

class FinanceWriteRepositoryImpl implements FinanceWriteRepository {
  final AppDatabase db;

  /// v2 E4 (denetim 2026-07-29): L-056'nın kalan yarısı — bu repo olay veri
  /// yoluna hiç bağlı değildi; finans yazımları özet motorunun arka plan
  /// tazeliğine hiç girmiyordu (mimari tutarlılık: health/education ile aynı).
  final DomainEventBus? domainEventBus;
  final _uuid = const Uuid();

  FinanceWriteRepositoryImpl(this.db, {this.domainEventBus});

  @override
  Future<void> insertFinanceProfile(FinanceProfile profile) async {
    final now = DateTime.now().toUtc();
    final companion = profile.toCompanion();
    final prepared = companion.copyWith(
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db.into(db.financeProfiles).insert(prepared, mode: InsertMode.replace);
  }

  @override
  Future<void> insertTransaction(
      FinanceTransaction transaction) async {
    final now = DateTime.now().toUtc();
    final companion = transaction.toCompanion();
    final prepared = companion.copyWith(
      id: companion.id.present ? companion.id : Value(_uuid.v4()),
      createdAt: companion.createdAt.present ? companion.createdAt : Value(now),
      updatedAt: Value(now),
    );
    await db
        .into(db.financeTransactions)
        .insert(prepared, mode: InsertMode.replace);

    if (prepared.date.present && domainEventBus != null) {
      domainEventBus!.broadcast(LogChangedEvent(
        date: prepared.date.value,
        module: 'finance',
        entityType: 'transaction',
        change: ChangeType.created,
      ));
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
  Future<void> softDeleteTransaction(String id) async {
    final now = DateTime.now().toUtc();
    await (db.update(db.financeTransactions)..where((t) => t.id.equals(id)))
        .write(FinanceTransactionsCompanion(
      deletedAt: Value(now),
      updatedAt: Value(now),
    ));
  }
}
