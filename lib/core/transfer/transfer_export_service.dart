import 'dart:io';

import 'package:path/path.dart' as p;

import 'package:lifeos/core/transfer/transfer_database.dart';
import 'package:lifeos/core/transfer/transfer_format.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';

/// Uygulamanın açık kaynaklarını (DB bağlantıları, Hive kutuları) tutarlı bir
/// kopya için kapatan / sonra yeniden açan kanca. Gerçek uygulamada
/// `PrivateDataResources.closeAll()` + `Hive.close()` ve dönüşte
/// `reopenAll()` + `HiveService.init()` + `invalidateAll()` bağlanır.
abstract interface class TransferLiveData {
  Future<void> close();
  Future<void> reopen();
}

enum TransferExportFailure {
  /// Güvenli depoda anahtar eksik/bozuk: anahtarsız veri taşınmaz.
  keysUnavailable,

  /// Ana veri tabanı yok ya da anahtarla açılmıyor.
  databaseUnreadable,

  /// WAL boşaltılamadı: tutarlı kopya garanti edilemez.
  consistencyFailed,

  /// Kopya doğrulaması (açılış + bütünlük) başarısız.
  copyVerificationFailed,

  /// Güvenli olmayan adlı bir Hive kutusu var: sessizce atlanıp eksik paket
  /// üretilmez.
  unsupportedFile,
}

class TransferExportException implements Exception {
  const TransferExportException(this.failure);
  final TransferExportFailure failure;

  @override
  String toString() => 'TransferExportException(${failure.name})';
}

/// Taşıma paketini üretir (LIFE-142, A-küçük).
///
/// Açıkken ham kopya YOK: kapat → WAL boşalt → kopyala → doğrula → yeniden
/// aç. Yeniden açma her koşulda (hata dahil) yapılır. Çıktı yalnız çağıranın
/// verdiği dizine yazılır; uygulama klasörüne düz dosya YAZILMAZ ve çalışma
/// kopyaları iş bitince (hata dahil) silinir.
class TransferExportService {
  TransferExportService({
    required this.documentsDir,
    required this.supportDir,
    required this.keyStore,
    required this.live,
    required this.appVersion,
    Directory? workDir,
    DateTime Function()? now,
  }) : workDir = workDir ?? Directory.systemTemp,
       _now = now ?? DateTime.now;

  static const String workPrefix = 'lifeos_tasima_hazirlik_';

  static const String mainDbName = 'lifeos_encrypted.sqlite';
  static const String brainDbName = 'brain.sqlite';

  final Directory documentsDir;
  final Directory supportDir;
  final TransferKeyStore keyStore;
  final TransferLiveData live;
  final String appVersion;

  /// Geçici kopyaların yeri: cihaz yedeğine GİRMEYEN önbellek/geçici dizin
  /// (varsayılan sistem geçici dizini). Çıktı dizini ya da belgeler OLMAZ.
  final Directory workDir;
  final DateTime Function() _now;

