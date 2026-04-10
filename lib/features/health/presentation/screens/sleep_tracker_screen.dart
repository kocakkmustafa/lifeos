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

class SleepTrackerScreen extends ConsumerStatefulWidget {
  const SleepTrackerScreen({super.key});

  @override
  ConsumerState<SleepTrackerScreen> createState() =>
      _SleepTrackerScreenState();
}

class _SleepTrackerScreenState extends ConsumerState<SleepTrackerScreen> {
  TimeOfDay _bedTime = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay _wakeTime = const TimeOfDay(hour: 7, minute: 0);
  int _quality = 3;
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
      final sleepStart = DateTime.utc(
          now.year, now.month, now.day - 1, _bedTime.hour, _bedTime.minute);
      final sleepEnd = DateTime.utc(
          now.year, now.month, now.day, _wakeTime.hour, _wakeTime.minute);

      await ref.read(healthDaoProvider).insertSleep(
            SleepLogsCompanion.insert(
              userId: userId,
              sleepStart: sleepStart,
              sleepEnd: sleepEnd,
              quality: _quality,
              notes: Value(_notesController.text.isEmpty
                  ? null
                  : _notesController.text),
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
      appBar: AppBar(title: const Text('Uyku Takibi')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Yatış Saati', style: AppTextStyles.titleMedium),
                    ListTile(
                      title: Text(_bedTime.format(context),
                          style: AppTextStyles.headlineLarge),
                      trailing: const Icon(Icons.access_time),
                      contentPadding: EdgeInsets.zero,
                      onTap: () async {
                        final t = await showTimePicker(
                            context: context, initialTime: _bedTime);
                        if (t != null) setState(() => _bedTime = t);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kalkış Saati', style: AppTextStyles.titleMedium),
                    ListTile(
                      title: Text(_wakeTime.format(context),
                          style: AppTextStyles.headlineLarge),
                      trailing: const Icon(Icons.access_time),
                      contentPadding: EdgeInsets.zero,
                      onTap: () async {
                        final t = await showTimePicker(
                            context: context, initialTime: _wakeTime);
                        if (t != null) setState(() => _wakeTime = t);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kalite', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        5,
                        (i) => IconButton(
                          icon: Icon(
                            i < _quality ? Icons.star : Icons.star_border,
                            color: AppColors.warning,
                            size: 32,
                          ),
                          onPressed: () => setState(() => _quality = i + 1),
                        ),
                      ),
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
