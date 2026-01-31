import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/navigation/home_shell.dart';
import '../features/analytics/analytics_screen.dart';
import '../features/debug/mvp_gate_screen.dart';
import '../features/today/today_screen.dart';
import '../features/weekly/weekly_screen.dart';
import '../features/monthly/monthly_screen.dart';
import '../features/log_edit/log_edit_screen.dart';
import '../features/workouts/workouts_screen.dart';
import '../features/nutrition/nutrition_screen.dart';
import '../features/finance/finance_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/trackers/trackers_screen.dart';
import '../features/trackers/tracker_detail_screen.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomeShell()),
    GoRoute(path: '/today', builder: (_, __) => const TodayScreen()),
    GoRoute(path: '/weekly', builder: (_, __) => const WeeklyScreen()),
    GoRoute(path: '/monthly', builder: (_, __) => const MonthlyScreen()),
    GoRoute(path: '/analytics', builder: (_, __) => const AnalyticsScreen()),
    GoRoute(
      path: '/log/edit',
      builder: (context, state) {
        final date = state.uri.queryParameters['date'];
        if (date == null || date.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('Missing date parameter')),
          );
        }
        return LogEditScreen(dateKey: date);
      },
    ),
    GoRoute(path: '/workouts', builder: (_, __) => const WorkoutsScreen()),
    GoRoute(path: '/nutrition', builder: (_, __) => const NutritionScreen()),
    GoRoute(path: '/finance', builder: (_, __) => const FinanceScreen()),
    GoRoute(path: '/trackers', builder: (_, __) => const TrackersScreen()),
    GoRoute(
      path: '/trackers/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        if (id == null || id.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('Missing tracker id')),
          );
        }
        return TrackerDetailScreen(trackerId: id);
      },
    ),
    GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    if (kDebugMode)
      GoRoute(
        path: '/debug/mvp-gate',
        builder: (_, __) => const MvpGateScreen(),
      ),
  ],
);
