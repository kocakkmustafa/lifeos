import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/database/app_database.dart';

/// Global database provider.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});
