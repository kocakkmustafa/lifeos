import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/features/paywall/premium_feature_gate.dart';
import 'package:lifeos/features/education/education_screen.dart';
import 'package:lifeos/features/education/screens/courses_screen.dart';
import 'package:lifeos/features/education/screens/course_form_screen.dart';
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
    // `?type=book` → kitap akışı (v2 L-045). Tanınmayan değer formda
    // sessizce `online`'a düşer.
    builder: (_, state) =>
        CourseFormScreen(initialType: state.uri.queryParameters['type']),
  ),
  GoRoute(
    path: '/education/courses/:id/edit',
    builder: (_, state) =>
        CourseFormScreen(courseId: state.pathParameters['id']),
  ),

  // ── v2 L-045 — üç "ekle" vaadi gerçek depolara bağlandı ────────────────
  // ÖNCE: üçü de `DomainContentScreen(items: const [])` + `onAdd` YOK →
  // hub satırı "Okuma listesine ekle" diyor, ekranda ekleme yolu yok.
  // SONRA: hiçbiri yeni depo AÇMAZ — üçünün de kanonik deposu zaten vardı:
  //   kitap        → `Courses` (type='book'); form chip'i ve `courseTypeBook`
  //                  çevirisi zaten mevcuttu → filtreli GÖRÜNÜM
  //   alışkanlık   → `/life/habits` (HabitsScreen + HabitRepository)
  //   hedef        → `/life/goals/new` (GoalSettingScreen + LongTermGoals)
  // İkinci bir depo açmak split-brain üretirdi (L-043'ün `bodyComp` vakası).
  GoRoute(
    path: '/education/books',
    builder: (_, _) => const CoursesScreen(typeFilter: 'book'),
  ),
  // Bu ikisinin lib içinde HİÇ nav kaynağı yoktu (öksüz rota) ve çalışan
  // ikizleri life modülünde duruyordu — derin bağlantılar kırılmasın diye
  // silinmek yerine kanonik yüzeye yönlendirilir.
  GoRoute(path: '/education/habits', redirect: (_, _) => '/life/habits'),
  GoRoute(path: '/education/goals', redirect: (_, _) => '/life/goals/new'),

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
