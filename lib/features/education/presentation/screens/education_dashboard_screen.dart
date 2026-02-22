import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/education_providers.dart';
import '../widgets/deadline_radar_header.dart';
import '../widgets/hero_summary_card.dart';
import '../widgets/skill_map_card.dart';
import '../widgets/growth_feed_card.dart';
import '../widgets/optimization_dashboard.dart';
import '../widgets/education_badges_card.dart';
import '../sheets/growth_profile_sheet.dart';
import '../widgets/range_selector_sheet.dart';
import '../widgets/tasks_assignments_card.dart';
import '../widgets/tomorrows_plan_card.dart';
import '../widgets/trackers_list_card.dart';
import '../widgets/weekly_schedule_card.dart';
import '../widgets/keep_it_up_card.dart';
import '../widgets/insights_modal.dart';
import '../widgets/education_settings_sheet.dart';

class EducationDashboardScreen extends ConsumerWidget {
  const EducationDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch trackers to trigger rebuilds on updates
    ref.watch(educationTrackersProvider);
    
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text("Education Center"),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                useRootNavigator: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const GrowthProfileSheet(),
              );
            },
            icon: const Icon(Icons.person_outline),
            tooltip: "Growth Profile",
          ),
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context, 
                isScrollControlled: true,
                builder: (_) => const InsightsModal(),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
              );
            }, 
            icon: const Icon(Icons.insights),
            tooltip: "Insights",
          ),
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context, 
                builder: (_) => const EducationSettingsSheet(),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
              );
            }, 
            icon: const Icon(Icons.settings),
            tooltip: "Settings",
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Invalidate providers to refetch
          ref.invalidate(educationLogsInRangeProvider);
          ref.invalidate(educationMetricsProvider);
          ref.invalidate(tomorrowPlanProvider);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(), // allow refresh on empty
          child: Column(
            children: const [
              HeroSummaryCard(),
              SizedBox(height: 16),
              SkillMapCard(),
              SizedBox(height: 16),
              GrowthFeedCard(),
              SizedBox(height: 16),
              OptimizationDashboard(),
              SizedBox(height: 16),
              EducationBadgesCard(),
              SizedBox(height: 16),
              TrackersListCard(),
              SizedBox(height: 24),
              TasksAssignmentsCard(),
              SizedBox(height: 24),
              TomorrowsPlanCard(),
              SizedBox(height: 24),
              WeeklyScheduleCard(),
              SizedBox(height: 24),
              KeepItUpCard(),
              SizedBox(height: 48),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
           // Quick Action: Log Study? or Add Task?
           // Maybe Quick Log
        },
        label: const Text("Log Study"),
        icon: const Icon(Icons.timer),
        backgroundColor: Colors.indigo,
      ),
    );
  }
}
