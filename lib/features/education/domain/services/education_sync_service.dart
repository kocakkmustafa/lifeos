import '../entities/education_settings.dart';
import '../../data/repositories/education_settings_repository.dart';

/// Stub for cloud sync. When backend exists: push/pull education_trackers, tasks, plans, routines.
/// For now: just update lastSyncAt when "sync" is triggered.
class EducationSyncService {
  EducationSyncService(this._settingsRepo);

  final EducationSettingsRepository _settingsRepo;

  Future<void> syncIfEnabled() async {
    final s = await _settingsRepo.get();
    if (!s.cloudSyncEnabled) return;
    // TODO: when Supabase/backend exists: upload local changes, download remote, merge.
    // Sync scope should include: 
    // - Core: EducationTracker, EducationTask, EducationPlan, RoutineTemplate, EducationLog
    // - Growth: GrowthProfile, SkillMetric, GrowthRecommendation (Phase 11/12)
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
