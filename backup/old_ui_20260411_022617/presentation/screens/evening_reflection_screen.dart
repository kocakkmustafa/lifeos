import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/today_entry.dart';
import '../providers/today_providers.dart';

class EveningReflectionScreen extends ConsumerStatefulWidget {
  const EveningReflectionScreen({super.key});

  @override
  ConsumerState<EveningReflectionScreen> createState() =>
      _EveningReflectionScreenState();
}

class _EveningReflectionScreenState
    extends ConsumerState<EveningReflectionScreen> {
  double _dayRating = 5;
  final _notesController = TextEditingController();
  final _achievementsController = TextEditingController();
  final _tomorrowController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _notesController.dispose();
    _achievementsController.dispose();
    _tomorrowController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final userId = await ref.read(currentUserIdProvider.future);
      if (userId < 0) return;

      final entry = TodayEntry(
        userId: userId,
        date: DateTime.now().toUtc(),
        dayRating: _dayRating.round(),
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        achievements: _achievementsController.text.isEmpty
            ? null
            : _achievementsController.text,
        tomorrowIntention:
            _tomorrowController.text.isEmpty ? null : _tomorrowController.text,
      );

      await ref.read(saveTodayEntryProvider).call(entry);
      ref.invalidate(todayEntryProvider);

      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Akşam Değerlendirme')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Day rating
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Günü Değerlendir', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Slider(
                      value: _dayRating,
                      min: 1,
                      max: 10,
                      divisions: 9,
                      onChanged: (v) => setState(() => _dayRating = v),
                    ),
                    Center(
                      child: Text(
                        '${_dayRating.round()}/10',
                        style: AppTextStyles.headlineLarge
                            .copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Notes
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Notlar', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Bugün nasıl geçti?',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Achievements
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Başarılar', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _achievementsController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Bugün ne başardın?',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Tomorrow intention
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Yarın İçin Niyet', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _tomorrowController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Yarın neye odaklanacaksın?',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.nightlight_round),
                  label: Text(_saving ? 'Kaydediliyor...' : 'Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
