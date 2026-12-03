import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';

/// Çalışan uygulamanın kaynaklarını (veri tabanı bağlantıları + Hive kutuları)
/// taşıma servislerine bağlar (LIFE-142 PR3).
///
/// `close`: önce kayıtlı özel veri kaynakları, sonra Hive. `reopen`: kaynaklar
/// yeniden açılır, Hive yeniden açılır ve önbellekler geçersiz kılınır.
/// Geri yüklemenin başarısında `reopen` ÇAĞRILMAZ (servis `live`ı KAPALI
/// bırakır); uygulama yeniden başlatılır.
final class AppTransferLiveData implements TransferLiveData {
  AppTransferLiveData();

  /// `close` anında Hive açık muydu? Açıksa `reopen` hatası YUTULMAZ (çalışan
  /// uygulama kapalı kalamaz). Değilse (kurtarma/ilk açılış: Hive zaten
  /// açılamıyordu) yeniden açma hatası asıl hatayı (örn. "yanlış kod") ezmesin
  /// diye yutulur; normal açılış kendi yolunda yeniden dener.
  bool _hiveWasOpen = false;

  @override
  Future<void> close() async {
    _hiveWasOpen = HiveService.isInitialized;
    await PrivateDataResources.closeAll();
    await HiveService.closeForTransfer();
  }

  @override
  Future<void> reopen() async {
    try {
      await PrivateDataResources.reopenAll();
      await HiveService.init();
    } catch (error) {
      if (_hiveWasOpen) rethrow;
      debugPrint('[Transfer] reopen skipped (storage was not open): $error');
    } finally {
      PrivateDataResources.invalidateAll();
    }
  }
}

/// Taşıma servislerini gerçek dizinlerle kurar. Yeni dosya ya da dizin
/// düzeni icat etmez: belgeler/destek dizini uygulamanın kendi yerleridir.
abstract final class TransferRuntime {
  /// Başlıkta yer alan bilgi amaçlı sürüm (zorlanan alan veri tabanı şemasıdır).
  static const String appVersion = String.fromEnvironment(
    'LIFEOS_TRANSFER_APP_VERSION',
    defaultValue: '1.6.2',
  );

  /// Paketin paylaşım için yazıldığı GEÇİCİ dizin (cihaz yedeğine girmeyen
  /// önbellek). Uygulama klasörüne düz dosya yazılmaz.
  static const String outputDirName = 'lifeos_tasima_cikti';

  static Future<TransferExportService> exportService() async {
    return TransferExportService(
      documentsDir: await getApplicationDocumentsDirectory(),
      supportDir: await getApplicationSupportDirectory(),
      keyStore: const SecureTransferKeyStore(),
      live: AppTransferLiveData(),
      appVersion: appVersion,
      workDir: await getTemporaryDirectory(),
    );
  }

  static Future<TransferRestoreService> restoreService() async {
    return TransferRestoreService(
      documentsDir: await getApplicationDocumentsDirectory(),
      supportDir: await getApplicationSupportDirectory(),
      keyStore: const SecureTransferKeyStore(),
      live: AppTransferLiveData(),
    );
  }

  /// Paylaşım için temiz bir çıktı dizini (öncekinden kalanlar silinir).
  static Future<Directory> freshOutputDir() async {
    final dir = Directory(
      p.join((await getTemporaryDirectory()).path, outputDirName),
    );
    await deleteOutputDir();
    await dir.create(recursive: true);
    return dir;
  }

  static Future<void> deleteOutputDir() async {
    final dir = Directory(
      p.join((await getTemporaryDirectory()).path, outputDirName),
    );
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {
      // Geçici dizin; bir sonraki dışa aktarmada yeniden denenir.
    }
  }
}
