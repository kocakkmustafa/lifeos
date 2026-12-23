import 'dart:convert';
import 'package:drift/drift.dart';

import 'package:lifeos/core/database/owned_rows.dart';
import 'package:lifeos/data/database/app_database.dart' as db;
import 'package:lifeos/domain/summary/entities/weekly_summary.dart' as domain;
import 'package:lifeos/domain/summary/entities/monthly_summary.dart' as domain;

/// Repository for reading and writing computed summaries to the local database.
class SummaryRepository {
  final db.AppDatabase _db;

  SummaryRepository(this._db);

  // ── Weekly Summaries ───────────────────────────────────────────────────

  Future<void> upsertWeeklySummary(domain.WeeklySummary summary) async {
    await _db.into(_db.weeklySummaries).insertOnConflictUpdate(
          db.WeeklySummariesCompanion.insert(
            id: summary.id,
            weekStartDate: summary.weekStartDate,
            weekEndDate: summary.weekEndDate,
            aggregatedMetricsJson: summary.metricsJson,
            sourceVersionHash: Value(summary.sourceVersionHash),
            createdAt: summary.createdAt,
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<domain.WeeklySummary?> getWeeklySummary(String weekStartDate) async {
    final query = _db.selectOwn(_db.weeklySummaries)
      ..where((t) => t.weekStartDate.equals(weekStartDate))
      ..where((t) => t.deletedAt.isNull());
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapWeeklyRowToEntity(row);
  }

  Future<List<domain.WeeklySummary>> getWeeklySummariesForMonth(
      String month) async {
    // A week belongs to a month if its start date is inside the month.
    // 'month' format is 'YYYY-MM'.
    final query = _db.selectOwn(_db.weeklySummaries)
      ..where((t) => t.weekStartDate.like('$month-%'))
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm(expression: t.weekStartDate, mode: OrderingMode.asc)
      ]);

    final rows = await query.get();
    return rows.map(_mapWeeklyRowToEntity).toList();
  }

  // ── Monthly Summaries ──────────────────────────────────────────────────

  Future<void> upsertMonthlySummary(domain.MonthlySummary summary) async {
    await _db.into(_db.monthlySummaries).insertOnConflictUpdate(
          db.MonthlySummariesCompanion.insert(
            id: summary.id,
            month: summary.month,
            aggregatedMetricsJson: summary.metricsJson,
            sourceWeekHash: Value(summary.sourceWeekHash),
            createdAt: summary.createdAt,
            updatedAt: DateTime.now(),
          ),
        );
  }

  Future<domain.MonthlySummary?> getMonthlySummary(String month) async {
    final query = _db.selectOwn(_db.monthlySummaries)
      ..where((t) => t.month.equals(month))
      ..where((t) => t.deletedAt.isNull());
    final row = await query.getSingleOrNull();
    if (row == null) return null;
    return _mapMonthlyRowToEntity(row);
  }

  // ── Mappers ────────────────────────────────────────────────────────────

  domain.WeeklySummary _mapWeeklyRowToEntity(db.WeeklySummary row) {
    return domain.WeeklySummary(
      id: row.id,
      weekStartDate: row.weekStartDate,
      weekEndDate: row.weekEndDate,
      sourceVersionHash: row.sourceVersionHash,
      metrics: jsonDecode(row.aggregatedMetricsJson) as Map<String, dynamic>,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  domain.MonthlySummary _mapMonthlyRowToEntity(db.MonthlySummary row) {
    return domain.MonthlySummary(
      id: row.id,
      month: row.month,
      sourceWeekHash: row.sourceWeekHash,
      metrics: jsonDecode(row.aggregatedMetricsJson) as Map<String, dynamic>,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
