import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/onboarding/presentation/providers/life_onboarding_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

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

  static const _identityTags = [
    'Disiplinli',
    'Finansal Bağımsız',
    'Formda',
    'Sakin',
    'Stratejik',
    'Derin Düşünen',
    'Lider',
    'Üretken',
    'Dayanıklı',
    'Odaklı',
    'Empatik',
    'Hırslı',
  ];

  // Persisted alignment-rule keys (stored via setAlignmentRule). Display labels
  // are resolved per-locale by [_alignmentRuleLabel].
  static const _alignmentRuleKeys = [
    'minimum_1_critical_task',
    '3_productive_hours',
    'follow_routine',
    'custom',
  ];

  String _alignmentRuleLabel(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context)!;
    switch (key) {
      case 'minimum_1_critical_task':
        return l10n.onboardingFlowLifeAlignmentMinTask;
      case '3_productive_hours':
        return l10n.onboardingFlowLifeAlignmentProductiveHours;
      case 'follow_routine':
        return l10n.onboardingFlowLifeAlignmentFollowRoutine;
      case 'custom':
        return l10n.onboardingFlowLifeAlignmentCustom;
      default:
        return key;
    }
  }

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
      backgroundColor: LifeTokens.bgPrimary,
      appBar: AppBar(
        backgroundColor: LifeTokens.bgPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: LifeTokens.bgPrimary,
        title: Text(AppLocalizations.of(context)!.onboardingFlowLifeAppBarTitle,
            style: LifeType.h2(context)),
        leading: _currentPage > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new,
                    size: 18, color: LifeTokens.inkPrimary),
                onPressed: _prevPage,
              )
            : null,
        actions: [
          TextButton(
            onPressed: () => context.go('/life-dashboard'),
            child: Text(
              AppLocalizations.of(context)!.onboardingFlowSkip,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkSecondary,
              ),
            ),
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
                                  ? LifeTokens.accent
                                  : LifeTokens.bgInset,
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
      title: AppLocalizations.of(context)!.onboardingFlowLifeIdentityTitle,
      subtitle: AppLocalizations.of(context)!.onboardingFlowLifeIdentitySubtitle,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _identityCtrl,
            maxLines: 3,
            cursorColor: LifeTokens.accent,
            style: LifeType.body(context),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!
                  .onboardingFlowLifeIdentityHint,
              hintStyle: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkTertiary,
              ),
              filled: true,
              fillColor: LifeTokens.bgInset,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                borderSide: const BorderSide(color: LifeTokens.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                borderSide: const BorderSide(color: LifeTokens.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                borderSide: const BorderSide(color: LifeTokens.accent),
              ),
            ),
            onChanged: (val) => notifier.setIdentity(val, state.identityTags),
          ),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context)!.onboardingFlowLifeIdentityTagsLabel,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _identityTags.map((tag) {
              final selected = state.identityTags.contains(tag);
              return GestureDetector(
                onTap: () => notifier.toggleTag(tag),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected
                        ? LifeTokens.accentSoft
                        : LifeTokens.bgElevated,
                    borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
                    border: Border.all(
                        color: selected ? LifeTokens.accent : LifeTokens.line),
                  ),
                  child: Text(
                    tag,
                    style: LifeType.body(context).copyWith(
                      fontSize: 13,
                      color: selected
                          ? LifeTokens.accent
                          : LifeTokens.inkSecondary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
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

  // Presentation-only labels. The map KEYS stay English because they
  // are persisted (jsonEncode(domainWeights)) and read by the provider.
  String _domainLabel(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context)!;
    switch (key) {
      case 'Health':
        return l10n.onboardingFlowLifeDomainHealth;
      case 'Finance':
        return l10n.onboardingFlowLifeDomainFinance;
      case 'Education':
        return l10n.onboardingFlowLifeDomainEducation;
      case 'Relationships':
        return l10n.onboardingFlowLifeDomainRelationships;
      case 'Mindset':
        return l10n.onboardingFlowLifeDomainMindset;
      case 'Freedom':
        return l10n.onboardingFlowLifeDomainFreedom;
      default:
        return key;
    }
  }

  Widget _buildStep2Domains(
      LifeOnboardingState state, LifeOnboardingNotifier notifier) {
    final domains = state.domainWeights.entries.toList();
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingFlowLifeDomainTitle,
      subtitle: AppLocalizations.of(context)!.onboardingFlowLifeDomainSubtitle,
      content: Column(
        children: domains.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                SizedBox(
                  width: 110,
                  child: Text(_domainLabel(context, entry.key),
                      style:
                          LifeType.body(context).copyWith(fontSize: 14)),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: LifeTokens.accent,
                      inactiveTrackColor: LifeTokens.bgInset,
                      thumbColor: LifeTokens.accent,
                      overlayColor: LifeTokens.accent.withValues(alpha: 0.15),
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
                    style: LifeType.numInline(context).copyWith(
                      color: LifeTokens.accent,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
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
      title: AppLocalizations.of(context)!.onboardingFlowLifeVisionTitle,
      subtitle: AppLocalizations.of(context)!.onboardingFlowLifeVisionSubtitle,
      content: Column(
        children: [
          ...state.goals.map((g) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: LifeTokens.bgElevated,
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  border: Border.all(color: LifeTokens.line),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: LifeTokens.accentSoft,
                        borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
                      ),
                      child: Text(g.horizon,
                          style: LifeType.numCaption(context).copyWith(
                            color: LifeTokens.accent,
                            fontWeight: FontWeight.w600,
                          )),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(g.title,
                              style: LifeType.body(context).copyWith(
                                fontWeight: FontWeight.w600,
                              )),
                          if (g.measurableTarget.isNotEmpty)
                            Text(g.measurableTarget,
                                style: LifeType.caption(context)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close,
                          color: LifeTokens.inkTertiary, size: 18),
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
              icon: const Icon(Icons.add, size: 16, color: LifeTokens.accent),
              label: Text(AppLocalizations.of(context)!.onboardingFlowLifeAddGoal,
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    color: LifeTokens.accent,
                    fontWeight: FontWeight.w500,
                  )),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: LifeTokens.accent),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(LifeTokens.radiusCard)),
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

    InputDecoration dialogField(String label, {String? hint}) =>
        InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: LifeType.body(context).copyWith(
            fontSize: 14,
            color: LifeTokens.inkSecondary,
          ),
          hintStyle: LifeType.body(context).copyWith(
            fontSize: 13,
            color: LifeTokens.inkTertiary,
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

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: LifeTokens.bgPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          ),
          title: Text(AppLocalizations.of(context)!.onboardingFlowLifeAddGoal,
              style: LifeType.h2(ctx)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedHorizon,
                  dropdownColor: LifeTokens.bgElevated,
                  style: LifeType.body(ctx),
                  decoration: dialogField(AppLocalizations.of(context)!
                      .onboardingFlowLifeGoalHorizonLabel),
                  items: ['1Y', '3Y', '5Y', '10Y']
                      .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                      .toList(),
                  onChanged: (val) =>
                      setDialogState(() => _selectedHorizon = val ?? '1Y'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _goalTitleCtrl,
                  cursorColor: LifeTokens.accent,
                  style: LifeType.body(ctx),
                  decoration: dialogField(AppLocalizations.of(context)!
                      .onboardingFlowLifeGoalTitleLabel),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _goalTargetCtrl,
                  cursorColor: LifeTokens.accent,
                  style: LifeType.body(ctx),
                  decoration: dialogField(
                      AppLocalizations.of(context)!
                          .onboardingFlowLifeGoalTargetLabel,
                      hint: AppLocalizations.of(context)!
                          .onboardingFlowLifeGoalTargetHint),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(AppLocalizations.of(context)!.onboardingFlowCancel,
                    style: LifeType.body(ctx).copyWith(
                      fontSize: 14,
                      color: LifeTokens.inkSecondary,
                    ))),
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
              style: FilledButton.styleFrom(
                backgroundColor: LifeTokens.accent,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              child: Text(AppLocalizations.of(context)!.onboardingFlowAdd),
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
      title: AppLocalizations.of(context)!.onboardingFlowLifeDirectionTitle,
      subtitle:
          AppLocalizations.of(context)!.onboardingFlowLifeDirectionSubtitle,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
              AppLocalizations.of(context)!.onboardingFlowLifePrimaryFocusLabel,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 8),
          TextField(
            controller: _focusCtrl,
            maxLines: 2,
            cursorColor: LifeTokens.accent,
            style: LifeType.body(context),
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!
                  .onboardingFlowLifePrimaryFocusHint,
              hintStyle: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkTertiary,
              ),
              filled: true,
              fillColor: LifeTokens.bgInset,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  borderSide: const BorderSide(color: LifeTokens.line)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  borderSide: const BorderSide(color: LifeTokens.line)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  borderSide: const BorderSide(color: LifeTokens.accent)),
            ),
            onChanged: (val) =>
                notifier.setStrategicDirection(val, _changeCtrl.text),
          ),
          const SizedBox(height: 24),
          Text(AppLocalizations.of(context)!.onboardingFlowLifeChangeLabel,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 8),
          TextField(
            controller: _changeCtrl,
            maxLines: 2,
            cursorColor: LifeTokens.accent,
            style: LifeType.body(context),
            decoration: InputDecoration(
              hintText:
                  AppLocalizations.of(context)!.onboardingFlowLifeChangeHint,
              hintStyle: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkTertiary,
              ),
              filled: true,
              fillColor: LifeTokens.bgInset,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  borderSide: const BorderSide(color: LifeTokens.line)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  borderSide: const BorderSide(color: LifeTokens.line)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  borderSide: const BorderSide(color: LifeTokens.accent)),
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
      title: AppLocalizations.of(context)!.onboardingFlowLifeAlignmentTitle,
      subtitle:
          AppLocalizations.of(context)!.onboardingFlowLifeAlignmentSubtitle,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ..._alignmentRuleKeys.map((ruleKey) {
            final selected = state.alignmentRule == ruleKey;
            return GestureDetector(
              onTap: () => notifier.setAlignmentRule(ruleKey),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: selected
                      ? LifeTokens.accentSoft
                      : LifeTokens.bgElevated,
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  border: Border.all(
                      color: selected ? LifeTokens.accent : LifeTokens.line),
                ),
                child: Text(
                  _alignmentRuleLabel(context, ruleKey),
                  style: LifeType.body(context).copyWith(
                    color:
                        selected ? LifeTokens.accent : LifeTokens.inkPrimary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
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
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    color: LifeTokens.danger,
                  )),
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
                  SnackBar(
                      content: Text(AppLocalizations.of(context)!
                          .onboardingSetupFailed(e))),
                );
              }
            },
      nextLabel: state.isSubmitting
          ? AppLocalizations.of(context)!.onboardingFlowBuilding
          : AppLocalizations.of(context)!.onboardingFlowLifeFinishButton,
    );
  }
}

// ── Shared wizard page widget ─────────────────────────────────────────

class _WizardPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget content;
  final VoidCallback? onNext;
  final String? nextLabel;

  const _WizardPage({
    required this.title,
    required this.subtitle,
    required this.content,
    this.onNext,
    this.nextLabel,
  });

  @override
  Widget build(BuildContext context) {
    final label = nextLabel ?? AppLocalizations.of(context)!.onboardingFlowNext;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: LifeType.h1(context)),
          const SizedBox(height: 8),
          Text(subtitle, style: LifeType.caption(context)),
          const SizedBox(height: 28),
          Expanded(child: SingleChildScrollView(child: content)),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                backgroundColor: LifeTokens.accent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: LifeTokens.bgInset,
                disabledForegroundColor: LifeTokens.inkTertiary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(LifeTokens.radiusCard)),
              ),
              child: Text(label,
                  style: LifeType.body(context).copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color:
                        onNext == null ? LifeTokens.inkTertiary : Colors.white,
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
