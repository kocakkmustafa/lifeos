import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/import_parsers/csv_reader.dart';
import 'package:lifeos/features/export/presentation/export_providers.dart';

ExportRow exportRow({
  String categoryId = 'sleep',
  String categoryTitle = 'Sleep',
  Object? value = 7.5,
  String? note = 'Ordinary note',
}) => ExportRow(
  id: 'entry-1',
  dateKey: '2026-09-13',
  categoryId: categoryId,
  categoryTitle: categoryTitle,
  value: value,
  note: note,
  createdAtIso: '2026-09-13T08:00:00.000',
  updatedAtIso: '2026-09-13T09:00:00.000',
  createdAtEpochMs: 1,
  updatedAtEpochMs: 2,
);

void main() {
  const unsafeText = <String>[
    '=1+1',
    '+SUM(1,2)',
    '-SUM(1,2)',
    '@SUM(1,2)',
    '＝1+1',
    '＋SUM(1,2)',
    '－SUM(1,2)',
    '＠SUM(1,2)',
    '  =1+1',
    '\t=1+1',
    '\r=1+1',
    '\n=1+1',
    '\ufeff=1+1',
    '\u00a0@SUM(1,2)',
    '\u0000=1+1',
    '\u007f=1+1',
    '\tordinary text',
    '\rordinary text',
    '\nordinary text',
    '=1+1";,=2+2',
    '=1+1\r\n=2+2',
    '-12.50',
  ];

  group('real CSV encoder treats imported text as spreadsheet text', () {
    for (var i = 0; i < unsafeText.length; i++) {
      test('untrusted value variant $i is marked and stays one cell', () {
        final raw = unsafeText[i];
        final row = exportRow(value: raw);
        final csv = debugBuildExportCsv([row]);
        final parsed = readCsv(csv);
        expect(parsed, hasLength(2));
        expect(parsed.last, hasLength(7));
        expect(
          parsed.last[3],
          "'${raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n')}",
        );
        expect(
          row.value,
          raw,
          reason: 'Only the output may change, never stored data.',
        );
        expect(
          csv,
          contains('"\''),
          reason: 'Marked text is a quoted CSV cell.',
        );
      });
    }

    test('all imported textual columns use the same protected encoder', () {
      final csv = debugBuildExportCsv([
        exportRow(
          categoryId: '=1+1',
          categoryTitle: '+1+1',
          value: '@SUM(1,2)',
          note: '-SUM(1,2)',
        ),
      ]);
      final row = readCsv(csv).last;
      expect(row, hasLength(7));
      expect(row.sublist(1, 5), ["'=1+1", "'+1+1", "'@SUM(1,2)", "'-SUM(1,2)"]);
    });

    test('embedded separator and quote cannot create an unprotected cell', () {
      const raw = 'ordinary",=1+1\r\n@SUM(1,2)';
      final parsed = readCsv(debugBuildExportCsv([exportRow(note: raw)]));
      expect(parsed, hasLength(2));
      expect(parsed.last, hasLength(7));
      expect(parsed.last[4], raw.replaceAll('\r\n', '\n'));
    });

    test('bare carriage return remains inside the quoted cell', () {
      final parsed = readCsv(
        debugBuildExportCsv([exportRow(note: 'first\r=1+1')]),
      );
      expect(parsed, hasLength(2));
      expect(parsed.last, hasLength(7));
      expect(parsed.last[4], 'first\n=1+1');
    });

    test('serialized bytes quote and escape without relying on CSV reader', () {
      expect(
        debugBuildExportCsv([exportRow(value: '=1+1', note: 'line\r"quote"')]),
        'date,categoryId,categoryTitle,value,note,createdAt,updatedAt\n'
        '2026-09-13,sleep,Sleep,"\'=1+1","line\r""quote""",'
        '2026-09-13T08:00:00.000,2026-09-13T09:00:00.000\n',
      );
    });

    test(
      'formula prefixes after whitespace and control characters are guarded',
      () {
        final prefixes = <String>[
          '',
          ' ',
          '\ufeff',
          '\u00a0',
          '\u2003',
          '\u202f',
          '\u3000',
          for (var code = 0; code < 32; code++) String.fromCharCode(code),
          '\u007f',
          ' \t\ufeff',
        ];
        for (final prefix in prefixes) {
          for (final operator in '=+-@＝＋－＠'.split('')) {
            final raw = '$prefix${operator}1+1';
            final csv = debugBuildExportCsv([exportRow(value: raw)]);
            expect(
              csv,
              contains(',"\'$raw",'),
              reason: 'Prefix ${prefix.codeUnits}',
            );
          }
        }
      },
    );
  });

  group('legitimate typed values and ordinary text remain intact', () {
    for (final raw in <Object?>[-12.5, -1, 0, 1.25, true, false, null]) {
      test(
        'typed ${raw.runtimeType} $raw is not converted to guarded text',
        () {
          final csv = debugBuildExportCsv([exportRow(value: raw)]);
          expect(readCsv(csv).last[3], raw?.toString() ?? '');
          expect(csv, isNot(contains('"\'')));
        },
      );
    }

    test(
      'Unicode, ordinary punctuation, quote, comma and apostrophe survive',
      () {
        for (final raw in <String>[
          'Şeker ölçümü — İğüşöç',
          'ordinary, "quoted" text',
          "'already literal",
          '2026-09-13',
          'a+b = c',
          '  leading spaces',
          '',
        ]) {
          final row = readCsv(debugBuildExportCsv([exportRow(note: raw)])).last;
          expect(row, hasLength(7));
          expect(row[4], raw);
        }
      },
    );

    test('empty export keeps the existing header', () {
      expect(
        debugBuildExportCsv([]),
        'date,categoryId,categoryTitle,value,note,createdAt,updatedAt\n',
      );
    });
  });
}
