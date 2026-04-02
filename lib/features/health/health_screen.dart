import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/features/health/widgets/health_overview_ring_widget.dart';
import 'package:lifeos/features/health/widgets/fitness_widget.dart';
import 'package:lifeos/features/health/widgets/diet_widget.dart';
import 'package:lifeos/features/health/widgets/biology_widget.dart';
import 'package:lifeos/features/health/widgets/medication_widget.dart';
import 'package:lifeos/features/health/widgets/smart_reminders_widget.dart';
import 'package:lifeos/features/health/widgets/health_timeline_widget.dart';
import 'package:lifeos/core/widgets/fade_in_entry.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/ai_micro_tip.dart';

class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'Health & Vitality',
          style: GlassTheme.headingSmall.copyWith(color: GlassTheme.textPrimary),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: GlassTheme.textPrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Update Health Setup',
            onPressed: () => context.push('/onboarding/health'),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null && picked != selectedDate) {
                ref.read(selectedDateProvider.notifier).state = picked;
              }
            },
          ),
        ],
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              children: [
                const SizedBox(height: 16),
                const FadeInEntry(
                    delay: Duration(milliseconds: 100),
                    child: HealthOverviewRingWidget()),
                const SizedBox(height: 12),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: AiMicroTip(
                    message: 'Bug\u00fcn enerji seviyen y\u00fcksek, antrenman i\u00e7in ideal bir g\u00fcn!',
                    module: 'health',
                  ),
                ),
                const SizedBox(height: 12),
                const FadeInEntry(
                    delay: Duration(milliseconds: 200),
                    child: SmartRemindersWidget()),
                const SizedBox(height: 24),
                const FadeInEntry(
                    delay: Duration(milliseconds: 300),
                    child: HealthTimelineWidget()),
                const SizedBox(height: 12),
                const FadeInEntry(
                    delay: Duration(milliseconds: 400), child: FitnessWidget()),
                const FadeInEntry(
                    delay: Duration(milliseconds: 500), child: DietWidget()),
                const FadeInEntry(
                    delay: Duration(milliseconds: 600), child: BiologyWidget()),
                const FadeInEntry(
                    delay: Duration(milliseconds: 700),
                    child: MedicationWidget()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
