import 'dart:convert';
import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';
import 'package:lifeos/core/transfer/transfer_format.dart';

// LIFE-142: kap biçimi. Yanlış kod / kesik / kurcalanmış / yeni şemalı paket
// HİÇBİR ŞEY yazmaz (hazırlık dizini boş kalır).
void main() {
  late Directory root;
  late Directory sources;
  late Directory staging;
  late Uint8List code;
  late Map<String, Uint8List> data;

  Uint8List bytes(int length, int seed) {
    final rng = Random(seed);
    return Uint8List.fromList(
      List<int>.generate(length, (_) => rng.nextInt(256)),
    );
  }

  TransferHeader header({
    int fmt = 1,
    int dbSchema = 22,
    String app = 'lifeos',
  }) => TransferHeader(
    fmt: fmt,
    app: app,
    appVersion: '1.6.2+33',
    dbSchema: dbSchema,
    createdAt: '2026-12-03T10:00:00Z',
    salt: bytes(16, 99),
  );

  setUp(() {
    root = Directory.systemTemp.createTempSync('lifeos_xfer_');
    sources = Directory('${root.path}/src')..createSync();
    staging = Directory('${root.path}/staging');
    code = TransferCode.generate(Random(5));
    data = {
      'lifeos_encrypted.sqlite': bytes(3 * 65536 + 123, 1), // çok parça
      'brain.sqlite': bytes(65536, 2), // tam 64 KiB
      'empty.hive': Uint8List(0), // boş giriş
      'lifeos.hive': bytes(1000, 3),
      'keys.json': Uint8List.fromList(utf8.encode('{"k":"v"}')),
    };
  });

  tearDown(() => root.deleteSync(recursive: true));

  List<TransferEntry> entries() => [
    for (final e in data.entries)
      TransferEntry(
        e.key,
        File('${sources.path}/${e.key}')..writeAsBytesSync(e.value),
      ),
  ];

  Future<File> build({TransferHeader? h, List<int>? useCode}) async {
    final out = File('${root.path}/pkg.lxt');
    await TransferFormat.write(
      destination: out,
      header: h ?? header(),
      code: useCode ?? code,
      entries: entries(),
    );
    return out;
  }

  Future<StagedTransfer> stage(
    File pkg, {
    List<int>? useCode,
    int maxSchema = 22,
  }) => TransferFormat.stage(
    package: pkg,
    code: useCode ?? code,
    stagingDir: staging,
    maxDbSchema: maxSchema,
  );

  Future<void> expectFails(
    File pkg,
    TransferFailure failure, {
    List<int>? useCode,
    int maxSchema = 22,
  }) async {
    await expectLater(
      stage(pkg, useCode: useCode, maxSchema: maxSchema),
      throwsA(
        isA<TransferFormatException>().having(
          (e) => e.failure,
          'failure',
          failure,
        ),
      ),
    );
    // Hiçbir şey yazılmadı.
    final left = staging.existsSync()
        ? staging.listSync().whereType<File>().toList()
        : <File>[];
    expect(left, isEmpty, reason: 'staging must stay empty');
  }

  // [offset, uzunluk] çiftleri: her parçanın u32 öneki dahil başlangıcı.
  List<(int, int)> chunkSpans(Uint8List pkg) {
    final view = ByteData.sublistView(pkg);
    var pos = 4 + 4 + view.getUint32(4);
    final spans = <(int, int)>[];
    while (pos < pkg.length) {
      final len = view.getUint32(pos);
      spans.add((pos, 4 + len));
      pos += 4 + len;
    }
    return spans;
  }

  test('round trip: every entry comes back byte for byte', () async {
    final pkg = await build();
    final staged = await stage(pkg);
    expect(staged.header.fmt, 1);
    expect(staged.header.dbSchema, 22);
    expect(staged.header.appVersion, '1.6.2+33');
    expect(staged.entries.map((e) => e.name), data.keys);
    for (final e in data.entries) {
      expect(staged.fileOf(e.key).readAsBytesSync(), e.value, reason: e.key);
    }
    expect(File('${pkg.path}.partial').existsSync(), isFalse);
  });

  test('package contains none of the plain data', () async {
    final pkg = await build();
    final raw = pkg.readAsBytesSync();
    final probe = data['lifeos.hive']!.sublist(0, 64);
    expect(_indexOf(raw, probe), -1);
    expect(_indexOf(raw, utf8.encode('{"k":"v"}')), -1);
    // Başlık düz kalır ama yalnız altı alan.
    expect(_indexOf(raw, utf8.encode('lifeos_encrypted.sqlite')), -1);
  });

  test(
    'two packages of the same data differ (fresh salt, no nonce reuse)',
    () async {
      final a = (await build(h: header())).readAsBytesSync();
      final h2 = TransferHeader(
        fmt: 1,
        app: 'lifeos',
        appVersion: '1.6.2+33',
        dbSchema: 22,
        createdAt: '2026-12-03T10:00:00Z',
        salt: bytes(16, 100),
      );
      final b = (await build(h: h2)).readAsBytesSync();
      expect(a, isNot(b));
    },
  );

  test('wrong code: nothing written', () async {
    final pkg = await build();
    await expectFails(
      pkg,
      TransferFailure.wrongCodeOrCorrupted,
      useCode: TransferCode.generate(Random(6)),
    );
  });

  test('1000 wrong codes, then the right one is still accepted', () async {
    final pkg = await build();
    final rng = Random(8);
    for (var i = 0; i < 1000; i++) {
      await expectLater(
        stage(pkg, useCode: TransferCode.generate(rng)),
        throwsA(isA<TransferFormatException>()),
      );
    }
    final staged = await stage(pkg);
    expect(staged.entries, hasLength(data.length));
  }, timeout: const Timeout(Duration(minutes: 3)));

  group('truncated', () {
    test('dropping the last chunk', () async {
      final pkg = await build();
      final raw = pkg.readAsBytesSync();
      final spans = chunkSpans(raw);
      expect(spans.length, greaterThan(3));
      final cut = File('${root.path}/cut.lxt')
        ..writeAsBytesSync(raw.sublist(0, spans.last.$1));
      await expectFails(cut, TransferFailure.truncated);
    });

    test(
      'a file still being opened does not come back after the clean-up',
      () async {
        final pkg = await build();
        final raw = pkg.readAsBytesSync();
        final cut = File('${root.path}/cut.lxt')
          ..writeAsBytesSync(raw.sublist(0, chunkSpans(raw).last.$1));
        // On a busy phone the file is created only after the failure is known.
        await IOOverrides.runZoned(
          () => expectFails(cut, TransferFailure.truncated),
          createFile: (path) => _LateFile(Zone.root.run(() => File(path))),
        );
        await Future<void>.delayed(const Duration(milliseconds: 2500));
        expect(staging.existsSync() ? staging.listSync() : const [], isEmpty);
      },
    );

    test('dropping everything after the manifest chunk', () async {
      final pkg = await build();
      final raw = pkg.readAsBytesSync();
      final spans = chunkSpans(raw);
      final cut = File('${root.path}/cut.lxt')
        ..writeAsBytesSync(raw.sublist(0, spans[1].$1));
      await expectFails(cut, TransferFailure.truncated);
    });

    test('cut in the middle of a chunk', () async {
      final pkg = await build();
      final raw = pkg.readAsBytesSync();
      final spans = chunkSpans(raw);
      final mid = spans[2].$1 + spans[2].$2 ~/ 2;
      final cut = File('${root.path}/cut.lxt')
        ..writeAsBytesSync(raw.sublist(0, mid));
      await expectFails(cut, TransferFailure.truncated);
    });

    test('every cut length is refused, never accepted', () async {
      final pkg = await build();
      final raw = pkg.readAsBytesSync();
      final spans = chunkSpans(raw);
      final points = <int>{
        0,
        1,
        3,
        4,
        7,
        8,
        20,
        4 + 4 + 5,
        for (final s in spans) ...[s.$1, s.$1 + 1, s.$1 + 4, s.$1 + s.$2 - 1],
        raw.length - 1,
      }..removeWhere((n) => n >= raw.length);
      for (final n in points) {
        final cut = File('${root.path}/cut_$n.lxt')
          ..writeAsBytesSync(raw.sublist(0, n));
        await expectLater(
          stage(cut),
          throwsA(isA<TransferFormatException>()),
          reason: 'cut at $n',
        );
      }
      expect(
        staging.existsSync() ? staging.listSync().whereType<File>() : <File>[],
        isEmpty,
      );
    });

    test('not a package at all', () async {
      final junk = File('${root.path}/junk.lxt')
        ..writeAsBytesSync(utf8.encode('this is not a transfer file'));
      await expectFails(junk, TransferFailure.notAPackage);
      final empty = File('${root.path}/empty.lxt')..writeAsBytesSync([]);
      await expectFails(empty, TransferFailure.notAPackage);
    });
  });

  group('tampering', () {
    test('one flipped byte anywhere is refused', () async {
      final pkg = await build();
      final raw = pkg.readAsBytesSync();
      final rng = Random(3);
      // Başlık, parça uzunlukları, şifreli metin ve etiketler.
      final spans = chunkSpans(raw);
      final points = <int>{
        0,
        5,
        9,
        12,
        for (final s in spans) ...[s.$1, s.$1 + 2, s.$1 + 4, s.$1 + s.$2 - 1],
        for (var i = 0; i < 40; i++) rng.nextInt(raw.length),
      }..removeWhere((n) => n >= raw.length);
      for (final n in points) {
        final copy = Uint8List.fromList(raw)..[n] ^= 0x01;
        final file = File('${root.path}/t_$n.lxt')..writeAsBytesSync(copy);
        await expectLater(
          stage(file),
          throwsA(isA<TransferFormatException>()),
          reason: 'flip at $n',
        );
      }
      expect(
        staging.existsSync() ? staging.listSync().whereType<File>() : <File>[],
        isEmpty,
      );
    });

    test('swapped chunks are refused', () async {
      final pkg = await build();
      final raw = pkg.readAsBytesSync();
      final spans = chunkSpans(raw);
      // Parça 1 ve 2 tam boyutlu (64 KiB) → yer değişimi uzunluğu bozmaz.
      final a = spans[1];
      final b = spans[2];
      expect(a.$2, b.$2);
      final out = BytesBuilder()
        ..add(raw.sublist(0, a.$1))
        ..add(raw.sublist(b.$1, b.$1 + b.$2))
        ..add(raw.sublist(a.$1, a.$1 + a.$2))
        ..add(raw.sublist(b.$1 + b.$2));
      final file = File('${root.path}/swap.lxt')
        ..writeAsBytesSync(out.takeBytes());
      await expectFails(file, TransferFailure.wrongCodeOrCorrupted);
    });

    test('a removed middle chunk is refused', () async {
      final pkg = await build();
      final raw = pkg.readAsBytesSync();
      final spans = chunkSpans(raw);
      final out = BytesBuilder()
        ..add(raw.sublist(0, spans[2].$1))
        ..add(raw.sublist(spans[3].$1));
      final file = File('${root.path}/gap.lxt')
        ..writeAsBytesSync(out.takeBytes());
      await expectFails(file, TransferFailure.wrongCodeOrCorrupted);
    });

    test('a duplicated chunk is refused', () async {
      final pkg = await build();
      final raw = pkg.readAsBytesSync();
      final spans = chunkSpans(raw);
      final out = BytesBuilder()
        ..add(raw.sublist(0, spans[1].$1 + spans[1].$2))
        ..add(raw.sublist(spans[1].$1, spans[1].$1 + spans[1].$2))
        ..add(raw.sublist(spans[2].$1));
      final file = File('${root.path}/dup.lxt')
        ..writeAsBytesSync(out.takeBytes());
      await expectFails(file, TransferFailure.wrongCodeOrCorrupted);
    });

    test('bytes appended after the final chunk are refused', () async {
      final pkg = await build();
      final raw = pkg.readAsBytesSync();
      final file = File('${root.path}/extra.lxt')
        ..writeAsBytesSync([...raw, ...List<int>.filled(64, 7)]);
      await expectLater(stage(file), throwsA(isA<TransferFormatException>()));
      // Tam bir ikinci kopya eklense de: ilk gerçek son parça artık son değil.
      final doubled = File('${root.path}/double.lxt')
        ..writeAsBytesSync([...raw, ...raw]);
      await expectLater(
        stage(doubled),
        throwsA(isA<TransferFormatException>()),
      );
    });

    test(
      'a huge declared chunk length is rejected before any allocation',
      () async {
        final pkg = await build();
        final raw = Uint8List.fromList(pkg.readAsBytesSync());
        final first = chunkSpans(raw).first.$1;
        ByteData.sublistView(raw).setUint32(first, 0xFFFFFFFF);
        final file = File('${root.path}/huge.lxt')..writeAsBytesSync(raw);
        await expectFails(file, TransferFailure.wrongCodeOrCorrupted);
      },
    );

    test('a huge declared header length is rejected', () async {
      final pkg = await build();
      final raw = Uint8List.fromList(pkg.readAsBytesSync());
      ByteData.sublistView(raw).setUint32(4, 0xFFFFFFF0);
      final file = File('${root.path}/hdr.lxt')..writeAsBytesSync(raw);
      await expectFails(file, TransferFailure.malformedHeader);
      ByteData.sublistView(raw).setUint32(4, 0);
      File('${root.path}/hdr0.lxt').writeAsBytesSync(raw);
      await expectFails(
        File('${root.path}/hdr0.lxt'),
        TransferFailure.malformedHeader,
      );
    });
  });

  group('header rules', () {
    Uint8List h(String json) => Uint8List.fromList(utf8.encode(json));
    final salt = base64Encode(List<int>.filled(16, 1));
    final good =
        '{"app":"lifeos","appVersion":"1.6.2+33","createdAt":"x","dbSchema":22,"fmt":1,"salt":"$salt"}';

    test('canonical header parses', () {
      final parsed = TransferHeader.parse(h(good));
      expect(parsed.fmt, 1);
      expect(parsed.salt, hasLength(16));
    });

    test('unknown field is rejected', () {
      expect(
        () => TransferHeader.parse(
          h(good.replaceFirst('"fmt":1', '"fmt":1,"extra":true')),
        ),
        throwsA(isA<TransferFormatException>()),
      );
    });

    test('duplicate field is rejected', () {
      expect(
        () => TransferHeader.parse(
          h(good.replaceFirst('"fmt":1', '"fmt":1,"fmt":1')),
        ),
        throwsA(isA<TransferFormatException>()),
      );
    });

    test('non-canonical spelling (spaces, key order) is rejected', () {
      expect(
        () => TransferHeader.parse(h(good.replaceAll(',', ', '))),
        throwsA(isA<TransferFormatException>()),
      );
      expect(
        () => TransferHeader.parse(
          h(
            '{"fmt":1,"app":"lifeos","appVersion":"1.6.2+33","createdAt":"x",'
            '"dbSchema":22,"salt":"$salt"}',
          ),
        ),
        throwsA(isA<TransferFormatException>()),
      );
    });

    test('wrong types, bad salt length, non-json are rejected', () {
      for (final bad in [
        good.replaceFirst('"fmt":1', '"fmt":"1"'),
        good.replaceFirst('"dbSchema":22', '"dbSchema":0'),
        good.replaceFirst(salt, base64Encode(List<int>.filled(8, 1))),
        good.replaceFirst(salt, '!!!'),
        'not json',
        '[]',
        '{}',
      ]) {
        expect(
          () => TransferHeader.parse(h(bad)),
          throwsA(isA<TransferFormatException>()),
          reason: bad,
        );
      }
    });

    test('foreign app name is not a LifeOS package', () async {
      final pkg = await build(h: header(app: 'other'));
      await expectFails(pkg, TransferFailure.notAPackage);
    });
  });

  group('newer package, older app: nothing written', () {
    test('newer fmt', () async {
      final pkg = await build(h: header(fmt: 2));
      await expectFails(pkg, TransferFailure.newerFormat);
    });

    test('newer database schema', () async {
      final pkg = await build(h: header(dbSchema: 23));
      await expectFails(pkg, TransferFailure.newerFormat);
    });

    test('same or older schema is accepted', () async {
      final pkg = await build(h: header(dbSchema: 21));
      final staged = await stage(pkg);
      expect(staged.header.dbSchema, 21);
    });
  });

  group('manifest rules', () {
    Uint8List m(Object json) =>
        Uint8List.fromList(utf8.encode(jsonEncode(json)));
    final sha = 'a' * 64;

    test('safe names only', () {
      for (final ok in [
        'lifeos.hive',
        'brain.sqlite',
        'keys.json',
        'a-b_c.1',
      ]) {
        expect(TransferFormat.isSafeName(ok), isTrue, reason: ok);
      }
      for (final bad in [
        '',
        '../evil',
        'a/b',
        r'a\b',
        '.hidden',
        '..',
        'a..b',
        '/abs',
        'x' * 129,
        'tab\there',
        'ünï.hive',
      ]) {
        expect(TransferFormat.isSafeName(bad), isFalse, reason: bad);
      }
    });

    test('writer refuses unsafe or duplicate names', () async {
      for (final names in [
        ['../evil'],
        ['a/b'],
        ['x.hive', 'x.hive'],
        <String>[],
      ]) {
        final list = [
          for (final n in names) TransferEntry(n, File('${sources.path}/none')),
        ];
        await expectLater(
          TransferFormat.write(
            destination: File('${root.path}/o.lxt'),
            header: header(),
            code: code,
            entries: list,
          ),
          throwsA(isA<TransferFormatException>()),
          reason: '$names',
        );
      }
      expect(File('${root.path}/o.lxt').existsSync(), isFalse);
    });

    test('reader parses a valid manifest and rejects bad ones', () {
      final ok = TransferFormat.parseManifest(
        m({
          'files': [
            {'name': 'a.hive', 'sha256': sha, 'size': 3},
          ],
        }),
      );
      expect(ok.single.name, 'a.hive');
      for (final bad in <Object>[
        {'files': []},
        {'files': 'x'},
        {
          'files': [
            {'name': '../x', 'sha256': sha, 'size': 1},
          ],
        },
        {
          'files': [
            {'name': 'a.hive', 'sha256': 'ABC', 'size': 1},
          ],
        },
        {
          'files': [
            {'name': 'a.hive', 'sha256': sha, 'size': -1},
          ],
        },
        {
          'files': [
            {'name': 'a.hive', 'sha256': sha, 'size': 1, 'extra': 1},
          ],
        },
        {
          'files': [
            {'name': 'a.hive', 'sha256': sha, 'size': 1},
            {'name': 'a.hive', 'sha256': sha, 'size': 1},
          ],
        },
        {'files': [], 'more': 1},
      ]) {
        expect(
          () => TransferFormat.parseManifest(m(bad)),
          throwsA(isA<TransferFormatException>()),
          reason: '$bad',
        );
      }
      expect(
        () => TransferFormat.parseManifest(Uint8List.fromList([1, 2, 3])),
        throwsA(isA<TransferFormatException>()),
      );
    });
  });

  test(
    'a failing write leaves neither a package nor a .partial file',
    () async {
      final out = File('${root.path}/pkg.lxt');
      await expectLater(
        TransferFormat.write(
          destination: out,
          header: header(),
          code: code,
          entries: [TransferEntry('x.hive', File('${sources.path}/missing'))],
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(out.existsSync(), isFalse);
      expect(File('${out.path}.partial').existsSync(), isFalse);
    },
  );

  group('manifest that lies (AEAD valid, content wrong)', () {
    tearDown(() => TransferFormat.debugManifestOverride = null);

    test('wrong sha256 → entryMismatch', () async {
      TransferFormat.debugManifestOverride = (infos) => [
        for (final i in infos)
          i.name == 'lifeos.hive'
              ? TransferEntryInfo(name: i.name, size: i.size, sha256: '0' * 64)
              : i,
      ];
      final pkg = await build();
      TransferFormat.debugManifestOverride = null;
      await expectLater(
        stage(pkg),
        throwsA(
          isA<TransferFormatException>().having(
            (e) => e.failure,
            'failure',
            TransferFailure.entryMismatch,
          ),
        ),
      );
    });

    test('wrong size is refused too', () async {
      TransferFormat.debugManifestOverride = (infos) => [
        for (final i in infos)
          i.name == 'lifeos.hive'
              ? TransferEntryInfo(
                  name: i.name,
                  size: i.size + 1,
                  sha256: i.sha256,
                )
              : i,
      ];
      final pkg = await build();
      TransferFormat.debugManifestOverride = null;
      await expectLater(stage(pkg), throwsA(isA<TransferFormatException>()));
    });
  });

  test('names that differ only by case are refused when writing', () async {
    final a = File('${sources.path}/a')..writeAsBytesSync([1]);
    final b = File('${sources.path}/b')..writeAsBytesSync([2]);
    await expectLater(
      TransferFormat.write(
        destination: File('${root.path}/dup.lxt'),
        header: header(),
        code: code,
        entries: [TransferEntry('Box.hive', a), TransferEntry('box.hive', b)],
      ),
      throwsA(isA<TransferFormatException>()),
    );
  });

  test('a code that is not 16 bytes is refused (write and stage)', () async {
    final pkg = await build();
    await expectLater(
      TransferFormat.stage(
        package: pkg,
        code: List<int>.filled(8, 1),
        stagingDir: staging,
        maxDbSchema: 22,
      ),
      throwsA(isA<ArgumentError>()),
    );
    await expectLater(
      TransferFormat.write(
        destination: File('${root.path}/short.lxt'),
        header: header(),
        code: List<int>.filled(8, 1),
        entries: entries(),
      ),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('memory entries are returned in memory and never touch disk', () async {
    final pkg = await build();
    final staged = await TransferFormat.stage(
      package: pkg,
      code: code,
      stagingDir: staging,
      maxDbSchema: 22,
      memoryEntries: const {'keys.json'},
    );
    expect(staged.memory['keys.json'], data['keys.json']);
    expect(File('${staging.path}/keys.json').existsSync(), isFalse);
    expect(staged.fileOf('lifeos.hive').readAsBytesSync(), data['lifeos.hive']);
  });

  test('an in-memory entry can be packaged without a file', () async {
    final out = File('${root.path}/mem.lxt');
    await TransferFormat.write(
      destination: out,
      header: header(),
      code: code,
      entries: [
        TransferEntry.bytes('keys.json', utf8.encode('{"m":1}')),
        TransferEntry(
          'lifeos.hive',
          File('${sources.path}/h')..writeAsBytesSync([5, 6, 7]),
        ),
      ],
    );
    final staged = await stage(out);
    expect(staged.fileOf('keys.json').readAsStringSync(), '{"m":1}');
    expect(staged.fileOf('lifeos.hive').readAsBytesSync(), [5, 6, 7]);
  });
}

int _indexOf(List<int> haystack, List<int> needle) {
  outer:
  for (var i = 0; i <= haystack.length - needle.length; i++) {
    for (var j = 0; j < needle.length; j++) {
      if (haystack[i + j] != needle[j]) continue outer;
    }
    return i;
  }
  return -1;
}

/// A file whose writer opens it late.
class _LateFile implements File {
  _LateFile(this._file);
  final File _file;

  @override
  String get path => _file.path;
  @override
  bool existsSync() => _file.existsSync();
  @override
  void deleteSync({bool recursive = false}) =>
      _file.deleteSync(recursive: recursive);
  @override
  IOSink openWrite({
    FileMode mode = FileMode.write,
    Encoding encoding = utf8,
  }) => IOSink(_LateWriter(_file), encoding: encoding);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _LateWriter implements StreamConsumer<List<int>> {
  _LateWriter(this._file);
  final File _file;

  @override
  Future<void> addStream(Stream<List<int>> stream) async {
    final all = <int>[];
    final read = stream.forEach(all.addAll);
    // Opened when the writer is closed, or long after the failure.
    await Future.any([read, Future<void>.delayed(const Duration(seconds: 2))]);
    _file.writeAsBytesSync(const []);
    await read;
    _file.writeAsBytesSync(all);
  }

  @override
  Future<void> close() async {}
}
