import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/features/education/presentation/widgets/plan_generator_sheet.dart';

class TomorrowsPlanCard extends ConsumerWidget {
  const TomorrowsPlanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final planAsync = ref.watch(tomorrowPlanProvider);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.next_plan_outlined, color: Color(0xFF5A6B8E)),
                    SizedBox(width: 8),
                    Text("Tomorrow's Plan",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                IconButton(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      useRootNavigator: true,
                      builder: (_) => const PlanGeneratorSheet(),
                      shape: const RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(20))),
                    );
                  },
                  icon: const Icon(Icons.bolt, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            planAsync.when(
              loading: () => const Center(
                  child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator())),
              error: (e, s) => Text("Error loading plan: $e"),
              data: (plan) {
                if (plan == null || plan.items.isEmpty) {
                  return _buildEmptyState(context, ref);
                }
                return _buildPlanList(plan);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF5A6B8E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Text(
            "No plan for tomorrow yet.",
            style: TextStyle(color: Color(0xFF5A6B8E), fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  useRootNavigator: true,
                  builder: (_) => const PlanGeneratorSheet(),
                  shape: const RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(20))),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF5A6B8E),
                foregroundColor: Colors.white,
              ),
              child: const Text("Generate Smart Plan"),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "AI will budget your time based on deadlines and goals.",
            style: TextStyle(fontSize: 10, color: Color(0xFF8A887F)),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanList(EducationPlan plan) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (plan.focusMode != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Chip(
              label:
                  Text("Focus: ${plan.focusMode.toString().split('.').last}"),
              backgroundColor: Color(0xFF5A6B8E),
              labelStyle: const TextStyle(fontSize: 11, color: Color(0xFF5A6B8E)),
            ),
          ),
        ...plan.items.map((item) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFF8A887F),
                child: Icon(Icons.school, size: 16, color: Colors.white),
              ),
              title: Text(item.title,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text("${item.plannedMinutes} min",
                  style: const TextStyle(fontSize: 12)),
              trailing:
                  const Icon(Icons.check_circle_outline, color: Color(0xFF8A887F)),
            )),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Color(0xFFEADFCF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Color(0xFFEADFCF)),
          ),
          child: const Row(
            children: [
              Icon(Icons.lightbulb, size: 16, color: Color(0xFFB88A3E)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Why? Focus mode set to 'Deadline First' prioritized the Algebra exam.",
                  style: TextStyle(fontSize: 11, color: Color(0xFF1F1E1B)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
