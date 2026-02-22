import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/health_dashboard_state.dart';
import '../../providers/health_providers_v2.dart';
import '../../../../core/widgets/fade_in_entry.dart';
import '../widgets/health_index_widget.dart';
import '../widgets/routine_system_widget.dart';
import '../widgets/training_center_widget.dart';
import '../widgets/nutrition_lab_widget.dart';
import '../widgets/medical_archive_widget.dart';
import '../widgets/medication_manager_widget.dart';
import '../widgets/recovery_center_widget.dart';
import '../widgets/stress_cognitive_widget.dart';
import '../widgets/longevity_widget.dart';
import '../widgets/action_plan_widget.dart';
import '../widgets/ai_health_insights_widget.dart';

/// Health & Vitality dashboard — evidence-based, dark glassmorphism theme.
///
/// Dashboard sections (in specified order):
/// 1. Health Index Rings (evidence-based, goal-profile aware)
/// 2. Daily Routine
/// 3. Weekly Routine
/// 4. Fitness widget
/// 5. Diet widget
/// 6. Recovery widget (NEW)
/// 7. Stress & Mind widget (NEW, PSS-10 based)
/// 8. Biology / Medical Archive
/// 9. Medications & Supplements
/// 10. Health Analytics entry card
/// 11. Longevity Mode entry card
/// 12. AI Health Insights (evidence-based, non-diagnostic)
///
/// Crash guard: if dashboard state is invalid (error), a fallback message is
/// shown instead of rendering the full tree. No state mutation in build.
class HealthDashboardScreen extends ConsumerStatefulWidget {
  const HealthDashboardScreen({super.key});

  @override
  ConsumerState<HealthDashboardScreen> createState() =>
      _HealthDashboardScreenState();
}

class _HealthDashboardScreenState extends ConsumerState<HealthDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(healthDashboardProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0E),
      appBar: AppBar(
        title: const Text(
          'Health & Vitality',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.link, color: Colors.greenAccent),
            onPressed: () => context.push('/health/connect'),
            tooltip: 'Connect Health Data',
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined,
                color: Colors.cyanAccent, size: 20),
            onPressed: () => _showDatePicker(context),
            tooltip: 'Date Picker',
          ),
          IconButton(
            icon: const Icon(Icons.analytics_outlined,
                color: Colors.cyanAccent),
            onPressed: () => context.push('/health/analytics'),
            tooltip: 'Analytics',
          ),
        ],
      ),
      body: _buildBody(dashboardState),
    );
  }

  /// Crash guard: do not render main content when state is invalid.
  Widget _buildBody(HealthDashboardState dashboardState) {
    if (dashboardState.errorMessage != null && !dashboardState.isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            'Something went wrong in Health Dashboard',
            style: const TextStyle(color: Colors.red, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _TimeFilterBar(),
          const SizedBox(height: 12),

          const HealthIndexWidget(),
            const SizedBox(height: 12),

            // 2-3. Daily & Weekly Routine
            const FadeInEntry(
              delay: Duration(milliseconds: 150),
              child: RoutineSystemWidget(),
            ),
            const SizedBox(height: 12),

            // 2b. Action Plan (Impact Estimator)
            const FadeInEntry(
              delay: Duration(milliseconds: 155),
              child: ActionPlanWidget(),
            ),
            const SizedBox(height: 12),

            // 4. Training & Performance Center
            const FadeInEntry(
              delay: Duration(milliseconds: 200),
              child: TrainingCenterWidget(),
            ),
            const SizedBox(height: 12),

            // 5. Diet / Nutrition
            const FadeInEntry(
              delay: Duration(milliseconds: 250),
              child: NutritionLabWidget(),
            ),
            const SizedBox(height: 12),

            // 6. Recovery Center
            const FadeInEntry(
              delay: Duration(milliseconds: 300),
              child: RecoveryCenterWidget(),
            ),
            const SizedBox(height: 12),

            // 7. Stress & Mind Center
            const FadeInEntry(
              delay: Duration(milliseconds: 350),
              child: StressCognitiveWidget(),
            ),
            const SizedBox(height: 12),

            // 8. Medications & Supplements
            const FadeInEntry(
              delay: Duration(milliseconds: 400),
              child: MedicationManagerWidget(),
            ),
            const SizedBox(height: 12),

            // 9. Biology & Medical Archive
            const FadeInEntry(
              delay: Duration(milliseconds: 450),
              child: MedicalArchiveWidget(),
            ),
            const SizedBox(height: 12),

            // 10. Health Analytics Entry
            FadeInEntry(
              delay: const Duration(milliseconds: 475),
              child: _EntryCard(
                title: 'Health Analytics',
                subtitle:
                    'Correlations, heatmaps, trends, and performance analysis',
                icon: Icons.analytics,
                color: Colors.blueAccent,
                onTap: () => context
                    .push('/health/analytics'), // Changed here
              ),
            ),
            const SizedBox(height: 12),

            // 11. Longevity Mode
            const FadeInEntry(
              delay: Duration(milliseconds: 500),
              child: LongevityWidget(),
            ),
            const SizedBox(height: 12),

            // 12. Health Timeline
            FadeInEntry(
              delay: const Duration(milliseconds: 550),
              child: _EntryCard(
                title: 'Health Timeline',
                subtitle:
                    'Lifetime milestones, screening reminders, risk transitions',
                icon: Icons.timeline,
                color: Colors.tealAccent,
                onTap: () => context
                    .push('/health/timeline'), // Changed here
              ),
            ),
            const SizedBox(height: 12),

            // 13. AI Health Insights (non-diagnostic)
            const FadeInEntry(
              delay: Duration(milliseconds: 600),
              child: AIHealthInsightsWidget(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      );
  }

  void _showDatePicker(BuildContext context) async {
    await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.cyanAccent,
              surface: Color(0xFF1E1E24),
            ),
          ),
          child: child!,
        );
      },
    );
    if (!mounted) return;
  }
}

class _EntryCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _EntryCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.12)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: color,
                          fontSize: 14,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 11)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: color.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }
}

class _TimeFilterBar extends ConsumerWidget {
  const _TimeFilterBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(healthTimeFilterProvider);
    final filters = {
      HealthTimeFilter.day: 'Day',
      HealthTimeFilter.week: 'Week',
      HealthTimeFilter.month: 'Month',
      HealthTimeFilter.ninety: '90 Days',
      HealthTimeFilter.year: '1 Year',
      HealthTimeFilter.allTime: 'All',
    };

    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: filters.entries.map((entry) {
          final isActive = entry.key == current;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () => ref
                  .read(healthTimeFilterProvider.notifier)
                  .state = entry.key,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isActive
                      ? Colors.cyanAccent.withValues(alpha: 0.15)
                      : Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isActive
                        ? Colors.cyanAccent.withValues(alpha: 0.3)
                        : Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Text(
                  entry.value,
                  style: TextStyle(
                    color:
                        isActive ? Colors.cyanAccent : Colors.white54,
                    fontSize: 12,
                    fontWeight:
                        isActive ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
