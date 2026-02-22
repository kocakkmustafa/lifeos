import '../../../domain/repositories/write/finance_write_repository.dart';
import '../../database/app_database.dart';
import 'package:drift/drift.dart';

class FinanceWriteRepositoryImpl implements FinanceWriteRepository {
  final AppDatabase db;
  FinanceWriteRepositoryImpl(this.db);

  @override
  Future<void> insertFinanceProfile(FinanceProfilesCompanion profile) async {
    await db.into(db.financeProfiles).insert(profile, mode: InsertMode.replace);
  }

  @override
  Future<void> insertTransaction(FinanceTransactionsCompanion transaction) async {
    await db.into(db.financeTransactions).insert(transaction, mode: InsertMode.replace);
  }

  @override
  Future<void> insertAsset(AssetsCompanion asset) async {
    await db.into(db.assets).insert(asset, mode: InsertMode.replace);
  }
}
