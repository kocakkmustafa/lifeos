import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/domain/models/cross_module/routine_log.dart';
import 'package:lifeos/domain/models/cross_module/daily_entry.dart';
import 'package:lifeos/domain/models/cross_module/legacy_weekly_summary.dart';
import 'package:lifeos/domain/models/cross_module/legacy_monthly_summary.dart';
import 'package:lifeos/domain/models/cross_module/daily_status_entry.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:drift/drift.dart';

extension RoutineMapper on Routine {
  static Routine fromData(RoutineData data) {
    return Routine(
      id: data.id,
      moduleType: data.moduleType,
      name: data.name,
      frequency: data.frequency,
      frequencyType: data.frequencyType,
      specificDays: data.specificDays,
      critical: data.critical,
      streakType: data.streakType,
      metadataJson: data.metadataJson,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  RoutinesCompanion toCompanion() {
    return RoutinesCompanion(
      id: Value(id),
      moduleType: Value(moduleType),
      name: Value(name),
      frequency: Value(frequency),
      frequencyType: Value(frequencyType),
      specificDays: Value(specificDays),
      critical: Value(critical),
      streakType: Value(streakType),
      metadataJson: Value(metadataJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension RoutineLogMapper on RoutineLog {
  static RoutineLog fromData(RoutineLogData data) {
    return RoutineLog(
      id: data.id,
      routineId: data.routineId,
      date: data.date,
      completed: data.completed,
      skipped: data.skipped,
      value: data.value,
      note: data.note,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  RoutineLogsCompanion toCompanion() {
    return RoutineLogsCompanion(
      id: Value(id),
      routineId: Value(routineId),
      date: Value(date),
      completed: Value(completed),
      skipped: Value(skipped),
      value: Value(value),
      note: Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension DailyEntryMapper on DailyEntry {
  static DailyEntry fromData(DailyEntryData data) {
    return DailyEntry(
      id: data.id,
      date: data.date,
      hasHealthEntry: data.hasHealthEntry,
      hasEducationEntry: data.hasEducationEntry,
      hasFinanceEntry: data.hasFinanceEntry,
      hasLifeEntry: data.hasLifeEntry,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  DailyEntriesCompanion toCompanion() {
    return DailyEntriesCompanion(
      id: Value(id),
      date: Value(date),
      hasHealthEntry: Value(hasHealthEntry),
      hasEducationEntry: Value(hasEducationEntry),
      hasFinanceEntry: Value(hasFinanceEntry),
      hasLifeEntry: Value(hasLifeEntry),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension LegacyWeeklySummaryMapper on LegacyWeeklySummary {
  static LegacyWeeklySummary fromData(LegacyWeeklySummaryData data) {
    return LegacyWeeklySummary(
      weekStart: data.weekStart,
      healthScore: data.healthScore,
      educationScore: data.educationScore,
      financeScore: data.financeScore,
      lifeScore: data.lifeScore,
    );
  }

  LegacyWeeklySummariesCompanion toCompanion() {
    return LegacyWeeklySummariesCompanion(
      weekStart: Value(weekStart),
      healthScore: Value(healthScore),
      educationScore: Value(educationScore),
      financeScore: Value(financeScore),
      lifeScore: Value(lifeScore),
    );
  }
}

extension LegacyMonthlySummaryMapper on LegacyMonthlySummary {
  static LegacyMonthlySummary fromData(LegacyMonthlySummaryData data) {
    return LegacyMonthlySummary(
      monthStart: data.monthStart,
      healthScore: data.healthScore,
      educationScore: data.educationScore,
      financeScore: data.financeScore,
      lifeScore: data.lifeScore,
    );
  }

  LegacyMonthlySummariesCompanion toCompanion() {
    return LegacyMonthlySummariesCompanion(
      monthStart: Value(monthStart),
      healthScore: Value(healthScore),
      educationScore: Value(educationScore),
      financeScore: Value(financeScore),
      lifeScore: Value(lifeScore),
    );
  }
}

extension DailyStatusEntryMapper on DailyStatusEntry {
  static DailyStatusEntry fromData(DailyStatusEntryData data) {
    return DailyStatusEntry(
      id: data.id,
      date: data.date,
      healthScore: data.healthScore,
      educationScore: data.educationScore,
      financeScore: data.financeScore,
      lifeScore: data.lifeScore,
      dayAligned: data.dayAligned,
      closed: data.closed,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  DailyStatusCompanion toCompanion() {
    return DailyStatusCompanion(
      id: Value(id),
      date: Value(date),
      healthScore: Value(healthScore),
      educationScore: Value(educationScore),
      financeScore: Value(financeScore),
      lifeScore: Value(lifeScore),
      dayAligned: Value(dayAligned),
      closed: Value(closed),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}
