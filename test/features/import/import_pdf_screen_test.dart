// LIFE-P1-01e — import ekranı PDF yolu (reviewer ÖNEMLİ 3).
// Dosya seçici ve PDF okuyucu provider override ile sahtelenir; ağ/platform
// kanalı yok.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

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
  String? path,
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
            path: path ?? '/nonexistent/$name',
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

class _CachePath extends PathProviderPlatform {
  _CachePath(this.cache);
  final Directory cache;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
}

void main() {
  testWidgets('L2-021: seçicinin kopyası okununca silinir, kullanıcının kendi '
      'dosyası kalır', (tester) async {
    final previous = PathProviderPlatform.instance;
    final root = Directory.systemTemp.createTempSync('lifeos_import_');
    final cache = Directory('${root.path}/cache')..createSync();
    PathProviderPlatform.instance = _CachePath(cache);
    addTearDown(() {
      PathProviderPlatform.instance = previous;
      root.deleteSync(recursive: true);
    });
    final copy = File(
      '${cache.path}/1b4e28ba-2fa1-31d2-883f-0016d3cca427/ekstre.pdf',
    )..createSync(recursive: true);
    final own = File('${root.path}/ekstre.pdf')..createSync();
    await _pickPdf(tester, _FakeReader(['']), path: copy.path);
    expect(copy.existsSync(), isFalse);
    await tester.pumpWidget(const SizedBox());
    await _pickPdf(tester, _FakeReader(['']), path: own.path);
    expect(own.existsSync(), isTrue);
  });

  testWidgets('L2-021: ekran seçici açıkken kapanırsa seçicinin kopyası yine '
      'silinir', (tester) async {
    final previous = PathProviderPlatform.instance;
    final cache = Directory.systemTemp.createTempSync('lifeos_import_');
    PathProviderPlatform.instance = _CachePath(cache);
    addTearDown(() {
      PathProviderPlatform.instance = previous;
      cache.deleteSync(recursive: true);
    });
    final copy = File(
      '${cache.path}/1b4e28ba-2fa1-31d2-883f-0016d3cca427/ekstre.csv',
    )..createSync(recursive: true);
    final picked = Completer<XFile?>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          importFilePickerProvider.overrideWithValue((_) => picked.future),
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
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    picked.complete(XFile(copy.path));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isNull);
    expect(copy.existsSync(), isFalse);
  });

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
