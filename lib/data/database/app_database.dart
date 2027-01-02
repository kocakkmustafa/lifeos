import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';

import 'package:lifeos/data/database/tables/core_tables.dart';
import 'package:lifeos/data/database/tables/health_tables.dart';
import 'package:lifeos/data/database/tables/education_tables.dart';
import 'package:lifeos/data/database/tables/finance_tables.dart';
import 'package:lifeos/data/database/tables/asset_tables.dart';
import 'package:lifeos/data/database/tables/life_tables.dart';
import 'package:lifeos/data/database/tables/cross_module_tables.dart';
import 'package:lifeos/data/database/tables/today_tables.dart';
import 'package:lifeos/data/database/tables/summary_tables.dart';
import 'package:lifeos/data/database/tables/alignment_tables.dart';
import 'package:lifeos/data/database/tables/capture_tables.dart';
import 'package:lifeos/data/database/tables/write_journal_tables.dart';
import 'package:lifeos/data/database/tables/record_store_tables.dart';
import 'package:lifeos/data/database/tables/record_sync_tables.dart';
import 'package:lifeos/domain/registry/record_forms.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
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
    FinanceBudgets,
    FinanceGoals,
    Subscriptions,
    PhysicalAssets,
    AssetMaintenanceRecords,
    AssetReminders,
    LifeProfiles,
    LongTermGoals,
    GoalProgressLogs,
    DailyAlignmentLogs,
    Routines,
    RoutineLogs,
    Programs,
    ProgramDays,
    ProgramEnrollments,
    DailyEntries,
    LegacyWeeklySummaries,
    LegacyMonthlySummaries,
    DailyStatus,
    OnboardingStates,
    TodayCardConfigs,
    WeeklySummaries,
    MonthlySummaries,
    AlignmentDays,
    CaptureCandidates,
    PendingCaptureDrafts,
    WriteJournals,
    WriteJournalSteps,
    Records,
    RecordOutbox,
    LegacyHolds,
    LegacyCopyRuns,
    RecordSync,
    RecordSyncNames,
    RecordSyncPlaces,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Production constructor — uses the centralized [createAppDatabase] factory.
  AppDatabase() : this._(DbInstanceRegistration());

  AppDatabase._(this._registration)
    : super(createAppDatabase(registration: _registration!));

  /// Injected executor for tests/migrations; no canonical registration by
  /// default. Lifecycle tests may explicitly supply an owned registration.
  AppDatabase.forTesting(super.e, [this._registration]);

  final DbInstanceRegistration? _registration;
  Future<void>? _closeFuture;

  @override
  int get schemaVersion => appSchemaVersion;

  @override
  Future<void> close() => _closeFuture ??= _closeOnce();

  Future<void> _closeOnce() async {
    await super.close();
    // Do not announce closure while the native executor is still closing,
    // or if it failed. Cache both success and failure for repeated callers.
    _registration?.dispose();
  }

  /// Test-only fault injection for the v22 owner migration (lifeos-03):
  /// throws after the named step, inside the migration transaction.
  @visibleForTesting
  static String? debugOwnerMigrationFault;

  Future<Map<String, String>> _financeDigests({
    Set<String> excluded = const {},
  }) async => {
    for (final table in financeRollbackTables)
      table: financeRowsDigest(
        (await customSelect(
          'SELECT * FROM "$table"',
        ).get()).map((row) => row.data),
        excludedColumns: excluded,
      ),
  };

  /// v21 → v22: finance owner isolation (A/1), atomically. Every existing
  /// finance row keeps owner_ref '' = unclaimed device archive; no row is
  /// attributed to any account or the guest area. Profiles move to
  /// PK(owner_ref, user_id), snapshots to UNIQUE(owner_ref, date).
  ///
  /// All steps and a content verification run in ONE transaction: if any
  /// step fails or any finance row differs afterwards (ID, field, timestamp,
  /// deletedAt), everything rolls back and the database stays exactly v21.
  /// FK enforcement cannot change inside a transaction, so it is switched
  /// off around it (as alterTable would do itself) and back on after.
  Future<void> _migrateFinanceOwnerV22(Migrator m, int from) async {
    void fault(String step) {
      if (debugOwnerMigrationFault == step) {
        throw StateError('Injected v22 owner migration fault after $step');
      }
    }

    await customStatement('PRAGMA foreign_keys = OFF');
    try {
      await transaction(() async {
        final before = await _financeDigests();
        // Tables created above by an older upgrade already carry it.
        Future<void> addOwner(dynamic table, GeneratedColumn col) async {
          try {
            await m.addColumn(table, col);
          } catch (e) {
            if (!e.toString().contains('duplicate column name')) rethrow;
          }
        }

        await addOwner(assets, assets.ownerRef);
        await addOwner(financeTransactions, financeTransactions.ownerRef);
        await addOwner(financeBudgets, financeBudgets.ownerRef);
        await addOwner(financeGoals, financeGoals.ownerRef);
        await addOwner(subscriptions, subscriptions.ownerRef);
        fault('columns');
        await m.alterTable(
          TableMigration(
            financeProfiles,
            newColumns: [financeProfiles.ownerRef],
          ),
        );
        fault('profiles');
        if (from >= 11) {
          // < 11 was already rebuilt to this definition above.
          await m.alterTable(
            TableMigration(
              portfolioSnapshots,
              newColumns: [portfolioSnapshots.ownerRef],
            ),
          );
        }
        fault('snapshots');
        final after = await _financeDigests(excluded: const {'owner_ref'});
        for (final table in financeRollbackTables) {
          if (before[table] != after[table]) {
            throw FinanceMigrationVerificationFailed(table);
          }
          final claimed = await customSelect(
            "SELECT COUNT(*) AS n FROM \"$table\" WHERE owner_ref <> ''",
          ).getSingle();
          if (claimed.read<int>('n') != 0) {
            throw FinanceMigrationVerificationFailed(table);
          }
        }
        fault('verified');
      });
    } finally {
      await customStatement('PRAGMA foreign_keys = ON');
    }
  }

  /// Row count and content digest of the tables that get an owner.
  /// Owned tables the step to 26 found, frozen: a root of a later schema
  /// does not exist yet when this step runs.
  static const _rootsOf26 = <String>[
    'routines',
    'program_enrollments',
    'courses',
    'long_term_goals',
    'physical_assets',
    'health_daily_logs',
    'daily_entries',
    'daily_alignment_logs',
    'alignment_days',
    'weekly_summaries',
    'monthly_summaries',
  ];

  Future<Map<String, String>> _ownedRowDigests() async => {
    for (final table in _rootsOf26)
      table: financeRowsDigest(
        (await customSelect(
          'SELECT * FROM "$table"',
        ).get()).map((row) => row.data),
        excludedColumns: const {OwnedRows.column},
      ),
  };

  /// All steps and the comparison run in one transaction: a failure leaves
  /// the database at its previous version.
  Future<void> _migrateRecordStoreV27(Migrator m) async {
    await transaction(() async {
      Future<Set<String>> columnsOf(String table) async => {
        for (final c in await customSelect('PRAGMA table_info("$table")').get())
          c.read<String>('name'),
      };
      final journal = await columnsOf('write_journals');
      if (!journal.contains('owner_ref')) {
        await m.addColumn(writeJournals, writeJournals.ownerRef);
      }
      if (!journal.contains('undo_of')) {
        await m.addColumn(writeJournals, writeJournals.undoOf);
      }
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_write_journals_owner_record '
        'ON write_journals (owner_ref, record_id)',
      );
      for (final table in <TableInfo<Table, dynamic>>[
        records,
        recordOutbox,
        legacyHolds,
      ]) {
        if ((await columnsOf(table.actualTableName)).isEmpty) {
          await m.createTable(table);
        }
      }
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_records_owner_kind '
        'ON records (owner_ref, kind)',
      );
    });
  }

  /// v29 → v30 (L2-229): `records` is keyed by owner and id and names its
  /// form; the outbox is keyed by its owner too. `ALTER TABLE` cannot change
  /// a key, so both are rebuilt with every row; one transaction, repeated
  /// safely (a table that has its new shape is left alone).
  Future<void> _migrateRecordStoreV30(Migrator m) async {
    // Cannot change inside a transaction (as in the step to 26).
    await customStatement('PRAGMA foreign_keys = OFF');
    try {
      await transaction(() => _rebuildRecordStoreV30(m));
    } finally {
      await customStatement('PRAGMA foreign_keys = ON');
    }
  }

  Future<void> _addRecordSyncV31(Migrator m) => transaction(() async {
    final had = {
      for (final r in await customSelect(
        "SELECT name FROM sqlite_master WHERE type IN ('table', 'index')",
      ).get())
        r.read<String>('name'),
    };
    for (final table in <TableInfo>[
      recordSync,
      recordSyncNames,
      recordSyncPlaces,
    ]) {
      if (!had.contains(table.actualTableName)) await m.createTable(table);
    }
    for (final index in [
      idxRecordSyncUnseen,
      idxRecordSyncUnsent,
      idxRecordSyncMeet,
      idxRecordSyncSource,
      idxRecordSyncKey,
      idxRecordSyncMerged,
      idxRecordSyncNamesId,
    ]) {
      if (!had.contains(index.entityName)) await m.createIndex(index);
    }
    for (final trigger in recordSyncTriggers) {
      await customStatement(trigger);
    }
  });

  Future<void> _rebuildRecordStoreV30(Migrator m) async {
    Future<Map<String, bool>> columnsOf(String table) async => {
      for (final c in await customSelect('PRAGMA table_info("$table")').get())
        c.read<String>('name'): c.read<int>('pk') > 0,
    };
    Future<int> count(String table) async => (await customSelect(
      'SELECT COUNT(*) AS n FROM "$table"',
    ).getSingle()).read<int>('n');
    final had = await columnsOf('records');
    if (!had.containsKey('form') || had['owner_ref'] != true) {
      final before = await count('records');
      await m.alterTable(
        TableMigration(
          records,
          newColumns: [
            for (final c in records.$columns)
              if (!had.containsKey(c.name)) c,
          ],
        ),
      );
      if (await count('records') != before) {
        throw StateError('records differ after the step to schema 30');
      }
    }
    final outboxSql = await customSelect(
      "SELECT sql FROM sqlite_master WHERE name = 'record_outbox'",
    ).getSingle();
    if (!outboxSql
        .read<String>('sql')
        .replaceAll(RegExp(r'["\s]'), '')
        .contains('UNIQUE(owner_ref,record_id,revision)')) {
      final before = await count('record_outbox');
      await m.alterTable(
        TableMigration(
          recordOutbox,
          columnTransformer: {
            recordOutbox.id: const CustomExpression<String>(
              "owner_ref || '|' || record_id || '#' || revision",
            ),
          },
        ),
      );
      if (await count('record_outbox') != before) {
        throw StateError('record_outbox differs after the step to 30');
      }
    }
    // The form of what is there: a task by its kind, a copy of an old row
    // by the table its source names.
    for (final f in kRecordForms) {
      final prefix = f.table == null ? 'new/' : 'drift/${f.table}/';
      await customStatement(
        "UPDATE records SET form = ? WHERE form IS NULL AND kind = ? "
        'AND substr(source_ref, 1, ?) = ?',
        [f.form, f.kind, prefix.length, prefix],
      );
    }
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_records_owner_kind '
      'ON records (owner_ref, kind)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_records_owner_form '
      'ON records (owner_ref, form)',
    );
  }

  Future<void> _migrateRowOwnerV26(Migrator m) async {
    await customStatement('PRAGMA foreign_keys = OFF');
    try {
      await transaction(() async {
        final before = await _ownedRowDigests();
        for (final name in _rootsOf26) {
          final table = allTables.firstWhere((t) => t.actualTableName == name);
          final columns = await customSelect(
            'PRAGMA table_info("$name")',
          ).get();
          // A table created by an older step above carries it already.
          final has = columns.any(
            (c) => c.read<String>('name') == OwnedRows.column,
          );
          if (has) continue;
          // `ALTER TABLE` cannot change a unique column: rebuild.
          await m.alterTable(
            TableMigration(
              table,
              newColumns: [table.columnsByName[OwnedRows.column]!],
              columnTransformer: {
                table.columnsByName[OwnedRows.column]!: const Constant(''),
              },
            ),
          );
        }
        final after = await _ownedRowDigests();
        for (final table in _rootsOf26) {
          if (before[table] != after[table]) {
            throw FinanceMigrationVerificationFailed(table);
          }
        }
      });
    } finally {
      await customStatement('PRAGMA foreign_keys = ON');
    }
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // Manual indexes for performance
      await customStatement(
        'CREATE INDEX IF NOT EXISTS routine_logs_routine_date_idx ON routine_logs (routine_id, date)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS today_card_configs_pos_idx ON today_card_configs (position)',
      );
      for (final trigger in recordSyncTriggers) {
        await customStatement(trigger);
      }
    },
    onUpgrade: (m, from, to) async {
      // v1 → v2: Finance schema expansion
      if (from < 2) {
        await m.addColumn(financeProfiles, financeProfiles.incomeType);
        await m.addColumn(financeProfiles, financeProfiles.payFrequency);
        await m.addColumn(financeProfiles, financeProfiles.currency);
        await m.addColumn(financeProfiles, financeProfiles.investmentHorizon);
        await m.addColumn(
          financeProfiles,
          financeProfiles.targetSavingsRatePercent,
        );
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
      // v5 → v6: Onboarding state table
      if (from < 6) {
        await m.createTable(onboardingStates);
      }
      // v6 → v7: Today card config table
      if (from < 7) {
        await m.createTable(todayCardConfigs);
      }
      // v7 → v8: Summary Finalization
      if (from < 8) {
        await m.createTable(weeklySummaries);
        await m.createTable(monthlySummaries);
      }
      // v8 → v9: AlignmentDays table
      if (from < 9) {
        await m.createTable(alignmentDays);
      }
      // v9 → v10: Performance indexes
      if (from < 10) {
        await customStatement(
          'CREATE INDEX IF NOT EXISTS routine_logs_routine_date_idx ON routine_logs (routine_id, date)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS today_card_configs_pos_idx ON today_card_configs (position)',
        );
      }

      // v10 → v11: Sync readiness (UUIDs + Timestamps + Soft Delete)
      if (from < 11) {
        // A. Add new columns to existing tables
        // Safe column injection checking system pragmas
        Future<void> safeAddColumn(dynamic table, GeneratedColumn col) async {
          try {
            // Ignore missing TableInfo types since drift wraps this safely natively
            await m.addColumn(table, col);
          } catch (e) {
            if (!e.toString().contains('duplicate column name')) {
              rethrow;
            }
          }
        }

        await safeAddColumn(userProfiles, userProfiles.updatedAt);
        await safeAddColumn(userProfiles, userProfiles.deletedAt);

        await safeAddColumn(healthProfiles, healthProfiles.createdAt);
        await safeAddColumn(healthProfiles, healthProfiles.updatedAt);
        await safeAddColumn(healthProfiles, healthProfiles.deletedAt);

        await safeAddColumn(workoutPrograms, workoutPrograms.createdAt);
        await safeAddColumn(workoutPrograms, workoutPrograms.updatedAt);
        await safeAddColumn(workoutPrograms, workoutPrograms.deletedAt);

        await safeAddColumn(workoutExercises, workoutExercises.createdAt);
        await safeAddColumn(workoutExercises, workoutExercises.updatedAt);
        await safeAddColumn(workoutExercises, workoutExercises.deletedAt);

        await safeAddColumn(dietTargets, dietTargets.createdAt);
        await safeAddColumn(dietTargets, dietTargets.updatedAt);
        await safeAddColumn(dietTargets, dietTargets.deletedAt);

        await safeAddColumn(hydrationTargets, hydrationTargets.createdAt);
        await safeAddColumn(hydrationTargets, hydrationTargets.updatedAt);
        await safeAddColumn(hydrationTargets, hydrationTargets.deletedAt);

        await safeAddColumn(sleepTargets, sleepTargets.createdAt);
        await safeAddColumn(sleepTargets, sleepTargets.updatedAt);
        await safeAddColumn(sleepTargets, sleepTargets.deletedAt);

        await safeAddColumn(supplementLists, supplementLists.createdAt);
        await safeAddColumn(supplementLists, supplementLists.updatedAt);
        await safeAddColumn(supplementLists, supplementLists.deletedAt);

        await safeAddColumn(educationProfiles, educationProfiles.createdAt);
        await safeAddColumn(educationProfiles, educationProfiles.updatedAt);
        await safeAddColumn(educationProfiles, educationProfiles.deletedAt);

        await safeAddColumn(courses, courses.createdAt);
        await safeAddColumn(courses, courses.updatedAt);
        await safeAddColumn(courses, courses.deletedAt);

        await safeAddColumn(studyPrograms, studyPrograms.createdAt);
        await safeAddColumn(studyPrograms, studyPrograms.updatedAt);
        await safeAddColumn(studyPrograms, studyPrograms.deletedAt);

        await safeAddColumn(studyDailyLogs, studyDailyLogs.createdAt);
        await safeAddColumn(studyDailyLogs, studyDailyLogs.updatedAt);
        await safeAddColumn(studyDailyLogs, studyDailyLogs.deletedAt);

        await safeAddColumn(financeProfiles, financeProfiles.createdAt);
        await safeAddColumn(financeProfiles, financeProfiles.updatedAt);
        await safeAddColumn(financeProfiles, financeProfiles.deletedAt);

        await safeAddColumn(assets, assets.createdAt);
        await safeAddColumn(assets, assets.updatedAt);
        await safeAddColumn(assets, assets.deletedAt);

        await safeAddColumn(financeTransactions, financeTransactions.createdAt);
        await safeAddColumn(financeTransactions, financeTransactions.updatedAt);
        await safeAddColumn(financeTransactions, financeTransactions.deletedAt);

        await safeAddColumn(lifeProfiles, lifeProfiles.createdAt);
        await safeAddColumn(lifeProfiles, lifeProfiles.updatedAt);
        await safeAddColumn(lifeProfiles, lifeProfiles.deletedAt);

        await safeAddColumn(longTermGoals, longTermGoals.createdAt);
        await safeAddColumn(longTermGoals, longTermGoals.updatedAt);
        await safeAddColumn(longTermGoals, longTermGoals.deletedAt);

        await safeAddColumn(goalProgressLogs, goalProgressLogs.createdAt);
        await safeAddColumn(goalProgressLogs, goalProgressLogs.updatedAt);
        await safeAddColumn(goalProgressLogs, goalProgressLogs.deletedAt);

        await safeAddColumn(routines, routines.createdAt);
        await safeAddColumn(routines, routines.updatedAt);
        await safeAddColumn(routines, routines.deletedAt);

        await safeAddColumn(routineLogs, routineLogs.createdAt);
        await safeAddColumn(routineLogs, routineLogs.updatedAt);
        await safeAddColumn(routineLogs, routineLogs.deletedAt);

        await safeAddColumn(todayCardConfigs, todayCardConfigs.deletedAt);
        await safeAddColumn(weeklySummaries, weeklySummaries.deletedAt);
        await safeAddColumn(monthlySummaries, monthlySummaries.deletedAt);
        await safeAddColumn(alignmentDays, alignmentDays.deletedAt);

        // B. Recreate tables that changed Primary Keys
        // We use recreateTable and provide a way to map values if needed.
        // For id backfill, we'll use customStatement to populate with hex(randomblob(16))
        // but Drift doesn't have a built-in 'backfill' arg in recreateTable.
        // Simplified: Add column first, backfill via SQL, then recreate.

        // Unrolled for Drift TableInfo macro typing
        Future<void> upgradeTableWithId(dynamic table) async {
          await m.addColumn(table, table.id);
          await customStatement(
            "UPDATE ${table.actualTableName} SET id = lower(hex(randomblob(4)) || '-' || hex(randomblob(2)) || '-4' || substr(hex(randomblob(2)), 2) || '-' || substr('89ab', 1 + (abs(random()) % 4), 1) || substr(hex(randomblob(2)), 2) || '-' || hex(randomblob(6))) WHERE id IS NULL",
          );
          // The rebuild targets the CURRENT definition; columns added by
          // later versions (v22 owner_ref) do not exist yet in the source.
          await m.alterTable(
            TableMigration(
              table,
              newColumns: [
                if (identical(table, portfolioSnapshots))
                  portfolioSnapshots.ownerRef,
              ],
              // v26 owner_ref does not exist in the source either.
              columnTransformer: {
                if (OwnedRows.roots.containsKey(table.actualTableName))
                  table.ownerRef: const Constant(''),
              },
            ),
          );
        }

        await upgradeTableWithId(healthDailyLogs);
        await upgradeTableWithId(portfolioSnapshots);
        await upgradeTableWithId(dailyAlignmentLogs);
        await upgradeTableWithId(dailyEntries);
        await upgradeTableWithId(dailyStatus);
      }

      // v11 → v12: Routine metadata JSON column
      // Carries forward `RoutineType` (sealed), reminder rules, and
      // tracker_link ids without re-migrating for each addition.
      if (from < 12) {
        try {
          await m.addColumn(routines, routines.metadataJson);
        } catch (e) {
          if (!e.toString().contains('duplicate column name')) {
            rethrow;
          }
        }
      }

      // v12 → v13: RoutineLogs per-day value + note
      // Enables Quantity / Duration / TargetByDate routines to record
      // a numeric value per day, plus an optional free-text note.
      if (from < 13) {
        Future<void> safeAddCol(dynamic table, GeneratedColumn col) async {
          try {
            await m.addColumn(table, col);
          } catch (e) {
            if (!e.toString().contains('duplicate column name')) {
              rethrow;
            }
          }
        }

        await safeAddCol(routineLogs, routineLogs.value);
        await safeAddCol(routineLogs, routineLogs.note);
      }

      // v13 → v14: Faz 2 Programs — multi-day staged routine bundles.
      // Three new tables: Programs (definition), ProgramDays (per-day
      // step), ProgramEnrollments (user's active programs + completion
      // bitmap). Pure additive; existing data untouched.
      if (from < 14) {
        await m.createTable(programs);
        await m.createTable(programDays);
        await m.createTable(programEnrollments);
      }

      // v14 → v15: Finance budgets + savings goals. Pure additive — backs
      // the budget/goals screens with real per-category limits and
      // user-defined goals. Existing data untouched.
      if (from < 15) {
        await m.createTable(financeBudgets);
        await m.createTable(financeGoals);
      }

      // v15 → v16: Subscriptions (recurring fixed expenses). Additive.
      if (from < 16) {
        await m.createTable(subscriptions);
      }
      // v16 → v17: RoutineLogs.skipped — bilinçli atlama (v2 L2.2).
      if (from < 17) {
        await m.addColumn(routineLogs, routineLogs.skipped);
      }
      // v17 → v18: Subscriptions genelleştirme (v2 L4.1) — kind + txType.
      // Pure additive; mevcut satırlar default'larla abonelik/gider kalır.
      if (from < 18) {
        await m.addColumn(subscriptions, subscriptions.kind);
        await m.addColumn(subscriptions, subscriptions.txType);
      }
      // v18 → v19: Varlıklar modülü (v2 L5) — üç yeni tablo, pure additive.
      if (from < 19) {
        await m.createTable(physicalAssets);
        await m.createTable(assetMaintenanceRecords);
        await m.createTable(assetReminders);
      }
      // v19 → v20: Eğitim — kurs/sertifika genişlemesi (v2 L8.2).
      // Pure additive; mevcut satırlar default'larla (progressPct=0.0)
      // kalır.
      if (from < 20) {
        await m.addColumn(courses, courses.platform);
        await m.addColumn(courses, courses.progressPct);
        await m.addColumn(courses, courses.certificateUrl);
      }
      // v20 → v21: Hedeflere kilometre taşı alanı (DEFTER L-024).
      // Pure additive; mevcut satırlar null ile devam eder.
      if (from < 21) {
        await m.addColumn(longTermGoals, longTermGoals.milestonesJson);
      }
      // v21 → v22: finance owner isolation (A/1). Every existing finance
      // row keeps owner_ref '' = unclaimed device archive; no row is
      // attributed to any account or the guest area. Profiles move to
      // PK(owner_ref, user_id) and snapshots to UNIQUE(owner_ref, date),
      // which needs a rebuild that copies every column unchanged.
      if (from < 22) {
        await _migrateFinanceOwnerV22(m, from);
      }
      // v22 → v23: onaylı aday kayıtlar (LIFE-P0-03, ADR-0001; capture_tables.dart). Pure
      // additive: yeni tablo, mevcut hiçbir satıra dokunulmaz. Geri alma =
      // tabloyu bırakıp sürümü 22'ye çekmek.
      if (from < 23) {
        await m.createTable(captureCandidates);
      }
      // v23 → v24: kalıcı bekleyen taslaklar (LIFE-UX-05d, ADR-D02;
      // capture_tables.dart). Pure additive: yeni tablo, mevcut hiçbir satıra
      // dokunulmaz. Geri alma = tabloyu bırakıp sürümü 23'e çekmek.
      if (from < 24) {
        await m.createTable(pendingCaptureDrafts);
      }
      // v24 → v25: kalıcı yazım günlüğü (LIFE-099b; write_journal_tables.dart).
      // Pure additive: yeni tablolar + durum indeksi, mevcut hiçbir satıra
      // dokunulmaz. Geri alma = tabloları bırakıp sürümü 24'e çekmek.
      if (from < 25) {
        await m.createTable(writeJournals);
        await m.createTable(writeJournalSteps);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_write_journals_status '
          'ON write_journals (status)',
        );
      }
      // v25 → v26: rows of a person carry their owner (L2-018). Every
      // existing row keeps '' (see OwnedRows); the day of a record is unique
      // per owner. Nothing but the new column changes.
      if (from < 26) {
        await _migrateRowOwnerV26(m);
      }
      // v26 → v27: the new record store, its outbox, the protected area and
      // the journal's owner (L2-038). Only adds; repeats safely after a cut
      // because every step looks first. The old reader of 26 opens the file.
      if (from < 27) {
        await _migrateRecordStoreV27(m);
      }
      // v27 → v28: progress of the copy of the old store (L2-045). Only
      // adds one empty table; repeats safely after a cut.
      if (from < 28) {
        if ((await customSelect(
          "SELECT 1 FROM sqlite_master WHERE type = 'table' "
          "AND name = 'legacy_copy_runs'",
        ).get()).isEmpty) {
          await m.createTable(legacyCopyRuns);
        }
      }
      // v28 → v29: a study session may keep words (L2-094). Only adds one
      // empty column; repeats safely after a cut.
      if (from < 29) {
        final columns = await customSelect(
          'PRAGMA table_info("study_daily_logs")',
        ).get();
        if (columns.every((c) => c.read<String>('name') != 'note')) {
          await m.addColumn(studyDailyLogs, studyDailyLogs.note);
        }
      }
      // v29 → v30: records of an owner by owner and id, with their form
      // (L2-229).
      if (from < 30) await _migrateRecordStoreV30(m);
      // v30 → v31: what this phone knows of the sync of a record (L2-132).
      // Only adds empty tables and triggers; repeats safely after a cut.
      if (from < 31) await _addRecordSyncV31(m);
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
