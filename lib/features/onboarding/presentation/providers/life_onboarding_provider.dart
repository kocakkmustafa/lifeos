import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/application/services/onboarding_service.dart';
import 'package:lifeos/application/providers/onboarding_providers.dart';
import 'package:lifeos/domain/models/core/app_setting.dart';
import 'package:lifeos/domain/models/life/life_profile.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/domain/models/cross_module/daily_entry.dart';

const _uuid = Uuid();

// ── Data models for individual goals ──────────────────────────────────

class GoalDraft {
  final String id;
  final String horizon; // 1Y, 3Y, 5Y, 10Y
  final String title;
  final String description;
  final String measurableTarget;
  final String? linkedModule;

  GoalDraft({
    String? id,
    required this.horizon,
    required this.title,
    this.description = '',
    this.measurableTarget = '',
    this.linkedModule,
  }) : id = id ?? _uuid.v4();
}

// ── State ─────────────────────────────────────────────────────────────

class LifeOnboardingState {
  // Step 1: Identity
  final String identityStatement;
  final List<String> identityTags;

  // Step 2: Domain Priorities (1–5 scale)
  final Map<String, int> domainWeights;

  // Step 3: Long-term Vision
  final List<GoalDraft> goals;

  // Step 4: Strategic Direction
  final String primaryFocusThisYear;
  final String whatMustChange;

  // Step 5: Alignment Rule
  final String alignmentRule;

  // Submission
  final bool isSubmitting;
  final String? error;

  const LifeOnboardingState({
    this.identityStatement = '',
    this.identityTags = const [],
    this.domainWeights = const {
      'Health': 3,
      'Finance': 3,
      'Education': 3,
      'Relationships': 3,
      'Mindset': 3,
      'Freedom': 3,
    },
    this.goals = const [],
    this.primaryFocusThisYear = '',
    this.whatMustChange = '',
    this.alignmentRule = 'minimum_1_critical_task',
    this.isSubmitting = false,
    this.error,
  });

  LifeOnboardingState copyWith({
    String? identityStatement,
    List<String>? identityTags,
    Map<String, int>? domainWeights,
    List<GoalDraft>? goals,
    String? primaryFocusThisYear,
    String? whatMustChange,
    String? alignmentRule,
    bool? isSubmitting,
    String? error,
  }) {
    return LifeOnboardingState(
      identityStatement: identityStatement ?? this.identityStatement,
      identityTags: identityTags ?? this.identityTags,
      domainWeights: domainWeights ?? this.domainWeights,
      goals: goals ?? this.goals,
      primaryFocusThisYear: primaryFocusThisYear ?? this.primaryFocusThisYear,
      whatMustChange: whatMustChange ?? this.whatMustChange,
      alignmentRule: alignmentRule ?? this.alignmentRule,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
    );
  }
}

// ── Notifier ──────────────────────────────────────────────────────────

class LifeOnboardingNotifier extends StateNotifier<LifeOnboardingState> {
  final OnboardingService _onboardingService;

  LifeOnboardingNotifier(this._onboardingService)
      : super(const LifeOnboardingState());

  // Step 1
  void setIdentity(String statement, List<String> tags) {
    state = state.copyWith(identityStatement: statement, identityTags: tags);
  }

  void toggleTag(String tag) {
    final tags = List<String>.from(state.identityTags);
    if (tags.contains(tag)) {
      tags.remove(tag);
    } else {
      tags.add(tag);
    }
    state = state.copyWith(identityTags: tags);
  }

  // Step 2
  void setDomainWeight(String domain, int weight) {
    final weights = Map<String, int>.from(state.domainWeights);
    weights[domain] = weight.clamp(1, 5);
    state = state.copyWith(domainWeights: weights);
  }

  // Step 3
  void addGoal(GoalDraft goal) {
    state = state.copyWith(goals: [...state.goals, goal]);
  }

  void removeGoal(String id) {
    state = state.copyWith(
      goals: state.goals.where((g) => g.id != id).toList(),
    );
  }

  // Step 4
  void setStrategicDirection(String focus, String change) {
    state = state.copyWith(
      primaryFocusThisYear: focus,
      whatMustChange: change,
    );
  }

  // Step 5
  void setAlignmentRule(String rule) {
    state = state.copyWith(alignmentRule: rule);
  }

  // Submit
  Future<void> submit() async {
    state = state.copyWith(isSubmitting: true, error: null);
    try {
      const userId = 'local_user';
      final now = DateTime.now();

      final lifeProfile = LifeProfile(
        userId: userId,
        lifeScore: 0.0,
        identityStatement: state.identityStatement,
        identityTags: jsonEncode(state.identityTags),
        primaryFocusThisYear: state.primaryFocusThisYear,
        whatMustChange: state.whatMustChange,
        alignmentRule: state.alignmentRule,
        domainWeights: jsonEncode(state.domainWeights),
        createdAt: now,
        updatedAt: now,
      );

      // No per-module flag — presence of profile data is sufficient
      const settingsProfile = AppSetting(
        id: 1,
        themeMode: 'system',
        reduceMotion: false,
        onboardingCompleted: true,
      );

      final driftGoals = state.goals
          .map((g) => LongTermGoal(
                id: g.id,
                horizon: g.horizon,
                title: g.title,
                description: g.description,
                targetDate: g.horizon == '1Y'
                    ? now.add(const Duration(days: 365)).toIso8601String()
                    : g.horizon == '3Y'
                        ? now.add(const Duration(days: 1095)).toIso8601String()
                        : g.horizon == '5Y'
                            ? now
                                .add(const Duration(days: 1825))
                                .toIso8601String()
                            : now
                                .add(const Duration(days: 3650))
                                .toIso8601String(),
                linkedModule: g.linkedModule,
                measurableTarget: g.measurableTarget,
                createdAt: now,
                updatedAt: now,
              ))
          .toList();

      final todayDate = now.toIso8601String().split('T')[0];
      final initialDailyEntry = DailyEntry(
        id: _uuid.v4(),
        date: todayDate,
        hasHealthEntry: false,
        hasFinanceEntry: false,
        hasEducationEntry: false,
        hasLifeEntry: false,
        createdAt: now,
        updatedAt: now,
      );

      await _onboardingService.completeLifeOnboarding(
        lifeProfile: lifeProfile,
        settingsProfile: settingsProfile,
        goals: driftGoals,
        initialDailyEntry: initialDailyEntry,
      );

      state = state.copyWith(isSubmitting: false);
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: e.toString());
    }
  }
}

// ── Dependency Providers ──────────────────────────────────────────────

final lifeOnboardingProvider =
    StateNotifierProvider<LifeOnboardingNotifier, LifeOnboardingState>((ref) {
  final service = ref.watch(onboardingServiceProvider);
  return LifeOnboardingNotifier(service);
});
