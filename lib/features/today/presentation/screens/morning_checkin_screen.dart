import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../domain/entities/today_entry.dart';
import '../providers/today_providers.dart';

class MorningCheckinScreen extends ConsumerStatefulWidget {
  const MorningCheckinScreen({super.key});

  @override
  ConsumerState<MorningCheckinScreen> createState() =>
      _MorningCheckinScreenState();
}

class _MorningCheckinScreenState
    extends ConsumerState<MorningCheckinScreen> {
  double _mood = 5;
  double _energy = 5;
  final _intentionController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _intentionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final userId = await ref.read(currentUserIdProvider.future);
      if (userId < 0) return;

      final streak = await ref.read(streakProvider.future);

      // Generate AI response
      final gemma = ref.read(gemmaServiceProvider);
      final prompt =
          'Kullanıcı bugünkü ruh hali: ${_mood.round()}/10, enerji: ${_energy.round()}/10. '
          'Niyeti: "${_intentionController.text}". '
          'Streak: $streak gün. Kısa motivasyon mesajı ver (max 50 kelime, Türkçe).';
      final aiResponse = await gemma.generate(prompt);

      final entry = TodayEntry(
        userId: userId,
        date: DateTime.now().toUtc(),
        mood: _mood.round(),
        energy: _energy.round(),
        intention: _intentionController.text.isEmpty
            ? null
            : _intentionController.text,
        aiResponse: aiResponse,
        streakDays: streak + 1,
      );

      await ref.read(saveTodayEntryProvider).call(entry);
      ref.invalidate(todayEntryProvider);
      ref.invalidate(streakProvider);

      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Sabah Check-in')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mood slider
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ruh Halin Nasıl?', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        const Text('😞'),
                        Expanded(
                          child: Slider(
                            value: _mood,
                            min: 1,
                            max: 10,
                            divisions: 9,
                            onChanged: (v) => setState(() => _mood = v),
                          ),
                        ),
                        const Text('😊'),
                      ],
                    ),
                    Center(
                      child: Text(
                        '${_mood.round()}/10',
                        style: AppTextStyles.headlineLarge
                            .copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Energy slider
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Enerji Seviyesi', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        const Text('🔋'),
                        Expanded(
                          child: Slider(
                            value: _energy,
                            min: 1,
                            max: 10,
                            divisions: 9,
                            activeColor: AppColors.secondary,
                            onChanged: (v) => setState(() => _energy = v),
                          ),
                        ),
                        const Text('⚡'),
                      ],
                    ),
                    Center(
                      child: Text(
                        '${_energy.round()}/10',
                        style: AppTextStyles.headlineLarge
                            .copyWith(color: AppColors.secondary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Intention
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Bugünkü Niyetin',
                        style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: _intentionController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Bugün neye odaklanmak istiyorsun?',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Save button
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.check),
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
