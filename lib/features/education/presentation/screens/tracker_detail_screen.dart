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
      backgroundColor: Color(0xFF8A887F),
      appBar: AppBar(
        title: Text(tracker.title),
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF1F1E1B),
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
            _buildHealthScoreCard(tracker, isPro, context), // Premium
            const SizedBox(height: 16),
            _buildForecastCard(tracker, isPro, context), // Premium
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
                              color: Color(0xFF5A6B8E))),
                      const Text("This Week",
                          style: TextStyle(color: Color(0xFF8A887F))),
                    ],
                  ),
                ),
                CircularProgressIndicator(
                  value: t.completionRateWeekly.clamp(0.0, 1.0),
                  backgroundColor: Color(0xFF8A887F),
                  color: Color(0xFF5A6B8E),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (t.behindByMinutes > 0)
              Text("Behind by ${t.behindByMinutes} min",
                  style: const TextStyle(
                      color: Color(0xFFA84A3A), fontWeight: FontWeight.w500))
            else
              const Text("On Track",
                  style: TextStyle(
                      color: Color(0xFF6B8E5A), fontWeight: FontWeight.w500)),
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
                Icon(Icons.flag_outlined, color: Color(0xFF8A887F)),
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
          Text(label, style: const TextStyle(color: Color(0xFF1F1E1B))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildHealthScoreCard(
      EducationTracker t, bool isPro, BuildContext context) {
    // Real logic
    final health = EducationAnalyticsService.computeTrackerHealth(
        t, 7); // assuming 7 day active range for calculation context

    return GestureDetector(
      onTap: !isPro
          ? () => EducationPaywallService(() {
                throw UnimplementedError();
              }).routeToPaywall(context, source: 'Health Score')
          : null,
      child: Card(
        elevation: 2,
        color: Color(0xFF5A6B8E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.health_and_safety, color: Color(0xFF5A6B8E)),
                  const SizedBox(width: 8),
                  const Text("Tracker Health Score",
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: Color(0xFF5A6B8E))),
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
                              ? Color(0xFF6B8E5A)
                              : (health.score >= 50
                                  ? Color(0xFFC86B3C)
                                  : Color(0xFFA84A3A)),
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
                          Color(0xFF8A887F), BlendMode.srcATop),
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
                              Icon(Icons.lock, color: Color(0xFF5A6B8E), size: 32)),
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
      EducationTracker t, bool isPro, BuildContext context) {
    // Real logic
    // We need history to calculate avgWeeklyMinutes properly.
    // For now, using t.progressWeeklyMinutes as a proxy for "recent average" to simplify without async fetch here.
    final forecast = EducationAnalyticsService.computeTrackerForecast(
        t, t.progressWeeklyMinutes.toDouble());

    return GestureDetector(
      onTap: !isPro
          ? () => EducationPaywallService(() {
                throw UnimplementedError();
              }).routeToPaywall(context, source: 'Forecast')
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
                  const Icon(Icons.show_chart, color: Color(0xFF8E6BA0)),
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
                              Shadow(color: Color(0xFF8A887F), blurRadius: 10)
                            ])),
                    Positioned.fill(
                      child: Center(
                          child:
                              Icon(Icons.lock, color: Color(0xFF8E6BA0), size: 32)),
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
          border: Border.all(color: Color(0xFF5A6B8E)),
          borderRadius: BorderRadius.circular(12),
          color: Color(0xFF5A6B8E),
        ),
        child: Row(
          children: [
            const Icon(Icons.auto_awesome, color: Color(0xFF5A6B8E)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Adaptive Goal Suggestion",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Color(0xFF5A6B8E))),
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
              foregroundColor: Color(0xFF1F1E1B),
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
              foregroundColor: Color(0xFF1F1E1B),
              elevation: 1,
            ),
          ),
        ),
      ],
    );
  }
}
