import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/programs/program_detail_screen.dart';
import 'package:lifeos/features/programs/programs_list_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

// LIFE-UI-06 — Program ekranları: 2.0 yazı ölçeğinde taşma yok, sohbet
// bağlantısı yalnız "Sohbette sor", emoji yok.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  for (final locale in ['tr', 'en']) {
    for (final detail in [false, true]) {
      testWidgets('$locale ${detail ? 'detail' : 'list'} 2x text', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = ProgramsRepository(db);
        await repo.seedDefaultsIfEmpty();
        final e = await repo.enroll('seed.sleep-reset-7');
        await repo.markDayCompleted(e, 1);
        final router = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) => detail
                  ? const ProgramDetailScreen(programId: 'seed.sleep-reset-7')
                  : const ProgramsListScreen(),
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
              builder: (c, child) => MediaQuery(
                data: MediaQuery.of(
                  c,
                ).copyWith(textScaler: const TextScaler.linear(2.0)),
                child: child!,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final ask = find.text(locale == 'tr' ? 'Sohbette sor' : 'Ask in chat');
        await tester.scrollUntilVisible(
          ask,
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(ask, findsOneWidget);
        expect(tester.takeException(), isNull);
        final emoji = RegExp(
          r'[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]',
          unicode: true,
        );
        for (final t in tester.widgetList<Text>(find.byType(Text))) {
          expect(emoji.hasMatch(t.data ?? ''), isFalse, reason: t.data);
        }
      });
    }
  }
}
