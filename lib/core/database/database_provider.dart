import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/db/app_database.dart' as legacy_db;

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

// ────────────────────────────────────────────────────────────────────────────
// LEGACY COMPATIBILITY — scheduled for removal after full table consolidation
// ────────────────────────────────────────────────────────────────────────────

/// Provides the legacy global database (data/db) for backward compatibility.
/// This opens 'lifeos_finance.db' — a SEPARATE file from the canonical DB.
/// NOTE: Scheduled for consolidation into the canonical schema in a future release.
final legacyGlobalDatabaseProvider = Provider<legacy_db.AppDatabase>((ref) {
  final db = legacy_db.AppDatabase();
  ref.onDispose(db.close);
  return db;
});
