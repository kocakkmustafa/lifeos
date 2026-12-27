import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Why an import file was refused. Kept as an enum so callers can decide how
/// to phrase it; the guard itself does no localisation.
enum ImportRejectReason {
  fileTooLarge,
  tooManyArchiveEntries,
  /// Refused from the central directory's DECLARED sizes, before any entry
  /// was decompressed. This is the branch that keeps a zip bomb out of
  /// memory; the one below only catches a file that lied about its sizes.
  archiveTooLargeDeclared,
  archiveTooLargeExpanded,
  malformedArchive,
}

class ImportFileRejected implements Exception {
  const ImportFileRejected(this.reason, this.message);

  final ImportRejectReason reason;
  final String message;

  bool get tooLarge =>
      reason == ImportRejectReason.fileTooLarge ||
      reason == ImportRejectReason.archiveTooLargeDeclared ||
      reason == ImportRejectReason.archiveTooLargeExpanded;

  @override
  String toString() => message;
}

/// Bounds on user-supplied import files.
///
/// An import file is untrusted input. It arrives from a file picker, so it can
/// come from AirDrop, chat or email, and neither the user nor the app knows
/// what is inside before it is opened. Before this guard the import screen
/// called `readAsBytes()` and `ZipDecoder().decodeBytes()` with no bound at
/// all: a zip bomb — a few kilobytes on disk that expands to gigabytes — was
/// enough to have the OS kill the app.
class ImportFileGuard {
  const ImportFileGuard._();

  /// Comfortably above any real export these parsers target (Fuelio, Daylio,
  /// Loop Habits and Drivvo exports are measured in kilobytes), while staying
  /// far below what would strain a phone.
  static const int maxFileBytes = 25 * 1024 * 1024;

  /// Loop Habits exports a handful of CSVs; hundreds means something else.
  static const int maxArchiveEntries = 200;

  /// Total decompressed budget across all entries.
  static const int maxTotalUncompressedBytes = 50 * 1024 * 1024;

  static void checkFileSize(int lengthInBytes) {
    if (lengthInBytes > maxFileBytes) {
      throw ImportFileRejected(
        ImportRejectReason.fileTooLarge,
        'Import file is ${lengthInBytes ~/ (1024 * 1024)} MB; '
        'the limit is ${maxFileBytes ~/ (1024 * 1024)} MB.',
      );
    }
  }

  /// Decodes an archive's text entries, refusing anything that would expand
  /// beyond the budget.
  ///
  /// The entry count and the declared uncompressed sizes are both checked
  /// BEFORE any content is touched. Zip bombs work by declaring those large
  /// sizes in the central directory, so this stops the realistic attack while
  /// memory is still untouched.
  ///
  /// Known limit, stated rather than implied: a hand-crafted archive could
  /// under-report an entry's size in its header, and this package version
  /// decompresses a single entry in one call with no streaming limit, so such
  /// an entry is only caught after it has been expanded. Bounding that
  /// properly needs a streaming inflater and is tracked separately — it is not
  /// covered here.
  static Map<String, String> readArchiveTextEntries(Uint8List bytes) {
    checkFileSize(bytes.lengthInBytes);

    final Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (e) {
      throw ImportFileRejected(
        ImportRejectReason.malformedArchive,
        'Import archive could not be read: $e',
      );
    }

    final files = archive.where((f) => f.isFile).toList(growable: false);
    if (files.isEmpty) {
      // ZipDecoder does not throw on non-zip bytes; it hands back an EMPTY
      // archive. Passing that along would report "0 records imported" for a
      // file that was never readable, which reads as success. An empty but
      // valid zip lands here too, and "nothing to import" is the honest
      // answer for it as well.
      throw const ImportFileRejected(
        ImportRejectReason.malformedArchive,
        'Import archive contains no readable files.',
      );
    }
    if (files.length > maxArchiveEntries) {
      throw ImportFileRejected(
        ImportRejectReason.tooManyArchiveEntries,
        'Import archive has ${files.length} entries; '
        'the limit is $maxArchiveEntries.',
      );
    }

    var declaredTotal = 0;
    for (final f in files) {
      declaredTotal += f.size;
      if (declaredTotal > maxTotalUncompressedBytes) {
        throw ImportFileRejected(
          ImportRejectReason.archiveTooLargeDeclared,
          'Import archive expands to at least '
          '${declaredTotal ~/ (1024 * 1024)} MB; the limit is '
          '${maxTotalUncompressedBytes ~/ (1024 * 1024)} MB.',
        );
      }
    }

    final out = <String, String>{};
    var actualTotal = 0;
    for (final f in files) {
      final List<int> data = f.content;
      actualTotal += data.length;
      if (actualTotal > maxTotalUncompressedBytes) {
        throw const ImportFileRejected(
          ImportRejectReason.archiveTooLargeExpanded,
          'Import archive expanded past its size limit; '
          'the declared entry sizes were understated.',
        );
      }
      // allowMalformed mirrors the screen's existing tolerance for CSVs saved
      // in Latin-1/Windows-1254: a wrong ENCODING is not a malicious file.
      out[f.name] = utf8.decode(data, allowMalformed: true);
    }
    return out;
  }
}
