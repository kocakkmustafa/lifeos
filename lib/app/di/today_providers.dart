import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/performance_logger.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/data/repositories/today_config_repository.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/domain/today/entities/today_integrity_report.dart';
import 'package:lifeos/features/today/domain/today_controller.dart';
import 'package:lifeos/features/today/domain/models/today_card_models.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/application/today/today_builder_service_v2.dart';
import 'package:lifeos/application/today/config_integrity_service.dart';
import 'package:lifeos/features/today/domain/repositories/daily_repository.dart';
import 'package:lifeos/features/today/data/repositories/daily_repository_impl.dart';
import 'package:lifeos/app/di/onboarding_providers.dart';
import 'package:lifeos/app/di/routine_providers.dart';
import 'package:lifeos/application/providers/compute_providers.dart';

/// Composition root: today config, builder, integrity. Domain does not import data/core/database.

final dailyRepositoryProvider = Provider<DailyRepository>((ref) {
  return DailyRepositoryImpl();
});

final todayConfigRepositoryProvider = Provider<TodayConfigRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return TodayConfigRepository(db);
});

final todayBuilderServiceProvider = Provider<TodayBuilderServiceV2>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final onboardingRepo = ref.watch(onboardingRepositoryProvider);
  final routineCompute = ref.watch(routineComputeProvider);
  final dayClosure = ref.watch(dayClosureServiceProvider);
  return TodayBuilderServiceV2(db, onboardingRepo, routineCompute, dayClosure);
});

final configIntegrityServiceProvider = Provider<ConfigIntegrityService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ConfigIntegrityService(db);
});

final todayViewModelProvider = FutureProvider<TodayViewModel>((ref) async {
  final logger = ref.read(performanceLoggerProvider.notifier);
  final stopwatch = Stopwatch()..start();

  final builder = ref.watch(todayBuilderServiceProvider);
  final vm = await builder.buildViewModel(DateTime.now());

  stopwatch.stop();
  logger.logDuration('Today Sync', stopwatch.elapsedMilliseconds);
  return vm;
});

final todayIntegrityReportProvider =
    FutureProvider<TodayIntegrityReport>((ref) async {
  final service = ref.watch(configIntegrityServiceProvider);
  return service.normalize();
});

final todayControllerProvider = Provider<TodayController>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final compute = ref.watch(routineComputeProvider);
  final dayClosure = ref.watch(dayClosureServiceProvider);
  return TodayController(db, compute, dayClosure, const SystemClock());
});

final todayCardsProvider = FutureProvider<List<TodayCardModel>>((ref) async {
  final controller = ref.watch(todayControllerProvider);
  return controller.buildCards();
});

final aiEntryApplyServiceProvider = Provider<AiEntryApplyService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return AiEntryApplyService(db);
});
