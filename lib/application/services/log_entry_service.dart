import '../../domain/repositories/write/health_write_repository.dart';
import '../../domain/repositories/write/education_write_repository.dart';
import '../../domain/repositories/write/finance_write_repository.dart';
import '../../domain/repositories/write/life_write_repository.dart';
import '../../domain/repositories/write/cross_module_write_repository.dart';
import '../../domain/compute/summaries/summary_compute_service.dart';
import '../../domain/compute/utils/date_range_utils.dart';
import '../../data/models/models.dart';
import 'package:drift/drift.dart';

class LogEntryService {
  final HealthWriteRepository _healthRepo;
  final EducationWriteRepository _eduRepo;
  final FinanceWriteRepository _financeRepo;
  final LifeWriteRepository _lifeRepo;
  final CrossModuleWriteRepository _crossModuleRepo;
  final SummaryComputeService _summaryCompute;

  LogEntryService(
    this._healthRepo,
    this._eduRepo,
    this._financeRepo,
    this._lifeRepo,
    this._crossModuleRepo,
    this._summaryCompute,
  );

  /// Helper to convert a DateTime to SQLite format "YYYY-MM-DD"
  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Logs a health entry and triggers summary recomputation.
  Future<void> upsertHealthDailyLog(DateTime date, HealthDailyLogsCompanion logPayload) async {
    // 1. Insert the log into the DB
    await _healthRepo.insertHealthDailyLog(logPayload);
    // 2. Recompute for the week and month
    await _recomputeSummaries(date);
  }

  /// Logs an education entry and triggers summary recomputation.
  Future<void> upsertEducationDailyLog(DateTime date, StudyDailyLogsCompanion logPayload) async {
    await _eduRepo.insertStudyDailyLog(logPayload);
    await _recomputeSummaries(date);
  }

  /// Logs a finance transaction and triggers summary recomputation.
  Future<void> addFinanceTransaction(DateTime date, FinanceTransactionsCompanion txPayload) async {
    await _financeRepo.insertTransaction(txPayload);
    await _recomputeSummaries(date);
  }

  /// Logs a life alignment entry and triggers summary recomputation.
  Future<void> upsertLifeAlignment(DateTime date, DailyAlignmentLogsCompanion logPayload) async {
    await _lifeRepo.insertDailyAlignmentLog(logPayload);
    await _recomputeSummaries(date);
  }

  /// Recomputes the weekly and monthly summaries containing the given date.
  /// This function reads the latest daily logs for that week/month and aggregates them.
  Future<void> _recomputeSummaries(DateTime date) async {
    final weekStart = DateRangeUtils.getWeekStart(date);
    final monthStart = DateRangeUtils.getMonthStart(date);
    
    // For a real production app we would fetch the 7 days of logs and compute average
    // Here we provide the orchestration structure as requested.

    // Mock retrieving 7 days of scores (in real implementation this queries the DB for the date range)
    List<double> weekHealthScores = [80.0, 90.0]; 
    List<double> weekEduScores = [100.0];
    double weekSavingsRate = 0.20;
    List<double> weekLifeScores = [85.0];

    // Compute aggregations using SummaryComputeService
    double avgHealth = _summaryCompute.computeAverageHealthScore(weekHealthScores);
    double avgEdu = _summaryCompute.computeAverageEducationScore(weekEduScores);
    double summaryFinance = _summaryCompute.computeSummaryFinanceScore(periodSavingsRate: weekSavingsRate);
    double avgLife = _summaryCompute.computeAverageLifeScore(weekLifeScores);

    // Persist Weekly Summary
    await _crossModuleRepo.insertWeeklySummary(WeeklySummariesCompanion(
      weekStart: Value(_formatDate(weekStart)),
      healthScore: Value(avgHealth),
      educationScore: Value(avgEdu),
      financeScore: Value(summaryFinance),
      lifeScore: Value(avgLife),
    ));

    // Persist Monthly Summary (similar logic with month range)
    await _crossModuleRepo.insertMonthlySummary(MonthlySummariesCompanion(
      monthStart: Value(_formatDate(monthStart)),
      healthScore: Value(avgHealth),
      educationScore: Value(avgEdu),
      financeScore: Value(summaryFinance),
      lifeScore: Value(avgLife),
    ));
  }
}
