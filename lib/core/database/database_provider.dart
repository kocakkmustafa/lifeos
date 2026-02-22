import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import '../../data/db/app_database.dart' as data_db;
import '../../data/database/app_database.dart' as v2_db;
import 'daos/core_dao.dart';
import 'daos/finance_dao.dart';
import 'daos/summary_dao.dart';

/// Provides the singleton instance of the AppDatabase.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Provides the singleton instance of the Global AppDatabase.
final dataAppDatabaseProvider = Provider<data_db.AppDatabase>((ref) {
  final db = data_db.AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Provides the singleton instance of the V2 AppDatabase (Supabase-ready).
final appDatabaseV2Provider = Provider<v2_db.AppDatabase>((ref) {
  final db = v2_db.AppDatabase();
  ref.onDispose(db.close);
  return db;
});



/// Core Data Access Object
final coreDaoProvider = Provider<CoreDao>((ref) {
  return CoreDao(ref.watch(appDatabaseProvider));
});

/// Finance Data Access Object
final financeDaoProvider = Provider<FinanceDao>((ref) {
  return FinanceDao(ref.watch(appDatabaseProvider));
});

/// Summary Data Access Object
final summaryDaoProvider = Provider<SummaryDao>((ref) {
  return SummaryDao(ref.watch(appDatabaseProvider));
});
