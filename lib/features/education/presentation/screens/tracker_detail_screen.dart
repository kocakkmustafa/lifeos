import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart' hide educationSettingsProvider;
import 'package:lifeos/features/education/domain/services/education_analytics_service.dart';
import 'package:lifeos/features/education/domain/services/education_paywall_service.dart';

class TrackerDetailScreen extends ConsumerWidget {
  final String trackerId;

  const TrackerDetailScreen({super.key, required this.trackerId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracker = ref.watch(trackerByIdProvider(trackerId));
    final settingsAsync = ref.watch(educationSettingsProvider);
    final isPro = settingsAsync.valueOrNull?.isPro ?? false;

    if (tracker == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text("Tracker not found")),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(tracker.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              // Edit tracker
            },
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            onPressed: () {
              // Archive
            },
            icon: const Icon(Icons.archive),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildProgressCard(tracker),
            const SizedBox(height: 16),
            _buildGoalCard(tracker),
            const SizedBox(height: 16),
            _buildHealthScoreCard(tracker, isPro, context, ref), // Premium
            const SizedBox(height: 16),
            _buildForecastCard(tracker, isPro, context, ref), // Premium
            const SizedBox(height: 16),
            _buildAdaptiveSuggestion(tracker, isPro, context), // Premium logic
            const SizedBox(height: 24),
            _buildQuickActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard(EducationTracker t) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Current Progress",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          "${t.progressWeeklyMinutes}m / ${t.goal.weeklyTargetMinutes}m",
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo)),
                      const Text("This Week",
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                ),
                CircularProgressIndicator(
                  value: t.completionRateWeekly.clamp(0.0, 1.0),
                  backgroundColor: Colors.grey.shade200,
                  color: Colors.indigo,
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (t.behindByMinutes > 0)
              Text("Behind by ${t.behindByMinutes} min",
                  style: const TextStyle(
                      color: Colors.red, fontWeight: FontWeight.w500))
            else
              const Text("On Track",
                  style: TextStyle(
                      color: Colors.green, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalCard(EducationTracker t) {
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
                const Text("Goals",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Icon(Icons.flag_outlined, color: Colors.grey.shade600),
              ],
            ),
            const Divider(),
            _buildGoalRow("Weekly Target", "${t.goal.weeklyTargetMinutes} min"),
            _buildGoalRow(
                "Monthly Target", "${t.goal.monthlyTargetMinutes} min"),
            if (t.goal.deadlineDate != null)
              _buildGoalRow(
                  "Deadline", t.goal.deadlineDate.toString().split(' ').first),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black87)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildHealthScoreCard(
      EducationTracker t, bool isPro, BuildContext context, WidgetRef ref) {
    // Real logic
    final health = EducationAnalyticsService.computeTrackerHealth(
        t, 7); // assuming 7 day active range for calculation context

    return GestureDetector(
      onTap: !isPro
          ? () => EducationPaywallService(
                  () => ref.read(educationSettingsProvider.future))
              .routeToPaywall(context, source: 'Health Score')
          : null,
      child: Card(
        elevation: 2,
        color: Colors.indigo.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.health_and_safety, color: Colors.indigo),
                  const SizedBox(width: 8),
                  const Text("Tracker Health Score",
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Colors.indigo)),
                  const Spacer(),
                  if (!isPro) EducationPaywallService.proBadge(),
                ],
              ),
              const SizedBox(height: 12),
              if (isPro) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Score: ${health.score}/100",
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(
                      health.label,
                      style: TextStyle(
                          color: health.score >= 80
                              ? Colors.green
                              : (health.score >= 50
                                  ? Colors.orange
                                  : Colors.red),
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (health.reasons.isNotEmpty)
                  ...health.reasons.map((r) =>
                      Text("• $r", style: const TextStyle(fontSize: 12))),
                if (health.reasons.isEmpty)
                  const Text("• Everything looks great!",
                      style: TextStyle(fontSize: 12)),
              ] else ...[
                // Locked state
                const Stack(
                  children: [
                    ImageFiltered(
                      imageFilter: ColorFilter.mode(
                          Colors.grey, BlendMode.srcATop),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Score: 85/100",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          Text("• Consistent logs...",
                              style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                    Positioned.fill(
                      child: Center(
                          child:
                              Icon(Icons.lock, color: Colors.indigo, size: 32)),
                    ),
                  ],
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForecastCard(
      EducationTracker t, bool isPro, BuildContext context, WidgetRef ref) {
    // Real logic
    // We need history to calculate avgWeeklyMinutes properly.
    // For now, using t.progressWeeklyMinutes as a proxy for "recent average" to simplify without async fetch here.
    final forecast = EducationAnalyticsService.computeTrackerForecast(
        t, t.progressWeeklyMinutes.toDouble());

    return GestureDetector(
      onTap: !isPro
          ? () => EducationPaywallService(
                  () => ref.read(educationSettingsProvider.future))
              .routeToPaywall(context, source: 'Forecast')
          : null,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.show_chart, color: Colors.purple),
                  const SizedBox(width: 8),
                  const Text("Long-Term Forecast",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const Spacer(),
                  if (!isPro) EducationPaywallService.proBadge(),
                ],
              ),
              const SizedBox(height: 12),
              if (isPro)
                Text(forecast.summary,
                    style: const TextStyle(fontSize: 13, height: 1.4))
              else
                const Stack(
                  // Locked
                  children: [
                    Text(
                        "At current pace (avg 140m/week), you will reach ~78% of your yearly goal.",
                        style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: Colors.transparent,
                            shadows: [
                              Shadow(color: Colors.grey, blurRadius: 10)
                            ])),
                    Positioned.fill(
                      child: Center(
                          child:
                              Icon(Icons.lock, color: Colors.purple, size: 32)),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAdaptiveSuggestion(
      EducationTracker t, bool isPro, BuildContext context) {
    if (!isPro) {
      return const SizedBox.shrink(); // Hide completely or show locked
    }
    // Mock logic for suggestion (real logic would need history trends)
    if (t.completionRateWeekly > 1.0) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.blue.shade200),
          borderRadius: BorderRadius.circular(12),
          color: Colors.blue.shade50,
        ),
        child: Row(
          children: [
            const Icon(Icons.auto_awesome, color: Colors.blue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Adaptive Goal Suggestion",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.blue)),
                  Text(
                      "You're crushing your weekly goal (${(t.completionRateWeekly * 100).toInt()}%)! Increase target by 10%?",
                      style: const TextStyle(fontSize: 12)),
                ],
              ),
            ),
            TextButton(onPressed: () {}, child: const Text("Apply")),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add_task),
            label: const Text("Add to Tomorrow's Plan (+30m)"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              elevation: 1,
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.schedule),
            label: const Text("Add to Weekly Bundle"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              elevation: 1,
            ),
          ),
        ),
      ],
    );
  }
}
