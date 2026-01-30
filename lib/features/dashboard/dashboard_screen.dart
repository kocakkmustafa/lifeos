import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../common/back_fab.dart';
import '../common/bottom_nav_bar.dart';
import 'presentation/dashboard_metrics_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = ref.watch(dashboardMetricsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('LifeOS Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _todayCard(context, metrics),
          const SizedBox(height: 12),

          _nav(context, 'Analytics', '/analytics'),
          _nav(context, 'Weekly Summary', '/weekly'),
          _nav(context, 'Monthly', '/monthly'),

          const SizedBox(height: 16),
          _nav(context, 'Workouts', '/workouts'),
          _nav(context, 'Nutrition', '/nutrition'),
          _nav(context, 'Finance', '/finance'),
          _nav(context, 'Categories', '/categories'),
          _nav(context, 'Settings', '/settings'),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(),
      floatingActionButton: const AppBackFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }

  Widget _todayCard(BuildContext context, DashboardMetrics metrics) {
    final percent = (metrics.todayProgress * 100).round();

    return Card(
      child: InkWell(
        onTap: () => context.go('/today'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Today',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: metrics.todayProgress),
              const SizedBox(height: 8),
              Text('$percent% (today check-in)'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip('Workout', metrics.gymStreak),
                  _chip('Diet', metrics.dietStreak),
                  _chip('Finance', metrics.financeStreak),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chip(String label, int streak) => Chip(label: Text('$label: ${streak}d'));

  Widget _nav(BuildContext context, String title, String route) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () => context.go(route),
      ),
    );
  }
}
