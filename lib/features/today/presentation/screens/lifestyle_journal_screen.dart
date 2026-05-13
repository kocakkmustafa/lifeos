import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/today/data/repositories/lifestyle_repository.dart';
import 'package:lifeos/features/today/domain/models/lifestyle_factor_model.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';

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
  static const _repo = LifestyleRepository();

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  void _loadExisting() {
    final existing = _repo.getToday();
    if (existing != null) {
      Future.microtask(() {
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
      title: 'Lifestyle Journal',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Caffeine ────────────────────────────────────────
          _buildStepperSection(
            icon: '\u{2615}',
            label: 'Caffeine',
            sublabel: 'cups today',
            value: caffeine,
            max: 10,
            onChanged: (v) =>
                ref.read(_caffeineCupsProvider.notifier).state = v,
          ),
          const SizedBox(height: 12),

          // ── Alcohol ─────────────────────────────────────────
          _buildStepperSection(
            icon: '\u{1F377}',
            label: 'Alcohol',
            sublabel: 'units today',
            value: alcohol.toInt(),
            max: 10,
            onChanged: (v) =>
                ref.read(_alcoholUnitsProvider.notifier).state = v.toDouble(),
          ),
          const SizedBox(height: 12),

          // ── Screen Time ─────────────────────────────────────
          _buildSliderSection(
            icon: '\u{1F4F1}',
            label: 'Screen Time',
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
            label: 'Outdoor Time',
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
            label: 'Social Interactions',
            sublabel: 'meaningful contacts',
            value: social,
            max: 10,
            onChanged: (v) =>
                ref.read(_socialCountProvider.notifier).state = v,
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
                    const Text(
                      'Stress Level',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '$stress/10',
                      style: const TextStyle(
                        color: Color(0xFF5C5A53),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Calm',
                        style: TextStyle(color: Color(0xFF8A887F), fontSize: 10)),
                    Expanded(
                      child: SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: _stressColor(stress),
                          inactiveTrackColor: Colors.white10,
                          thumbColor: _stressColor(stress),
                          overlayColor:
                              _stressColor(stress).withValues(alpha: 0.2),
                          trackHeight: 4,
                        ),
                        child: Slider(
                          value: stress.toDouble(),
                          min: 1,
                          max: 10,
                          divisions: 9,
                          onChanged: (v) => ref
                              .read(_stressLevelProvider.notifier)
                              .state = v.toInt(),
                        ),
                      ),
                    ),
                    const Text('Max',
                        style: TextStyle(color: Color(0xFF8A887F), fontSize: 10)),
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
                const Row(
                  children: [
                    Icon(Icons.edit_note, color: Color(0xFF8A887F), size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Notes',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _notesController,
                  maxLines: 4,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'Anything noteworthy today...',
                    hintStyle: const TextStyle(color: Colors.white24),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.05),
                    contentPadding: const EdgeInsets.all(12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (v) =>
                      ref.read(_notesProvider.notifier).state = v,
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
                    ? Colors.white24
                    : const Color(0xFF34A853).withValues(alpha: 0.6),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: saved ? null : _save,
              child: Text(
                saved ? 'Saved' : 'Save Journal Entry',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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
                Text(label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    )),
                Text(sublabel,
                    style:
                        const TextStyle(color: Color(0xFF8A887F), fontSize: 11)),
              ],
            ),
          ),
          // Stepper controls
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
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
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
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
          color: onTap != null ? Color(0xFF5C5A53) : Colors.white24,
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
              Text(label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  )),
              const Spacer(),
              Text(
                format(value),
                style: const TextStyle(
                  color: Color(0xFF5C5A53),
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor:
                  const Color(0xFF34A853).withValues(alpha: 0.7),
              inactiveTrackColor: Colors.white10,
              thumbColor: const Color(0xFF34A853),
              overlayColor:
                  const Color(0xFF34A853).withValues(alpha: 0.2),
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
    if (m < 60) return '${m}m';
    final h = m ~/ 60;
    final rem = m % 60;
    return rem > 0 ? '${h}h ${rem}m' : '${h}h';
  }

  Color _stressColor(int level) {
    if (level <= 3) return Colors.greenAccent;
    if (level <= 6) return Colors.amberAccent;
    return Colors.redAccent;
  }

  Future<void> _save() async {
    final factor = LifestyleFactor(
      date: DateTime.now(),
      caffeineCups: ref.read(_caffeineCupsProvider),
      alcoholUnits: ref.read(_alcoholUnitsProvider),
      screenTimeMinutes: ref.read(_screenTimeProvider),
      outdoorMinutes: ref.read(_outdoorTimeProvider),
      socialInteractions: ref.read(_socialCountProvider),
      stressLevel: ref.read(_stressLevelProvider),
      notes: ref.read(_notesProvider).isEmpty
          ? null
          : ref.read(_notesProvider),
    );

    await _repo.save(factor);
    ref.read(_savedProvider.notifier).state = true;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Lifestyle journal saved'),
          backgroundColor: const Color(0xFF34A853).withValues(alpha: 0.8),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }
}
