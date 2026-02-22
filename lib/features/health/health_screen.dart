import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'providers/health_provider.dart';
import 'widgets/health_overview_ring_widget.dart';
import 'widgets/fitness_widget.dart';
import 'widgets/diet_widget.dart';
import 'widgets/biology_widget.dart';
import 'widgets/medication_widget.dart';
import 'widgets/smart_reminders_widget.dart';
import 'widgets/health_timeline_widget.dart';
import '../../core/widgets/fade_in_entry.dart';

class HealthScreen extends ConsumerWidget {
  const HealthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Health & Vitality',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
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
      body: Container(
        color: Colors.grey.shade50,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 32),
          child: Column(
            children: const [
              SizedBox(height: 16),
              FadeInEntry(delay: Duration(milliseconds: 100), child: HealthOverviewRingWidget()),
              SizedBox(height: 12),
              FadeInEntry(delay: Duration(milliseconds: 200), child: SmartRemindersWidget()),
              SizedBox(height: 24),
              FadeInEntry(delay: Duration(milliseconds: 300), child: HealthTimelineWidget()),
              SizedBox(height: 12),
              FadeInEntry(delay: Duration(milliseconds: 400), child: FitnessWidget()),
              FadeInEntry(delay: Duration(milliseconds: 500), child: DietWidget()),
              FadeInEntry(delay: Duration(milliseconds: 600), child: BiologyWidget()),
              FadeInEntry(delay: Duration(milliseconds: 700), child: MedicationWidget()),
            ],
          ),
        ),
      ),
    );
  }
}
