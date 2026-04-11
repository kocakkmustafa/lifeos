import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_button.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/atoms/app_slider.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../providers/health_providers.dart';

class SleepTrackerScreen extends ConsumerStatefulWidget {
  const SleepTrackerScreen({super.key});
  @override
  ConsumerState<SleepTrackerScreen> createState() => _SleepTrackerScreenState();
}

class _SleepTrackerScreenState extends ConsumerState<SleepTrackerScreen> {
  TimeOfDay _bedTime = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay _wakeTime = const TimeOfDay(hour: 7, minute: 0);
  double _quality = 7;

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(sleepLogsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Uyku Takibi'),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: [
          AppCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Yeni Kayit', style: AppTypography.titleSmall),
            const SizedBox(height: AppSpacing.md),
            Row(children: [
              Expanded(child: _TimePicker(label: 'Yatis', time: _bedTime, onChanged: (t) => setState(() => _bedTime = t))),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: _TimePicker(label: 'Kalkis', time: _wakeTime, onChanged: (t) => setState(() => _wakeTime = t))),
            ]),
            const SizedBox(height: AppSpacing.md),
            AppSlider(label: 'Kalite', value: _quality, onChanged: (v) => setState(() => _quality = v), activeColor: AppColors.tertiary),
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Kaydet', onPressed: () {}),
          ])),
          const SizedBox(height: AppSpacing.xl),
          Text('Son 30 Gun', style: AppTypography.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          logsAsync.when(
            data: (logs) => logs.isEmpty
                ? const EmptyState(icon: Icons.bedtime, title: 'Kayit yok')
                : Column(children: logs.take(10).map((log) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: AppCard(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('${log.sleepStart.day}/${log.sleepStart.month}', style: AppTypography.bodyMedium),
                      Text('${log.sleepEnd.difference(log.sleepStart).inMinutes} dk', style: AppTypography.mono),
                    ])),
                  )).toList()),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Center(child: Text('Hata')),
          ),
        ],
      ),
    );
  }
}

class _TimePicker extends StatelessWidget {
  const _TimePicker({required this.label, required this.time, required this.onChanged});
  final String label;
  final TimeOfDay time;
  final ValueChanged<TimeOfDay> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final t = await showTimePicker(context: context, initialTime: time);
        if (t != null) onChanged(t);
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: AppSpacing.borderRadiusMd, border: Border.all(color: AppColors.border)),
        child: Column(children: [
          Text(label, style: AppTypography.labelSmall),
          Text(time.format(context), style: AppTypography.titleMedium),
        ]),
      ),
    );
  }
}
