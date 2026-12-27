import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/onboarding/onboarding_state.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// Repository for onboarding state persistence.
///
/// Uses Drift (OnboardingStates table) as source of truth.
/// Syncs Hive cache after every write for the synchronous router gate.
class OnboardingRepository {
  final AppDatabase _db;

  OnboardingRepository(this._db);

  // ── Read ──────────────────────────────────────────────────────

  /// Get current onboarding state. Creates default row if missing.
  Future<OnboardingState> getState() async {
    final row = await (_db.select(
      _db.onboardingStates,
    )..where((t) => t.id.equals(1))).getSingleOrNull();

    if (row == null) {
      // First access — create default row
      await _db
          .into(_db.onboardingStates)
          .insert(OnboardingStatesCompanion.insert());
      return const OnboardingState();
    }

    return OnboardingState(
      versionCompleted: row.versionCompleted,
      completedAt: row.completedAt,
      exitMode: OnboardingExitMode.fromStorageString(row.exitMode),
      lastStep: row.lastStep,
      moduleStatuses: OnboardingState.moduleStatusesFromJson(
        row.moduleStatuses,
      ),
    );
  }

  // ── Write ─────────────────────────────────────────────────────

  /// Checkpoint current step progress. Called when entering each step.
  Future<void> checkpoint(String stepId) async {
    await _upsert(exitMode: const Value('none'), lastStep: Value(stepId));
    await _syncHive(OnboardingExitMode.none);
    if (kDebugMode) {
      debugPrint('[Onboarding] Checkpoint: $stepId');
    }
  }

  /// Mark onboarding as "finish later".
  /// Preserves lastStep for future resume. Prevents auto-open.
  Future<void> finishLater() async {
    await _upsert(exitMode: const Value('finish_later'));
    await _syncHive(OnboardingExitMode.finishLater);
    if (kDebugMode) {
      debugPrint('[Onboarding] Finish later');
    }
  }

  /// Mark onboarding as completed.
  Future<void> complete() async {
    await _upsert(
      exitMode: const Value('completed'),
      versionCompleted: const Value(currentOnboardingVersion),
      completedAt: Value(DateTime.now()),
      lastStep: const Value(null),
    );
    await _syncHive(OnboardingExitMode.completed);
    if (kDebugMode) {
      debugPrint('[Onboarding] Completed (v$currentOnboardingVersion)');
    }
  }

  /// As before the first start: only after the records are erased.
  Future<void> forget() async {
    await _db.delete(_db.onboardingStates).go();
    await HiveService.writeOnboardingCompleted(false);
    await _syncHive(OnboardingExitMode.none);
  }

  /// Update a single module's config status.
  Future<void> setModuleStatus(String module, ModuleConfigStatus status) async {
    final current = await getState();
    final updated = Map<String, ModuleConfigStatus>.from(
      current.moduleStatuses,
    );
    updated[module] = status;

    await _upsert(
      moduleStatuses: Value(OnboardingState.moduleStatusesToJson(updated)),
    );
    if (kDebugMode) {
      debugPrint('[Onboarding] Module $module → ${status.name}');
    }
  }

  /// Update multiple modules' config statuses at once.
  Future<void> setModuleStatuses(
    Map<String, ModuleConfigStatus> statuses,
  ) async {
    final current = await getState();
    final updated = Map<String, ModuleConfigStatus>.from(
      current.moduleStatuses,
    );
    updated.addAll(statuses);

    await _upsert(
      moduleStatuses: Value(OnboardingState.moduleStatusesToJson(updated)),
    );
  }

  /// Prepare for edit mode (Settings → "Update Setup").
  /// Does NOT wipe data. Just sets exit mode so flow can proceed.
  Future<void> resetForEdit() async {
    await _upsert(
      exitMode: const Value('none'),
      lastStep: const Value('module_selection'),
    );
    // Don't sync Hive completed=false — we still consider user "completed"
    // for routing purposes. Edit mode uses query param ?mode=edit.
  }

  // ── State Normalization ───────────────────────────────────────

  /// Normalize state on boot. Fixes any inconsistencies.
  Future<void> normalize() async {
    final state = await getState();
    var needsUpdate = false;
    var exitMode = state.exitMode;
    var versionCompleted = state.versionCompleted;
    String? lastStep = state.lastStep;

    // Fix: completed + versionCompleted=0
    if (exitMode == OnboardingExitMode.completed && versionCompleted == 0) {
      versionCompleted = 1;
      needsUpdate = true;
    }

    // Fix: exitMode=none + lastStep=null + versionCompleted>0
    if (exitMode == OnboardingExitMode.none &&
        lastStep == null &&
        versionCompleted > 0) {
      exitMode = OnboardingExitMode.completed;
      needsUpdate = true;
    }

    // Fix: completed + lastStep set
    if (exitMode == OnboardingExitMode.completed && lastStep != null) {
      lastStep = null;
      needsUpdate = true;
    }

    if (needsUpdate) {
      await _upsert(
        exitMode: Value(exitMode.toStorageString()),
        versionCompleted: Value(versionCompleted),
        lastStep: Value(lastStep),
      );
      if (kDebugMode) {
        debugPrint('[Onboarding] State normalized');
      }
    }

    // Always sync Hive with Drift truth
    await _syncHive(exitMode);
  }

  // ── Private ───────────────────────────────────────────────────

  Future<void> _upsert({
    Value<String>? exitMode,
    Value<int>? versionCompleted,
    Value<DateTime?>? completedAt,
    Value<String?>? lastStep,
    Value<String>? moduleStatuses,
  }) async {
    final companion = OnboardingStatesCompanion(
      id: const Value(1),
      exitMode: exitMode ?? const Value.absent(),
      versionCompleted: versionCompleted ?? const Value.absent(),
      completedAt: completedAt ?? const Value.absent(),
      lastStep: lastStep ?? const Value.absent(),
      moduleStatuses: moduleStatuses ?? const Value.absent(),
    );

    await _db.into(_db.onboardingStates).insertOnConflictUpdate(companion);
  }

  /// Drift = doğruluk, Hive = router'ın açılışta okuduğu HIZLI önbellek.
  ///
  /// Yazımın bitmesi BEKLENİR: eskiden fire-and-forget'ti (iki Future
  /// await edilmeden bırakılıyordu), yani kullanıcı yazımdan hemen sonra
  /// uygulamayı kapatırsa bayrak diske hiç inmeyebiliyordu.
  ///
  /// Hive hatası Drift doğruluğunu bozmaz (testlerde Hive açık olmayabilir);
  /// açılıştaki [normalize] önbelleği zaten yeniden kurar.
  Future<void> _syncHive(OnboardingExitMode mode) async {
    try {
      await HiveService.writeOnboardingCompleted(
        mode == OnboardingExitMode.completed,
      );
      await HiveService.writeOnboardingExitMode(mode.toStorageString());
    } catch (_) {
      // best-effort önbellek
    }
  }
}
