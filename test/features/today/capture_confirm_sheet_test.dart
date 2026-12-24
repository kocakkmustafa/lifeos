// v2 L3 — onay-önizleme sheet'i sözleşmesi.
//
// Dürüstlük kilitleri: unknown parça seçilemez ve "yazılmayacak" der;
// düşük-güven vurgusu görünür; onay YALNIZ seçili parçaları döndürür;
// iptal null döndürür (hiçbir şey yazılmaz).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/today/presentation/widgets/capture_confirm_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

const _entries = [
  CapturedEntry(
    type: CaptureType.water,
    raw: 'su 500',
    amount: 500,
    unit: 'ml',
  ),
  CapturedEntry(
    type: CaptureType.expense,
    raw: 'kahve 15',
    amount: 15,
    unit: 'tl',
    confident: false,
  ),
  CapturedEntry(type: CaptureType.unknown, raw: 'asdf qwer'),
];

List<CaptureCandidate> _c(List<CapturedEntry> es) => [
  for (final e in es)
    CaptureCandidate.fromCapturedEntry(e, createdAt: DateTime(2026, 11, 8)),
];

Future<List<CaptureCandidate>?> _open(
  WidgetTester tester, {
  List<CapturedEntry> entries = _entries,
  Locale locale = const Locale('tr'),
  String currencySymbol = r'$',
}) async {
  List<CaptureCandidate>? result;
  var done = false;
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                result = await CaptureConfirmSheet.show(
                  context,
                  _c(entries),
                  currencySymbol: currencySymbol,
                );
                done = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  expect(done, isFalse); // sheet açık
  return result;
}

