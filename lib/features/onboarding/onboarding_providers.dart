import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_from.dart';

import 'package:lifeos/app/di/onboarding_providers.dart';
import 'package:lifeos/data/repositories/onboarding_repository.dart';
import 'package:lifeos/domain/onboarding/onboarding_state.dart';

// ────────────────────────────────────────────────────────────────────────────
// State Provider (async, reads from Drift)
// ────────────────────────────────────────────────────────────────────────────

final onboardingStateProvider = FutureProvider<OnboardingState>((ref) async {
  final repo = ref.watch(onboardingRepositoryProvider);
  return repo.getState();
});

// ────────────────────────────────────────────────────────────────────────────
// Controller (state machine)
// ────────────────────────────────────────────────────────────────────────────

final onboardingControllerProvider =
    StateNotifierProvider<OnboardingController, OnboardingControllerState>((
      ref,
    ) {
      return OnboardingController(ref.watch(onboardingRepositoryProvider), ref);
    });

/// The transient UI state for the onboarding flow.
class OnboardingControllerState {
  final String currentStep;
  final bool isEditMode;
  final bool isLoading;
  final AppFailure? error;

  const OnboardingControllerState({
    this.currentStep = 'welcome',
    this.isEditMode = false,
    this.isLoading = false,
    this.error,
  });

  OnboardingControllerState copyWith({
    String? currentStep,
    bool? isEditMode,
    bool? isLoading,
    AppFailure? error,
    bool clearError = false,
  }) {
    return OnboardingControllerState(
      currentStep: currentStep ?? this.currentStep,
      isEditMode: isEditMode ?? this.isEditMode,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Onboarding state machine controller.
///
/// Coordinates:
/// - Step navigation with checkpointing
/// - Module status updates
/// - Finish later / complete
/// - Edit mode (from Settings)
class OnboardingController extends StateNotifier<OnboardingControllerState> {
  final OnboardingRepository _repo;
  final Ref _ref;

  OnboardingController(this._repo, this._ref)
    : super(const OnboardingControllerState());

  /// Initialize from persisted state (resume or fresh start).
  Future<void> initialize({bool editMode = false}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final onboardingState = await _repo.getState();

      if (editMode) {
        await _repo.resetForEdit();
        state = state.copyWith(
          currentStep: 'module_selection',
          isEditMode: true,
          isLoading: false,
        );
      } else if (onboardingState.isInterrupted &&
          onboardingState.lastStep != null) {
        // Resume from crash
        state = state.copyWith(
          currentStep: onboardingState.lastStep!,
          isLoading: false,
        );
      } else {
        // Fresh start
        state = state.copyWith(currentStep: 'welcome', isLoading: false);
      }
    } catch (e, st) {
      state = state.copyWith(isLoading: false, error: appFailureFrom(e, st));
    }
  }

  /// Move to a specific step with checkpointing.
  Future<void> goToStep(String stepId) async {
    await _repo.checkpoint(stepId);
    state = state.copyWith(currentStep: stepId, clearError: true);
  }

  /// Set a module's config status.
  Future<void> setModuleStatus(String module, ModuleConfigStatus status) async {
    await _repo.setModuleStatus(module, status);
  }

  /// Set multiple module statuses at once (e.g., from module selection screen).
  Future<void> setModuleStatuses(
    Map<String, ModuleConfigStatus> statuses,
  ) async {
    await _repo.setModuleStatuses(statuses);
  }

  /// User chose "Finish Later".
  Future<void> finishLater() async {
    await _repo.finishLater();
    _invalidateState();
  }

  /// User completed onboarding.
  Future<void> complete() async {
    await _repo.complete();
    _invalidateState();
  }

  /// Refresh the global onboarding state provider.
  void _invalidateState() {
    _ref.invalidate(onboardingStateProvider);
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Derived Providers
// ────────────────────────────────────────────────────────────────────────────

/// Whether to show the "Setup incomplete" reminder banner on Home/Today.
final onboardingReminderProvider = FutureProvider<bool>((ref) async {
  final state = await ref.watch(onboardingStateProvider.future);
  return state.isFinishLater;
});

/// Whether there's a new onboarding version available (for Settings badge).
final onboardingNewVersionProvider = FutureProvider<bool>((ref) async {
  final state = await ref.watch(onboardingStateProvider.future);
  return state.hasNewVersion;
});
