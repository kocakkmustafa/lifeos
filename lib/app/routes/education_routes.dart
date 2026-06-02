import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/paywall/paywall_sheet.dart';
import 'package:lifeos/features/brain/presentation/domain_content_screen.dart';
import 'package:lifeos/features/education/presentation/screens/task_detail_screen.dart';
import 'package:lifeos/features/education/presentation/screens/pomodoro_screen.dart';
import 'package:lifeos/features/education/screens/education_analytics_screen.dart';
import 'package:lifeos/features/education/screens/weekly_planning_screen.dart';
import 'package:lifeos/features/education/presentation/screens/weekly_review_screen.dart';
import 'package:lifeos/features/education/presentation/screens/routine_template_editor_screen.dart';
import 'package:lifeos/features/education/presentation/screens/education_history_screen.dart';

final List<RouteBase> educationRoutes = [
  GoRoute(
    path: '/education',
    builder: (_, __) =>
        const PremiumGate(domain: 'Education', child: EducationScreen()),
  ),
  GoRoute(
      path: '/education-dashboard', redirect: (_, __) => '/education'),
  GoRoute(
    path: '/education/courses',
    builder: (_, __) => const PremiumGate(
        domain: 'Education',
        child: DomainContentScreen(
            title: 'Kurslar', items: [], emptyMessage: 'Henüz kurs eklemedin.')),
  ),
  GoRoute(
    path: '/education/books',
    builder: (_, __) => const PremiumGate(
        domain: 'Education',
        child: DomainContentScreen(
            title: 'Kitaplar', items: [], emptyMessage: 'Henüz kitap eklemedin.')),
  ),
  GoRoute(
    path: '/education/habits',
    builder: (_, __) => const PremiumGate(
        domain: 'Education',
        child: DomainContentScreen(
            title: 'Alışkanlıklar',
            items: [],
            emptyMessage: 'Henüz alışkanlık eklemedin.')),
  ),
  GoRoute(
    path: '/education/goals',
    builder: (_, __) => const PremiumGate(
        domain: 'Education',
        child: DomainContentScreen(
            title: 'Hedefler', items: [], emptyMessage: 'Henüz hedef eklemedin.')),
  ),

  // ── Pomodoro Timer (10 study techniques) ───────────────
  GoRoute(
      path: '/education/pomodoro',
      builder: (_, __) => const PomodoroScreen()),

  // ── Education Analytics (ROI + Flow State) ─────────────
  GoRoute(
      path: '/education/analytics',
      builder: (_, __) => const EducationAnalyticsScreen()),

  // ── Deep education tools ──────────────────────────────
  GoRoute(
      path: '/education/weekly-plan',
      builder: (_, __) => const WeeklyPlanningScreen()),
  GoRoute(
      path: '/education/weekly-review',
      builder: (_, __) => const WeeklyReviewScreen()),
  GoRoute(
      path: '/education/routines',
      builder: (_, __) => const RoutineTemplateEditorScreen()),
  GoRoute(
      path: '/education/history',
      builder: (_, __) => const EducationHistoryScreen()),

  // ── Quarterly Plan (redirect to life feature) ──────────
  GoRoute(
      path: '/education/quarterly-plan',
      redirect: (_, __) => '/life/quarterly-plan'),

  // ── Today > Education front screens ────────────────────
  GoRoute(
    path: '/today/education/task/:id',
    builder: (context, state) {
      final id = state.pathParameters['id'];
      if (id == null || id.isEmpty) {
        return const Scaffold(
            body: Center(child: Text('Missing task id')));
      }
      return TaskDetailScreen(taskId: id);
    },
  ),
];
