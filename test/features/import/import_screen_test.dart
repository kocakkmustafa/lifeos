// v2 L6 WP3 — import UI widget testleri.
//
// Dosya-seçici (file_selector) gerçek bir platform kanalı açtığı için widget
// testinde MOCK'lanmaz/tetiklenmez — bunun yerine aşamalar test edilebilir,
// provider'sız SAF widget'lara ayrılmıştır (bkz. import_screen.dart dosya
// başlığı): [ImportDrivvoUnsupportedCard] ve [ImportPreviewSection] sahte
// veriyle doğrudan render edilir. Aşama A (dosya seç) ise ImportScreen'in
// varsayılan (ilk) durumu olduğu için dosya seçilmeden test edilebilir.
import 'dart:ui' show CheckedState;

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

ImportPlanItem _row(DateTime date, ImportRowDecision decision, String? why) =>
    ImportPlanItem(
      row: ImportRow(
        kind: ImportRowKind.costRecord,
        date: date,
        sourceLine: 2,
        amount: 7.5,
      ),
      decision: decision,
      reason: why,
    );

/// The list before the import and, below it, what a finished import lists.
Future<void> _pumpRows(
  WidgetTester tester,
  Locale locale,
  List<ImportPlanItem> items, {
  Size size = const Size(1170, 3200),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ImportPreviewSection(
                report: ImportParseReport(
                  format: 'fuelio',
                  rows: [for (final i in items) i.row],
                  errors: const [],
                ),
                plan: ImportPlan(items),
                needsVehicleTarget: false,
                vehicles: const [],
                targetAssetId: null,
                onTargetAssetChanged: (_) {},
                onGoToAssets: () {},
                habitNames: const [],
                routines: const [],
                routineIdByHabit: const {},
                onHabitRoutineChanged: (_, _) {},
                includedDuplicates: const {},
                onDuplicateToggled: (_, _) {},
                onIncludeAllDuplicatesChanged: (_) {},
                saving: false,
                onApply: () {},
              ),
              ImportNotTaken(
                items: [
                  for (final i in items)
                    if (i.decision == ImportRowDecision.notTaken) i,
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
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
    },
  );

  testWidgets('Drivvo dürüst-red kartı mesajı render eder', (tester) async {
    await _pumpBare(
      tester,
      const ImportDrivvoUnsupportedCard(message: 'Test drivvo mesajı'),
    );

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
      final plan = ImportPlan([
        ImportPlanItem(
          row: report.rows.single,
          decision: ImportRowDecision.apply,
        ),
      ]);
      final vehicle = PhysicalAssetData(
        ownerRef: 'guest',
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
          includedDuplicates: const {},
          onDuplicateToggled: (_, _) {},
          onIncludeAllDuplicatesChanged: (_) {},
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
    },
  );

  testWidgets(
    'ImportDaylioMoodMappingSection (mühür P1-2): başlık + etiket dropdown\'ları '
    '+ Devam butonu render olur',
    (tester) async {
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
    },
  );

  testWidgets('a row the app cannot show: named before the import, which can '
      'still run, and listed after it', (tester) async {
    final item = ImportPlanItem(
      row: ImportRow(
        kind: ImportRowKind.costRecord,
        date: DateTime(1969, 7, 8),
        sourceLine: 2,
        amount: 7.5,
      ),
      decision: ImportRowDecision.notTaken,
      reason: 'before1970',
    );
    var applied = 0;
    await _pumpBare(
      tester,
      SingleChildScrollView(
        child: Column(
          children: [
            ImportPreviewSection(
              report: ImportParseReport(
                format: 'fuelio',
                rows: [item.row],
                errors: const [],
              ),
              plan: ImportPlan([item]),
              needsVehicleTarget: false,
              vehicles: const [],
              targetAssetId: null,
              onTargetAssetChanged: (_) {},
              onGoToAssets: () {},
              habitNames: const [],
              routines: const [],
              routineIdByHabit: const {},
              onHabitRoutineChanged: (_, _) {},
              includedDuplicates: const {},
              onDuplicateToggled: (_, _) {},
              onIncludeAllDuplicatesChanged: (_) {},
              saving: false,
              onApply: () => applied++,
            ),
            ImportNotTaken(items: [item]),
          ],
        ),
      ),
    );
    expect(find.text('Atlandı'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            (w.data ?? '').contains('1969') &&
            (w.data ?? '').endsWith(' · Atlandı'),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('İçe aktar'));
    await tester.tap(find.text('İçe aktar'));
    expect(applied, 1);
  });

  for (final (locale, sentence, skipped, apply) in [
    ('tr', "Alınmadı: gün 1970'ten önce", 'Atlandı', 'Uygula'),
    ('en', 'Not taken over: the day is before 1970', 'Skipped', 'Apply'),
  ]) {
    testWidgets('a row before 1970 says why, in the list and in the result; '
        'other rows do not ($locale)', (tester) async {
      await _pumpRows(tester, Locale(locale), [
        _row(DateTime(1969, 7, 8), ImportRowDecision.notTaken, 'before1970'),
        _row(DateTime.now(), ImportRowDecision.apply, null),
        _row(DateTime(2026, 7, 8), ImportRowDecision.notTaken, 'noRecord'),
      ]);
      // Once in the list before the import, once in the result.
      expect(find.text(sentence), findsNWidgets(2));
      expect(find.text(apply), findsOneWidget);
      // The two rows that were left out keep the word they had.
      expect(find.text(skipped), findsNWidgets(2));
      expect(find.textContaining(' · $skipped'), findsNWidgets(2));
    });
  }

  testWidgets(
    'the reason fits every language at large text on a small screen',
    (tester) async {
      for (final locale in AppLocalizations.supportedLocales) {
        for (final scale in [1.0, 1.3, 2.0, 3.0]) {
          await _pumpRows(
            tester,
            locale,
            [
              _row(
                DateTime(1969, 7, 8),
                ImportRowDecision.notTaken,
                'before1970',
              ),
              _row(DateTime(2026, 7, 8), ImportRowDecision.duplicate, null),
            ],
            size: const Size(320, 640),
            textScale: scale,
          );
          final l10n = AppLocalizations.of(
            tester.element(find.byType(ImportNotTaken)),
          )!;
          expect(
            find.text(l10n.importReasonBefore1970),
            findsNWidgets(2),
            reason: '$locale $scale',
          );
          expect(tester.takeException(), isNull, reason: '$locale $scale');
        }
      }
    },
  );

  testWidgets(
    'ImportPreviewSection (LIFE-P1-01c): mükerrer satır onay kutusu yalnız o '
    'satırı seçer; uygula düğmesi seçimle açılır',
    (tester) async {
      final rows = [
        for (var d = 1; d <= 3; d++)
          ImportRow(
            kind: ImportRowKind.financeExpense,
            date: DateTime(2026, 7, d),
            sourceLine: d + 1,
            amount: 10.0 * d,
          ),
      ];
      final plan = ImportPlan([
        for (final r in rows)
          ImportPlanItem(row: r, decision: ImportRowDecision.duplicate),
      ]);
      final selected = <int>{};
      var applied = 0;
      await _pumpBare(
        tester,
        StatefulBuilder(
          builder: (context, setState) => SingleChildScrollView(
            child: ImportPreviewSection(
              report: ImportParseReport(
                format: 'genericFinance',
                rows: rows,
                errors: const [],
              ),
              plan: plan,
              needsVehicleTarget: false,
              vehicles: const [],
              targetAssetId: null,
              onTargetAssetChanged: (_) {},
              onGoToAssets: () {},
              habitNames: const [],
              routines: const [],
              routineIdByHabit: const {},
              onHabitRoutineChanged: (_, _) {},
              includedDuplicates: selected,
              onDuplicateToggled: (i, v) =>
                  setState(() => v ? selected.add(i) : selected.remove(i)),
              onIncludeAllDuplicatesChanged: (_) {},
              saving: false,
              onApply: () => applied++,
            ),
          ),
        ),
      );

      Finder applyBtn() => find.text('İçe aktar');
      // Varsayılan: seçim yok → uygulanacak satır 0, düğme pasif.
      expect(find.byType(Checkbox), findsNWidgets(3));
      expect(selected, isEmpty);
      await tester.tap(applyBtn(), warnIfMissed: false);
      expect(applied, 0);

      await tester.tap(find.byKey(const ValueKey('importDupInclude1')));
      await tester.pumpAndSettle();
      expect(selected, {1});
      expect(
        tester
            .widget<Checkbox>(find.byKey(const ValueKey('importDupInclude0')))
            .value,
        isFalse,
      );
      await tester.tap(applyBtn());
      expect(applied, 1);
    },
  );

  testWidgets('L2-156: rows that could not be read are told on the result, '
      'each reason with its count', (tester) async {
    await _pumpBare(
      tester,
      const ImportUnreadReasons(
        report: ImportParseReport(
          format: 'fuelio',
          rows: [],
          errors: [
            ImportRowError(line: 2, reason: 'badDate'),
            ImportRowError(line: 3, reason: 'badNumber'),
            ImportRowError(line: 9, reason: 'badDate'),
          ],
        ),
      ),
    );
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ImportUnreadReasons)),
    )!;
    expect(find.text('2 · ${l10n.importReasonBadDate}'), findsOneWidget);
    expect(find.text('1 · ${l10n.importReasonBadNumber}'), findsOneWidget);
  });

  testWidgets('ImportPreviewSection (LIFE-P1-01c): satır onay kutusu ≥44dp ve '
      'ekran okuyucu etiketi satırı tanımlar', (tester) async {
    final handle = tester.ensureSemantics();
    final rows = [
      for (var d = 1; d <= 2; d++)
        ImportRow(
          kind: ImportRowKind.financeExpense,
          date: DateTime(2026, 7, d),
          sourceLine: d + 1,
          amount: 10.0 * d,
        ),
    ];
    await _pumpBare(
      tester,
      SingleChildScrollView(
        child: ImportPreviewSection(
          report: ImportParseReport(
            format: 'genericFinance',
            rows: rows,
            errors: const [],
          ),
          plan: ImportPlan([
            for (final r in rows)
              ImportPlanItem(row: r, decision: ImportRowDecision.duplicate),
          ]),
          needsVehicleTarget: false,
          vehicles: const [],
          targetAssetId: null,
          onTargetAssetChanged: (_) {},
          onGoToAssets: () {},
          habitNames: const [],
          routines: const [],
          routineIdByHabit: const {},
          onHabitRoutineChanged: (_, _) {},
          includedDuplicates: const {1},
          onDuplicateToggled: (_, _) {},
          onIncludeAllDuplicatesChanged: (_) {},
          saving: false,
          onApply: () {},
        ),
      ),
    );

    final box = find.byKey(const ValueKey('importDupInclude1'));
    final size = tester.getSize(
      find.ancestor(of: box, matching: find.byType(SizedBox)).first,
    );
    expect(size.width, greaterThanOrEqualTo(44));
    expect(size.height, greaterThanOrEqualTo(44));
    final node = tester.getSemantics(
      find.bySemanticsLabel(RegExp(r'^2026-07-02, .*Mükerrer$')),
    );
    expect(node.label, contains('2026-07-02'));
    expect(node.label, contains('20.00'));
    // Satırlar birbirinden ayırt edilir.
    expect(
      tester
          .getSemantics(find.byKey(const ValueKey('importDupInclude0')))
          .label,
      contains('2026-07-01'),
    );
    expect(node.flagsCollection.isChecked, CheckedState.isTrue);
    handle.dispose();
  });
}
