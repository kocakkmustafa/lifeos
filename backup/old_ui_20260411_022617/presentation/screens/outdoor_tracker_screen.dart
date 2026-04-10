import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

/// Activity type for outdoor sessions.
enum OutdoorActivity {
  walk('Yuruyus', Icons.directions_walk),
  run('Kosu', Icons.directions_run),
  park('Park', Icons.park),
  cycling('Bisiklet', Icons.directions_bike),
  hiking('Dogada Yuruyus', Icons.terrain),
  other('Diger', Icons.nature_people);

  const OutdoorActivity(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// In-memory outdoor session (will be replaced by Drift entity).
class _OutdoorSession {
  const _OutdoorSession({
    required this.activity,
    required this.durationMinutes,
    required this.date,
  });

  final OutdoorActivity activity;
  final int durationMinutes;
  final DateTime date;
}

class OutdoorTrackerScreen extends StatefulWidget {
  const OutdoorTrackerScreen({super.key});

  @override
  State<OutdoorTrackerScreen> createState() => _OutdoorTrackerScreenState();
}

class _OutdoorTrackerScreenState extends State<OutdoorTrackerScreen> {
  double _weeklyGoalHours = 10.0;
  final List<_OutdoorSession> _sessions = [];

  double get _weeklyTotalHours {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekStartDate =
        DateTime(weekStart.year, weekStart.month, weekStart.day);

    var totalMinutes = 0;
    for (final session in _sessions) {
      if (session.date.isAfter(weekStartDate) ||
          session.date.isAtSameMomentAs(weekStartDate)) {
        totalMinutes += session.durationMinutes;
      }
    }
    return totalMinutes / 60.0;
  }

  void _addSession() {
    var selectedActivity = OutdoorActivity.walk;
    final durationController = TextEditingController(text: '30');

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dis Mekan Oturumu Ekle',
                  style: AppTextStyles.titleLarge),
              const SizedBox(height: AppSpacing.md),
              Text('Aktivite Turu', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: OutdoorActivity.values.map((activity) {
                  final isSelected = activity == selectedActivity;
                  return ChoiceChip(
                    avatar: Icon(
                      activity.icon,
                      size: 18,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    label: Text(activity.label),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    backgroundColor: AppColors.surfaceLow,
                    labelStyle: AppTextStyles.bodySmall.copyWith(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.borderSubtle,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setSheetState(() => selectedActivity = activity);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Sure (dakika)', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: durationController,
                keyboardType: TextInputType.number,
                style: AppTextStyles.bodyLarge,
                decoration: InputDecoration(
                  hintText: '30',
                  hintStyle: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textDisabled,
                  ),
                  suffixText: 'dk',
                  suffixStyle: AppTextStyles.bodyMedium,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.borderSubtle),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.borderSubtle),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceLow,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    final minutes =
                        int.tryParse(durationController.text) ?? 30;
                    if (minutes <= 0) return;
                    setState(() {
                      _sessions.insert(
                        0,
                        _OutdoorSession(
                          activity: selectedActivity,
                          durationMinutes: minutes,
                          date: DateTime.now(),
                        ),
                      );
                    });
                    Navigator.pop(ctx);
                  },
                  child: Text(
                    'Kaydet',
                    style: AppTextStyles.titleSmall.copyWith(
                      color: AppColors.background,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _weeklyGoalHours > 0
        ? (_weeklyTotalHours / _weeklyGoalHours).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Dis Mekan Takibi')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: _addSession,
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _buildGoalSlider(),
            const SizedBox(height: AppSpacing.lg),
            _buildProgressCard(progress),
            const SizedBox(height: AppSpacing.lg),
            _buildSessionsList(),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalSlider() {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Haftalik Hedef', style: AppTextStyles.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: AppColors.primary,
                    inactiveTrackColor: AppColors.surfaceHigh,
                    thumbColor: AppColors.primary,
                    overlayColor: AppColors.primary.withValues(alpha: 0.2),
                  ),
                  child: Slider(
                    value: _weeklyGoalHours,
                    min: 1,
                    max: 30,
                    divisions: 29,
                    onChanged: (v) =>
                        setState(() => _weeklyGoalHours = v),
                  ),
                ),
              ),
              SizedBox(
                width: 56,
                child: Text(
                  '${_weeklyGoalHours.toStringAsFixed(0)}h',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.primary,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          Text(
            'Haftalik dis mekan hedefin',
            style: AppTextStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(double progress) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Bu Hafta', style: AppTextStyles.titleSmall),
              Text(
                '${_weeklyTotalHours.toStringAsFixed(1)} / ${_weeklyGoalHours.toStringAsFixed(0)} saat',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: progress >= 1.0
                      ? AppColors.success
                      : AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              backgroundColor: AppColors.surfaceHigh,
              valueColor: AlwaysStoppedAnimation<Color>(
                progress >= 1.0 ? AppColors.success : AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            progress >= 1.0
                ? 'Tebrikler! Haftalik hedefe ulastin.'
                : '${(_weeklyGoalHours - _weeklyTotalHours).toStringAsFixed(1)} saat kaldi',
            style: AppTextStyles.bodySmall.copyWith(
              color:
                  progress >= 1.0 ? AppColors.success : AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionsList() {
    if (_sessions.isEmpty) {
      return GlassCard(
        child: Column(
          children: [
            Icon(
              Icons.wb_sunny_outlined,
              size: 48,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Henuz oturum yok.\n+ butonuyla ekle.',
              style: AppTextStyles.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bu Haftanin Oturumlari', style: AppTextStyles.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        ...List.generate(_sessions.length, (i) {
          final session = _sessions[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: GlassCard(
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      session.activity.icon,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.activity.label,
                          style: AppTextStyles.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          _formatDate(session.date),
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${session.durationMinutes} dk',
                    style: AppTextStyles.titleSmall.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}
