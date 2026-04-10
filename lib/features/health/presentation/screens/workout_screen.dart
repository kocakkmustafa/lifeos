import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../providers/health_providers.dart';

class WorkoutScreen extends ConsumerStatefulWidget {
  const WorkoutScreen({super.key});

  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  static const _activities = [
    'Koşu',
    'Yürüyüş',
    'Bisiklet',
    'Yüzme',
    'Ağırlık',
    'Yoga',
    'HIIT',
    'Pilates',
    'Diğer',
  ];
  static const _intensities = ['Düşük', 'Orta', 'Yüksek'];

  String _activity = _activities.first;
  String _intensity = _intensities[1];
  int _duration = 30;
  final _notesController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final userId = await ref.read(currentUserIdProvider.future);
      final now = DateTime.now().toUtc();

      await ref.read(healthDaoProvider).insertWorkout(
            WorkoutLogsCompanion.insert(
              userId: userId,
              activityType: _activity,
              durationMinutes: _duration,
              intensity: _intensity.toLowerCase(),
              notes: Value(
                  _notesController.text.isEmpty ? null : _notesController.text),
              performedAt: now,
              createdAt: now,
            ),
          );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Antrenman')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              // Activity type
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Aktivite', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: _activities.map((a) {
                        final sel = a == _activity;
                        return ChoiceChip(
                          label: Text(a),
                          selected: sel,
                          selectedColor: AppColors.primary,
                          onSelected: (_) => setState(() => _activity = a),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Duration
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Süre', style: AppTextStyles.titleMedium),
                    Slider(
                      value: _duration.toDouble(),
                      min: 5,
                      max: 180,
                      divisions: 35,
                      label: '$_duration dk',
                      onChanged: (v) =>
                          setState(() => _duration = v.round()),
                    ),
                    Center(
                      child: Text('$_duration dakika',
                          style: AppTextStyles.bodyLarge),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Intensity
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Yoğunluk', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    SegmentedButton<String>(
                      segments: _intensities
                          .map((i) =>
                              ButtonSegment(value: i, label: Text(i)))
                          .toList(),
                      selected: {_intensity},
                      onSelectionChanged: (s) =>
                          setState(() => _intensity = s.first),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              GlassCard(
                child: TextField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(hintText: 'Notlar'),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Kaydediliyor...' : 'Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
