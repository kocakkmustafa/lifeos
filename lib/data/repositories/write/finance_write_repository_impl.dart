import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/data/mappers/finance/finance_mappers.dart';
import 'package:lifeos/domain/models/finance/finance_profile.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/models/finance/asset.dart';

class FinanceWriteRepositoryImpl implements FinanceWriteRepository {
  final AppDatabase db;
  final _uuid = const Uuid();

  FinanceWriteRepositoryImpl(this.db);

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
