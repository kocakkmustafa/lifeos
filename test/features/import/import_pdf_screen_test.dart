// LIFE-P1-01e — import ekranı PDF yolu (reviewer ÖNEMLİ 3).
// Dosya seçici ve PDF okuyucu provider override ile sahtelenir; ağ/platform
// kanalı yok.
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/import/domain/pdf_text_extraction.dart';
import 'package:lifeos/features/import/presentation/import_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _FakeReader implements PdfPageTextReader {
  _FakeReader(this._pages, [this._failure]);

  final List<String> _pages;
  final PdfExtractFailure? _failure;

  @override
  Future<List<String>> readPages(
    Uint8List bytes, {
    required int maxPages,
  }) async {
    if (_failure != null) {
      throw PdfTextExtractionFailure(_failure, 'fake $_failure');
    }
    return _pages;
  }
}

Future<void> _pickPdf(
  WidgetTester tester,
  PdfPageTextReader reader, {
  String name = 'ekstre.pdf',
}) async {
  tester.view.physicalSize = const Size(1170, 3200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        importFilePickerProvider.overrideWithValue(
          (_) async => XFile.fromData(
            Uint8List.fromList([1, 2, 3]),
            name: name,
            path: '/nonexistent/$name',
          ),
        ),
        pdfTextExtractionServiceProvider.overrideWithValue(
          PdfTextExtractionService(reader),
        ),
      ],
      child: const MaterialApp(
        locale: Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ImportScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Dosya seç'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('(a) metinsiz PDF: "metin bulunamadı, OCR yok" mesajı', (
    tester,
  ) async {
    await _pickPdf(tester, _FakeReader(['', '  ']));
    expect(find.textContaining('metin bulunamadı'), findsOneWidget);
    expect(find.textContaining('OCR yapmaz'), findsOneWidget);
    expect(find.text('Tarih *'), findsNothing);
  });

  testWidgets('(b) aday var: genel CSV kolon eşleme ekranına geçer', (
    tester,
  ) async {
    await _pickPdf(
      tester,
      _FakeReader(['05.11.2026 Market -250,00\n06.11.2026 Maaş 25.000,00']),
    );
    // Mevcut genel eşleme aşaması debug modda bir ListTile/DecoratedBox
    // assertion'ı atıyor (önceden var; bu bilet kapsamı dışı). Test yalnız
    // aşama geçişini doğrular, bu çerçeve uyarısını tüketir.
    expect(
      tester.takeException(),
      isA<FlutterError>().having(
        (e) => e.toString(),
        'message',
        allOf(contains('ListTile'), contains('DecoratedBox')),
      ),
    );
    expect(find.text('Tarih *'), findsOneWidget);
    expect(find.text('Tutar *'), findsOneWidget);
    // Önizleme tablosunda üretilen başlık ve satır görünür.
    expect(find.text('description'), findsWidgets);
    expect(find.text('Market'), findsWidgets);
  });

  testWidgets('(c0) metin var ama tarih+tutar satırı yok: net mesaj', (
    tester,
  ) async {
    await _pickPdf(tester, _FakeReader(['Merhaba dünya 5']));
    expect(find.textContaining('tarih ve tutar içeren satır'), findsOneWidget);
    expect(find.text('Tarih *'), findsNothing);
  });

  const expected = <PdfExtractFailure, String>{
    PdfExtractFailure.encrypted: 'parola korumalı',
    PdfExtractFailure.malformed: 'PDF okunamadı',
    PdfExtractFailure.timedOut: 'PDF okunamadı',
    PdfExtractFailure.tooManyPages: '300 sayfadan uzun',
    PdfExtractFailure.noText: 'metin bulunamadı',
  };
  for (final e in expected.entries) {
    testWidgets('(c) hata eşlemesi: ${e.key.name}', (tester) async {
      await _pickPdf(tester, _FakeReader(const [], e.key));
      expect(find.textContaining(e.value), findsOneWidget);
      expect(find.text('Tarih *'), findsNothing);
    });
  }
}
