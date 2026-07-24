// v2 L8.2 — Kurslar listesi render sözleşmesi: boş durumda EmptyState + CTA,
// doluysa kurs adı satırı ve %100 ilerlemede sertifika rozeti görünür.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/education/screens/courses_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;
  late CoursesRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = CoursesRepository(db);
  });
  tearDown(() async => db.close());

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [coursesRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: CoursesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('boş durumda EmptyState + CTA görünür', (tester) async {
    await pumpScreen(tester);

    expect(
        find.text('Henüz kurs eklemedin. İlkini ekle — okul, bir online '
            'kurs ya da çalıştığın bir kitap.'),
        findsOneWidget);
    expect(find.text('Kurs ekle'), findsWidgets);
  });

  testWidgets('1 kursla ad satırı görünür, sertifika rozeti yok (<%100)',
      (tester) async {
    await repo.upsertCourse(
      name: 'Flutter Bootcamp',
      type: 'online',
      startDate: '2026-01-01',
      progressPct: 45,
    );

    await pumpScreen(tester);

    expect(find.text('Flutter Bootcamp'), findsOneWidget);
    expect(find.byIcon(Icons.workspace_premium), findsNothing);
  });

  testWidgets('%100 ilerlemede sertifika rozeti görünür', (tester) async {
    await repo.upsertCourse(
      name: 'AWS Sertifikası',
      type: 'online',
      startDate: '2026-01-01',
      progressPct: 100,
      certificateUrl: 'https://example.com/cert/123',
    );

    await pumpScreen(tester);

    expect(find.byIcon(Icons.workspace_premium), findsOneWidget);
  });
}
