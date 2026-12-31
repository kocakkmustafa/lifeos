import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';

/// A routine's opt-in to health auto-completion. A routine becomes
/// health-trackable by carrying `healthSource` (steps | sleep | workout) in its
/// `metadataJson` (top-level, or under the `templateSource` namespace when it
/// came from a template).
class HealthRoutineHint {
  final String id;
  final String source; // 'steps' | 'sleep' | 'workout'
  final int? stepTarget;
  final int? sleepMinTarget;
  const HealthRoutineHint({
    required this.id,
    required this.source,
    this.stepTarget,
    this.sleepMinTarget,
  });
}

/// PURE: given the health hints + today's signals, return the routine ids whose
/// target is met and should be auto-completed. No I/O — trivially unit-testable.
List<String> routinesToAutoComplete(
  List<HealthRoutineHint> hints, {
  required int steps,
  required int sleepMinutes,
  required bool didWorkout,
}) {
  final out = <String>[];
  for (final h in hints) {
    final match = switch (h.source) {
      'steps' => steps >= (h.stepTarget ?? 7000),
      'sleep' => sleepMinutes >= (h.sleepMinTarget ?? 360),
      'workout' => didWorkout,
      _ => false,
    };
    if (match) out.add(h.id);
  }
  return out;
}

/// PURE: extract a [HealthRoutineHint] from a routine's `metadataJson`, or null
/// if the routine hasn't opted into health tracking. Checks the top-level bag
/// first, then the `templateSource` namespace (where template metadata lands).
HealthRoutineHint? healthHintForMetadata(String routineId, String metadataJson) {
  try {
    final decoded = jsonDecode(metadataJson);
    if (decoded is! Map<String, dynamic>) return null;
    var source = decoded['healthSource'] as String?;
    var stepTarget = (decoded['stepTarget'] as num?)?.toInt();
    var sleepMinTarget = (decoded['sleepMinTarget'] as num?)?.toInt();
    final ts = decoded['templateSource'];
    if (source == null && ts is Map<String, dynamic>) {
      source = ts['healthSource'] as String?;
      stepTarget ??= (ts['stepTarget'] as num?)?.toInt();
      sleepMinTarget ??= (ts['sleepMinTarget'] as num?)?.toInt();
    }
    if (source == null) return null;
    return HealthRoutineHint(
      id: routineId,
      source: source,
      stepTarget: stepTarget,
      sleepMinTarget: sleepMinTarget,
    );
  } catch (_) {
    return null;
  }
}

/// Bridges Apple HealthKit / Google Health Connect (via the existing
/// [HealthPlatformService]) to routine auto-completion: reads today's steps /
/// sleep / workouts and marks any opted-in routine complete when its target is
/// met. A safe no-op when the platform health service is unavailable (no
/// device, no permission), so it never throws on a simulator.
class RoutineHealthSync {
  RoutineHealthSync(this._health, this._repo, {this._brainSync});

  final HealthPlatformService _health;
  final RoutineRepository _repo;

  /// Opsiyonel beyin köprüsü — otomatik tamamlanan rutinleri beyne de işler
  /// (null ise yalnız RoutineLogs'a yazılır; geriye dönük uyumlu).
  final RoutineBrainSync? _brainSync;

  /// Returns the number of routines auto-completed.
  Future<int> syncToday({DateTime? now}) async {
    if (!await _health.isAvailable()) return 0;

    final routines = await _repo.listActive();
    final hints = routines
        .map((r) => healthHintForMetadata(r.id, r.metadataJson))
        .whereType<HealthRoutineHint>()
        .toList();
    if (hints.isEmpty) return 0;

    final today = now ?? DateTime.now();
    final start = DateTime(today.year, today.month, today.day);
    final end = start.add(const Duration(days: 1));

    final steps = hints.any((h) => h.source == 'steps')
        ? await _health.fetchSteps(start, end)
        : 0;
    final sleepMinutes = hints.any((h) => h.source == 'sleep')
        ? (await _health.fetchSleepStages(today))
            .values
            .fold<int>(0, (a, b) => a + b)
        : 0;
    final didWorkout = hints.any((h) => h.source == 'workout')
        ? (await _health.fetchWorkouts(start, end)).isNotEmpty
        : false;

    final ids = routinesToAutoComplete(
      hints,
      steps: steps,
      sleepMinutes: sleepMinutes,
      didWorkout: didWorkout,
    );
    for (final id in ids) {
      await _repo.markCompleted(id, today);
      // Beyin köprüsü: otomatik (HealthKit) tamamlama da beyni besler (varsa).
      // Read from the health platform, under its own permission.
      await HealthValueConsent.kept(
        () async => _brainSync?.ingestCompletion(routineId: id, date: today),
      );
    }
    return ids.length;
  }
}

final routineHealthSyncProvider = Provider<RoutineHealthSync>((ref) {
  return RoutineHealthSync(
    ref.watch(healthPlatformServiceProvider),
    ref.watch(routineRepositoryProvider),
    brainSync: ref.watch(routineBrainSyncProvider),
  );
});
