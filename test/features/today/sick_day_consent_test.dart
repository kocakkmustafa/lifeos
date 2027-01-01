// L2-173 on the sick day card (L2-103), with the real gate, sheet and service:
// "Not now" is said once, never as a failure to try again.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/health_value_consent_binding.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/education/data/repositories/daily_task_progress_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_task_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/sick_day.dart';
import 'package:lifeos/features/today/widgets/sick_day_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _R extends Fake implements RoutineRepository {}

class _P extends Fake implements ProgramsRepository {}

class _T extends Fake implements EducationTaskRepository {}

class _D extends Fake implements DailyTaskProgressRepository {}

void main() {
  testWidgets('sick day after Not now: what is said', (tester) async {
    ScopeService.setCurrentUserId(null);
    ConsentService.debugResetQueues();
    addTearDown(() => HealthValueConsent.gate = null);
    final nav = GlobalKey<NavigatorState>();
    late WidgetRef root;
    final router = GoRouter(
      navigatorKey: nav,
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              Scaffold(body: ListView(children: const [SickDayCard()])),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          consentStoreProvider.overrideWithValue(InMemoryConsentStore()),
          consentAccountIdProvider.overrideWith((_) => null),
          consentEffectsProvider.overrideWithValue(const NoConsentEffects()),
          todayDateProvider.overrideWithValue(DateTime(2026, 12, 31)),
          sickDayServiceProvider.overrideWithValue(
            SickDayService(
              routines: _R(),
              programs: _P(),
              studyTasks: _T(),
              studyProgress: _D(),
              history: (_) => null,
            ),
          ),
        ],
        child: Consumer(
          builder: (_, ref, _) {
            root = ref;
            return MaterialApp.router(
              routerConfig: router,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    bindHealthValueConsent(root.read, navigator: () => nav.currentContext);
    final l = lookupAppLocalizations(const Locale('en'));
    await tester.tap(find.byKey(const Key('sick_day_mark')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('health-value-notnow')));
    await tester.pumpAndSettle();
    final seen = <String>[];
    for (var i = 0; i < 15; i++) {
      for (final (n, x) in [
        ('refused', l.healthConsentRefused),
        ('not applied, try again', l.commonNotSavedSnack),
      ]) {
        if (find.text(x).evaluate().isNotEmpty &&
            (seen.isEmpty || seen.last != n)) {
          seen.add(n);
        }
      }
      await tester.pump(const Duration(seconds: 1));
    }
    expect(seen, ['refused']);
  });
}
