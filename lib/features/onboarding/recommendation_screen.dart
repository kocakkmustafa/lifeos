import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/onboarding_recommender.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/onboarding/onboarding_providers.dart';
import 'package:lifeos/features/onboarding/presentation/providers/health_onboarding_provider.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/recommend` — "Senin için öneri": pick a focus area + time budget, get a
/// science-backed starter set (a seed program + routine shortlist) from the
/// pure [OnboardingRecommender], then one-tap add them. Closes the Day-1
/// "empty app" gap; reachable from the template library.
class RecommendationScreen extends ConsumerStatefulWidget {
  const RecommendationScreen({super.key});

  @override
  ConsumerState<RecommendationScreen> createState() =>
      _RecommendationScreenState();
}

class _RecommendationScreenState extends ConsumerState<RecommendationScreen> {
  static const _recommender = OnboardingRecommender();

  OnboardingFocus? _focus;
  int _minutes = 15;
  bool _structure = true;
  bool _adding = false;
  bool _seededFromOnboarding = false;

  @override
  void initState() {
    super.initState();
    // Pre-select the focus from the user's REAL onboarding answers so this
    // screen opens tuned instead of blank. Best-effort: silently leaves the
    // picker empty if onboarding state can't be read.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _seedFocusFromOnboarding(),
    );
  }

  Future<void> _seedFocusFromOnboarding() async {
    if (_focus != null) return; // respect an early manual pick
    try {
      final state = await ref.read(onboardingStateProvider.future);
      final active = <String>{
        for (final m in state.moduleStatuses.keys)
          if (state.isModuleActive(m)) m,
      };
      if (active.isEmpty) return;
      final health = ref.read(healthOnboardingProvider);
      final derived = focusFromOnboarding(
        activeModules: active,
        healthGoalType: health.goalType,
        sleepHoursPerNight: health.sleepHoursPerNight,
      );
      if (!mounted || _focus != null) return;
      setState(() {
        _focus = derived;
        _seededFromOnboarding = true;
      });
    } catch (_) {
      // Leave _focus null → the user picks a focus manually.
    }
  }

  // Identity is the [OnboardingFocus] enum (compared via `_focus == o.$1`);
  // only the displayed label is localized at build time.
  List<(OnboardingFocus, String, IconData)> _focusOptions(
    BuildContext context,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return [
      (
        OnboardingFocus.sleep,
        l10n.onboardingRecoFocusSleep,
        Icons.bedtime_outlined,
      ),
      (
        OnboardingFocus.fitness,
        l10n.onboardingRecoFocusFitness,
        Icons.fitness_center,
      ),
      (
        OnboardingFocus.mind,
        l10n.onboardingRecoFocusMind,
        Icons.self_improvement_outlined,
      ),
      (
        OnboardingFocus.learning,
        l10n.onboardingRecoFocusLearning,
        Icons.menu_book_outlined,
      ),
      (
        OnboardingFocus.nutrition,
        l10n.onboardingRecoFocusNutrition,
        Icons.restaurant_menu,
      ),
      (
        OnboardingFocus.newHabit,
        l10n.onboardingRecoFocusNewHabit,
        Icons.eco_outlined,
      ),
    ];
  }

  // Tanınan seed program kimlikleri — başlıkları render anında yerelleştirilir.
  static const _knownProgramIds = <String>{
    'seed.sleep-reset-7',
    'seed.morning-reset-21',
    'seed.habit-formation-66',
  };

  /// Stabil program kimliğini yerelleştirilmiş başlığa çevirir; tanınmıyorsa null.
  String? _programName(BuildContext context, String? id) {
    final l10n = AppLocalizations.of(context)!;
    switch (id) {
      case 'seed.sleep-reset-7':
        return l10n.onboardingRecoProgramSleepReset7;
      case 'seed.morning-reset-21':
        return l10n.onboardingRecoProgramMorningReset21;
      case 'seed.habit-formation-66':
        return l10n.onboardingRecoProgramHabit66;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rec = _focus == null
        ? null
        : _recommender.recommend(
            focus: _focus!,
            minutesPerDay: _minutes,
            prefersStructure: _structure,
          );
    final templates = rec == null
        ? const <PresetTemplate>[]
        : rec.templateIds
              .map(TemplateRegistry.byId)
              .whereType<PresetTemplate>()
              .toList();

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.onboardingRecoTopBar,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          Text(
            AppLocalizations.of(context)!.onboardingRecoTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context)!.onboardingRecoSubtitle,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space5),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in _focusOptions(context))
                _chip(
                  o.$2,
                  o.$3,
                  _focus == o.$1,
                  () => setState(() => _focus = o.$1),
                ),
            ],
          ),
          if (_seededFromOnboarding && _focus != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  size: 14,
                  color: LifePalette.of(context).accent,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.onboardingRecoSeededNote,
                    style: LifeType.caption(
                      context,
                    ).copyWith(color: LifePalette.of(context).accent),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: LifeTokens.space5),

          if (_focus != null) ...[
            Text(
              AppLocalizations.of(context)!.onboardingRecoDailyTimeLabel,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(
                  AppLocalizations.of(context)!.onboardingRecoTimeLow,
                  Icons.timer_outlined,
                  _minutes == 5,
                  () => setState(() => _minutes = 5),
                ),
                _chip(
                  AppLocalizations.of(context)!.onboardingRecoTimeMedium,
                  Icons.timer_outlined,
                  _minutes == 15,
                  () => setState(() => _minutes = 15),
                ),
                _chip(
                  AppLocalizations.of(context)!.onboardingRecoTimeHigh,
                  Icons.timer_outlined,
                  _minutes == 45,
                  () => setState(() => _minutes = 45),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _structure,
              onChanged: (v) => setState(() => _structure = v),
              activeThumbColor: LifePalette.of(context).accent,
              title: Text(
                AppLocalizations.of(context)!.onboardingRecoStructureTitle,
                style: LifeType.body(context),
              ),
              subtitle: Text(
                AppLocalizations.of(context)!.onboardingRecoStructureSubtitle,
                style: LifeType.caption(context),
              ),
            ),
            const SizedBox(height: LifeTokens.space5),
          ],

          if (rec != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: LifePalette.of(context).accent.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                border: Border.all(
                  color: LifePalette.of(context).accent.withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome_outlined,
                        size: 14,
                        color: LifePalette.of(context).accent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        AppLocalizations.of(context)!.onboardingRecoForYouLabel,
                        style: LifeType.sectionLabel(
                          context,
                        ).copyWith(color: LifePalette.of(context).accent),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    rec.rationale,
                    style: LifeType.body(context).copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: LifeTokens.space5),
            if (rec.programId != null &&
                _knownProgramIds.contains(rec.programId)) ...[
              Text(
                AppLocalizations.of(context)!.onboardingRecoProgramLabel,
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: 8),
              _itemTile(
                Icons.event_repeat,
                _programName(context, rec.programId)!,
                AppLocalizations.of(context)!.onboardingRecoProgramSubtitle,
              ),
              const SizedBox(height: LifeTokens.space5),
            ],
            if (templates.isNotEmpty) ...[
              Text(
                AppLocalizations.of(context)!.onboardingRecoRoutinesLabel,
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: 8),
              for (final t in templates)
                _itemTile(
                  t.icon,
                  t.title,
                  t.evidence?.level.label ?? t.domain.label,
                ),
              const SizedBox(height: LifeTokens.space5),
            ],
            ElevatedButton(
              onPressed: _adding ? null : () => _addAll(rec, templates),
              style: ElevatedButton.styleFrom(
                backgroundColor: LifePalette.of(context).accent,
                foregroundColor: LifePalette.of(context).bgPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _adding
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      AppLocalizations.of(context)!.onboardingRecoAddAllButton,
                      style: LifeType.body(context).copyWith(
                        color: LifePalette.of(context).bgPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ],
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _adding ? null : _skip,
              child: Text(
                AppLocalizations.of(context)!.onboardingRecoSkip,
                style: LifeType.body(
                  context,
                ).copyWith(color: LifePalette.of(context).inkSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Clean exit so a user routed here from onboarding is never trapped:
  /// pop back when opened as a sub-route (library), else land on /today.
  void _skip() {
    final router = GoRouter.of(context);
    if (context.canPop()) {
      router.pop();
    } else {
      router.go('/today');
    }
  }

  Widget _chip(String label, IconData icon, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? LifePalette.of(context).accent.withValues(alpha: 0.12)
              : LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? LifePalette.of(context).accent
                : LifePalette.of(context).line,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected
                  ? LifePalette.of(context).accent
                  : LifePalette.of(context).inkSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: LifeType.caption(context).copyWith(
                color: selected
                    ? LifePalette.of(context).accent
                    : LifePalette.of(context).inkSecondary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemTile(IconData icon, String title, String trailing) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: LifePalette.of(context).accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: LifeType.body(
                context,
              ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          Text(
            trailing,
            style: LifeType.caption(context).copyWith(
              fontSize: 12,
              color: LifePalette.of(context).inkTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addAll(
    OnboardingRecommendation rec,
    List<PresetTemplate> templates,
  ) async {
    if (_adding) return;
    setState(() => _adding = true);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final routineRepo = ref.read(routineRepositoryProvider);
    final programsRepo = ref.read(programsRepositoryProvider);
    var added = 0;
    try {
      for (final t in templates) {
        if (await routineRepo.ensureFromTemplate(t)) added++;
      }
      if (rec.programId != null) {
        await programsRepo.enroll(rec.programId!);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _adding = false);
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: LifePalette.of(context).danger,
          content: Text(AppLocalizations.of(context)!.onboardingRecoAddFailed),
        ),
      );
      return;
    }
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          rec.programId != null
              ? AppLocalizations.of(
                  context,
                )!.onboardingRecoAddedWithProgram(added)
              : AppLocalizations.of(
                  context,
                )!.onboardingRecoAddedRoutinesOnly(added),
        ),
      ),
    );
    router.go('/routines');
  }
}
