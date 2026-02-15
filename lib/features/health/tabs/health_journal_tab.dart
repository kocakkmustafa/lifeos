import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_types.dart';
import '../providers/health_provider.dart';
import 'package:intl/intl.dart';

class HealthJournalTab extends ConsumerStatefulWidget {
  const HealthJournalTab({super.key});

  @override
  ConsumerState<HealthJournalTab> createState() => _HealthJournalTabState();
}

class _HealthJournalTabState extends ConsumerState<HealthJournalTab> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final healthState = ref.watch(healthProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildCalendarStrip(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader('Daytime Inputs'),
                  _buildManualInputSection(healthState),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Nighttime Inputs'),
                  _buildNightInputSection(healthState),
                   const SizedBox(height: 24),
                  _buildSectionHeader('Auto-Collected'),
                  _buildAutoCollectedList(healthState.latestMetrics),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarStrip() {
    // Simple 7-day strip
    final today = DateTime.now();
    final startOfWeek = today.subtract(Duration(days: today.weekday - 1));

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
           BoxShadow(color: Colors.grey.withOpacity(0.05), offset: const Offset(0, 4), blurRadius: 4),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (index) {
          final date = startOfWeek.add(Duration(days: index));
          final isSelected = _selectedDate.day == date.day;
          final isToday = today.day == date.day;

          return GestureDetector(
            onTap: () => setState(() => _selectedDate = date),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.black : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: isToday && !isSelected ? Border.all(color: Colors.black12) : null,
              ),
              child: Column(
                children: [
                  Text(
                    DateFormat('E').format(date)[0],
                    style: TextStyle(
                      color: isSelected ? Colors.white70 : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('d').format(date),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildManualInputSection(HealthState state) {
    return Column(
      children: [
        _buildSliderInput(
          label: 'Mood',
          value: state.todayJournal.inputs[JournalEntryType.mood] ?? 5,
          min: 1,
          max: 10,
          divisions: 9,
          onChanged: (v) => ref.read(healthProvider.notifier).updateJournal(JournalEntryType.mood, v),
        ),
        _buildSliderInput(
          label: 'Hydration (L)',
          value: state.todayJournal.inputs[JournalEntryType.hydration] ?? 0,
          min: 0,
          max: 4,
          divisions: 8,
          onChanged: (v) => ref.read(healthProvider.notifier).updateJournal(JournalEntryType.hydration, v),
        ),
        _buildSliderInput(
          label: 'Caffeine (mg)',
          value: state.todayJournal.inputs[JournalEntryType.caffeine] ?? 0,
          min: 0,
          max: 400,
          divisions: 8,
          onChanged: (v) => ref.read(healthProvider.notifier).updateJournal(JournalEntryType.caffeine, v),
        ),
      ],
    );
  }
  
  Widget _buildNightInputSection(HealthState state) {
    return Column(
      children: [
        _buildSliderInput(
          label: 'Screen Time in Bed (min)',
          value: state.todayJournal.inputs[JournalEntryType.screenTimeInBed] ?? 0,
          min: 0,
          max: 120,
          divisions: 12,
          onChanged: (v) => ref.read(healthProvider.notifier).updateJournal(JournalEntryType.screenTimeInBed, v),
        ),
      ],
    );
  }

  Widget _buildSliderInput({
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Function(double) onChanged,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.grey.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(value.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
              ],
            ),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              activeColor: Colors.blue,
              inactiveColor: Colors.blue.withOpacity(0.2),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildAutoCollectedList(List<HealthMetric> metrics) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      itemBuilder: (context, index) {
        final m = metrics[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.auto_awesome, size: 20, color: Colors.purple),
          ),
          title: Text(m.type.name),
          trailing: Text('${m.value} ${m.unit}', style: const TextStyle(fontWeight: FontWeight.bold)),
        );
      },
    );
  }
}
