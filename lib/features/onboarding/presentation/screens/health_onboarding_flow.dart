// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/onboarding/presentation/providers/health_onboarding_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class HealthOnboardingFlow extends ConsumerStatefulWidget {
  const HealthOnboardingFlow({super.key});

  @override
  ConsumerState<HealthOnboardingFlow> createState() =>
      _HealthOnboardingFlowState();
}

class _HealthOnboardingFlowState extends ConsumerState<HealthOnboardingFlow> {
  final PageController _pageController = PageController();

  // Step 1 Controllers
  final _ageCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  bool _isMale = true;

  // Step 4 Controller
  double _activityFactor = 1.2;

  // Step 8, 9, 10
  final _cardioCtrl = TextEditingController();
  final _hydrationCtrl = TextEditingController();
  final _sleepCtrl = TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _ageCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _cardioCtrl.dispose();
    _hydrationCtrl.dispose();
    _sleepCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    _pageController.nextPage(
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  void _prevPage() {
    _pageController.previousPage(
        duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
  }

  // Warm-paper styled input decoration, matching the rest of the app.
  InputDecoration _fieldDecoration(String label, {String? suffix}) {
    return InputDecoration(
      labelText: label,
      suffixText: suffix,
      labelStyle: LifeType.body(context).copyWith(
        fontSize: 14,
        color: LifeTokens.inkSecondary,
      ),
      filled: true,
      fillColor: LifeTokens.bgInset,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: const BorderSide(color: LifeTokens.line)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: const BorderSide(color: LifeTokens.line)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: const BorderSide(color: LifeTokens.accent)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(healthOnboardingProvider);
    final notifier = ref.read(healthOnboardingProvider.notifier);

    return Scaffold(
      backgroundColor: LifeTokens.bgPrimary,
      appBar: AppBar(
        backgroundColor: LifeTokens.bgPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: LifeTokens.bgPrimary,
        title: Text(AppLocalizations.of(context)!.onboardingHealthAppBarTitle,
            style: LifeType.h2(context)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: LifeTokens.inkPrimary),
          onPressed: () => context.pop(),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(), // Force using buttons
        children: [
          _buildStep1BasicInfo(notifier),
          _buildStep2Medical(notifier),
          _buildStep3Goal(notifier, state.goalType),
          _buildStep4Activity(notifier),
          _buildStep5DietPref(notifier, state.dietPreference),
          _buildStep6WorkoutConfig(
              notifier, state.splitType, state.weeklyFrequency),
          _buildStep7ExerciseBuilder(notifier),
          _buildStep8Cardio(notifier),
          _buildStep9Hydration(notifier, state.hydrationMlPerDay),
          _buildStep10Sleep(notifier, state.sleepHoursPerNight),
          _buildStep11FinalSubmit(state, notifier),
        ],
      ),
    );
  }

  // ── 1. Basic Info ────────────────────────────────────────────────────────
  Widget _buildStep1BasicInfo(HealthOnboardingNotifier notifier) {
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingHealthStep1Title,
      description: AppLocalizations.of(context)!.onboardingHealthStep1Desc,
      canGoBack: false,
      onNext: () {
        final age = int.tryParse(_ageCtrl.text);
        final h = double.tryParse(_heightCtrl.text);
        final w = double.tryParse(_weightCtrl.text);
        if (age != null && h != null && w != null) {
          notifier.setBasicInfo(
              age: age, isMale: _isMale, heightCm: h, weightKg: w);
          _nextPage();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(
                  AppLocalizations.of(context)!.onboardingHealthFillAllError)));
        }
      },
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: RadioListTile<bool>(
                  title: Text(
                      AppLocalizations.of(context)!.onboardingHealthGenderMale,
                      style: LifeType.body(context)),
                  value: true,
                  groupValue: _isMale,
                  activeColor: LifeTokens.accent,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => setState(() => _isMale = v!),
                ),
              ),
              Expanded(
                child: RadioListTile<bool>(
                  title: Text(
                      AppLocalizations.of(context)!.onboardingHealthGenderFemale,
                      style: LifeType.body(context)),
                  value: false,
                  groupValue: _isMale,
                  activeColor: LifeTokens.accent,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) => setState(() => _isMale = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
              controller: _ageCtrl,
              cursorColor: LifeTokens.accent,
              style: LifeType.body(context),
              decoration: _fieldDecoration(
                  AppLocalizations.of(context)!.onboardingHealthFieldAge),
              keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(
              controller: _heightCtrl,
              cursorColor: LifeTokens.accent,
              style: LifeType.body(context),
              decoration: _fieldDecoration(
                  AppLocalizations.of(context)!.onboardingHealthFieldHeight,
                  suffix: 'cm'),
              keyboardType: TextInputType.number),
          const SizedBox(height: 12),
          TextField(
              controller: _weightCtrl,
              cursorColor: LifeTokens.accent,
              style: LifeType.body(context),
              decoration: _fieldDecoration(
                  AppLocalizations.of(context)!.onboardingHealthFieldWeight,
                  suffix: 'kg'),
              keyboardType: TextInputType.number),
        ],
      ),
    );
  }

  // ── 2. Medical ───────────────────────────────────────────────────────────
  Widget _buildStep2Medical(HealthOnboardingNotifier notifier) {
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingHealthStep2Title,
      description: AppLocalizations.of(context)!.onboardingHealthStep2Desc,
      onBack: _prevPage,
      onNext: () {
        // We'll skip complex list builders for MVP UI speed and just advance
        notifier.setMedical(illnesses: [], medications: [], allergies: []);
        _nextPage();
      },
      child: Center(
          child: Text(
              AppLocalizations.of(context)!.onboardingHealthAddMedicalItem,
              style: LifeType.caption(context))),
    );
  }

  // ── 3. Goal ──────────────────────────────────────────────────────────────
  Widget _buildStep3Goal(
      HealthOnboardingNotifier notifier, String? currentGoal) {
    final l10n = AppLocalizations.of(context)!;
    final goals = [
      ('Cut', l10n.onboardingHealthGoalCut),
      ('Bulk', l10n.onboardingHealthGoalBulk),
      ('Maintain', l10n.onboardingHealthGoalMaintain),
      ('Recomposition', l10n.onboardingHealthGoalRecomp),
    ];
    return _WizardPage(
      title: l10n.onboardingHealthStep3Title,
      description: l10n.onboardingHealthStep3Desc,
      onBack: _prevPage,
      onNext: currentGoal == null ? null : _nextPage,
      child: Column(
        children: goals.map((g) {
          return RadioListTile<String>(
            title: Text(g.$2, style: LifeType.body(context)),
            value: g.$1.toLowerCase(),
            groupValue: currentGoal?.toLowerCase(),
            activeColor: LifeTokens.accent,
            contentPadding: EdgeInsets.zero,
            onChanged: (v) {
              if (v != null) {
                notifier.setGoalType(v);
              }
            },
          );
        }).toList(),
      ),
    );
  }

  // ── 4. Activity ──────────────────────────────────────────────────────────
  Widget _buildStep4Activity(HealthOnboardingNotifier notifier) {
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingHealthStep4Title,
      description: AppLocalizations.of(context)!.onboardingHealthStep4Desc,
      onBack: _prevPage,
      onNext: () {
        notifier.setActivityFactor(_activityFactor);
        _nextPage();
      },
      child: Column(
        children: [
          RadioListTile<double>(
              title: Text(
                  AppLocalizations.of(context)!
                      .onboardingHealthActivitySedentary,
                  style: LifeType.body(context)),
              value: 1.2,
              groupValue: _activityFactor,
              activeColor: LifeTokens.accent,
              contentPadding: EdgeInsets.zero,
              onChanged: (v) => setState(() => _activityFactor = v!)),
          RadioListTile<double>(
              title: Text(
                  AppLocalizations.of(context)!.onboardingHealthActivityLight,
                  style: LifeType.body(context)),
              value: 1.375,
              groupValue: _activityFactor,
              activeColor: LifeTokens.accent,
              contentPadding: EdgeInsets.zero,
              onChanged: (v) => setState(() => _activityFactor = v!)),
          RadioListTile<double>(
              title: Text(
                  AppLocalizations.of(context)!.onboardingHealthActivityModerate,
                  style: LifeType.body(context)),
              value: 1.55,
              groupValue: _activityFactor,
              activeColor: LifeTokens.accent,
              contentPadding: EdgeInsets.zero,
              onChanged: (v) => setState(() => _activityFactor = v!)),
          RadioListTile<double>(
              title: Text(
                  AppLocalizations.of(context)!.onboardingHealthActivityActive,
                  style: LifeType.body(context)),
              value: 1.725,
              groupValue: _activityFactor,
              activeColor: LifeTokens.accent,
              contentPadding: EdgeInsets.zero,
              onChanged: (v) => setState(() => _activityFactor = v!)),
        ],
      ),
    );
  }

  // ── 5. Diet Pref ─────────────────────────────────────────────────────────
  Widget _buildStep5DietPref(HealthOnboardingNotifier notifier, String? pref) {
    final l10n = AppLocalizations.of(context)!;
    final prefs = [
      ('Balanced', l10n.onboardingHealthDietBalanced),
      ('High Protein', l10n.onboardingHealthDietHighProtein),
      ('Low Carb', l10n.onboardingHealthDietLowCarb),
    ];
    return _WizardPage(
      title: l10n.onboardingHealthStep5Title,
      description: l10n.onboardingHealthStep5Desc,
      onBack: _prevPage,
      onNext: pref == null ? null : _nextPage,
      child: Column(
        children: prefs
            .map((p) => RadioListTile<String>(
                  title: Text(p.$2, style: LifeType.body(context)),
                  value: p.$1.toLowerCase(),
                  groupValue: pref?.toLowerCase(),
                  activeColor: LifeTokens.accent,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (v) {
                    if (v != null) notifier.setDietPreference(v);
                  },
                ))
            .toList(),
      ),
    );
  }

  // ── 6. Workout Config ────────────────────────────────────────────────────
  Widget _buildStep6WorkoutConfig(
      HealthOnboardingNotifier notifier, String? split, int? freq) {
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingHealthStep6Title,
      description: AppLocalizations.of(context)!.onboardingHealthStep6Desc,
      onBack: _prevPage,
      onNext: () {
        notifier.setWorkoutStructure(
            splitType: split ?? 'Push/Pull/Legs', weeklyFrequency: freq ?? 4);
        _nextPage();
      },
      child: Center(
          child: Text(
              AppLocalizations.of(context)!.onboardingHealthStep6Placeholder,
              style: LifeType.caption(context))),
    );
  }

  // ── 7. Exercise Builder ──────────────────────────────────────────────────
  Widget _buildStep7ExerciseBuilder(HealthOnboardingNotifier notifier) {
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingHealthStep7Title,
      description: AppLocalizations.of(context)!.onboardingHealthStep7Desc,
      onBack: _prevPage,
      onNext: () {
        // Skip for MVP, assume default list mapped
        notifier.setWorkoutExercises({
          'Day 1': [
            {
              'muscleGroup': 'Chest',
              'exerciseName': 'Bench Press',
              'sets': 3,
              'reps': '8-10'
            }
          ]
        });
        _nextPage();
      },
      child: Center(
          child: Text(
              AppLocalizations.of(context)!.onboardingHealthStep7Placeholder,
              style: LifeType.caption(context))),
    );
  }

  // ── 8. Cardio ────────────────────────────────────────────────────────────
  Widget _buildStep8Cardio(HealthOnboardingNotifier notifier) {
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingHealthStep8Title,
      description: AppLocalizations.of(context)!.onboardingHealthStep8Desc,
      onBack: _prevPage,
      onNext: () {
        final val = int.tryParse(_cardioCtrl.text) ?? 0;
        notifier.setCardio(val);
        _nextPage();
      },
      child: TextField(
          controller: _cardioCtrl,
          cursorColor: LifeTokens.accent,
          style: LifeType.body(context),
          decoration: _fieldDecoration(
              AppLocalizations.of(context)!.onboardingHealthFieldMinPerWeek),
          keyboardType: TextInputType.number),
    );
  }

  // ── 9. Hydration ─────────────────────────────────────────────────────────
  Widget _buildStep9Hydration(
      HealthOnboardingNotifier notifier, int? recommendedMl) {
    if (_hydrationCtrl.text.isEmpty && recommendedMl != null) {
      _hydrationCtrl.text = recommendedMl.toString();
    }
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingHealthStep9Title,
      description: AppLocalizations.of(context)!.onboardingHealthStep9Desc,
      onBack: _prevPage,
      onNext: () {
        final val = int.tryParse(_hydrationCtrl.text) ?? 2000;
        notifier.setHydration(val);
        _nextPage();
      },
      child: TextField(
          controller: _hydrationCtrl,
          cursorColor: LifeTokens.accent,
          style: LifeType.body(context),
          decoration: _fieldDecoration(
              AppLocalizations.of(context)!.onboardingHealthFieldMlPerDay,
              suffix: 'ml'),
          keyboardType: TextInputType.number),
    );
  }

  // ── 10. Sleep ────────────────────────────────────────────────────────────
  Widget _buildStep10Sleep(
      HealthOnboardingNotifier notifier, double? recommendedHours) {
    if (_sleepCtrl.text.isEmpty && recommendedHours != null) {
      _sleepCtrl.text = recommendedHours.toString();
    }
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingHealthStep10Title,
      description: AppLocalizations.of(context)!.onboardingHealthStep10Desc,
      onBack: _prevPage,
      onNext: () {
        final val = double.tryParse(_sleepCtrl.text) ?? 8.0;
        notifier.setSleep(val);
        _nextPage();
      },
      child: TextField(
          controller: _sleepCtrl,
          cursorColor: LifeTokens.accent,
          style: LifeType.body(context),
          decoration: _fieldDecoration(
              AppLocalizations.of(context)!.onboardingHealthFieldHours,
              suffix: 'saat'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true)),
    );
  }

  // ── 11. Final Submit ─────────────────────────────────────────────────────
  Widget _buildStep11FinalSubmit(
      HealthOnboardingState state, HealthOnboardingNotifier notifier) {
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingHealthStep11Title,
      description: AppLocalizations.of(context)!.onboardingHealthStep11Desc,
      onBack: _prevPage,
      onNext: state.isSubmitting
          ? null
          : () async {
              await notifier.submit();
              if (mounted && state.error == null) {
                context.go('/health'); // Navigate to health dashboard
              }
            },
      nextLabel: state.isSubmitting
          ? AppLocalizations.of(context)!.onboardingHealthSubmitBuilding
          : AppLocalizations.of(context)!.onboardingHealthSubmitButton,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(state.error!,
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    color: LifeTokens.danger,
                  )),
            ),
          _buildSummaryRow('BMR', '${state.bmr?.toStringAsFixed(0)} kcal'),
          _buildSummaryRow('TDEE', '${state.tdee?.toStringAsFixed(0)} kcal'),
          const Divider(color: LifeTokens.line, height: 28),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingHealthSummaryGoal,
              state.goalType?.toUpperCase() ?? ''),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingHealthSummaryTargetCalories,
              '${state.targetCalories?.toStringAsFixed(0)} kcal'),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingHealthSummaryProtein,
              '${state.targetProteinG}g'),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingHealthSummaryFat,
              '${state.targetFatsG}g'),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingHealthSummaryCarbs,
              '${state.targetCarbsG}g'),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkSecondary,
              )),
          Text(value,
              style: LifeType.numInline(context).copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }
}

