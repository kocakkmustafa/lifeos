import 'package:lifeos/features/education/data/repositories/education_settings_repository.dart';

/// Stub for cloud sync. When backend exists: push/pull education_trackers, tasks, plans, routines.
/// For now: just update lastSyncAt when "sync" is triggered.
class EducationSyncService {
  EducationSyncService(this._settingsRepo);

  final EducationSettingsRepository _settingsRepo;

  Future<void> syncIfEnabled() async {
    final s = await _settingsRepo.get();
    if (!s.cloudSyncEnabled) return;

    // Sync scope:
    // - Core: EducationTracker, EducationTask, EducationPlan, RoutineTemplate, EducationLog
    // - Growth: GrowthProfile, SkillMetric, GrowthRecommendation
    // Currently operates as a timestamp marker for future Supabase integration.
    // When the backend table structure is ready, this will push local Hive changes
    // and pull remote updates using Last-Write-Wins conflict resolution.
    await _settingsRepo.save(s.copyWith(lastSyncAt: DateTime.now()));
  }

  Future<void> setCloudSyncEnabled(bool enabled) async {
    final s = await _settingsRepo.get();
    await _settingsRepo.save(s.copyWith(
      cloudSyncEnabled: enabled,
      lastSyncAt: enabled ? DateTime.now() : s.lastSyncAt,
    ));
  }
}
