import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/domain/compute/receipt_parser.dart';

/// FK6 — fiş tarama: kamera → cihazdaki OCR → ayrıştırma → onay kartı.
///
/// Gizlilik sözleşmesi (kurucu kararı 2026-11-01):
/// - Görüntü yalnız bu tarama için çekilir ve cihazda okunur
///   (iOS Vision, Android paketli ML Kit).
/// - Görüntü SAKLANMAZ: kameranın yazdığı geçici dosya, sonuç ne olursa olsun
///   (bulundu, bulunamadı, okuyucu hata verdi) `finally` içinde silinir.
/// - Görüntü YÜKLENMEZ: bu servisin ağ, bulut ya da AI bağımlılığı yoktur;
///   yalnız iki yerel arayüzü ve dosya silmeyi kullanır.
///   `test/features/today/receipt_scan_service_test.dart` bunu denetler.

/// Kamerayı açar, çekilen görüntünün geçici dosya yolunu verir.
/// İptal, izin reddi ya da kamera yokluğu → null.
abstract class ReceiptImageSource {
  Future<String?> capture();
}

/// Görüntüdeki metin satırları, cihazda. Okuyucu yoksa null.
abstract class ReceiptTextReader {
  Future<List<String>?> readLines(String imagePath);
}

enum ReceiptScanStatus { cancelled, unavailable, noTotal, found }

class ReceiptScanOutcome {
  const ReceiptScanOutcome(this.status, [this.reading]);
  final ReceiptScanStatus status;
  final ReceiptReading? reading;
}

Future<void> _deleteQuietly(String path) async {
  try {
    final f = File(path);
    if (await f.exists()) await f.delete();
  } catch (_) {
    // Silinemeyen geçici dosya OS'un geçici klasöründe kalır; tarama
    // sonucu bundan etkilenmez.
  }
}

class ReceiptScanService {
  ReceiptScanService(
    this._source,
    this._reader, {
    Future<void> Function(String path)? remove,
  }) : _remove = remove ?? _deleteQuietly;

  final ReceiptImageSource _source;
  final ReceiptTextReader _reader;
  final Future<void> Function(String path) _remove;

  Future<ReceiptScanOutcome> scan({required DateTime today}) async {
    final String? path;
    try {
      path = await _source.capture();
    } catch (_) {
      return const ReceiptScanOutcome(ReceiptScanStatus.unavailable);
    }
    if (path == null) {
      return const ReceiptScanOutcome(ReceiptScanStatus.cancelled);
    }
    try {
      final lines = await _reader.readLines(path);
      if (lines == null) {
        return const ReceiptScanOutcome(ReceiptScanStatus.unavailable);
      }
      final reading = parseReceiptText(lines, today: today);
      return ReceiptScanOutcome(
        reading.hasTotal ? ReceiptScanStatus.found : ReceiptScanStatus.noTotal,
        reading,
      );
    } catch (_) {
      return const ReceiptScanOutcome(ReceiptScanStatus.unavailable);
    } finally {
      await _remove(path);
    }
  }
}

class _NoReceiptSource implements ReceiptImageSource {
  const _NoReceiptSource();
  @override
  Future<String?> capture() async => null;
}

class _NoReceiptReader implements ReceiptTextReader {
  const _NoReceiptReader();
  @override
  Future<List<String>?> readLines(String imagePath) async => null;
}

/// Güvenli varsayılan: kamera yok. Gerçek kamera + OCR, `main.dart`
/// açılış override'ında takılır (foto yakalama ile aynı swap deseni).
final receiptScanServiceProvider = Provider<ReceiptScanService>(
  (ref) =>
      ReceiptScanService(const _NoReceiptSource(), const _NoReceiptReader()),
);

/// Uygulama içi açıklama yalnız ilk "Fiş tara" dokunuşunda gösterilir.
const String kReceiptScanRationaleSeenKey = 'receipt.scan.rationale.seen';