// ── Helper ────────────────────────────────────────────────────────────────

class _WizardPage extends StatelessWidget {
  final String title;
  final String description;
  final Widget child;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final bool canGoBack;
  final String nextLabel;

  const _WizardPage({
    required this.title,
    required this.description,
    required this.child,
    this.onBack,
    this.onNext,
    this.canGoBack = true,
    this.nextLabel = 'İleri',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: LifeType.h1(context)),
          const SizedBox(height: 8),
          Text(description, style: LifeType.caption(context)),
          const SizedBox(height: 32),
          Expanded(child: SingleChildScrollView(child: child)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (canGoBack)
                TextButton(
                    onPressed: onBack,
                    style: TextButton.styleFrom(
                      foregroundColor: LifeTokens.inkSecondary,
                    ),
                    child: Text(AppLocalizations.of(context)!.onboardingWizardBack,
                        style: LifeType.body(context).copyWith(
                          fontSize: 14,
                          color: LifeTokens.inkSecondary,
                        )))
              else
                const SizedBox.shrink(),
              FilledButton(
                onPressed: onNext,
                style: FilledButton.styleFrom(
                  backgroundColor: LifeTokens.accent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: LifeTokens.bgInset,
                  disabledForegroundColor: LifeTokens.inkTertiary,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(LifeTokens.radiusCard)),
                ),
                child: Text(nextLabel,
                    style: LifeType.body(context).copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color:
                          onNext == null ? LifeTokens.inkTertiary : Colors.white,
                    )),
              ),
            ],
          )
        ],
      ),
    );
  }
}
