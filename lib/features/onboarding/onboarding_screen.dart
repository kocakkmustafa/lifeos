import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/models/identity_models.dart';
import 'package:lifeos/core/providers/identity_provider.dart';
import 'package:lifeos/features/onboarding/widgets/picker_widgets.dart';
import 'package:lifeos/features/onboarding/widgets/tag_input.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the state (UserIdentity)
    final identity = ref.watch(identityProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header with Progress
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: (_currentStep + 1) / 5,
                    backgroundColor: Colors.grey.shade100,
                    color: CupertinoColors.activeBlue,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Step ${_currentStep + 1} of 5',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentStep = i),
                children: [
                  _buildBiometricsStep(identity),
                  _buildHealthStep(identity),
                  _buildFitnessStep(identity),
                  _buildSleepStep(identity),
                  _buildGoalStep(identity),
                ],
              ),
            ),

            _buildFooter(),
          ],
        ),
      ),
    );
  }

  // Step 1: Biometrics (The Actor)
  Widget _buildBiometricsStep(UserIdentity identity) {
    return _stepWrapper(
      title: 'The Actor',
      subtitle: 'Your biometrics are the baseline for Gemini\'s calculations.',
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Gender Segmented Control
            CupertinoSlidingSegmentedControl<String>(
              groupValue: identity.biometrics.gender,
              children: const {
                'Male': Text('Male'),
                'Female': Text('Female'),
              },
              onValueChanged: (v) =>
                  ref.read(identityProvider.notifier).setBiometrics(gender: v),
            ),
            const SizedBox(height: 40),

            // Height Ruler
            Text('HEIGHT',
                style:
                    TextStyle(color: Colors.grey.shade500, letterSpacing: 1.2)),
            const SizedBox(height: 10),
            RulerPicker(
              value: identity.biometrics.height,
              min: 100,
              max: 250,
              unit: 'cm',
              onChanged: (v) =>
                  ref.read(identityProvider.notifier).setBiometrics(height: v),
            ),

            const SizedBox(height: 40),

            // Weight Ruler
            Text('WEIGHT',
                style:
                    TextStyle(color: Colors.grey.shade500, letterSpacing: 1.2)),
            const SizedBox(height: 10),
            RulerPicker(
              value: identity.biometrics.weight,
              min: 30,
              max: 200,
              unit: 'kg',
              onChanged: (v) =>
                  ref.read(identityProvider.notifier).setBiometrics(weight: v),
            ),

            const SizedBox(height: 40),
            // Age Slider (Simple)
            Text('AGE: ${identity.biometrics.age}',
                style: TextStyle(
                    color: Colors.grey.shade500,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.bold)),
            Slider(
              value: identity.biometrics.age.toDouble(),
              min: 10,
              max: 100,
              activeColor: CupertinoColors.activeBlue,
              onChanged: (v) => ref
                  .read(identityProvider.notifier)
                  .setBiometrics(age: v.toInt()),
            ),
          ],
        ),
      ),
    );
  }

  // Step 2: Health (The Engine)
  Widget _buildHealthStep(UserIdentity identity) {
    return _stepWrapper(
      title: 'The Engine',
      subtitle: 'Tell us about your internal machinery.',
      child: SingleChildScrollView(
        child: Column(
          children: [
            TagInput(
              label: 'Medical Conditions',
              tags: identity.health.conditions,
              onChanged: (tags) =>
                  ref.read(identityProvider.notifier).updateHealth(conds: tags),
            ),
            const SizedBox(height: 20),
            TagInput(
              label: 'Active Medications',
              tags: identity.health.medications,
              onChanged: (tags) =>
                  ref.read(identityProvider.notifier).updateHealth(meds: tags),
            ),
            const SizedBox(height: 20),
            TagInput(
              label: 'Supplements',
              tags: identity.health.supplements,
              onChanged: (tags) =>
                  ref.read(identityProvider.notifier).updateHealth(supps: tags),
            ),
            const SizedBox(height: 20),
            TagInput(
              label: 'Allergies',
              tags: identity.health.allergies,
              onChanged: (tags) =>
                  ref.read(identityProvider.notifier).updateHealth(alls: tags),
            ),
          ],
        ),
      ),
    );
  }

  // Step 3: Fitness (The Motion)
  Widget _buildFitnessStep(UserIdentity identity) {
    return _stepWrapper(
      title: 'The Motion',
      subtitle: 'Define your activity baseline.',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<ActivityLevel>(
              initialValue: identity.fitness.activityLevel,
              decoration: const InputDecoration(
                labelText: 'Activity Level',
                border: OutlineInputBorder(),
              ),
              items: ActivityLevel.values
                  .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text(e.name
                            .replaceAll('ActivityLevel.', '')
                            .replaceAllMapped(RegExp(r'([A-Z])'),
                                (match) => ' ${match.group(0)}')
                            .trim()),
                      ))
                  .toList(),
              onChanged: (v) =>
                  ref.read(identityProvider.notifier).setFitness(level: v),
            ),
            const SizedBox(height: 30),
            const Text('Workout Days',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: List.generate(7, (index) {
                final day = index + 1;
                final isSelected = identity.fitness.workoutDays.contains(day);
                final dayName = ['M', 'T', 'W', 'T', 'F', 'S', 'S'][index];
                return ChoiceChip(
                  label: Text(dayName),
                  selected: isSelected,
                  selectedColor: CupertinoColors.activeBlue,
                  labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black),
                  onSelected: (selected) {
                    final current =
                        List<int>.from(identity.fitness.workoutDays);
                    if (selected) {
                      current.add(day);
                    } else {
                      current.remove(day);
                    }
                    current.sort();
                    ref
                        .read(identityProvider.notifier)
                        .setFitness(days: current, workouts: current.length);
                  },
                );
              }),
            ),
            const SizedBox(height: 30),
            const Text('Preferences',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }

  // Step 4: Sleep (The Recharge)
  Widget _buildSleepStep(UserIdentity identity) {
    return _stepWrapper(
      title: 'The Recharge',
      subtitle: 'Quality sleep is the foundation of performance.',
      child: Column(
        children: [
          const SizedBox(height: 20),
          const Text('Target Sleep Duration',
              style: TextStyle(color: Colors.grey)),
          Text('${identity.sleep.targetSleepHours.toStringAsFixed(1)} hrs',
              style:
                  const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
          Slider(
            value: identity.sleep.targetSleepHours,
            min: 4,
            max: 12,
            divisions: 16,
            onChanged: (v) =>
                ref.read(identityProvider.notifier).setSleep(target: v),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  const Text('Bedtime',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TimeWheelPicker(
                    time: identity.sleep.typicalBedtime,
                    onTimeChanged: (t) =>
                        ref.read(identityProvider.notifier).setSleep(bed: t),
                  ),
                ],
              ),
              Column(
                children: [
                  const Text('Wake Up',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TimeWheelPicker(
                    time: identity.sleep.typicalWakeTime,
                    onTimeChanged: (t) =>
                        ref.read(identityProvider.notifier).setSleep(wake: t),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Step 5: Goal (The North Star)
  Widget _buildGoalStep(UserIdentity identity) {
    // Need BMR and TDEE dynamically.
    // UserIdentity doesn't carry them directly in Hive model, but we can helper calc them or use calculatedTargets
    // ACTUALLY, calculatedTargets has dailyCalories.
    // BMR/TDEE are derived.
    final bmr = identity.biometrics.calculateBMR();
    final tdee = bmr * identity.fitness.activityFactor;

    return _stepWrapper(
      title: 'The North Star',
      subtitle: 'Where do you want to go?',
      child: SingleChildScrollView(
        child: Column(
          children: [
            ...GoalType.values.map((g) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Card(
                    elevation: identity.fitness.goalType == g ? 4 : 0,
                    color: identity.fitness.goalType == g
                        ? Colors.blue.shade50
                        : Colors.grey.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: identity.fitness.goalType == g
                          ? const BorderSide(color: Colors.blue, width: 2)
                          : BorderSide.none,
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      title: Text(g.name.toUpperCase(),
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18)),
                      subtitle: Text(_getGoalDescription(g)),
                      trailing: identity.fitness.goalType == g
                          ? const Icon(Icons.check_circle,
                              color: Colors.blue, size: 30)
                          : null,
                      onTap: () => ref
                          .read(identityProvider.notifier)
                          .setFitness(goal: g),
                    ),
                  ),
                )),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text('YOUR DAILY FUEL',
                      style:
                          TextStyle(color: Colors.white70, letterSpacing: 2)),
                  const SizedBox(height: 10),
                  Text(
                    '${identity.calculatedTargets.dailyCalories} kcal',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 42,
                        fontWeight: FontWeight.bold),
                  ),
                  const Divider(color: Colors.white24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statItem('BMR', '${bmr.round()}'),
                      _statItem('TDEE', '${tdee.round()}'),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  String _getGoalDescription(GoalType type) {
    switch (type) {
      case GoalType.lose:
        return 'Deficit for fat loss while preserving muscle.';
      case GoalType.gain:
        return 'Surplus for maximum muscle hypertrophy.';
      case GoalType.maintain:
        return 'Performance optimization and maintenance.';
    }
  }

  Widget _stepWrapper(
      {required String title,
      required String subtitle,
      required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -1)),
          const SizedBox(height: 8),
          Text(subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 32),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            TextButton(
              onPressed: () => _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.ease),
              child: const Text('Back',
                  style: TextStyle(fontSize: 16, color: Colors.grey)),
            )
          else
            const SizedBox(width: 60),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: CupertinoColors.activeBlue,
              foregroundColor: Colors.white,
              minimumSize: const Size(140, 56),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 4,
            ),
            onPressed: _handleNext,
            child: Text(
              _currentStep == 4 ? 'Initialize LifeOS' : 'Next',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleNext() async {
    if (_currentStep < 4) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 300), curve: Curves.ease);
    } else {
      // Finalize
      await ref.read(identityProvider.notifier).saveIdentity();
      if (mounted) {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/today');
        }
      }
    }
  }
}