  /// [code]: 16 baytlık taşıma kodu. [outputDir]: paketin yazılacağı dizin
  /// (paylaşım için; uygulamanın yedek klasörü DEĞİL).
  Future<File> export({
    required List<int> code,
    required Directory outputDir,
  }) async {
    // 1. Anahtarlar: eksikse hiçbir şeye dokunmadan dur.
    final TransferKeys keys;
    try {
      keys = TransferKeys.fromStore(await keyStore.readTransferKeys());
    } on TransferKeysException {
      throw const TransferExportException(
        TransferExportFailure.keysUnavailable,
      );
    }

    _sweepStale();
    final copies = Directory(
      p.join(workDir.path, '$workPrefix${_now().microsecondsSinceEpoch}'),
    )..createSync(recursive: true);

    // close() yarıda hata verse de yeniden açılabilsin diye ÖNCE işaretlenir.
    var closed = true;
    try {
      await live.close();
      final entries = <TransferEntry>[];
      var schema = 0;

      // 2. Veri tabanları: WAL boşalt → kopyala → kopyayı doğrula.
      for (final name in [mainDbName, brainDbName]) {
        final source = File(p.join(documentsDir.path, name));
        if (!source.existsSync() || source.lengthSync() == 0) {
          if (name == mainDbName) {
            throw const TransferExportException(
              TransferExportFailure.databaseUnreadable,
            );
          }
          continue; // brain.sqlite isteğe bağlı
        }
        try {
          schema = _max(
            schema,
            TransferDatabase.inspect(source, keys.activeDbKey),
          );
        } on TransferDatabaseException {
          throw const TransferExportException(
            TransferExportFailure.databaseUnreadable,
          );
        }
        try {
          TransferDatabase.checkpoint(source, keys.activeDbKey);
        } on TransferDatabaseException {
          throw const TransferExportException(
            TransferExportFailure.consistencyFailed,
          );
        }
        final copy = File(p.join(copies.path, name));
        source.copySync(copy.path);
        try {
          TransferDatabase.inspect(copy, keys.activeDbKey);
        } on TransferDatabaseException {
          throw const TransferExportException(
            TransferExportFailure.copyVerificationFailed,
          );
        }
        entries.add(TransferEntry(name, copy));
      }

      // 3. Hive: kapalıyken kopya tutarlı (ek-yazımlı dosya).
      final boxes =
          supportDir
              .listSync(followLinks: false)
              .whereType<File>()
              .where((f) => p.extension(f.path) == '.hive')
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path));
      for (final box in boxes) {
        final name = p.basename(box.path);
        if (!TransferFormat.isSafeName(name)) {
          throw const TransferExportException(
            TransferExportFailure.unsupportedFile,
          );
        }
        final copy = File(p.join(copies.path, name));
        box.copySync(copy.path);
        entries.add(TransferEntry(name, copy));
      }

      // 4. Anahtarlar: diske HİÇ yazılmaz; yalnız paketin ŞİFRELİ gövdesine.
      entries.add(TransferEntry.bytes(TransferKeys.entryName, keys.toBytes()));

      // 5. Uygulama kaynaklarını HEMEN geri aç; paketleme kopyalar üzerinde.
      closed = false; // reopen hata verirse finally ikinci kez denemesin
      await live.reopen();

      final stamp = _now().toUtc();
      final fileName =
          'lifeos-tasima-${stamp.year.toString().padLeft(4, '0')}-'
          '${stamp.month.toString().padLeft(2, '0')}-'
          '${stamp.day.toString().padLeft(2, '0')}'
          '-${stamp.hour.toString().padLeft(2, '0')}'
          '${stamp.minute.toString().padLeft(2, '0')}'
          '${stamp.second.toString().padLeft(2, '0')}.lxt';
      final destination = File(p.join(outputDir.path, fileName));
      await TransferFormat.write(
        destination: destination,
        header: TransferHeader(
          fmt: TransferHeader.supportedFmt,
          app: TransferHeader.appName,
          appVersion: appVersion,
          dbSchema: schema,
          createdAt: stamp.toIso8601String(),
          salt: TransferHeader.freshSalt(),
        ),
        code: code,
        entries: entries,
      );
      return destination;
    } finally {
      try {
        if (closed) {
          // Kopya hatası da olsa uygulama açık durumuna döner.
          await live.reopen();
        }
      } finally {
        // reopen hata verse de kopyalar silinir.
        _deleteQuietly(copies);
      }
    }
  }

  /// Önceki çökmeden kalan geçici kopya dizinlerini siler.
  void _sweepStale() {
    try {
      if (!workDir.existsSync()) return;
      for (final e in workDir.listSync(followLinks: false)) {
        if (e is Directory && p.basename(e.path).startsWith(workPrefix)) {
          _deleteQuietly(e);
        }
      }
    } catch (_) {}
  }

  static int _max(int a, int b) => a > b ? a : b;

  static void _deleteQuietly(Directory dir) {
    try {
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    } catch (_) {}
  }
}
