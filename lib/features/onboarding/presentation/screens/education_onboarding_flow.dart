import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Material;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/onboarding/widgets/tag_input.dart';

import 'package:lifeos/features/onboarding/presentation/providers/education_onboarding_provider.dart';

class AppTheme {
  static const Color backgroundDark = Color(0xFF0F1115);
  static const Color surfaceDark = Color(0xFF1A1D24);
  static const Color primaryLight = Color(0xFF457AED);
}

class EducationOnboardingFlow extends ConsumerStatefulWidget {
  const EducationOnboardingFlow({super.key});

  @override
  ConsumerState<EducationOnboardingFlow> createState() =>
      _EducationOnboardingFlowState();
}

class _EducationOnboardingFlowState
    extends ConsumerState<EducationOnboardingFlow> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(educationOnboardingProvider);
    final notifier = ref.read(educationOnboardingProvider.notifier);

    return Material(
      color: AppTheme.backgroundDark,
      child: CupertinoPageScaffold(
        backgroundColor: AppTheme.backgroundDark,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppTheme.backgroundDark.withValues(alpha: 0.8),
          middle: const Text('Education Setup',
              style: TextStyle(color: CupertinoColors.white)),
          leading: _currentPage > 0
              ? CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _prevPage,
                  child: const Icon(CupertinoIcons.back,
                      color: AppTheme.primaryLight),
                )
              : null,
          trailing: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: () {
              // Skip flow — go directly to Education Dashboard
              context.go('/education');
            },
            child: const Text('Skip',
                style: TextStyle(color: CupertinoColors.systemGrey)),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Progress Bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: List.generate(5, (index) {
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 2.0),
                        height: 4,
                        decoration: BoxDecoration(
                          color: index <= _currentPage
                              ? AppTheme.primaryLight
                              : AppTheme.surfaceDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (idx) {
                    setState(() => _currentPage = idx);
                  },
                  children: [
                    _buildStep1Profile(state, notifier),
                    _buildStep2Items(state, notifier),
                    _buildStep3Availability(state, notifier),
                    _buildStep4Schedule(state, notifier),
                    _buildStep5Review(state, notifier, context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1Profile(
      EducationOnboardingState state, EducationOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Current Focus',
      subtitle: 'What is your primary education or career goal right now?',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSegmentedControl(
            options: ['university', 'exam', 'career-switch', 'skill-building'],
            currentValue: state.primaryFocus,
            onChanged: (val) => notifier.setProfile(
                val, state.interestTags, state.weeklyTargetHours),
          ),
          const SizedBox(height: 24),
          const Text('Interest Tags',
              style: TextStyle(color: CupertinoColors.white, fontSize: 16)),
          const SizedBox(height: 8),
          TagInput(
            label: 'Interest Tags',
            tags: state.interestTags,
            onChanged: (tags) => notifier.setProfile(
                state.primaryFocus ?? 'university',
                tags,
                state.weeklyTargetHours),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Weekly Target',
                  style: TextStyle(color: CupertinoColors.white, fontSize: 16)),
              Text('${state.weeklyTargetHours.toStringAsFixed(1)} hours',
                  style: const TextStyle(
                      color: AppTheme.primaryLight,
                      fontSize: 16,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          CupertinoSlider(
            value: state.weeklyTargetHours,
            min: 1.0,
            max: 40.0,
            divisions: 39,
            activeColor: AppTheme.primaryLight,
            onChanged: (val) => notifier.setProfile(
                state.primaryFocus ?? 'university', state.interestTags, val),
          ),
        ],
      ),
      onNext: state.primaryFocus != null ? _nextPage : null,
    );
  }

  Widget _buildStep2Items(
      EducationOnboardingState state, EducationOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Study Subjects',
      subtitle:
          'Add the courses, books, or projects you are currently tackling.',
      content: Column(
        children: [
          ...state.courses.map((c) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: const TextStyle(
                                  color: CupertinoColors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16)),
                          const SizedBox(height: 4),
                          Text(c.type,
                              style: const TextStyle(
                                  color: CupertinoColors.systemGrey,
                                  fontSize: 14)),
                        ],
                      ),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => notifier.removeCourse(c.id),
                      child: const Icon(CupertinoIcons.delete,
                          color: CupertinoColors.destructiveRed),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 16),
          CupertinoButton(
            color: AppTheme.surfaceDark,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.add, color: AppTheme.primaryLight),
                SizedBox(width: 8),
                Text('Add Subject',
                    style: TextStyle(color: AppTheme.primaryLight)),
              ],
            ),
            onPressed: () {
              // Show dialog to add course
              _showAddCourseDialog(context, notifier);
            },
          ),
        ],
      ),
      onNext: state.courses.isNotEmpty ? _nextPage : null,
    );
  }

  Widget _buildStep3Availability(
      EducationOnboardingState state, EducationOnboardingNotifier notifier) {
    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return _WizardPage(
      title: 'Weekly Availability',
      subtitle: 'Which days are you available to study?',
      content: Column(
        children: days.map((day) {
          final isSelected = state.availableDays.contains(day);
          return GestureDetector(
            onTap: () => notifier.toggleAvailableDay(day),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.primaryLight.withValues(alpha: 0.2)
                    : AppTheme.surfaceDark,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color:
                      isSelected ? AppTheme.primaryLight : AppTheme.surfaceDark,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(day,
                      style: const TextStyle(color: CupertinoColors.white)),
                  if (isSelected)
                    const Icon(CupertinoIcons.check_mark,
                        color: AppTheme.primaryLight),
                ],
              ),
            ),
          );
        }).toList(),
      ),
      onNext: state.availableDays.isNotEmpty ? _nextPage : null,
    );
  }

  Widget _buildStep4Schedule(
      EducationOnboardingState state, EducationOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Schedule Builder',
      subtitle: 'We distributed your weekly minutes evenly. Adjust if needed.',
      content: state.studyProgram.isEmpty
          ? const Center(
              child: Text('No schedule generated.',
                  style: TextStyle(color: CupertinoColors.systemGrey)))
          : Column(
              children: state.studyProgram.entries
                  .where((entry) => state.courses.any((c) => c.id == entry.key))
                  .map((entry) {
                final course =
                    state.courses.firstWhere((c) => c.id == entry.key);
                return Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(course.name,
                          style: const TextStyle(
                              color: AppTheme.primaryLight,
                              fontWeight: FontWeight.bold,
                              fontSize: 18)),
                      const SizedBox(height: 12),
                      ...entry.value.entries.map((dayEntry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(dayEntry.key,
                                  style: const TextStyle(
                                      color: CupertinoColors.white)),
                              Row(
                                children: [
                                  Text('${dayEntry.value} min',
                                      style: const TextStyle(
                                          color: CupertinoColors.systemGrey)),
                                  const SizedBox(width: 8),
                                  CupertinoButton(
                                    padding: EdgeInsets.zero,
                                    child: const Icon(
                                        CupertinoIcons.minus_circle,
                                        size: 20),
                                    onPressed: () =>
                                        notifier.updateScheduleMinutes(
                                            course.id,
                                            dayEntry.key,
                                            dayEntry.value - 10),
                                  ),
                                  CupertinoButton(
                                    padding: EdgeInsets.zero,
                                    child: const Icon(
                                        CupertinoIcons.add_circled,
                                        size: 20),
                                    onPressed: () =>
                                        notifier.updateScheduleMinutes(
                                            course.id,
                                            dayEntry.key,
                                            dayEntry.value + 10),
                                  ),
                                ],
                              )
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                );
              }).toList(),
            ),
      onNext: _nextPage,
    );
  }

  Widget _buildStep5Review(EducationOnboardingState state,
      EducationOnboardingNotifier notifier, BuildContext context) {
    return _WizardPage(
      title: 'Review & Build',
      subtitle: 'Your education environment is ready.',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ReviewItem(label: 'Focus', value: state.primaryFocus ?? ''),
          _ReviewItem(
              label: 'Weekly Target',
              value: '${state.weeklyTargetHours.toStringAsFixed(1)} h'),
          _ReviewItem(
              label: 'Active Subjects', value: '${state.courses.length} items'),
          const SizedBox(height: 24),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(state.error!,
                  style:
                      const TextStyle(color: CupertinoColors.destructiveRed)),
            ),
        ],
      ),
      onNext: state.isSubmitting
          ? null
          : () async {
              await notifier.submit();
              if (!context.mounted) return;
              if (ref.read(educationOnboardingProvider).error == null) {
                context.go('/education');
              }
            },
      nextLabel: state.isSubmitting ? 'Building...' : 'Finish Onboarding',
    );
  }

  Widget _buildSegmentedControl({
    required List<String> options,
    required String? currentValue,
    required Function(String) onChanged,
  }) {
    return Column(
      children: options.map((opt) {
        final isSelected = opt == currentValue;
        return GestureDetector(
          onTap: () => onChanged(opt),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryLight : AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              opt.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color:
                    isSelected ? CupertinoColors.black : CupertinoColors.white,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _showAddCourseDialog(
      BuildContext context, EducationOnboardingNotifier notifier) {
    String name = '';
    String type = 'school_course';

    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Add Subject'),
        content: Column(
          children: [
            const SizedBox(height: 16),
            CupertinoTextField(
              placeholder: 'E.g. Calculus 101, Python Bootcamp',
              onChanged: (val) => name = val,
              style: const TextStyle(color: CupertinoColors.black),
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(ctx),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('Add'),
            onPressed: () {
              if (name.isNotEmpty) {
                notifier.addCourse(name: name, type: type);
                Navigator.pop(ctx);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _WizardPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget content;
  final VoidCallback? onNext;
  final String nextLabel;

  const _WizardPage({
    required this.title,
    required this.subtitle,
    required this.content,
    this.onNext,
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
              style: const TextStyle(
                  color: CupertinoColors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle,
              style: const TextStyle(
                  color: CupertinoColors.systemGrey, fontSize: 16)),
          const SizedBox(height: 32),
          Expanded(
            child: SingleChildScrollView(
              child: content,
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: CupertinoButton(
              color: AppTheme.primaryLight,
              onPressed: onNext,
              child: Text(nextLabel,
                  style: const TextStyle(
                      color: CupertinoColors.black,
                      fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final String label;
  final String value;
  const _ReviewItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: CupertinoColors.systemGrey, fontSize: 16)),
          Text(value,
              style: const TextStyle(
                  color: CupertinoColors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
