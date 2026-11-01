import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/programs/program_detail_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// SQLite timestamps have second precision: tied history rows may precede the
// fresh enrollment. Force that valid ordering rather than depending on UUIDs.
class _TiedHistoryFirst extends ProgramsRepository {
  _TiedHistoryFirst(super.db);
  @override
  Future<List<ProgramEnrollment>> allEnrollments() async {
    final rows = await super.allEnrollments();
    rows.sort(
      (a, b) => b.completedDays.length.compareTo(a.completedDays.length),
    );
    return rows;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  for (final locale in ['en', 'tr']) {
    testWidgets('$locale newest paused run remains selected', (tester) async {
      tester.view.physicalSize = const Size(1100, 2200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = ProgramsRepository(db);
      await repo.seedDefaultsIfEmpty();
      const program = 'seed.sleep-reset-7';
      final old = await repo.enroll(program);
      await repo.markDayCompleted(old, 1);
      await repo.pauseEnrollment(old);
      final newest = await repo.enroll(program);
      for (var day = 1; day <= 3; day++) {
        await repo.markDayCompleted(newest, day);
      }
      await repo.pauseEnrollment(newest);
      // Force distinct historical timestamps; query order is newest first.
      await db.customStatement(
        'UPDATE program_enrollments SET created_at=1 WHERE id=?',
        [old],
      );
      await db.customStatement(
        'UPDATE program_enrollments SET created_at=2 WHERE id=?',
        [newest],
      );
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const ProgramDetailScreen(programId: program),
          ),
        ],
      );
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        router.dispose();
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [programsRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp.router(
            routerConfig: router,
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('3/7'), findsOneWidget);
      expect(find.textContaining('1/7'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      '$locale completed program restart paints fresh active progress',
      (tester) async {
        tester.view.physicalSize = const Size(1100, 2200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = _TiedHistoryFirst(db);
        await repo.seedDefaultsIfEmpty();
        const program = 'seed.sleep-reset-7';
        final old = await repo.enroll(program);
        for (var day = 1; day <= 7; day++) {
          await repo.markDayCompleted(old, day);
        }
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => const ProgramDetailScreen(programId: program),
            ),
          ],
        );
        addTearDown(() async {
          await tester.pumpWidget(const SizedBox.shrink());
          router.dispose();
        });
        await tester.pumpWidget(
          ProviderScope(
            overrides: [programsRepositoryProvider.overrideWithValue(repo)],
            child: MaterialApp.router(
              routerConfig: router,
              locale: Locale(locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final label = locale == 'en'
            ? 'Restart program'
            : 'Programı tekrar başlat';
        final button = find.text(label);
        expect(button, findsOneWidget);
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(
          find.text(label),
          findsNothing,
          reason: 'fresh active run must replace completed history',
        );
        final fresh = (await repo.activeEnrollments()).single;
        expect(fresh.id, isNot(old));
        expect(fresh.completedDays, isEmpty);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
