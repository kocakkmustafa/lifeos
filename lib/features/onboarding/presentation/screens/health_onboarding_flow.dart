// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/onboarding/presentation/providers/health_onboarding_provider.dart';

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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(healthOnboardingProvider);
    final notifier = ref.read(healthOnboardingProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Identity'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Kapat',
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
      title: 'Basic Information',
      description: 'We need this to compute your BMR and TDEE accurately.',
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
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Please fill all fields')));
        }
      },
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('Male'),
                  value: true,
                  groupValue: _isMale,
                  onChanged: (v) => setState(() => _isMale = v!),
                ),
              ),
              Expanded(
                child: RadioListTile<bool>(
                  title: const Text('Female'),
                  value: false,
                  groupValue: _isMale,
                  onChanged: (v) => setState(() => _isMale = v!),
                ),
              ),
            ],
          ),
          TextField(
              controller: _ageCtrl,
              decoration: const InputDecoration(labelText: 'Age'),
              keyboardType: TextInputType.number),
          TextField(
              controller: _heightCtrl,
              decoration: const InputDecoration(labelText: 'Height (cm)'),
              keyboardType: TextInputType.number),
          TextField(
              controller: _weightCtrl,
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              keyboardType: TextInputType.number),
        ],
      ),
    );
  }

  // ── 2. Medical ───────────────────────────────────────────────────────────
  Widget _buildStep2Medical(HealthOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Medical History',
      description: 'Any active illnesses, allergies, or medications?',
      onBack: _prevPage,
      onNext: () {
        // We'll skip complex list builders for MVP UI speed and just advance
        notifier.setMedical(illnesses: [], medications: [], allergies: []);
        _nextPage();
      },
      child: const Center(child: Text('Add Medical Items (Optional)')),
    );
  }

  // ── 3. Goal ──────────────────────────────────────────────────────────────
  Widget _buildStep3Goal(
      HealthOnboardingNotifier notifier, String? currentGoal) {
    final goals = ['Cut', 'Bulk', 'Maintain', 'Recomposition'];
    return _WizardPage(
      title: 'Primary Goal',
      description: 'What are you trying to achieve?',
      onBack: _prevPage,
      onNext: currentGoal == null ? null : _nextPage,
      child: Column(
        children: goals.map((g) {
          return RadioListTile<String>(
            title: Text(g),
            value: g.toLowerCase(),
            groupValue: currentGoal?.toLowerCase(),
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
      title: 'Activity Level',
      description: 'How active are you on average?',
      onBack: _prevPage,
      onNext: () {
        notifier.setActivityFactor(_activityFactor);
        _nextPage();
      },
      child: Column(
        children: [
          RadioListTile<double>(
              title: const Text('Sedentary (1.2)'),
              value: 1.2,
              groupValue: _activityFactor,
              onChanged: (v) => setState(() => _activityFactor = v!)),
          RadioListTile<double>(
              title: const Text('Light (1.375)'),
              value: 1.375,
              groupValue: _activityFactor,
              onChanged: (v) => setState(() => _activityFactor = v!)),
          RadioListTile<double>(
              title: const Text('Moderate (1.55)'),
              value: 1.55,
              groupValue: _activityFactor,
              onChanged: (v) => setState(() => _activityFactor = v!)),
          RadioListTile<double>(
              title: const Text('Active (1.725)'),
              value: 1.725,
              groupValue: _activityFactor,
              onChanged: (v) => setState(() => _activityFactor = v!)),
        ],
      ),
    );
  }

  // ── 5. Diet Pref ─────────────────────────────────────────────────────────
  Widget _buildStep5DietPref(HealthOnboardingNotifier notifier, String? pref) {
    final prefs = ['Balanced', 'High Protein', 'Low Carb'];
    return _WizardPage(
      title: 'Diet Preference',
      description: 'How do you prefer your macronutrients distributed?',
      onBack: _prevPage,
      onNext: pref == null ? null : _nextPage,
      child: Column(
        children: prefs
            .map((p) => RadioListTile<String>(
                  title: Text(p),
                  value: p.toLowerCase(),
                  groupValue: pref?.toLowerCase(),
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
      title: 'Workout Structure',
      description: 'Define your weekly training split.',
      onBack: _prevPage,
      onNext: () {
        notifier.setWorkoutStructure(
            splitType: split ?? 'Push/Pull/Legs', weeklyFrequency: freq ?? 4);
        _nextPage();
      },
      child: const Center(
          child: Text('Draft Split Config... Select Next for now.')),
    );
  }

  // ── 7. Exercise Builder ──────────────────────────────────────────────────
  Widget _buildStep7ExerciseBuilder(HealthOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Exercise Builder',
      description: 'Select your specific exercises per day.',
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
      child: const Center(
          child: Text('Build routine... Select Next to skip to Cardio')),
    );
  }

  // ── 8. Cardio ────────────────────────────────────────────────────────────
  Widget _buildStep8Cardio(HealthOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Cardio Target',
      description: 'Target minutes per week.',
      onBack: _prevPage,
      onNext: () {
        final val = int.tryParse(_cardioCtrl.text) ?? 0;
        notifier.setCardio(val);
        _nextPage();
      },
      child: TextField(
          controller: _cardioCtrl,
          decoration: const InputDecoration(labelText: 'Minutes / Week'),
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
      title: 'Hydration Target',
      description: 'We suggest 35ml per kg of bodyweight.',
      onBack: _prevPage,
      onNext: () {
        final val = int.tryParse(_hydrationCtrl.text) ?? 2000;
        notifier.setHydration(val);
        _nextPage();
      },
      child: TextField(
          controller: _hydrationCtrl,
          decoration:
              const InputDecoration(labelText: 'Ml / Day', suffixText: 'ml'),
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
      title: 'Sleep Target',
      description: 'Aim for 7-9 hours per night.',
      onBack: _prevPage,
      onNext: () {
        final val = double.tryParse(_sleepCtrl.text) ?? 8.0;
        notifier.setSleep(val);
        _nextPage();
      },
      child: TextField(
          controller: _sleepCtrl,
          decoration:
              const InputDecoration(labelText: 'Hours', suffixText: 'hrs'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true)),
    );
  }

  // ── 11. Final Submit ─────────────────────────────────────────────────────
  Widget _buildStep11FinalSubmit(
      HealthOnboardingState state, HealthOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Review & Build Engine',
      description: 'Here are your calculated baselines.',
      onBack: _prevPage,
      onNext: state.isSubmitting
          ? null
          : () async {
              await notifier.submit();
              if (mounted && state.error == null) {
                context.go('/health'); // Navigate to health dashboard
              }
            },
      nextLabel: state.isSubmitting ? 'Building...' : 'Complete Onboarding',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.error != null)
            Text(state.error!, style: const TextStyle(color: Colors.red)),
          Text('BMR: ${state.bmr?.toStringAsFixed(0)} kcal'),
          Text('TDEE: ${state.tdee?.toStringAsFixed(0)} kcal'),
          const Divider(),
          Text('Goal: ${state.goalType?.toUpperCase()}'),
          Text(
              'Target Calories: ${state.targetCalories?.toStringAsFixed(0)} kcal'),
          Text('Protein: ${state.targetProteinG}g'),
          Text('Fats: ${state.targetFatsG}g'),
          Text('Carbs: ${state.targetCarbsG}g'),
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
    this.nextLabel = 'Next',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(description,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: Colors.grey)),
          const SizedBox(height: 32),
          Expanded(child: SingleChildScrollView(child: child)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (canGoBack)
                TextButton(onPressed: onBack, child: const Text('Back'))
              else
                const SizedBox.shrink(),
              FilledButton(
                onPressed: onNext,
                child: Text(nextLabel),
              ),
            ],
          )
        ],
      ),
    );
  }
}
