import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/education_providers.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';

class PlanGeneratorSheet extends ConsumerStatefulWidget {
  const PlanGeneratorSheet({super.key});

  @override
  ConsumerState<PlanGeneratorSheet> createState() => _PlanGeneratorSheetState();
}

class _PlanGeneratorSheetState extends ConsumerState<PlanGeneratorSheet> {
  int _timeBudget = 60;
  PlanFocusMode _focusMode = PlanFocusMode.balanced;
  bool _includeRoutines = true;
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Generate Smart Plan",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text("For Tomorrow", style: TextStyle(color: Color(0xFF8A887F))),
          const SizedBox(height: 24),
          Text("Time Budget: ${_timeBudget}m",
              style: const TextStyle(fontWeight: FontWeight.w600)),
          Slider(
            value: _timeBudget.toDouble(),
            min: 15,
            max: 300,
            divisions: 19,
            label: "$_timeBudget min",
            onChanged: (v) => setState(() => _timeBudget = v.toInt()),
          ),
          const Divider(),
          const Text("Focus Mode",
              style: TextStyle(fontWeight: FontWeight.w600)),
          Wrap(
            spacing: 8,
            children: PlanFocusMode.values.map((mode) {
              final isSelected = mode == _focusMode;
              return ChoiceChip(
                label: Text(mode.toString().split('.').last.toUpperCase()),
                selected: isSelected,
                onSelected: (v) => setState(() => _focusMode = mode),
              );
            }).toList(),
          ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text("Include Routine Blocks"),
            value: _includeRoutines,
            onChanged: (v) => setState(() => _includeRoutines = v),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isGenerating ? null : _generate,
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF5A6B8E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              icon: _isGenerating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.auto_awesome),
              label: const Text("Generate Plan"),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generate() async {
    setState(() => _isGenerating = true);

    // Call service
    final service = ref.read(educationPlanningServiceProvider);
    final plan = await service.generatePlanForDate(
      date: DateTime.now().add(const Duration(days: 1)),
      timeBudgetMinutes: _timeBudget,
      focusMode: _focusMode,
      includeRoutines: _includeRoutines,
    );

    // Save Plan
    final repo = ref.read(educationPlanRepositoryProvider);
    await repo.save(plan);
    ref.invalidate(educationPlanProvider); // update UI

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Plan Generated!")));
    }
  }
}
