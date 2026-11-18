// LIFE-UI-06 — Kurslar listesi (salt okur) render sözleşmesi.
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

  testWidgets('boş durumda nötr boş durum + Sohbette sor; ekleme vaadi yok', (
    tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('Henüz kayıtlı kurs yok.'), findsOneWidget);
    expect(find.text('Sohbette sor'), findsOneWidget);
    // Sohbet kurs oluşturamaz: hiçbir "ekle/düzelt/yanıtla" vaadi olmaz.
    expect(find.textContaining('Sohbette ekle'), findsNothing);
    expect(find.textContaining('Sohbette çalışma kaydı'), findsNothing);
    expect(find.text('Kurs ekle'), findsNothing);
  });

  testWidgets(
    '1 kursla ad satırı ve %45 metni görünür, sertifika yok (<%100)',
    (tester) async {
      await repo.upsertCourse(
        name: 'Flutter Bootcamp',
        type: 'online',
        startDate: '2026-01-01',
        progressPct: 45,
      );

      await pumpScreen(tester);

      expect(find.text('Flutter Bootcamp'), findsOneWidget);
      expect(find.text('%45'), findsOneWidget);
      expect(find.byIcon(Icons.workspace_premium_outlined), findsNothing);
    },
  );

  testWidgets('%100 ilerlemede Bitti ve sertifika düğmesi görünür', (
    tester,
  ) async {
    await repo.upsertCourse(
      name: 'AWS Sertifikası',
      type: 'online',
      startDate: '2026-01-01',
      progressPct: 100,
      certificateUrl: 'https://example.com/cert/123',
    );

    await pumpScreen(tester);

    expect(find.text('Bitti'), findsOneWidget);
    expect(find.byIcon(Icons.workspace_premium_outlined), findsOneWidget);
    final size = tester.getSize(
      find
          .ancestor(
            of: find.byIcon(Icons.workspace_premium_outlined),
            matching: find.byType(SizedBox),
          )
          .first,
    );
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('textScaler 2.0 ile taşma yok', (tester) async {
    await repo.upsertCourse(
      name: 'Çok uzun bir kurs adı: derin öğrenmeye giriş ve uygulamalar',
      type: 'online',
      platform: 'Uzun bir platform adı',
      startDate: '2026-01-01',
      progressPct: 100,
      certificateUrl: 'https://example.com/cert/123',
    );
    tester.view.physicalSize = const Size(360, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [coursesRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2.0)),
            child: child!,
          ),
          home: const CoursesScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
