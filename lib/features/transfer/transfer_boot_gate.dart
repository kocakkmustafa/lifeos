import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/core/transfer/transfer_runtime.dart';

/// Açılış kapısının sonucu (LIFE-142 PR3).
enum TransferGateOutcome {
  /// Yarım kalmış geri yükleme yok: normal açılışa geç.
  proceed,

  /// Yarım kalan geri yükleme tamamlandı. Süreç eski veriye bağlı olabilir:
  /// uygulama kapatılıp yeniden açılmalıdır (normal açılış YOK).
  restartRequired,

  /// Yarım kalan geri yükleme sürdürülemedi. Normal açılış YOK: kullanıcı
  /// yeniden dener ya da [TransferBootGate.abandon] ile bırakır.
  failed,
}

typedef TransferRestoreServiceFactory =
    Future<TransferRestoreService> Function();

/// Açılış kapısını çalıştıran işlev; testlerde değiştirilir (gerçek yol
/// sağlayıcı olmayan ortamlarda kapı çalıştırılamaz).
final transferBootGateProvider =
    Provider<Future<TransferGateOutcome> Function()>(
      (ref) =>
          () => TransferBootGate.run(),
    );

/// Yarım kalmış taşıma geri yüklemesini, HİÇBİR veri açılmadan ÖNCE (Hive,
/// veri tabanı, göç) sürdürür. Başarısız sürdürmede uygulama normal açılmaz:
/// yarım yerleşmiş veriyle açılış yeni (boş/yanlış anahtarlı) veri üretebilir.
abstract final class TransferBootGate {
  static Future<TransferGateOutcome> run({
    TransferRestoreServiceFactory? factory,
  }) async {
    try {
      final service = await (factory ?? TransferRuntime.restoreService)();
      if (!service.hasPendingResume) return TransferGateOutcome.proceed;
      await service.resumeIfNeeded();
      return TransferGateOutcome.restartRequired;
    } catch (_) {
      // İşaret okunamadı ya da sürdürme başarısız: güvenli taraf, açma.
      return TransferGateOutcome.failed;
    }
  }

  /// Sürdürülemeyen yarım geri yüklemeyi bırakır. İşaret, hazırlık dizini ve
  /// bekleyen anahtar kaydı silinir; yerleşmiş ve yana alınmış dosyalar
  /// OLDUĞU GİBİ kalır (taşıma dosyası + kod elde olduğu sürece yeniden
  /// denenebilir). Sürdürme denemesi kaynakları kapatmıştı: normal açılışa
  /// geçmeden ÖNCE yeniden açılır ve önbellekler geçersiz kılınır (Hive'ı
  /// açılış kendisi açar).
  static Future<void> abandon({
    TransferRestoreServiceFactory? factory,
    Future<void> Function()? reopenResources,
  }) async {
    final service = await (factory ?? TransferRuntime.restoreService)();
    await service.abandonPending();
    await (reopenResources ?? _reopenResources)();
  }

  static Future<void> _reopenResources() async {
    try {
      await PrivateDataResources.reopenAll();
    } catch (_) {
      // Açılış kendi yolunda yeniden dener.
    } finally {
      PrivateDataResources.invalidateAll();
    }
  }
}
