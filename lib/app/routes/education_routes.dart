import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/paywall/premium_feature_gate.dart';
import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/education/screens/courses_screen.dart';
import 'package:lifeos/features/education/screens/course_form_screen.dart';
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
    builder: (_, _) => const EducationScreen(),
  ),
  GoRoute(
      path: '/education-dashboard', redirect: (_, _) => '/education'),
  // ── Courses (v2 L8.2 — gerçek kurs/sertifika CRUD) ─────
  GoRoute(
    path: '/education/courses',
    builder: (_, _) => const CoursesScreen(),
  ),
  GoRoute(
    path: '/education/courses/new',
    builder: (_, _) => const CourseFormScreen(),
  ),
  GoRoute(
    path: '/education/courses/:id/edit',
    builder: (_, state) =>
        CourseFormScreen(courseId: state.pathParameters['id']),
  ),
  GoRoute(
    path: '/education/books',
    builder: (context, _) => DomainContentScreen(
        title: AppLocalizations.of(context)!.educationPillBooks,
        items: const [],
        emptyMessage: AppLocalizations.of(context)!.educationBooksEmpty),
  ),
  GoRoute(
    path: '/education/habits',
    builder: (context, _) => DomainContentScreen(
        title: AppLocalizations.of(context)!.educationPillHabits,
        items: const [],
        emptyMessage: AppLocalizations.of(context)!.educationHabitsEmpty),
  ),
  GoRoute(
    path: '/education/goals',
    builder: (context, _) => DomainContentScreen(
        title: AppLocalizations.of(context)!.goals,
        items: const [],
        emptyMessage: AppLocalizations.of(context)!.educationGoalsEmpty),
  ),

  // ── Pomodoro Timer (10 study techniques) ───────────────
  GoRoute(
      path: '/education/pomodoro',
      builder: (_, _) => const PomodoroScreen()),

  // ── Education Analytics (ROI + Flow State) ─────────────
  GoRoute(
      path: '/education/analytics',
      builder: (context, _) => PremiumFeatureGate(
          feature: PremiumFeature.advancedAnalytics,
          label: AppLocalizations.of(context)!.paywallLabelEducationAnalytics,
          child: const EducationAnalyticsScreen())),

  // ── Deep education tools ──────────────────────────────
  GoRoute(
      path: '/education/weekly-plan',
      builder: (_, _) => const WeeklyPlanningScreen()),
  GoRoute(
      path: '/education/weekly-review',
      builder: (_, _) => const WeeklyReviewScreen()),
  GoRoute(
      path: '/education/routines',
      builder: (_, _) => const RoutineTemplateEditorScreen()),
  GoRoute(
      path: '/education/history',
      builder: (_, _) => const EducationHistoryScreen()),

  // ── Quarterly Plan (redirect to life feature) ──────────
  GoRoute(
      path: '/education/quarterly-plan',
      redirect: (_, _) => '/life/quarterly-plan'),

  // ── Today > Education front screens ────────────────────
  GoRoute(
    path: '/today/education/task/:id',
    builder: (context, state) {
      final id = state.pathParameters['id'];
      if (id == null || id.isEmpty) {
        return Scaffold(
            body: Center(
                child: Text(
                    AppLocalizations.of(context)!.routerMissingTaskId)));
      }
      return TaskDetailScreen(taskId: id);
    },
  ),
];
