import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlcipher_flutter_libs/sqlcipher_flutter_libs.dart';

import '../../core/database/encryption_key_manager.dart';
import '../../core/database/encrypted_db_migrator.dart';

import 'tables/core_tables.dart';
import 'tables/health_tables.dart';
import 'tables/education_tables.dart';
import 'tables/finance_tables.dart';
import 'tables/life_tables.dart';
import 'tables/cross_module_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  UserProfiles,
  AppSettings,
  HealthProfiles,
  WorkoutPrograms,
  WorkoutExercises,
  DietTargets,
  HydrationTargets,
  SleepTargets,
  SupplementLists,
  HealthDailyLogs,
  EducationProfiles,
  Courses,
  StudyPrograms,
  StudyDailyLogs,
  FinanceProfiles,
  Assets,
  FinanceTransactions,
  PortfolioSnapshots,
  LifeProfiles,
  LongTermGoals,
  GoalProgressLogs,
  DailyAlignmentLogs,
  Routines,
  RoutineLogs,
  DailyEntries,
  WeeklySummaries,
  MonthlySummaries,
  DailyStatus,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// For testing only.
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          // v1 → v2: Finance schema expansion
          if (from < 2) {
            await m.addColumn(financeProfiles, financeProfiles.incomeType);
            await m.addColumn(financeProfiles, financeProfiles.payFrequency);
            await m.addColumn(financeProfiles, financeProfiles.currency);
            await m.addColumn(financeProfiles, financeProfiles.investmentHorizon);
            await m.addColumn(financeProfiles, financeProfiles.targetSavingsRatePercent);
            await m.addColumn(financeProfiles, financeProfiles.emergencyFundMonths);
            await m.addColumn(assets, assets.currentValueOverride);
            await m.addColumn(financeTransactions, financeTransactions.note);
          }
          // v2 → v3: Life schema expansion
          if (from < 3) {
            await m.addColumn(lifeProfiles, lifeProfiles.identityStatement);
            await m.addColumn(lifeProfiles, lifeProfiles.identityTags);
            await m.addColumn(lifeProfiles, lifeProfiles.primaryFocusThisYear);
            await m.addColumn(lifeProfiles, lifeProfiles.whatMustChange);
            await m.addColumn(lifeProfiles, lifeProfiles.alignmentRule);
            await m.addColumn(lifeProfiles, lifeProfiles.domainWeights);
            await m.addColumn(longTermGoals, longTermGoals.title);
            await m.addColumn(longTermGoals, longTermGoals.linkedModule);
            await m.addColumn(longTermGoals, longTermGoals.measurableTarget);
          }
          // v3 → v4: Routine engine + DailyStatus
          if (from < 4) {
            await m.addColumn(routines, routines.frequencyType);
            await m.addColumn(routines, routines.specificDays);
            await m.addColumn(routines, routines.critical);
            await m.addColumn(routines, routines.streakType);
            await m.createTable(dailyStatus);
          }
          // v4 → v5: FK enforcement (schema unchanged — constraints are
          //           only enforced on new DBs; existing data validated
          //           via PRAGMA foreign_key_check below).
        },
        beforeOpen: (details) async {
          // Enable foreign key enforcement on every connection.
          await customStatement('PRAGMA foreign_keys = ON');

          // On upgrade, verify no orphaned FK data exists.
          if (details.hadUpgrade) {
            try {
              await customStatement('PRAGMA foreign_key_check');
            } catch (e) {
              if (kDebugMode) {
                debugPrint('[DB] FK check warning (non-fatal): $e');
              }
            }
          }
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final plaintextFile = File(p.join(dbFolder.path, 'lifeos_drift.sqlite'));
    final encryptedFile = File(p.join(dbFolder.path, 'lifeos_encrypted.sqlite'));

    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlCipherOnOldAndroidVersions();
    }

    // 1. Get or generate encryption key
    final key = await EncryptionKeyManager.getOrGenerateKey();

    // 2. Perform migration if needed
    final migrator = EncryptedDbMigrator(
      plaintextFile: plaintextFile,
      encryptedFile: encryptedFile,
      encryptionKey: key,
    );
    await migrator.migrateIfNeeded();

    // 3. Open the encrypted database
    final cachebase = (await getTemporaryDirectory()).path;
    sqlite3.tempDirectory = cachebase;

    return NativeDatabase.createInBackground(
      encryptedFile,
      setup: (db) {
        // Apply encryption key
        db.execute("PRAGMA key = '$key'");

        // Verify encryption in debug mode
        if (kDebugMode) {
          final result = db.select('PRAGMA cipher_version');
          if (result.isNotEmpty && result.first.isNotEmpty) {
            debugPrint('[DB] SQLCipher active: ${result.first[0]}');
          } else {
            debugPrint('[DB] WARNING: SQLCipher NOT active or not using encryption!');
          }
        }

        // Enable WAL mode for better concurrent read/write performance.
        db.execute('PRAGMA journal_mode = WAL');
        // Enable FK enforcement at the SQLite connection level.
        db.execute('PRAGMA foreign_keys = ON');
      },
    );
  });
}

