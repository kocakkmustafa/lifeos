import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/onboarding/presentation/providers/life_onboarding_provider.dart';

class LifeOnboardingFlow extends ConsumerStatefulWidget {
  const LifeOnboardingFlow({super.key});

  @override
  ConsumerState<LifeOnboardingFlow> createState() => _LifeOnboardingFlowState();
}

class _LifeOnboardingFlowState extends ConsumerState<LifeOnboardingFlow> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  static const _totalSteps = 5;

  // Controllers for text fields
  final _identityCtrl = TextEditingController();
  final _focusCtrl = TextEditingController();
  final _changeCtrl = TextEditingController();

  // Goal entry controllers
  final _goalTitleCtrl = TextEditingController();
  final _goalDescCtrl = TextEditingController();
  final _goalTargetCtrl = TextEditingController();
  String _selectedHorizon = '1Y';

  static const _bgColor = Color(0xFF0F1115);
  static const _surfaceColor = Color(0xFF1A1D24);
  static const _accentColor = Color(0xFFA159D7);

  static const _identityTags = [
    'Disciplined',
    'Financially Independent',
    'Fit',
    'Calm',
    'Strategic',
    'Deep Thinker',
    'Leader',
    'Creator',
    'Resilient',
    'Focused',
    'Empathetic',
    'Ambitious',
  ];

  static const _alignmentRules = {
    'minimum_1_critical_task': 'Complete at least 1 critical task',
    '3_productive_hours': 'Log 3+ productive hours',
    'follow_routine': 'Follow my daily routine',
    'custom': 'Custom rule',
  };

  void _nextPage() {
    if (_currentPage < _totalSteps - 1) {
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
  void dispose() {
    _pageController.dispose();
    _identityCtrl.dispose();
    _focusCtrl.dispose();
    _changeCtrl.dispose();
    _goalTitleCtrl.dispose();
    _goalDescCtrl.dispose();
    _goalTargetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(lifeOnboardingProvider);
    final notifier = ref.read(lifeOnboardingProvider.notifier);

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        elevation: 0,
        title: const Text('Life Setup', style: TextStyle(color: Colors.white)),
        leading: _currentPage > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: _accentColor),
                tooltip: 'Geri',
                onPressed: _prevPage,
              )
            : null,
        actions: [
          TextButton(
            onPressed: () => context.go('/life-dashboard'),
            child: const Text('Skip', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: List.generate(
                    _totalSteps,
                    (i) => Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            height: 4,
                            decoration: BoxDecoration(
                              color: i <= _currentPage
                                  ? _accentColor
                                  : _surfaceColor.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        )),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                children: [
                  _buildStep1Identity(state, notifier),
                  _buildStep2Domains(state, notifier),
                  _buildStep3Vision(state, notifier),
                  _buildStep4Direction(state, notifier),
                  _buildStep5Alignment(state, notifier, context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── STEP 1: Identity ──────────────────────────────────────────────

  Widget _buildStep1Identity(
      LifeOnboardingState state, LifeOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Who Do You Want to Become?',
      subtitle: 'Define the person you are building towards.',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _identityCtrl,
            maxLines: 3,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText:
                  'e.g. A disciplined, financially independent creator who lives on their own terms.',
              hintStyle: TextStyle(color: Colors.grey.shade600),
              filled: true,
              fillColor: _surfaceColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (val) => notifier.setIdentity(val, state.identityTags),
          ),
          const SizedBox(height: 24),
          const Text('Identity Tags',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _identityTags.map((tag) {
              final selected = state.identityTags.contains(tag);
              return FilterChip(
                label: Text(tag),
                selected: selected,
                onSelected: (_) => notifier.toggleTag(tag),
                selectedColor: _accentColor.withValues(alpha: 0.3),
                backgroundColor: _surfaceColor,
                labelStyle:
                    TextStyle(color: selected ? _accentColor : Colors.white70),
                checkmarkColor: _accentColor,
                side: BorderSide(
                    color: selected ? _accentColor : Colors.transparent),
              );
            }).toList(),
          ),
        ],
      ),
      onNext: _identityCtrl.text.isNotEmpty || state.identityTags.isNotEmpty
          ? _nextPage
          : null,
    );
  }

  // ── STEP 2: Domain Priorities ─────────────────────────────────────

  Widget _buildStep2Domains(
      LifeOnboardingState state, LifeOnboardingNotifier notifier) {
    final domains = state.domainWeights.entries.toList();
    return _WizardPage(
      title: 'Life Priorities',
      subtitle: 'Rate the importance of each domain in your life (1–5).',
      content: Column(
        children: domains.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  child: Text(entry.key,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 15)),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: _accentColor,
                      inactiveTrackColor: _surfaceColor,
                      thumbColor: _accentColor,
                      overlayColor: _accentColor.withValues(alpha: 0.2),
                    ),
                    child: Slider(
                      value: entry.value.toDouble(),
                      min: 1,
                      max: 5,
                      divisions: 4,
                      label: entry.value.toString(),
                      onChanged: (val) =>
                          notifier.setDomainWeight(entry.key, val.toInt()),
                    ),
                  ),
                ),
                SizedBox(
                  width: 28,
                  child: Text(
                    entry.value.toString(),
                    style: const TextStyle(
                        color: _accentColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
      onNext: _nextPage,
    );
  }

  // ── STEP 3: Long-Term Vision ──────────────────────────────────────

  Widget _buildStep3Vision(
      LifeOnboardingState state, LifeOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Long-Term Vision',
      subtitle: 'Add goals across different time horizons.',
      content: Column(
        children: [
          ...state.goals.map((g) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _surfaceColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _accentColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(g.horizon,
                          style: const TextStyle(
                              color: _accentColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g.title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600)),
                          if (g.measurableTarget.isNotEmpty)
                            Text(g.measurableTarget,
                                style: TextStyle(
                                    color: Colors.grey.shade500, fontSize: 12)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon:
                          const Icon(Icons.close, color: Colors.grey, size: 18),
                      tooltip: 'Kaldır',
                      onPressed: () => notifier.removeGoal(g.id),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showAddGoalDialog(notifier),
              icon: const Icon(Icons.add, color: _accentColor),
              label:
                  const Text('Add Goal', style: TextStyle(color: _accentColor)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: _accentColor),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
      onNext: state.goals.isNotEmpty ? _nextPage : null,
    );
  }

  void _showAddGoalDialog(LifeOnboardingNotifier notifier) {
    _goalTitleCtrl.clear();
    _goalDescCtrl.clear();
    _goalTargetCtrl.clear();
    _selectedHorizon = '1Y';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: _surfaceColor,
          title: const Text('Add Goal', style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedHorizon,
                  dropdownColor: _surfaceColor,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Horizon',
                    labelStyle: TextStyle(color: Colors.grey.shade500),
                    filled: true,
                    fillColor: _bgColor,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none),
                  ),
                  items: ['1Y', '3Y', '5Y', '10Y']
                      .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                      .toList(),
                  onChanged: (val) =>
                      setDialogState(() => _selectedHorizon = val ?? '1Y'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _goalTitleCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Title',
                    labelStyle: TextStyle(color: Colors.grey.shade500),
                    filled: true,
                    fillColor: _bgColor,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _goalTargetCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Measurable Target',
                    hintText: 'e.g. \$100k net worth',
                    hintStyle: TextStyle(color: Colors.grey.shade700),
                    labelStyle: TextStyle(color: Colors.grey.shade500),
                    filled: true,
                    fillColor: _bgColor,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child:
                    const Text('Cancel', style: TextStyle(color: Colors.grey))),
            FilledButton(
              onPressed: () {
                if (_goalTitleCtrl.text.isNotEmpty) {
                  notifier.addGoal(GoalDraft(
                    horizon: _selectedHorizon,
                    title: _goalTitleCtrl.text,
                    description: _goalDescCtrl.text,
                    measurableTarget: _goalTargetCtrl.text,
                  ));
                  Navigator.pop(ctx);
                }
              },
              style: FilledButton.styleFrom(backgroundColor: _accentColor),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  // ── STEP 4: Strategic Direction ───────────────────────────────────

  Widget _buildStep4Direction(
      LifeOnboardingState state, LifeOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Strategic Direction',
      subtitle: 'What guides your decisions this year?',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Primary Focus This Year',
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          TextField(
            controller: _focusCtrl,
            maxLines: 2,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'e.g. Build financial independence through my startup',
              hintStyle: TextStyle(color: Colors.grey.shade700),
              filled: true,
              fillColor: _surfaceColor,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
            onChanged: (val) =>
                notifier.setStrategicDirection(val, _changeCtrl.text),
          ),
          const SizedBox(height: 24),
          const Text('What Must Change',
              style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          TextField(
            controller: _changeCtrl,
            maxLines: 2,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'e.g. Stop procrastinating on deep work sessions',
              hintStyle: TextStyle(color: Colors.grey.shade700),
              filled: true,
              fillColor: _surfaceColor,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
            onChanged: (val) =>
                notifier.setStrategicDirection(_focusCtrl.text, val),
          ),
        ],
      ),
      onNext: _focusCtrl.text.isNotEmpty ? _nextPage : null,
    );
  }

  // ── STEP 5: Alignment Rule + Review ───────────────────────────────

  Widget _buildStep5Alignment(LifeOnboardingState state,
      LifeOnboardingNotifier notifier, BuildContext context) {
    return _WizardPage(
      title: 'Alignment Rule',
      subtitle: 'When should a day count as aligned with your goals?',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ..._alignmentRules.entries.map((entry) {
            final selected = state.alignmentRule == entry.key;
            return GestureDetector(
              onTap: () => notifier.setAlignmentRule(entry.key),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: selected
                      ? _accentColor.withValues(alpha: 0.15)
                      : _surfaceColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: selected ? _accentColor : Colors.transparent),
                ),
                child: Text(
                  entry.value,
                  style: TextStyle(
                    color: selected ? _accentColor : Colors.white70,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 24),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(state.error!,
                  style: const TextStyle(color: Colors.redAccent)),
            ),
        ],
      ),
      onNext: state.isSubmitting
          ? null
          : () async {
              try {
                await notifier.submit();
                if (!context.mounted) return;
                final s = ref.read(lifeOnboardingProvider);
                if (s.error == null) {
                  context.go('/life-dashboard');
                }
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Setup failed: $e')),
                );
              }
            },
      nextLabel: state.isSubmitting ? 'Building...' : 'Finish Life Setup',
    );
  }
}

// ── Shared wizard page widget ─────────────────────────────────────────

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
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15)),
          const SizedBox(height: 28),
          Expanded(child: SingleChildScrollView(child: content)),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFA159D7),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(nextLabel,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
