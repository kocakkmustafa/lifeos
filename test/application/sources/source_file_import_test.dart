// L2-156, L2-157, L2-159 — the recognition of a picked file and the checks
// of an untrusted archive, before any adapter reads it. All files are
// invented.
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/dayone_adapter.dart';
import 'package:lifeos/application/sources/file_adapters.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/application/sources/streaks_adapter.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';

Uint8List _text(String s) => Uint8List.fromList(utf8.encode(s));

Uint8List _zip(Map<String, String> files) {
  final a = Archive();
  files.forEach((n, t) => a.addFile(ArchiveFile.string(n, t)));
  return Uint8List.fromList(ZipEncoder().encode(a));
}

void main() {
  RecognisedFile r(String name, Uint8List b) => recogniseSourceFile(name, b);

  test('each app is recognised by its own marks', () {
    expect(
      r(
        'export.csv',
        _text('full_date,date,weekday,time,mood,activities\n'),
      ).sourceId,
      kDaylioSourceId,
    );
    expect(
      r('\uFEFFx.csv', _text('\uFEFF"full_date","mood"\n')).sourceId,
      kDaylioSourceId,
    );
    expect(
      r('streaks.csv', _text('entry_date,entry_type,title\n')).sourceId,
      kStreaksSourceId,
    );
    expect(
      r('Checkmarks.csv', _text('Date,Read,Run,\n')).sourceId,
      kLoopSourceId,
    );
    expect(
      r('Journal.json', _text('{"metadata":{},"entries":[]}')).sourceId,
      kDayOneSourceId,
    );
    expect(
      r('loop.zip', _zip({'001 Read/Checkmarks.csv': 'Date,Value\n'})).sourceId,
      kLoopSourceId,
    );
    expect(
      r('loop.zip', _zip({'Checkmarks.csv': 'Date,Read\n'})).sourceId,
      kLoopSourceId,
    );
    expect(
      r('d1.zip', _zip({'Journal.json': '{}', 'photos/a.jpeg': 'x'})).sourceId,
      kDayOneSourceId,
    );
  });

  test('the import screen keeps Fuelio, Drivvo-like logs and PDFs', () {
    expect(
      r('fuel.csv', _text('"## Vehicle"\nName\n## Log\n')).guess,
      FileGuess.legacy,
    );
    expect(r('s.pdf', _text('%PDF-1.7')).guess, FileGuess.legacy);
    expect(r('s.bin', _text('%PDF-1.4 x')).guess, FileGuess.legacy);
  });

  test('anything else is asked', () {
    expect(r('notes.csv', _text('when,what\n')).guess, FileGuess.ask);
    expect(r('Date.csv', _text('Date,Read\n')).guess, FileGuess.ask);
    expect(
      r('x.bin', Uint8List.fromList([0xff, 0xfe, 0x00, 0x01])).guess,
      FileGuess.ask,
    );
    expect(r('x.zip', _zip({'a.txt': 'hi'})).guess, FileGuess.ask);
    expect(
      r('x.zip', Uint8List.fromList([0x50, 0x4B, 1, 2])).guess,
      FileGuess.ask,
    );
    expect(r('none.csv', _text('{"entries2": 1}')).guess, FileGuess.ask);
  });

  test('archive names: climbing, rooted, drive and deep paths are refused', () {
    expect(checkArchiveNames(_zip({'a/b/Journal.json': '{}'})), isNull);
    for (final bad in [
      '../x.json',
      'a/../../x.json',
      '/etc/x.json',
      'C:/x.json',
      r'a\..\..\x.json',
      '${List.filled(kMaxArchiveDepth + 1, 'd').join('/')}/x.json',
    ]) {
      expect(
        checkArchiveNames(_zip({bad: '{}'})),
        FileImportError.unsafeArchive,
        reason: bad,
      );
    }
    expect(
      checkArchiveNames(Uint8List.fromList([0x50, 0x4B, 3, 4, 9])),
      FileReadError.unreadable,
    );
  });

  test('a file is checked for size and emptiness before it is read', () {
    expect(
      SourceFileImport.checkFile(
        SourceFile(name: 'a.csv', bytes: Uint8List(26 * 1024 * 1024)),
      ),
      FileReadError.tooLarge,
    );
    expect(
      SourceFileImport.checkFile(
        SourceFile(name: 'a.csv', bytes: Uint8List(0)),
      ),
      FileReadError.empty,
    );
    expect(
      SourceFileImport.checkFile(SourceFile(name: 'a.csv', bytes: _text('x'))),
      isNull,
    );
    expect(
      SourceFileImport.checkFile(
        SourceFile(name: 'a.zip', bytes: _zip({'../a.json': '{}'})),
      ),
      FileImportError.unsafeArchive,
    );
  });

  test('an archive with more names than an export has is too large', () {
    final many = {for (var i = 0; i <= kMaxArchiveNames; i++) 'p/$i.jpeg': ''};
    expect(checkArchiveNames(_zip(many)), FileReadError.tooLarge);
  });

  test('an archive whose entries declare more than the guard\'s total is '
      'too large, before anything is unpacked', () {
    final bytes = _zip({'Journal.json': '{}', 'a/b.json': '{}'});
    expect(checkArchiveNames(bytes), isNull);
    // Each central directory entry (PK 1 2) declares its unpacked size at
    // offset 24: say 40 MB for both, 80 MB in all.
    final d = ByteData.sublistView(bytes);
    var patched = 0;
    for (var i = 0; i + 28 < bytes.length; i++) {
      if (d.getUint32(i, Endian.little) == 0x02014b50) {
        d.setUint32(i + 24, 40 * 1024 * 1024, Endian.little);
        patched++;
      }
    }
    expect(patched, 2);
    expect(checkArchiveNames(bytes), FileReadError.tooLarge);
  });

  test('a fuel log goes on the import screen\'s path, also as Drivvo and in '
      'Latin-1; a file that is no UTF-8 and no log is asked', () {
    expect(
      r('drivvo.csv', _text('#Refuelling\nDate,Odometer\n')).guess,
      FileGuess.legacy,
    );
    expect(
      r(
        'fuelio.csv',
        Uint8List.fromList(
          latin1.encode('"## Vehicle"\nCaf\u00e9,x\n## Log\n'),
        ),
      ).guess,
      FileGuess.legacy,
    );
    expect(
      r('x.csv', Uint8List.fromList(latin1.encode('Caf\u00e9,x\n'))).guess,
      FileGuess.ask,
    );
  });
}
