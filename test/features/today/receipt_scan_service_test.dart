// FK6 — fiş tarama gizlilik sözleşmesi: görüntü saklanmaz, yüklenmez.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/today/domain/receipt_scan_service.dart';

class _FileSource implements ReceiptImageSource {
  _FileSource(this.dir);
  final Directory dir;
  String? lastPath;

  /// Kameranın yaptığı gibi geçici bir görüntü dosyası yazar.
  @override
  Future<String?> capture() async {
    final f = File('${dir.path}/image_picker_receipt.jpg');
    await f.writeAsBytes(const [0xFF, 0xD8, 0xFF, 0xD9]);
    return lastPath = f.path;
  }
}

class _CancelSource implements ReceiptImageSource {
  @override
  Future<String?> capture() async => null;
}

class _ThrowingSource implements ReceiptImageSource {
  @override
  Future<String?> capture() async => throw StateError('camera');
}

class _Reader implements ReceiptTextReader {
  _Reader(this.result, {this.throws = false});
  final List<String>? result;
  final bool throws;
  final paths = <String>[];

  @override
  Future<List<String>?> readLines(String imagePath) async {
    paths.add(imagePath);
    // Okuma anında dosya vardır (OCR onu okur).
    expect(File(imagePath).existsSync(), isTrue);
    if (throws) throw StateError('ocr');
    return result;
  }
}

void main() {
  final today = DateTime(2026, 11, 1);
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('receipt_scan_'));
  tearDown(() => dir.deleteSync(recursive: true));

  group('image is not kept', () {
    for (final (name, reader, status) in [
      ('found', _Reader(['Migros', 'TOPLAM *245,90']), ReceiptScanStatus.found),
      ('no total', _Reader(['Migros', 'hello']), ReceiptScanStatus.noTotal),
      ('reader unavailable', _Reader(null), ReceiptScanStatus.unavailable),
      (
        'reader throws',
        _Reader(const [], throws: true),
        ReceiptScanStatus.unavailable,
      ),
    ]) {
      test('$name → temp image deleted', () async {
        final source = _FileSource(dir);
        final outcome = await ReceiptScanService(
          source,
          reader,
        ).scan(today: today);
        expect(outcome.status, status);
        expect(reader.paths, [source.lastPath]);
        expect(File(source.lastPath!).existsSync(), isFalse);
        // Taramadan geriye hiçbir dosya kalmaz.
        expect(dir.listSync(), isEmpty);
      });
    }

    test('found reading carries only the parsed values', () async {
      final outcome = await ReceiptScanService(
        _FileSource(dir),
        _Reader(['Migros', '28.10.2026', 'TOPLAM *245,90']),
      ).scan(today: today);
      expect(outcome.reading!.total, 245.90);
      expect(outcome.reading!.merchant, 'Migros');
      expect(outcome.reading!.date, DateTime(2026, 10, 28));
    });

    test('cancel → nothing read, nothing to delete', () async {
      final removed = <String>[];
      final reader = _Reader(const []);
      final outcome = await ReceiptScanService(
        _CancelSource(),
        reader,
        remove: (p) async => removed.add(p),
      ).scan(today: today);
      expect(outcome.status, ReceiptScanStatus.cancelled);
      expect(reader.paths, isEmpty);
      expect(removed, isEmpty);
    });

    test('camera failure is reported as unavailable', () async {
      final outcome = await ReceiptScanService(
        _ThrowingSource(),
        _Reader(const []),
      ).scan(today: today);
      expect(outcome.status, ReceiptScanStatus.unavailable);
    });
  });

  // Yüklenmez: tarama hattının hiçbir dosyası ağ, bulut, eşitleme, AI ya da
  // kalıcı depolama koduna bağlanmaz; görüntü yolu da başka yere yazılmaz.
  test('scan pipeline has no network, cloud, AI or storage dependency', () {
    const files = [
      'lib/features/today/domain/receipt_scan_service.dart',
      'lib/features/today/integrations/receipt_scan_platform.dart',
      'lib/domain/compute/receipt_parser.dart',
    ];
    final forbidden = RegExp(
      r'''import\s+'[^']*(http|dio|supabase|sync|cloud|gateway|ai_|'''
      r'''hive|drift|database|storage|path_provider|share|upload|'''
      r'''analytics|crash|telemetry)[^']*';''',
      caseSensitive: false,
    );
    for (final path in files) {
      final source = File(path).readAsStringSync();
      expect(
        forbidden.allMatches(source).map((m) => m.group(0)).toList(),
        isEmpty,
        reason: path,
      );
      // dart:io yalnız geçici dosyayı silmek için: yazma ya da kopyalama yok.
      expect(
        RegExp(r'\.(writeAs|copy|rename|openWrite)').hasMatch(source),
        isFalse,
        reason: path,
      );
    }
  });

  test('native OCR bridges only read the image', () {
    final swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    // Yalnız OCR sınıfının gövdesi (eşleşen kapanış parantezine kadar):
    // dosyanın geri kalanı başka köprüleri (örn. yedek dışlama) içerir ve
    // onlar FileManager'ı meşru kullanır.
    final start = swift.indexOf('class ReceiptOcrBridge');
    expect(start, greaterThanOrEqualTo(0));
    final open = swift.indexOf('{', start);
    var depth = 0;
    var end = -1;
    for (var i = open; i < swift.length; i++) {
      final c = swift[i];
      if (c == '{') depth++;
      if (c == '}') {
        depth--;
        if (depth == 0) {
          end = i + 1;
          break;
        }
      }
    }
    expect(
      end,
      greaterThan(open),
      reason: 'ReceiptOcrBridge gövdesi bulunamadı',
    );
    final bridge = swift.substring(start, end);
    expect(bridge, contains('VNRecognizeTextRequest'));
    expect(
      RegExp(
        r'URLSession|write\(|FileManager|UIImageWriteToSavedPhotosAlbum',
      ).hasMatch(bridge),
      isFalse,
    );

    // Android: the receipt goes the way of a picked photo, to the reader in
    // the process without network (test/platform/android_image_text_test.dart).
    const kt = 'android/app/src/main/kotlin/com/mustafakaankocak/lifeos';
    final activity = File('$kt/MainActivity.kt').readAsStringSync();
    expect(activity, contains('ImageTextBridge.receipt(applicationContext'));
    final native = File('$kt/ImageTextBridge.kt').readAsStringSync();
    expect(native, contains('"lifeos.receipt.ocr", "readLines"'));
    expect(
      RegExp(
        r'HttpURLConnection|OkHttp|writeBytes|outputStream|MediaStore',
      ).hasMatch(activity + native),
      isFalse,
    );

    // The open-source reader, one pinned version; Google's reader is gone.
    final gradle = File('android/app/build.gradle.kts').readAsStringSync();
    expect(
      gradle,
      contains('"cz.adaptech.tesseract4android:tesseract4android:4.9.0"'),
    );
    expect(gradle, isNot(contains('mlkit')));
    // 16 KiB: only the 32-bit ARM copy is left out, 64 bit stays.
    expect(gradle, contains('"lib/armeabi-v7a/libtesseract.so"'));
    expect(gradle, isNot(contains('arm64-v8a/lib')));
  });
}
