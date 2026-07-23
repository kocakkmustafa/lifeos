// v2 L6 WP3 — import UI widget testleri.
//
// Dosya-seçici (file_selector) gerçek bir platform kanalı açtığı için widget
// testinde MOCK'lanmaz/tetiklenmez — bunun yerine aşamalar test edilebilir,
// provider'sız SAF widget'lara ayrılmıştır (bkz. import_screen.dart dosya
// başlığı): [ImportDrivvoUnsupportedCard] ve [ImportPreviewSection] sahte
// veriyle doğrudan render edilir. Aşama A (dosya seç) ise ImportScreen'in
// varsayılan (ilk) durumu olduğu için dosya seçilmeden test edilebilir.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import 'package:lifeos/features/import/presentation/import_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

Future<void> _pumpScreen(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1170, 3200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpBare(WidgetTester tester, Widget child) async {
  await _pumpScreen(tester, Scaffold(body: child));
}

void main() {
  testWidgets(
      'Aşama A: başlık + dosya-seç butonu + desteklenen format listesi render olur',
      (tester) async {
    await _pumpScreen(tester, const ImportScreen());

    expect(find.text('Veri içe aktar'), findsOneWidget); // top bar başlığı
    expect(find.text('Dosya seç'), findsOneWidget);
    expect(find.textContaining('Fuelio'), findsOneWidget);
    expect(find.textContaining('Loop Habit Tracker'), findsOneWidget);
  });

  testWidgets('Drivvo dürüst-red kartı mesajı render eder', (tester) async {
    await _pumpBare(
        tester, const ImportDrivvoUnsupportedCard(message: 'Test drivvo mesajı'));

    expect(find.text('Test drivvo mesajı'), findsOneWidget);
  });

  testWidgets(
      'ImportPreviewSection: sayılar + hata satırı + hedef araç dropdown render olur',
      (tester) async {
    final report = ImportParseReport(
      format: 'fuelio',
      rows: [
        ImportRow(
          kind: ImportRowKind.fuelRecord,
          date: DateTime(2026, 7, 1),
          sourceLine: 2,
          amount: 500.0,
          recordType: 'fuel',
        ),
      ],
      errors: const [ImportRowError(line: 5, reason: 'badDate')],
    );
    final plan = ImportPlan(
      [
        ImportPlanItem(
            row: report.rows.single, decision: ImportRowDecision.apply),
      ],
    );
    final vehicle = PhysicalAssetData(
      id: 'asset-1',
      name: 'Honda Civic',
      kind: 'vehicle',
      currency: 'USD',
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );

    await _pumpBare(
      tester,
      ImportPreviewSection(
        report: report,
        plan: plan,
        needsVehicleTarget: true,
        vehicles: [vehicle],
        targetAssetId: null,
        onTargetAssetChanged: (_) {},
        onGoToAssets: () {},
        habitNames: const [],
        routines: const [],
        routineIdByHabit: const {},
        onHabitRoutineChanged: (_, _) {},
        includeDuplicates: false,
        onIncludeDuplicatesChanged: (_) {},
        saving: false,
        onApply: () {},
      ),
    );

    // Sayılar: 1 satır okundu · 1 hata.
    expect(find.textContaining('1 satır okundu'), findsOneWidget);
    // Hata satırı: satır no + lokalize neden.
    expect(find.textContaining('Satır 5'), findsOneWidget);
    expect(find.textContaining('Tarih okunamadı'), findsOneWidget);
    // Hedef araç dropdown'ı render olur (başlık etiketi).
    expect(find.text('Hedef araç'), findsWidgets);
    expect(find.byType(DropdownButtonFormField<String?>), findsOneWidget);
    // Dropdown'ı açınca araç adı seçenek olarak görünür.
    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await tester.pumpAndSettle();
    expect(find.text('Honda Civic'), findsWidgets);
  });

  testWidgets(
      'ImportDaylioMoodMappingSection (mühür P1-2): başlık + etiket dropdown\'ları '
      '+ Devam butonu render olur', (tester) async {
    String? changedLabel;
    int? changedLevel;

    await _pumpBare(
      tester,
      ImportDaylioMoodMappingSection(
        unresolvedLabels: const ['harika', 'meh-ish'],
        selections: const {},
        onSelectionChanged: (label, level) {
          changedLabel = label;
          changedLevel = level;
        },
        onContinue: () {},
      ),
    );

    expect(find.text('Ruh hâli etiketlerini eşle'), findsOneWidget);
    // İki benzersiz etiket için iki dropdown alanı (labelText = etiket adı).
    expect(find.text('harika'), findsOneWidget);
    expect(find.text('meh-ish'), findsOneWidget);
    expect(find.text('Devam'), findsOneWidget);

    // İlk dropdown'ı açıp "3 Orta" seçeneğini seçince callback tetiklenir.
    final dropdowns = find.byType(DropdownButtonFormField<int?>);
    expect(dropdowns, findsNWidgets(2));
    await tester.tap(dropdowns.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('3 Orta').last);
    await tester.pumpAndSettle();

    expect(changedLabel, 'harika');
    expect(changedLevel, 3);
  });
}
