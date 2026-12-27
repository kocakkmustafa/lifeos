import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/performance_logger.dart';
import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/data/repositories/today_config_repository.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart'
    show kHealthEntryPhotoText, kHealthEntryTextOnly, kHealthEntryValueAbsent;
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/domain/today/entities/today_integrity_report.dart';
import 'package:lifeos/features/brain/story_day_cells.dart'
    show kAiChatEntrySource;
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/application/today/today_builder_service_v2.dart';
import 'package:lifeos/application/today/config_integrity_service.dart';
import 'package:lifeos/app/di/onboarding_providers.dart';
import 'package:lifeos/app/di/routine_providers.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/application/providers/compute_providers.dart';

/// Composition root: today config, builder, integrity. Domain does not import data/core/database.

final todayConfigRepositoryProvider = Provider<TodayConfigRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return TodayConfigRepository(db);
});

final todayBuilderServiceProvider = Provider<TodayBuilderServiceV2>((ref) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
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
  ref.watch(appDayProvider);
  final logger = ref.read(performanceLoggerProvider.notifier);
  final stopwatch = Stopwatch()..start();

  final builder = ref.watch(todayBuilderServiceProvider);
  // Tercih yüklenirken/hatada seri gizli kalır ve duraklatma yoktur; Bugün
  // düşmez.
  final prefs = ref.watch(streakPreferencesProvider).value;
  final vm = await builder.buildViewModel(
    DateTime.now(),
    showStreak: prefs?.enabled ?? false,
    isPaused: prefs?.pausedPredicate(),
  );

  stopwatch.stop();
  logger.logDuration('Today Sync', stopwatch.elapsedMilliseconds);
  return vm;
});

final todayIntegrityReportProvider = FutureProvider<TodayIntegrityReport>((
  ref,
) async {
  final service = ref.watch(configIntegrityServiceProvider);
  return service.normalize();
});

final aiEntryApplyServiceProvider = Provider<AiEntryApplyService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return AiEntryApplyService(
    db,
    mirrorToScreens: (type, value, unit, date, {photoText}) async {
      await ref
          .read(healthEntriesProvider(date).notifier)
          .addEntry(
            DailyEntry(
              date: date,
              trackerType: type,
              value: value,
              unit: unit,
              meta: photoText == null
                  ? null
                  : {
                      kHealthEntryPhotoText: photoText,
                      if (type == kHealthEntryTextOnly)
                        kHealthEntryValueAbsent: true,
                    },
              source: kAiChatEntrySource,
            ),
          );
      // Uyku özeti (Sağlık pill) Hive'ı salt okur; yazım yolu kendini yeniler.
      if (type == TrackerTypes.sleepTstMin) {
        ref.invalidate(sleepEntriesProvider);
      }
    },
  );
});
