import 'dart:async' show unawaited;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/models/identity_models.dart';
import 'package:lifeos/core/providers/identity_provider.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/domain/identity_brain_seeder.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/onboarding/widgets/claude_design.dart';
import 'package:lifeos/features/onboarding/widgets/dosed_tag_input.dart';
import 'package:lifeos/features/onboarding/widgets/numeric_field.dart';
import 'package:lifeos/features/onboarding/widgets/tag_input.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Five-step onboarding flow.
///
/// Rewritten end-to-end against the Claude Design V2 spec:
/// warm paper background, serif headings, mono numerics, terracotta accent
/// only on CTAs. No glassmorphism, no shadow-heavy cards.
///
/// Pickers, sliders, and tag entry get a deliberate make-over:
///   * `NumericField` replaces the cramped Cupertino wheel rulers — gives the
///     user a wide slider, +/- buttons, direct text input, and a kg ↔ lb /
///     cm ↔ ft unit toggle.
///   * `DosedTagInput` captures medication and supplement dose + frequency
///     (e.g. "Vitamin D · 1000 IU · daily").
///   * The sleep step uses `Expanded` columns for bedtime / wake-up so
///     `CupertinoDatePicker` is properly constrained — no more
///     `RIGHT OVERFLOWED` red banner.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  static const int _stepCount = 5;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final identity = ref.watch(identityProvider);
    return Scaffold(
      backgroundColor: ClaudeDesign.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            _ProgressHeader(step: _currentStep, total: _stepCount),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentStep = i),
                children: [
                  _BiometricsStep(identity: identity, ref: ref),
                  _HealthStep(identity: identity, ref: ref),
                  _MotionStep(identity: identity, ref: ref),
                  _RechargeStep(identity: identity, ref: ref),
                  _NorthStarStep(identity: identity, ref: ref),
                ],
              ),
            ),
            _Footer(
              currentStep: _currentStep,
              totalSteps: _stepCount,
              onBack: _currentStep == 0
                  ? null
                  : () => _pageController.previousPage(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut),
              onNext: () => _handleNext(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleNext() async {
    if (_currentStep < _stepCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
      return;
    }
    // Onay akışı: Privacy/Terms/AI onayı son adımda.
    // Skip consent dialog in debug/screenshot mode.
    final consent = kDebugMode ? true : await _showConsentDialog(context);
    if (consent != true) return;
    await ref.read(identityProvider.notifier).saveIdentity();
    // Beyin köprüsü (herkese ulaşır): kimlik profilini — yaş/cinsiyet/biyometri/
    // uyku/aktivite/hastalık/ilaç — beyne tohumla. Kararlı `idn:` id'leri →
    // idempotent (brain-setup'ta yeniden tohumlansa da çakışmaz). ASLA patlamaz.
    // ARKA PLANDA koşar — navigasyonu BEKLETMEZ: iOS sim'de tohumlama sırasında
    // tetiklenen Gemma indirme kickoff'u onboarding'i kilitliyordu (sim-doğrulandı).
    // Hücreler idempotent olduğundan yarıda kalsa bile tekrar tohumlama güvenli.
    try {
      final brain = ref.read(brainServiceProvider);
      final cells =
          seedCellsFromIdentity(ref.read(identityProvider), now: DateTime.now());
      unawaited(() async {
        try {
          for (final cell in cells) {
            await brain.repo.upsertCell(cell);
            await brain.indexAndLink(cell); // model yoksa güvenli no-op
          }
        } catch (_) {
          // beyin tohumlama onboarding'i ASLA bloklamaz
        }
      }());
    } catch (_) {
      // beyin tohumlama onboarding'i ASLA bloklamaz
    }
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      // First-run completion → tailored starter set (Day-1 empty-app gap).
      // /recommend seeds the focus from these onboarding answers and offers a
      // one-tap add; it always has a "Şimdilik geç" exit to /today.
      context.go('/recommend');
    }
  }

  /// Kullanıcıdan onboarding'in sonunda Gizlilik, Kullanım Koşulları ve
  /// AI veri kullanımı için açık onay alır. Apple Kasım 2025 kuralı +
  /// KVKK / GDPR uyumluluğu için zorunlu.
  Future<bool?> _showConsentDialog(BuildContext context) async {
    bool privacy = false;
    bool terms = false;
    bool ai = false;
    bool sync = false;
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: ClaudeDesign.bgPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(AppLocalizations.of(context)!.onboardingConsentDialogTitle,
              style: ClaudeDesign.h2(ctx)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.onboardingConsentIntro,
                  style: ClaudeDesign.body(ctx).copyWith(fontSize: 14),
                ),
                const SizedBox(height: 14),
                _ConsentCheck(
                  value: privacy,
                  onChanged: (v) => setState(() => privacy = v ?? false),
                  title: AppLocalizations.of(context)!
                      .onboardingConsentPrivacyTitle,
                  link:
                      AppLocalizations.of(context)!.onboardingConsentPrivacyLink,
                  onLink: () => context.push('/legal/privacy'),
                ),
                _ConsentCheck(
                  value: terms,
                  onChanged: (v) => setState(() => terms = v ?? false),
                  title:
                      AppLocalizations.of(context)!.onboardingConsentTermsTitle,
                  link: AppLocalizations.of(context)!.onboardingConsentTermsLink,
                  onLink: () => context.push('/legal/terms'),
                ),
                _ConsentCheck(
                  value: ai,
                  onChanged: (v) => setState(() => ai = v ?? false),
                  title: AppLocalizations.of(context)!.onboardingConsentAiTitle,
                  hint: AppLocalizations.of(context)!.onboardingConsentAiHint,
                ),
                _ConsentCheck(
                  value: sync,
                  onChanged: (v) => setState(() => sync = v ?? false),
                  title: AppLocalizations.of(context)!.onboardingConsentSyncTitle,
                  hint: AppLocalizations.of(context)!.onboardingConsentSyncHint,
                  optional: true,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(AppLocalizations.of(context)!.onboardingConsentCancelButton),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    (privacy && terms) ? ClaudeDesign.accent : ClaudeDesign.line,
                foregroundColor: ClaudeDesign.bgPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: (privacy && terms)
                  ? () => Navigator.pop(ctx, true)
                  : null,
              child: Text(AppLocalizations.of(context)!.onboardingConsentConfirmButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsentCheck extends StatelessWidget {
  final bool value;
  final ValueChanged<bool?> onChanged;
  final String title;
  final String? link;
  final VoidCallback? onLink;
  final String? hint;
  final bool optional;

  const _ConsentCheck({
    required this.value,
    required this.onChanged,
    required this.title,
    this.link,
    this.onLink,
    this.hint,
    this.optional = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: value,
                onChanged: onChanged,
                activeColor: ClaudeDesign.accent,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    optional
                        ? '$title ${AppLocalizations.of(context)!.onboardingOptionalSuffix}'
                        : title,
                    style: ClaudeDesign.body(context).copyWith(fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
          if (link != null && onLink != null)
            Padding(
              padding: const EdgeInsets.only(left: 48, top: 2),
              child: InkWell(
                onTap: onLink,
                child: Text(
                  link!,
                  style: ClaudeDesign.body(context).copyWith(
                    fontSize: 12,
                    color: ClaudeDesign.accent,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(left: 48, top: 2),
              child: Text(
                hint!,
                style: ClaudeDesign.caption(context).copyWith(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Layout helpers ──────────────────────────────────────────────────

class _ProgressHeader extends StatelessWidget {
  final int step;
  final int total;
  const _ProgressHeader({required this.step, required this.total});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: (step + 1) / total,
              backgroundColor: ClaudeDesign.bgInset,
              color: ClaudeDesign.accent,
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.center,
            child: Text(
              AppLocalizations.of(context)!.onboardingStepOf(step + 1, total),
              style: ClaudeDesign.sectionLabel(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _StepShell({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: ClaudeDesign.h1(context)),
          const SizedBox(height: 8),
          Text(subtitle, style: ClaudeDesign.caption(context)),
          const SizedBox(height: 28),
          child,
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final VoidCallback? onBack;
  final VoidCallback onNext;

  const _Footer({
    required this.currentStep,
    required this.totalSteps,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isLast = currentStep == totalSteps - 1;
    return Container(
      decoration: const BoxDecoration(
        color: ClaudeDesign.bgPrimary,
        border: Border(top: BorderSide(color: ClaudeDesign.line)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: onBack,
            style: TextButton.styleFrom(
              foregroundColor: ClaudeDesign.inkSecondary,
              minimumSize: const Size(72, 48),
            ),
            child: Text(onBack == null ? '' : loc.onboardingBack),
          ),
          FilledButton(
            onPressed: onNext,
            style: FilledButton.styleFrom(
              backgroundColor: ClaudeDesign.accent,
              foregroundColor: LifeTokens.onAccent,
              minimumSize: const Size(160, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w600),
            ),
            child: Text(
                isLast ? loc.onboardingInitialize : loc.onboardingContinue),
          ),
        ],
      ),
    );
  }
}

// ── Step 1 · The Actor (biometrics) ─────────────────────────────────

class _BiometricsStep extends StatelessWidget {
  final UserIdentity identity;
  final WidgetRef ref;
  const _BiometricsStep({required this.identity, required this.ref});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final bio = identity.biometrics;
    return _StepShell(
      title: loc.onboardingStepActorTitle,
      subtitle: loc.onboardingStepActorSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(loc.onboardingGenderLabel,
              style: ClaudeDesign.sectionLabel(context)),
          const SizedBox(height: 10),
          CupertinoSlidingSegmentedControl<String>(
            groupValue: bio.gender,
            backgroundColor: ClaudeDesign.bgInset,
            thumbColor: ClaudeDesign.bgPrimary,
            // Keys stay 'Male'/'Female' — stored values the BMR formula
            // depends on; only the visible labels are localized.
            children: {
              'Male': _segLabel(context, loc.onboardingGenderMale),
              'Female': _segLabel(context, loc.onboardingGenderFemale),
            },
            onValueChanged: (v) {
              if (v != null) {
                ref.read(identityProvider.notifier).setBiometrics(gender: v);
              }
            },
          ),
          const SizedBox(height: 28),
          NumericField(
            label: loc.onboardingAgeLabel,
            value: bio.age.toDouble(),
            units: [
              NumericUnit.identity(
                label: loc.onboardingUnitYears,
                min: 13,
                max: 100,
                step: 1,
              ),
            ],
            onChanged: (v) => ref
                .read(identityProvider.notifier)
                .setBiometrics(age: v.round()),
          ),
          const SizedBox(height: 28),
          NumericField(
            label: loc.onboardingHeightLabel,
            value: bio.height,
            units: [
              NumericUnit.identity(
                label: loc.onboardingUnitCm,
                min: 120,
                max: 230,
                step: 1,
                decimals: 0,
              ),
              NumericUnit(
                label: loc.onboardingUnitFt,
                fromCanonical: (cm) => cm / 30.48,
                toCanonical: (ft) => ft * 30.48,
                min: 3.9,
                max: 7.5,
                step: 0.1,
                decimals: 1,
              ),
            ],
            onChanged: (v) =>
                ref.read(identityProvider.notifier).setBiometrics(height: v),
          ),
          const SizedBox(height: 28),
          NumericField(
            label: loc.onboardingWeightLabel,
            value: bio.weight,
            units: [
              NumericUnit.identity(
                label: loc.onboardingUnitKg,
                min: 30,
                max: 200,
                step: 0.1,
                decimals: 1,
              ),
              NumericUnit(
                label: loc.onboardingUnitLb,
                fromCanonical: (kg) => kg * 2.20462,
                toCanonical: (lb) => lb / 2.20462,
                min: 66,
                max: 440,
                step: 0.5,
                decimals: 1,
              ),
            ],
            onChanged: (v) =>
                ref.read(identityProvider.notifier).setBiometrics(weight: v),
          ),
        ],
      ),
    );
  }

  Widget _segLabel(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(text, style: ClaudeDesign.body(context)),
      );
}

// ── Step 2 · The Engine (medical / meds / supplements) ──────────────

class _HealthStep extends StatelessWidget {
  final UserIdentity identity;
  final WidgetRef ref;
  const _HealthStep({required this.identity, required this.ref});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final health = identity.health;
    final notifier = ref.read(identityProvider.notifier);
    return _StepShell(
      title: loc.onboardingStepEngineTitle,
      subtitle: loc.onboardingStepEngineSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TagInput(
            label: loc.onboardingConditionsLabel,
            tags: health.conditions,
            hint: loc.onboardingConditionsHint,
            onChanged: (t) => notifier.updateHealth(conds: t),
          ),
          const SizedBox(height: 24),
          DosedTagInput(
            label: loc.onboardingMedicationsLabel,
            tags: health.medications,
            namePlaceholder: loc.onboardingMedicationNamePlaceholder,
            dosePlaceholder: loc.onboardingMedicationDosePlaceholder,
            frequencyPlaceholder: loc.onboardingMedicationFreqPlaceholder,
            onChanged: (t) => notifier.updateHealth(meds: t),
          ),
          const SizedBox(height: 24),
          DosedTagInput(
            label: loc.onboardingSupplementsLabel,
            tags: health.supplements,
            namePlaceholder: loc.onboardingSupplementNamePlaceholder,
            dosePlaceholder: loc.onboardingSupplementDosePlaceholder,
            frequencyPlaceholder: loc.onboardingSupplementFreqPlaceholder,
            onChanged: (t) => notifier.updateHealth(supps: t),
          ),
          const SizedBox(height: 24),
          TagInput(
            label: loc.onboardingAllergiesLabel,
            tags: health.allergies,
            hint: loc.onboardingAllergiesHint,
            onChanged: (t) => notifier.updateHealth(alls: t),
          ),
        ],
      ),
    );
  }
}

// ── Step 3 · The Motion (activity + workout days) ──────────────────

class _MotionStep extends ConsumerWidget {
  final UserIdentity identity;
  // Kept for parity with siblings; provider is read off the WidgetRef Riverpod gives us.
  // ignore: unused_element_parameter
  final WidgetRef ref;
  const _MotionStep({required this.identity, required this.ref});

  static Map<ActivityLevel, (String, String)> _activityLabels(
          AppLocalizations loc) =>
      {
        ActivityLevel.sedentary: (
          loc.onboardingActivitySedentary,
          loc.onboardingActivitySedentaryDesc
        ),
        ActivityLevel.lightlyActive: (
          loc.onboardingActivityLight,
          loc.onboardingActivityLightDesc
        ),
        ActivityLevel.moderatelyActive: (
          loc.onboardingActivityModerate,
          loc.onboardingActivityModerateDesc
        ),
        ActivityLevel.veryActive: (
          loc.onboardingActivityVery,
          loc.onboardingActivityVeryDesc
        ),
        ActivityLevel.superActive: (
          loc.onboardingActivitySuper,
          loc.onboardingActivitySuperDesc
        ),
      };

  /// Monday-first (ISO day 1..7), matching `fitness.workoutDays`.
  static List<String> _dayLabels(AppLocalizations loc) => [
        loc.onboardingDayMon,
        loc.onboardingDayTue,
        loc.onboardingDayWed,
        loc.onboardingDayThu,
        loc.onboardingDayFri,
        loc.onboardingDaySat,
        loc.onboardingDaySun,
      ];

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final loc = AppLocalizations.of(context)!;
    final fitness = identity.fitness;
    final notifier = widgetRef.read(identityProvider.notifier);
    return _StepShell(
      title: loc.onboardingStepMotionTitle,
      subtitle: loc.onboardingStepMotionSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(loc.onboardingActivityLevelLabel,
              style: ClaudeDesign.sectionLabel(context)),
          const SizedBox(height: 10),
          ..._activityLabels(loc).entries.map((entry) {
            final selected = fitness.activityLevel == entry.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _ChoiceRow(
                title: entry.value.$1,
                subtitle: entry.value.$2,
                selected: selected,
                onTap: () => notifier.setFitness(level: entry.key),
              ),
            );
          }),
          const SizedBox(height: 24),
          Text(loc.onboardingWorkoutDaysLabel,
              style: ClaudeDesign.sectionLabel(context)),
          const SizedBox(height: 10),
          Row(
            children: List<Widget>.generate(7, (i) {
              final day = i + 1;
              final isSelected = fitness.workoutDays.contains(day);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GestureDetector(
                    onTap: () {
                      final next = List<int>.from(fitness.workoutDays);
                      if (isSelected) {
                        next.remove(day);
                      } else {
                        next.add(day);
                      }
                      next.sort();
                      notifier.setFitness(
                          days: next, workouts: next.length);
                    },
                    child: Container(
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? ClaudeDesign.accentSoft
                            : ClaudeDesign.bgElevated,
                        border: Border.all(
                          color: isSelected
                              ? ClaudeDesign.accent
                              : ClaudeDesign.line,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _dayLabels(loc)[i],
                        style: ClaudeDesign.body(context).copyWith(
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected
                              ? ClaudeDesign.accent
                              : ClaudeDesign.inkPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ── Step 4 · The Recharge (sleep) ──────────────────────────────────

class _RechargeStep extends StatelessWidget {
  final UserIdentity identity;
  final WidgetRef ref;
  const _RechargeStep({required this.identity, required this.ref});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final sleep = identity.sleep;
    final notifier = ref.read(identityProvider.notifier);
    return _StepShell(
      title: loc.onboardingStepRechargeTitle,
      subtitle: loc.onboardingStepRechargeSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumericField(
            label: loc.onboardingSleepTargetLabel,
            value: sleep.targetSleepHours,
            units: [
              NumericUnit.identity(
                label: loc.onboardingUnitHours,
                min: 4,
                max: 12,
                step: 0.25,
                decimals: 2,
              ),
            ],
            onChanged: (v) => notifier.setSleep(target: v),
          ),
          const SizedBox(height: 28),
          Text(loc.onboardingScheduleLabel,
              style: ClaudeDesign.sectionLabel(context)),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _TimeColumn(
                  label: loc.onboardingBedtimeLabel,
                  time: sleep.typicalBedtime,
                  onChanged: (t) => notifier.setSleep(bed: t),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _TimeColumn(
                  label: loc.onboardingWakeUpLabel,
                  time: sleep.typicalWakeTime,
                  onChanged: (t) => notifier.setSleep(wake: t),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeColumn extends StatelessWidget {
  final String label;
  final String time;
  final ValueChanged<String> onChanged;
  const _TimeColumn({
    required this.label,
    required this.time,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final parts = time.split(':');
    final h = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 23 : 23;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return Container(
      decoration: BoxDecoration(
        color: ClaudeDesign.bgElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ClaudeDesign.line),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: ClaudeDesign.sectionLabel(context)),
          const SizedBox(height: 4),
          Text(
            '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}',
            style: ClaudeDesign.numericLarge(context).copyWith(fontSize: 28),
          ),
          SizedBox(
            height: 110,
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.time,
              initialDateTime: DateTime(2024, 1, 1, h, m),
              use24hFormat: true,
              minuteInterval: 5,
              onDateTimeChanged: (dt) {
                final hh = dt.hour.toString().padLeft(2, '0');
                final mm = dt.minute.toString().padLeft(2, '0');
                onChanged('$hh:$mm');
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Step 5 · The North Star (goal + fuel preview) ──────────────────

class _NorthStarStep extends StatelessWidget {
  final UserIdentity identity;
  final WidgetRef ref;
  const _NorthStarStep({required this.identity, required this.ref});

  static Map<GoalType, (String, String)> _goalCopy(AppLocalizations loc) => {
        GoalType.lose: (
          loc.onboardingGoalLose,
          loc.onboardingGoalLoseDesc,
        ),
        GoalType.maintain: (
          loc.onboardingGoalMaintain,
          loc.onboardingGoalMaintainDesc,
        ),
        GoalType.gain: (
          loc.onboardingGoalGain,
          loc.onboardingGoalGainDesc,
        ),
      };

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final bmr = identity.biometrics.calculateBMR();
    final tdee = bmr * identity.fitness.activityFactor;
    final notifier = ref.read(identityProvider.notifier);

    return _StepShell(
      title: loc.onboardingStepNorthStarTitle,
      subtitle: loc.onboardingStepNorthStarSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._goalCopy(loc).entries.map((entry) {
            final selected = identity.fitness.goalType == entry.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ChoiceRow(
                title: entry.value.$1,
                subtitle: entry.value.$2,
                selected: selected,
                onTap: () => notifier.setFitness(goal: entry.key),
              ),
            );
          }),
          const SizedBox(height: 24),
          Container(
            decoration: BoxDecoration(
              color: ClaudeDesign.inkPrimary,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.onboardingDailyFuelLabel,
                  style: ClaudeDesign.sectionLabel(context)
                      .copyWith(color: const Color(0xFF5C5A53)),
                ),
                const SizedBox(height: 6),
                Text(
                  loc.onboardingDailyCalories(
                      identity.calculatedTargets.dailyCalories),
                  style: ClaudeDesign.numericLarge(context)
                      .copyWith(color: LifeTokens.onAccent, fontSize: 38),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _kpi(context, loc.onboardingBmrLabel,
                        bmr.round().toString()),
                    _kpi(context, loc.onboardingTdeeLabel,
                        tdee.round().toString()),
                    _kpi(
                        context,
                        loc.onboardingProteinLabel,
                        loc.onboardingProteinGrams(
                            identity.calculatedTargets.proteinGrams)),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpi(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(label,
            style: ClaudeDesign.sectionLabel(context)
                .copyWith(color: const Color(0xFF5C5A53))),
        const SizedBox(height: 4),
        Text(value,
            style: ClaudeDesign.numericInline(context)
                .copyWith(color: LifeTokens.onAccent, fontSize: 18)),
      ],
    );
  }
}

// ── Shared bits ────────────────────────────────────────────────────

class _ChoiceRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  const _ChoiceRow({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? ClaudeDesign.accentSoft : ClaudeDesign.bgElevated,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? ClaudeDesign.accent : ClaudeDesign.line,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: ClaudeDesign.body(context)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: ClaudeDesign.caption(context)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(
                selected
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: selected
                    ? ClaudeDesign.accent
                    : ClaudeDesign.inkTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
