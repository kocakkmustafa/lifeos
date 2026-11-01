import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/data/database/app_database.dart';

// ────────────────────────────────────────────────────────────────────────────
// CANONICAL DB PROVIDER — the ONLY AppDatabase instance for production use.
// ────────────────────────────────────────────────────────────────────────────

/// Provides the singleton instance of the canonical encrypted AppDatabase.
/// This is the SINGLE SOURCE OF TRUTH for all DB access.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
