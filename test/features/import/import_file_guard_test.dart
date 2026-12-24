// LIFEOS-P0-03 (roadmap §9 item 5) — "malformed CSV/ZIP zip-bomb size sınırı".
//
// Measured before writing this: the import screen called
// `file.readAsBytes()` and `ZipDecoder().decodeBytes(bytes)` on an arbitrary
// user-chosen file with no bound on the file size, the entry count, or the
// DECOMPRESSED size of each entry. A zip bomb is a few kilobytes on disk that
// expands to gigabytes in memory, so picking one in the file dialog killed the
// app. The file itself is untrusted input: it can arrive over AirDrop, chat or
// email, and the user has no way to know what is inside before choosing it.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/import/domain/import_file_guard.dart';

void main() {
  Uint8List zipOf(Map<String, List<int>> entries) {
    final archive = Archive();
    for (final e in entries.entries) {
      archive.addFile(ArchiveFile(e.key, e.value.length, e.value));
    }
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  group('plain file size', () {
    test('accepts a file within the limit', () {
      expect(
        () => ImportFileGuard.checkFileSize(ImportFileGuard.maxFileBytes),
        returnsNormally,
      );
    });

    test('rejects a file over the limit', () {
      expect(
        () => ImportFileGuard.checkFileSize(ImportFileGuard.maxFileBytes + 1),
        throwsA(
          isA<ImportFileRejected>().having(
            (e) => e.reason,
            'reason',
            ImportRejectReason.fileTooLarge,
          ),
        ),
      );
    });
  });

  group('archive expansion', () {
    test('reads a normal archive', () {
      final bytes = zipOf({
        'Checkmarks.csv': utf8.encode('date,habit\n2026-08-19,su\n'),
        'Habits.csv': utf8.encode('name\nsu\n'),
      });

      final entries = ImportFileGuard.readArchiveTextEntries(bytes);

      expect(entries.keys, containsAll(['Checkmarks.csv', 'Habits.csv']));
      expect(entries['Checkmarks.csv'], contains('2026-08-19'));
    });

    test('rejects a zip bomb before expanding it', () {
      // 80 MB of zeros compresses to a few KB. Without a guard this is
      // decoded into memory in full.
      final bomb = zipOf({'bomb.csv': Uint8List(80 * 1024 * 1024)});
      expect(
        bomb.length,
        lessThan(ImportFileGuard.maxFileBytes),
        reason:
            'the archive must look harmless on disk, otherwise the '
            'file-size check would catch it and this test would not be '
            'exercising the expansion guard',
      );

      expect(
        () => ImportFileGuard.readArchiveTextEntries(bomb),
        throwsA(
          isA<ImportFileRejected>().having(
            (e) => e.reason,
            'reason',
            // Asserting the DECLARED-size branch specifically. With the
            // generic reason this test passed even with the pre-expansion
            // check deleted, because the post-expansion fallback caught the
            // bomb after decompressing all 80 MB into memory — which is the
            // thing the guard exists to prevent. R2 finding F5.
            ImportRejectReason.archiveTooLargeDeclared,
          ),
        ),
      );
    });

    test('rejects an archive with too many entries', () {
      final many = <String, List<int>>{
        for (var i = 0; i < ImportFileGuard.maxArchiveEntries + 1; i++)
          'f$i.csv': utf8.encode('a'),
      };

      expect(
        () => ImportFileGuard.readArchiveTextEntries(zipOf(many)),
        throwsA(
          isA<ImportFileRejected>().having(
            (e) => e.reason,
            'reason',
            ImportRejectReason.tooManyArchiveEntries,
          ),
        ),
      );
    });

    test('rejects malformed bytes instead of crashing', () {
      final notAZip = Uint8List.fromList(utf8.encode('bu bir zip değil'));

      expect(
        () => ImportFileGuard.readArchiveTextEntries(notAZip),
        throwsA(
          isA<ImportFileRejected>().having(
            (e) => e.reason,
            'reason',
            ImportRejectReason.malformedArchive,
          ),
        ),
      );
    });

    test('keeps decoding files that are merely non-UTF8, not malformed', () {
      // Windows-1254 Turkish bytes are not valid UTF-8. The existing screen
      // deliberately tolerates these (allowMalformed) rather than rejecting
      // the file; the guard must not turn that into a hard failure.
      final latin1 = zipOf({
        'Checkmarks.csv': [0x53, 0xFE, 0x6B, 0x65, 0x72], // "Şeker" in cp1254
      });

      final entries = ImportFileGuard.readArchiveTextEntries(latin1);

      expect(entries, hasLength(1));
      expect(entries.values.single, isNotEmpty);
    });
  });
}