void main() {
  testWidgets('fractional mood is blocked and cannot enable Apply', (
    tester,
  ) async {
    await _open(
      tester,
      locale: const Locale('en'),
      entries: parseQuickCapture('mood 3.5; ruh hali 4,5'),
    );
    expect(find.byIcon(Icons.block), findsNWidgets(2));
    expect(find.text('"mood 3.5"'), findsOneWidget);
    expect(find.text('"ruh hali 4,5"'), findsOneWidget);
    expect(
      tester.widget<LifeButton>(find.byType(LifeButton)).onPressed,
      isNull,
    );
  });

  testWidgets('invalid mood is blocked beside a selectable valid integer', (
    tester,
  ) async {
    await _open(
      tester,
      locale: const Locale('en'),
      entries: parseQuickCapture('mood 3.5; mood 5'),
    );
    expect(find.byIcon(Icons.block), findsOneWidget);
    expect(find.text('Mood · 5'), findsOneWidget);
    expect(
      tester.widget<LifeButton>(find.byType(LifeButton)).onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Mood · 5'));
    await tester.pump();
    expect(
      tester.widget<LifeButton>(find.byType(LifeButton)).onPressed,
      isNull,
    );
  });

  testWidgets(
    'review invalid durations are blocked; decimal preview is exact',
    (tester) async {
      await _open(
        tester,
        locale: const Locale('en'),
        entries: parseQuickCapture(
          'sleep -.5h; run1h30; sleep20sec; sleep .5h',
        ),
      );
      expect(find.byIcon(Icons.block), findsNWidgets(3));
      expect(find.textContaining('0.5 h'), findsOneWidget);
    },
  );

  testWidgets(
    'parsed mixed duration and invalid measurements preview honestly',
    (tester) async {
      await _open(
        tester,
        locale: const Locale('en'),
        entries: parseQuickCapture(
          'uyku 7 saat 30 dk; walk 1h30min; water 0 ml',
        ),
      );
      expect(find.textContaining('7.5 h'), findsOneWidget);
      expect(find.textContaining('90 min'), findsOneWidget);
      expect(find.byIcon(Icons.block), findsOneWidget);
      expect(find.textContaining('0 ml', findRichText: false), findsOneWidget);
    },
  );

  testWidgets('income and expense previews use the selected currency', (
    tester,
  ) async {
    await _open(
      tester,
      locale: const Locale('en'),
      currencySymbol: '€',
      entries: const [
        CapturedEntry(
          type: CaptureType.expense,
          raw: 'kahve 15',
          amount: 15,
          unit: 'tl',
        ),
        CapturedEntry(
          type: CaptureType.income,
          raw: 'gelir 200',
          amount: 200,
          unit: 'tl',
        ),
      ],
    );

    expect(find.textContaining('€15'), findsOneWidget);
    expect(find.textContaining('€200'), findsOneWidget);
    expect(find.textContaining(' tl'), findsNothing);
  });

  testWidgets('English previews hide internal Turkish unit codes', (
    tester,
  ) async {
    await _open(
      tester,
      locale: const Locale('en'),
      entries: const [
        CapturedEntry(
          type: CaptureType.sleep,
          raw: 'uyku 7',
          amount: 7,
          unit: 'saat',
        ),
        CapturedEntry(
          type: CaptureType.workout,
          raw: 'spor 45',
          amount: 45,
          unit: 'dk',
        ),
        CapturedEntry(
          type: CaptureType.steps,
          raw: '8000 adım',
          amount: 8000,
          unit: 'adım',
        ),
        CapturedEntry(
          type: CaptureType.water,
          raw: 'su 120',
          amount: 120,
          unit: 'ml',
        ),
      ],
    );

    expect(find.textContaining('7 h'), findsOneWidget);
    expect(find.textContaining('45 min'), findsOneWidget);
    // English thousands mark at the moment of showing (L2-027 forms).
    expect(find.text('Steps · 8,000'), findsOneWidget);
    expect(find.textContaining('120 ml'), findsOneWidget);
    expect(find.textContaining(' saat'), findsNothing);
    expect(find.textContaining(' dk'), findsNothing);
    expect(find.textContaining(' · 8000 adım'), findsNothing);
    expect(find.text('"8000 adım"'), findsOneWidget);
  });

  testWidgets('unknown parça seçilemez, yazılmayacak etiketi görünür', (
    tester,
  ) async {
    await _open(tester);

    expect(find.text('ŞUNU ANLADIM'), findsOneWidget);
    expect(find.textContaining('anlaşılmadı — yazılmayacak'), findsOneWidget);
    expect(find.text('kontrol et'), findsOneWidget); // düşük-güven çipi
    // F1.3: yalnız güvenli yazılabilir parça seçili; düşük güvenli harcama
    // kullanıcı ekleyene kadar seçili değil.
    expect(find.text('1 kaydı ekle'), findsOneWidget);
  });

  testWidgets('parça çıkarma sayacı günceller; onay seçilenleri döndürür', (
    tester,
  ) async {
    List<CaptureCandidate>? captured;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async => captured =
                    await CaptureConfirmSheet.show(context, _c(_entries)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Düşük-güvenli harcamayı bilerek ekle, sonra suyu çıkar.
    expect(find.text('1 kaydı ekle'), findsOneWidget);
    await tester.tap(find.textContaining('Harcama'));
    await tester.pump();
    expect(find.text('2 kaydı ekle'), findsOneWidget);
    await tester.tap(find.textContaining('Su'));
    await tester.pump();
    expect(find.text('1 kaydı ekle'), findsOneWidget);

    await tester.tap(find.widgetWithText(LifeButton, '1 kaydı ekle'));
    await tester.pumpAndSettle();

    expect(captured, isNotNull);
    expect(captured!.length, 1);
    expect(captured!.single.kind, CandidateKind.expense);
  });

  testWidgets('iptal null döndürür — hiçbir şey yazılmaz sözleşmesi', (
    tester,
  ) async {
    List<CaptureCandidate>? captured = _c(_entries); // sentinel
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async => captured =
                    await CaptureConfirmSheet.show(context, _c(_entries)),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(captured, isNull);
  });

  MaterialLocalizations materialOf(WidgetTester tester) =>
      MaterialLocalizations.of(tester.element(find.byType(AlertDialog)));

  group('F1.3 — satırda düzeltme', () {
    Future<List<CaptureCandidate>?> openAndCapture(
      WidgetTester tester,
      List<CapturedEntry> entries,
      Future<void> Function() interact,
    ) async {
      List<CaptureCandidate>? captured;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async => captured =
                      await CaptureConfirmSheet.show(context, _c(entries)),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await interact();
      return captured;
    }

    testWidgets('düşük güvenli değer düzeltilince seçilir ve güvenli döner', (
      tester,
    ) async {
      const entries = [
        CapturedEntry(
          type: CaptureType.mood,
          raw: 'ruh halim iyi',
          amount: 4,
          confident: false,
        ),
      ];
      final out = await openAndCapture(tester, entries, () async {
        expect(find.text('0 kaydı ekle'), findsOneWidget);
        await tester.tap(find.byIcon(Icons.edit_outlined));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), '5');
        await tester.tap(find.text(materialOf(tester).okButtonLabel));
        await tester.pumpAndSettle();
        expect(find.text('1 kaydı ekle'), findsOneWidget);
        await tester.tap(find.widgetWithText(LifeButton, '1 kaydı ekle'));
        await tester.pumpAndSettle();
      });
      expect(out!.single.amount, 5);
      expect(out.single.provenance.userConfirmed, isTrue);
      expect(out.single.canPersist, isTrue);
      expect(out.single.raw, 'ruh halim iyi');
    });

    testWidgets('geçersiz değer kabul edilmez; iptal hiçbir şeyi değiştirmez', (
      tester,
    ) async {
      const entries = [
        CapturedEntry(
          type: CaptureType.sleep,
          raw: '7 saat uyudum',
          amount: 7,
          unit: 'saat',
        ),
      ];
      final out = await openAndCapture(tester, entries, () async {
        await tester.tap(find.byIcon(Icons.edit_outlined));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), '30');
        await tester.tap(find.text(materialOf(tester).okButtonLabel));
        await tester.pumpAndSettle();
        expect(find.text('Bu değer bu kayıt türüne uymuyor.'), findsOneWidget);
        await tester.tap(find.text(materialOf(tester).cancelButtonLabel));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(LifeButton, '1 kaydı ekle'));
        await tester.pumpAndSettle();
      });
      expect(out!.single.amount, 7);
    });
  });

  group('LIFE-P0-03 belge türleri (fatura, randevu, garanti, dekont)', () {
    Future<void> openCandidates(
      WidgetTester tester,
      List<CaptureCandidate> cs,
      void Function(List<CaptureCandidate>?) onResult, {
      Locale locale = const Locale('tr'),
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async => onResult(
                    await CaptureConfirmSheet.show(
                      context,
                      cs,
                      currencySymbol: '₺',
                      currencyCode: 'TRY',
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    final now = DateTime(2026, 11, 8);

    testWidgets(
      'tarihli fatura seçili gelir; onay confirm edilmiş aday döndürür',
      (tester) async {
        List<CaptureCandidate>? out;
        await openCandidates(
          tester,
          parseCaptureCandidates(
            'elektrik faturası 450 tl 15 Kasım 2026',
            now: now,
          ),
          (r) => out = r,
        );
        expect(find.textContaining('Fatura'), findsOneWidget);
        expect(find.text('1 kaydı ekle'), findsOneWidget);
        await tester.tap(find.widgetWithText(LifeButton, '1 kaydı ekle'));
        await tester.pumpAndSettle();
        expect(out, isNotNull);
        final c = out!.single;
        expect(c.kind, CandidateKind.bill);
        expect(c.amount, 450);
        expect(c.dateKey, '2026-11-15');
        expect(c.canPersist, isTrue);
      },
    );

    testWidgets('tarihsiz fatura seçilemez; tarih seçilince seçilir', (
      tester,
    ) async {
      List<CaptureCandidate>? out;
      await openCandidates(
        tester,
        parseCaptureCandidates('su faturası', now: now),
        (r) => out = r,
      );
      expect(find.text('tarih gerekli'), findsOneWidget);
      // Onay düğmesi pasif: hiçbir şey seçili değil.
      expect(find.text('0 kaydı ekle'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('capture-date-0')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Tamam'));
      await tester.pumpAndSettle();

      expect(find.text('tarih gerekli'), findsNothing);
      expect(find.text('1 kaydı ekle'), findsOneWidget);
      await tester.tap(find.widgetWithText(LifeButton, '1 kaydı ekle'));
      await tester.pumpAndSettle();
      final c = out!.single;
      expect(c.date, isNotNull);
      expect(c.provenance.editHistory.single.field, 'date');
      expect(c.canPersist, isTrue);
    });

    testWidgets(
      'belirsiz günü olan randevu seçili gelmez ve kontrol çipi taşır',
      (tester) async {
        await openCandidates(
          tester,
          parseCaptureCandidates('randevu 03/04', now: now),
          (_) {},
        );
        expect(find.text('kontrol et'), findsOneWidget);
        expect(find.text('0 kaydı ekle'), findsOneWidget);
      },
    );

    testWidgets('fatura tutarı düzeltilebilir; düzeltme izi tutulur', (
      tester,
    ) async {
      List<CaptureCandidate>? out;
      await openCandidates(
        tester,
        parseCaptureCandidates(
          'doğalgaz faturası 480 tl 20 Kasım 2026',
          now: now,
        ),
        (r) => out = r,
      );
      await tester.tap(find.byKey(const ValueKey('capture-edit-0')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '510');
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(LifeButton, '1 kaydı ekle'));
      await tester.pumpAndSettle();
      expect(out!.single.amount, 510);
      expect(out!.single.provenance.editHistory.single.field, 'amount');
    });

    testWidgets('İngilizce etiketler', (tester) async {
      await openCandidates(
        tester,
        parseCaptureCandidates(
          'warranty March 3 2028',
          now: now,
          dayFirst: false,
        ),
        (_) {},
        locale: const Locale('en'),
      );
      expect(find.textContaining('Warranty'), findsOneWidget);
    });
  });
}
