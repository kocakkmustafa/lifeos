import 'dart:async';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';

/// Schedules periodic background syncs from platform health APIs.
class HealthSyncScheduler {
  final HealthPlatformService _platformService;
  final HealthRepositoryV2 _repository;
  Timer? _timer;

  HealthSyncScheduler({
    required HealthPlatformService platformService,
    required HealthRepositoryV2 repository,
  })  : _platformService = platformService,
        _repository = repository;

  /// Start periodic sync (every 15 minutes).
  void start({Duration interval = const Duration(minutes: 15)}) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => syncNow());
    // Also sync immediately on start
    syncNow();
  }

  /// Stop periodic sync.
  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Run a single sync cycle.
  Future<void> syncNow() async {
    final available = await _platformService.isAvailable();
    if (!available) return;

    final now = DateTime.now();
    final dayStart = DateTime(now.year, now.month, now.day);

    try {
      // Sync biometric readings
      final heartRateData = await _platformService.fetchBiometrics(
        type: HealthDataType.heartRate,
        from: dayStart,
        to: now,
      );
      for (final reading in heartRateData) {
        await _repository.saveBiometric(reading);
      }

      final hrvData = await _platformService.fetchBiometrics(
        type: HealthDataType.heartRateVariability,
        from: dayStart,
        to: now,
      );
      for (final reading in hrvData) {
        await _repository.saveBiometric(reading);
      }

      // Sync workouts
      final workouts = await _platformService.fetchWorkouts(dayStart, now);
      for (final workout in workouts) {
        await _repository.saveWorkout(workout);
      }
    } catch (_) {
      // Silently fail -- will retry on next cycle
    }
  }

  /// Dispose resources.
  void dispose() {
    stop();
  }
}
