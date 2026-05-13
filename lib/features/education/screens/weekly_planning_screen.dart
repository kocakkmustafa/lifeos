import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/providers/education_provider.dart';

class WeeklyPlanningScreen extends ConsumerStatefulWidget {
  const WeeklyPlanningScreen({super.key});

  @override
  ConsumerState<WeeklyPlanningScreen> createState() =>
      _WeeklyPlanningScreenState();
}

class _WeeklyPlanningScreenState extends ConsumerState<WeeklyPlanningScreen> {
  final _targetHoursController = TextEditingController(text: "15");
  // Map courseId -> hours
  final Map<String, double> _courseAllocations = {};

  @override
  void initState() {
    super.initState();
    // In a real app, we would load existing allocations.
    // For now, we initialize with 0 or default logic in build/didChangeDependencies
  }

  @override
  void dispose() {
    _targetHoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(educationProvider);
    final courses = state.courses;

    // Initialize allocations if empty (one-time logic for now)
    if (_courseAllocations.isEmpty && courses.isNotEmpty) {
      for (var course in courses) {
        _courseAllocations[course.id] = course.weeklyHoursTarget;
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("Weekly Plan")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Set Your Target",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _targetHoursController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Total Weekly Hours",
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixText: "hrs",
              ),
            ),
            const SizedBox(height: 32),
            const Text("Allocate Time",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Text("Distribute your target hours across active courses.",
                style: TextStyle(color: Color(0xFF8A887F))),
            const SizedBox(height: 16),
            if (courses.isEmpty)
              const Center(
                  child: Text("No courses available to plan.",
                      style: TextStyle(color: Color(0xFF8A887F)))),
            ...courses.map((course) {
              final allocated = _courseAllocations[course.id] ?? 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: Text(course.title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600),
                                overflow: TextOverflow.ellipsis)),
                        Text("${allocated.toStringAsFixed(1)} hrs"),
                      ],
                    ),
                    Slider(
                      value: allocated,
                      min: 0,
                      max: 20,
                      divisions: 40,
                      label: allocated.toString(),
                      onChanged: (val) {
                        setState(() {
                          _courseAllocations[course.id] = val;
                        });
                      },
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  ref.read(educationProvider.notifier).updateWeeklyPlan(_courseAllocations);
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Plan Saved!")));
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Color(0xFF5A6B8E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("Save Weekly Plan"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
