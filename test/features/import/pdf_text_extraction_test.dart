// LIFE-P1-01e — PDF metin çıkarma servisi + aday üretimi.
// Test PDF'leri `pdf` paketiyle ELLE üretilir (repoda ikili fixture yok,
// telif sorunu yok); font: repodaki NotoSans (Türkçe glifler dahil).
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_cos/pdf_cos.dart'
    show CosPasswordException, UnsupportedEncryptionException;

import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/import_parsers.dart';
import 'package:lifeos/features/import/domain/import_file_guard.dart';
import 'package:lifeos/features/import/domain/pdf_graphics_text_reader.dart';
import 'package:lifeos/features/import/domain/pdf_statement_candidates.dart';
import 'package:lifeos/features/import/domain/pdf_text_extraction.dart';

void main() {
  final font = pw.Font.ttf(
    File(
      'assets/fonts/NotoSans-Regular.ttf',
    ).readAsBytesSync().buffer.asByteData(),
  );

  Future<Uint8List> pdfOf(List<List<String>> pages) async {
    final doc = pw.Document();
    for (final lines in pages) {
      doc.addPage(
        pw.Page(
          build: (_) => pw.Column(
            children: [
              for (final l in lines)
                pw.Text(l, style: pw.TextStyle(font: font)),
            ],
          ),
        ),
      );
    }
    return Uint8List.fromList(await doc.save());
  }

  const service = PdfTextExtractionService(PdfGraphicsTextReader());

  Matcher failsWith(PdfExtractFailure r) => throwsA(
    isA<PdfTextExtractionFailure>().having((e) => e.reason, 'reason', r),
  );

  group('metin çıkarma', () {
    test('çok sayfalı PDF: tüm sayfaların metni sırayla gelir', () async {
      final r = await service.extract(
        await pdfOf([
          ['05.11.2026 Market -250,00'],
          ['06.11.2026 Kira -5.000,00'],
          ['07.11.2026 Maaş 25.000,00'],
        ]),
      );
      expect(r.pages, hasLength(3));
      expect(r.text.indexOf('Market'), lessThan(r.text.indexOf('Kira')));
      expect(r.text.indexOf('Kira'), lessThan(r.text.indexOf('Maaş')));
    });

    test('Türkçe karakterler bozulmaz', () async {
      final r = await service.extract(
        await pdfOf([
          ['05.11.2026 ŞÖĞÜT İŞLEMİ ığüşöç -1,00'],
        ]),
      );
      expect(r.text, contains('ŞÖĞÜT İŞLEMİ ığüşöç'));
    });

    test('metinsiz (boş sayfa) PDF → noText', () async {
      final doc = pw.Document()..addPage(pw.Page(build: (_) => pw.SizedBox()));
      final bytes = Uint8List.fromList(await doc.save());
      await expectLater(
        service.extract(bytes),
        failsWith(PdfExtractFailure.noText),
      );
    });

    test('bozuk dosya → malformed', () async {
      await expectLater(
        service.extract(Uint8List.fromList([1, 2, 3, 4, 5])),
        failsWith(PdfExtractFailure.malformed),
      );
    });

    test('gövdesi kesik PDF: çökmez, net hata verir', () async {
      final good = await pdfOf([
        ['05.11.2026 Market -250,00'],
      ]);
      final cut = Uint8List.sublistView(good, 0, good.length ~/ 3);
      // Ayrıştırıcı kesik dosyadan bazen yapıyı kurtarır (metin yok → noText),
      // bazen reddeder (malformed): ikisi de dürüst hata, sessiz boş sonuç değil.
      await expectLater(
        service.extract(cut),
        throwsA(
          isA<PdfTextExtractionFailure>().having(
            (e) => e.reason,
            'reason',
            anyOf(PdfExtractFailure.malformed, PdfExtractFailure.noText),
          ),
        ),
      );
    });

    test(
      'boyut sınırı aşılınca ImportFileRejected (okuyucuya inmez)',
      () async {
        final big = Uint8List(ImportFileGuard.maxFileBytes + 1);
        await expectLater(
          service.extract(big),
          throwsA(
            isA<ImportFileRejected>().having(
              (e) => e.reason,
              'reason',
              ImportRejectReason.fileTooLarge,
            ),
          ),
        );
      },
    );

    test('sayfa sınırı aşılınca tooManyPages', () async {
      final r = await const PdfGraphicsTextReader().readPages(
        await pdfOf([
          ['a 1'],
          ['b 2'],
          ['c 3'],
        ]),
        maxPages: 5,
      );
      expect(r, hasLength(3));
      await expectLater(
        const PdfGraphicsTextReader().readPages(
          await pdfOf([
            ['a 1'],
            ['b 2'],
            ['c 3'],
          ]),
          maxPages: 2,
        ),
        failsWith(PdfExtractFailure.tooManyPages),
      );
    });

    test('sınıra yakın büyük (120 sayfa) PDF okunur', () async {
      final pages = [
        for (var i = 0; i < 120; i++) ['01.01.2026 Satır$i -1,00'],
      ];
      final r = await service.extract(await pdfOf(pages));
      expect(r.pages, hasLength(120));
      expect(r.text, contains('Satır119'));
    });
  });

  group('aday üretimi', () {
    test('tarih+tutar satırları CSV olur, kalan satırlar sayılır', () {
      final c = PdfStatementCandidates.fromText(
        'Hesap Ekstresi\n'
        '05.11.2026 ŞÖĞÜT MARKET -1.250,50 TL\n'
        '06.11.2026 Maaş 25.000,00 40.000,00\n'
        'Toplam: 123\n'
        '2026-11-07 Kira, ay "kasım" -5.000,00\n',
      );
      expect(c.candidateCount, 3);
      expect(c.skippedLineCount, 2);
      final rows = readCsv(c.csv);
      expect(rows.first, ['date', 'description', 'amount', 'extra']);
      expect(rows[1], ['05.11.2026', 'ŞÖĞÜT MARKET', '-1.250,50', '']);
      expect(rows[2], ['06.11.2026', 'Maaş', '25.000,00', '40.000,00']);
      expect(rows[3], ['2026-11-07', 'Kira, ay "kasım"', '-5.000,00', '']);
    });

    test('hiç aday yoksa 0', () {
      final c = PdfStatementCandidates.fromText('Merhaba\nDünya 5');
      expect(c.candidateCount, 0);
    });

    test('uçtan uca: PDF → aday CSV → mevcut genel CSV ayrıştırıcı', () async {
      final r = await service.extract(
        await pdfOf([
          ['05.11.2026 Market -250,00', '06.11.2026 Maaş 25.000,00'],
        ]),
      );
      final csv = PdfStatementCandidates.fromText(r.text).csv;
      final report = parseGenericFinance(
        csv,
        const GenericFinanceMapping(
          dateCol: 0,
          amountCol: 2,
          noteCol: 1,
          hasHeader: true,
          decimalSeparator: 'comma',
        ),
      );
      expect(report.errors, isEmpty);
      expect(report.rows, hasLength(2));
      expect(report.rows.first.amount, 250.0);
      expect(report.rows.first.kind, ImportRowKind.financeExpense);
      expect(report.rows.last.amount, 25000.0);
    });
  });

  group('aday üretimi: tutar/tarih sertleştirme (reviewer ÖNEMLİ 1)', () {
    List<String> row(String line) {
      final c = PdfStatementCandidates.fromText(line);
      expect(c.candidateCount, 1, reason: line);
      return readCsv(c.csv)[1];
    }

    test('açıklamadaki tam sayı tutar sanılmaz (Taksit 3)', () {
      expect(row('05.11.2026 Taksit 3 -250,00'), [
        '05.11.2026',
        'Taksit 3',
        '-250,00',
        '',
      ]);
    });

    test('8 haneli referans no tutar sanılmaz', () {
      expect(row('05.11.2026 Havale 20261105 -250,00'), [
        '05.11.2026',
        'Havale 20261105',
        '-250,00',
        '',
      ]);
    });

    test('iki ondalıklı sayı: ilki tutar, ikincisi bakiye (extra)', () {
      expect(row('05.11.2026 Market -250,00 12.340,00'), [
        '05.11.2026',
        'Market',
        '-250,00',
        '12.340,00',
      ]);
    });

    test('ondalıksız tek sayı satırı aday olmaz', () {
      expect(
        PdfStatementCandidates.fromText('05.11.2026 Taksit 3').candidateCount,
        0,
      );
    });

    test('U+2212 eksi işareti ASCII - olur', () {
      expect(row('05.11.2026 Market \u2212250,00')[2], '-250,00');
    });

    test('parserın tanımadığı/geçersiz tarih aday sayılmaz', () {
      final c = PdfStatementCandidates.fromText(
        '05-11-2026 A -1,00\n31.02.2026 B -1,00\n2026-13-01 C -1,00\n'
        '5/11/2026 D -1,00\n2026-1-5 E -1,00\n',
      );
      expect(c.candidateCount, 2);
      expect(c.skippedLineCount, 3);
    });

    test('U+2028 / U+0085 satır ayracı sayılır, CSV satırı bölünmez', () {
      final c = PdfStatementCandidates.fromText(
        '05.11.2026 Market\u2028Şubesi -1,00',
      );
      // U+2028 satır ayracıdır: iki parça da aday olmaz (biri tutarsız, biri
      // tarihsiz); CSV'ye ham ayraç sızmaz.
      expect(c.csv.contains('\u2028'), isFalse);
      expect(c.candidateCount, 0);
    });
  });

  group('okuyucu istisna eşlemesi (reviewer ÖNEMLİ 2/4)', () {
    final dummy = Uint8List(4);

    test('CosPasswordException → encrypted', () {
      final r = readPdfPagesSync(
        dummy,
        10,
        open: (_) => throw CosPasswordException(),
      );
      expect(r.$1, PdfExtractFailure.encrypted);
    });

    test('UnsupportedEncryptionException → encrypted', () {
      final r = readPdfPagesSync(
        dummy,
        10,
        open: (_) => throw UnsupportedEncryptionException('x'),
      );
      expect(r.$1, PdfExtractFailure.encrypted);
    });

    test('başka istisna → malformed', () {
      final r = readPdfPagesSync(dummy, 10, open: (_) => throw StateError('x'));
      expect(r.$1, PdfExtractFailure.malformed);
    });

    // LIFE-199: eski sınama 1 µs süre aşımına ve gerçek bir 40 sayfalık
    // okumanın yavaşlığına güveniyordu. Ana isolate işletim sistemince
    // beklediğinde çocuk okumayı zamanlayıcıdan ÖNCE bitirip sonucu kuyruğa
    // koyabiliyordu (tekil koşuda ~%15 düşüş); süre aşımı yolu gerçek okuma
    // hızına bağlı olmamalı. Burada çocuk iş hiç yanıt vermez ama canlı kalır:
    // süre aşımı tek olası sonuçtur, zamanlamadan bağımsızdır.
    test('süre aşımı → timedOut (yanıt vermeyen çocuk iş kesilir)', () async {
      const timeout = Duration(milliseconds: 200);
      final sw = Stopwatch()..start();
      await expectLater(
        const PdfGraphicsTextReader(
          timeout: timeout,
          isolateEntry: _neverRespondingEntry,
        ).readPages(dummy, maxPages: 300),
        failsWith(PdfExtractFailure.timedOut),
      );
      // Süre aşımı dolmadan dönmemeli (erken/yanlış hata yolu olmasın).
      expect(sw.elapsed, greaterThanOrEqualTo(timeout));
    });
  });
}

/// Hiç sonuç yollamayan ama açık bir port tutarak canlı kalan çocuk iş:
/// "takılan okuyucu"nun deterministik karşılığı. Port bilerek kapatılmaz;
/// isolate'ı okuyucunun `kill`i sonlandırır.
void _neverRespondingEntry((SendPort, Uint8List, int) args) {
  ReceivePort();
}
