import 'dart:convert';

/// Current onboarding schema version.
/// Bump when adding new onboarding questions in future releases.
const int currentOnboardingVersion = 1;

/// How the user exited onboarding.
enum OnboardingExitMode {
  /// Never started or app killed mid-flow (interruptible).
  none,

  /// User completed the full onboarding flow.
  completed,

  /// User explicitly chose "Finish Later".
  finishLater;

  String toStorageString() {
    switch (this) {
      case OnboardingExitMode.none:
        return 'none';
      case OnboardingExitMode.completed:
        return 'completed';
      case OnboardingExitMode.finishLater:
        return 'finish_later';
    }
  }

  static OnboardingExitMode fromStorageString(String? value) {
    switch (value) {
      case 'completed':
        return OnboardingExitMode.completed;
      case 'finish_later':
        return OnboardingExitMode.finishLater;
      default:
        return OnboardingExitMode.none;
    }
  }
}

/// Per-module configuration status.
enum ModuleConfigStatus {
  /// Module selected but not yet configured.
  pending,

  /// Onboarding completed for this module.
  configured,

  /// User explicitly skipped config (uses defaults).
  skipped,

  /// User chose not to enable this module.
  disabled;

  String toStorageString() => name;

  static ModuleConfigStatus fromStorageString(String? value) {
    switch (value) {
      case 'configured':
        return ModuleConfigStatus.configured;
      case 'skipped':
        return ModuleConfigStatus.skipped;
      case 'disabled':
        return ModuleConfigStatus.disabled;
      default:
        return ModuleConfigStatus.pending;
    }
  }
}

/// Known module identifiers.
abstract class OnboardingModules {
  static const health = 'health';
  static const finance = 'finance';
  static const education = 'education';
  static const life = 'life';

  static const all = [health, finance, education, life];
}

/// Immutable snapshot of onboarding state.
class OnboardingState {
  final int versionCompleted;
  final DateTime? completedAt;
  final OnboardingExitMode exitMode;
  final String? lastStep;
  final Map<String, ModuleConfigStatus> moduleStatuses;

  const OnboardingState({
    this.versionCompleted = 0,
    this.completedAt,
    this.exitMode = OnboardingExitMode.none,
    this.lastStep,
    this.moduleStatuses = const {},
  });

  /// Whether onboarding has ever been completed.
  bool get isCompleted => exitMode == OnboardingExitMode.completed;

  /// Whether user explicitly deferred.
  bool get isFinishLater => exitMode == OnboardingExitMode.finishLater;

  /// Whether user is mid-flow (app was killed).
  bool get isInterrupted =>
      exitMode == OnboardingExitMode.none && lastStep != null;

  /// Whether this is a true first launch (never started).
  bool get isFirstLaunch =>
      exitMode == OnboardingExitMode.none &&
      lastStep == null &&
      versionCompleted == 0;

  /// Whether a newer onboarding version is available.
  bool get hasNewVersion =>
      isCompleted && versionCompleted < currentOnboardingVersion;

  /// Whether a module is active (configured or skipped).
  bool isModuleActive(String module) {
    final status = moduleStatuses[module];
    return status == ModuleConfigStatus.configured ||
        status == ModuleConfigStatus.skipped;
  }

  /// Whether a module is explicitly disabled.
  bool isModuleDisabled(String module) =>
      moduleStatuses[module] == ModuleConfigStatus.disabled;

  /// Serialize moduleStatuses to JSON string.
  static String moduleStatusesToJson(Map<String, ModuleConfigStatus> map) {
    return jsonEncode(
      map.map((k, v) => MapEntry(k, v.toStorageString())),
    );
  }

  /// Deserialize moduleStatuses from JSON string.
  static Map<String, ModuleConfigStatus> moduleStatusesFromJson(String json) {
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return map.map(
        (k, v) =>
            MapEntry(k, ModuleConfigStatus.fromStorageString(v as String?)),
      );
    } catch (_) {
      return {};
    }
  }

  OnboardingState copyWith({
    int? versionCompleted,
    DateTime? completedAt,
    OnboardingExitMode? exitMode,
    String? lastStep,
    Map<String, ModuleConfigStatus>? moduleStatuses,
    bool clearLastStep = false,
    bool clearCompletedAt = false,
  }) {
    return OnboardingState(
      versionCompleted: versionCompleted ?? this.versionCompleted,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      exitMode: exitMode ?? this.exitMode,
      lastStep: clearLastStep ? null : (lastStep ?? this.lastStep),
      moduleStatuses: moduleStatuses ?? this.moduleStatuses,
    );
  }
}
