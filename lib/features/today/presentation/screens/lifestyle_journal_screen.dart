import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

import 'package:lifeos/features/today/data/repositories/lifestyle_repository.dart';
import 'package:lifeos/features/today/domain/models/lifestyle_factor_model.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

// ── State providers ─────────────────────────────────────────────
final _caffeineCupsProvider = StateProvider<int>((ref) => 0);
final _alcoholUnitsProvider = StateProvider<double>((ref) => 0);
final _screenTimeProvider = StateProvider<int>((ref) => 120);
final _outdoorTimeProvider = StateProvider<int>((ref) => 0);
final _socialCountProvider = StateProvider<int>((ref) => 0);
final _stressLevelProvider = StateProvider<int>((ref) => 5);
final _notesProvider = StateProvider<String>((ref) => '');
final _savedProvider = StateProvider<bool>((ref) => false);

class LifestyleJournalScreen extends ConsumerStatefulWidget {
  const LifestyleJournalScreen({super.key});

  @override
  ConsumerState<LifestyleJournalScreen> createState() =>
      _LifestyleJournalScreenState();
}

class _LifestyleJournalScreenState
    extends ConsumerState<LifestyleJournalScreen> {
  final _notesController = TextEditingController();
  final _repo = LifestyleRepository();
  final _lifetime = PrivateDataLifetime();

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  void _loadExisting() {
    final existing = _repo.getToday();
    if (existing != null) {
      Future.microtask(() {
        if (!mounted || !_lifetime.isCurrent) return;
        ref.read(_caffeineCupsProvider.notifier).state = existing.caffeineCups;
        ref.read(_alcoholUnitsProvider.notifier).state = existing.alcoholUnits;
        ref.read(_screenTimeProvider.notifier).state =
            existing.screenTimeMinutes;
        ref.read(_outdoorTimeProvider.notifier).state = existing.outdoorMinutes;
        ref.read(_socialCountProvider.notifier).state =
            existing.socialInteractions;
        ref.read(_stressLevelProvider.notifier).state = existing.stressLevel;
        ref.read(_notesProvider.notifier).state = existing.notes ?? '';
        _notesController.text = existing.notes ?? '';
      });
    }
  }

  @override
  void dispose() {
    _lifetime.dispose();
    _notesController.dispose();
    super.dispose();
  }

  static const _stressEmojis = [
    '',
    '\u{1F60C}', // 1 - relaxed
    '\u{1F642}', // 2
    '\u{1F610}', // 3
    '\u{1F614}', // 4
    '\u{1F61F}', // 5
    '\u{1F623}', // 6
    '\u{1F630}', // 7
    '\u{1F628}', // 8
    '\u{1F631}', // 9
    '\u{1F525}', // 10 - fire / max stress
  ];

  @override
  Widget build(BuildContext context) {
    final caffeine = ref.watch(_caffeineCupsProvider);
    final alcohol = ref.watch(_alcoholUnitsProvider);
    final screenTime = ref.watch(_screenTimeProvider);
    final outdoorTime = ref.watch(_outdoorTimeProvider);
    final social = ref.watch(_socialCountProvider);
    final stress = ref.watch(_stressLevelProvider);
    final saved = ref.watch(_savedProvider);

    return GlassScreenScaffold(
      title: AppLocalizations.of(context)!.todayLifestyleTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // ── Caffeine ────────────────────────────────────────
          _buildStepperSection(
            icon: '\u{2615}',
            label: AppLocalizations.of(context)!.todayLifestyleCaffeine,
            sublabel: AppLocalizations.of(context)!.todayLifestyleCaffeineSub,
            value: caffeine,
            max: 10,
            onChanged: (v) =>
                ref.read(_caffeineCupsProvider.notifier).state = v,
          ),
          const SizedBox(height: 12),

          // ── Alcohol ─────────────────────────────────────────
          _buildStepperSection(
            icon: '\u{1F377}',
            label: AppLocalizations.of(context)!.todayLifestyleAlcohol,
            sublabel: AppLocalizations.of(context)!.todayLifestyleAlcoholSub,
            value: alcohol.toInt(),
            max: 10,
            onChanged: (v) =>
                ref.read(_alcoholUnitsProvider.notifier).state = v.toDouble(),
          ),
          const SizedBox(height: 12),

          // ── Screen Time ─────────────────────────────────────
          _buildSliderSection(
            icon: '\u{1F4F1}',
            label: AppLocalizations.of(context)!.todayLifestyleScreenTime,
            value: screenTime.toDouble(),
            min: 0,
            max: 600,
            divisions: 60,
            format: _formatMinutes,
            onChanged: (v) =>
                ref.read(_screenTimeProvider.notifier).state = v.toInt(),
          ),
          const SizedBox(height: 12),

          // ── Outdoor Time ────────────────────────────────────
          _buildSliderSection(
            icon: '\u{1F333}',
            label: AppLocalizations.of(context)!.todayLifestyleOutdoorTime,
            value: outdoorTime.toDouble(),
            min: 0,
            max: 300,
            divisions: 30,
            format: _formatMinutes,
            onChanged: (v) =>
                ref.read(_outdoorTimeProvider.notifier).state = v.toInt(),
          ),
          const SizedBox(height: 12),

          // ── Social Interactions ─────────────────────────────
          _buildStepperSection(
            icon: '\u{1F465}',
            label: AppLocalizations.of(context)!.todayLifestyleSocial,
            sublabel: AppLocalizations.of(context)!.todayLifestyleSocialSub,
            value: social,
            max: 10,
            onChanged: (v) => ref.read(_socialCountProvider.notifier).state = v,
          ),
          const SizedBox(height: 12),

          // ── Stress Level ────────────────────────────────────
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _stressEmojis[stress],
                      style: const TextStyle(fontSize: 22),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      AppLocalizations.of(context)!.todayLifestyleStressLevel,
                      style: LifeType.body(
                        context,
                      ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    Text(
                      '$stress/10',
                      style: LifeType.numCaption(
                        context,
                      ).copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      AppLocalizations.of(context)!.todayLifestyleStressCalm,
                      style: LifeType.caption(context).copyWith(
                        fontSize: 10,
                        color: LifePalette.of(context).inkTertiary,
                      ),
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: _stressColor(stress),
                          inactiveTrackColor: LifePalette.of(context).line,
                          thumbColor: _stressColor(stress),
                          overlayColor: _stressColor(
                            stress,
                          ).withValues(alpha: 0.2),
                          trackHeight: 4,
                        ),
                        child: Slider(
                          value: stress.toDouble(),
                          min: 1,
                          max: 10,
                          divisions: 9,
                          onChanged: (v) =>
                              ref.read(_stressLevelProvider.notifier).state = v
                                  .toInt(),
                        ),
                      ),
                    ),
                    Text(
                      AppLocalizations.of(context)!.todayLifestyleStressMax,
                      style: LifeType.caption(context).copyWith(
                        fontSize: 10,
                        color: LifePalette.of(context).inkTertiary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ── Notes ───────────────────────────────────────────
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.edit_note,
                      color: LifePalette.of(context).inkTertiary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppLocalizations.of(context)!.todayLifestyleNotes,
                      style: LifeType.body(
                        context,
                      ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _notesController,
                  maxLines: 4,
                  style: LifeType.body(context),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(
                      context,
                    )!.todayLifestyleNotesHint,
                    hintStyle: LifeType.body(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkTertiary),
                    filled: true,
                    fillColor: LifePalette.of(context).bgInset,
                    contentPadding: const EdgeInsets.all(12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: LifePalette.of(context).line,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: LifePalette.of(context).line,
                      ),
                    ),
                  ),
                  onChanged: (v) => ref.read(_notesProvider.notifier).state = v,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ── Save ────────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: saved
                    ? LifePalette.of(context).bgInset
                    : LifePalette.of(context).accent,
                foregroundColor: saved
                    ? LifePalette.of(context).inkSecondary
                    : LifePalette.of(context).bgPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: saved ? null : _save,
              child: Text(
                saved
                    ? AppLocalizations.of(context)!.todaySaved
                    : AppLocalizations.of(context)!.todayLifestyleSave,
                style: LifeType.body(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────

  Widget _buildStepperSection({
    required String icon,
    required String label,
    required String sublabel,
    required int value,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return GlassSection(
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: LifeType.body(
                    context,
                  ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
                ),
                Text(
                  sublabel,
                  style: LifeType.caption(context).copyWith(
                    fontSize: 11,
                    color: LifePalette.of(context).inkTertiary,
                  ),
                ),
              ],
            ),
          ),
          // Stepper controls
          Container(
            decoration: BoxDecoration(
              color: LifePalette.of(context).bgInset,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: LifePalette.of(context).line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _stepperButton(
                  Icons.remove,
                  onTap: value > 0 ? () => onChanged(value - 1) : null,
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    '$value',
                    textAlign: TextAlign.center,
                    style: LifeType.numInline(
                      context,
                    ).copyWith(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                _stepperButton(
                  Icons.add,
                  onTap: value < max ? () => onChanged(value + 1) : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepperButton(IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Icon(
          icon,
          color: onTap != null
              ? LifePalette.of(context).inkSecondary
              : LifePalette.of(context).inkTertiary,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildSliderSection({
    required String icon,
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String Function(double) format,
    required ValueChanged<double> onChanged,
  }) {
    return GlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 22)),
              const SizedBox(width: 10),
              Text(
                label,
                style: LifeType.body(
                  context,
                ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const Spacer(),
              Text(
                format(value),
                style: LifeType.numCaption(
                  context,
                ).copyWith(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: LifePalette.of(context).accent,
              inactiveTrackColor: LifePalette.of(context).line,
              thumbColor: LifePalette.of(context).accent,
              overlayColor: LifePalette.of(
                context,
              ).accent.withValues(alpha: 0.15),
              trackHeight: 4,
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  String _formatMinutes(double val) {
    final m = val.toInt();
    if (m < 60) return '${m}d';
    final h = m ~/ 60;
    final rem = m % 60;
    return rem > 0 ? '${h}s ${rem}d' : '${h}s';
  }

  Color _stressColor(int level) {
    if (level <= 3) return LifePalette.of(context).success;
    if (level <= 6) return LifePalette.of(context).warning;
    return LifePalette.of(context).danger;
  }

  Future<void> _save() async {
    if (!mounted || !_lifetime.isCurrent) return;
    final factor = LifestyleFactor(
      date: DateTime.now(),
      caffeineCups: ref.read(_caffeineCupsProvider),
      alcoholUnits: ref.read(_alcoholUnitsProvider),
      screenTimeMinutes: ref.read(_screenTimeProvider),
      outdoorMinutes: ref.read(_outdoorTimeProvider),
      socialInteractions: ref.read(_socialCountProvider),
      stressLevel: ref.read(_stressLevelProvider),
      notes: ref.read(_notesProvider).isEmpty ? null : ref.read(_notesProvider),
    );

    await _repo.save(factor);
    if (!mounted || !_lifetime.isCurrent) return;
    ref.read(_savedProvider.notifier).state = true;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.todayLifestyleSavedSnack,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).bgPrimary),
          ),
          backgroundColor: LifePalette.of(context).success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }
}
