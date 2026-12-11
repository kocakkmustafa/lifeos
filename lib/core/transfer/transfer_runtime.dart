import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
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
  AppTransferLiveData({this.afterReopen});

  /// Kaynaklar yeniden açılıp önbellekler geçersiz kılındıktan SONRA çağrılır
  /// (örn. dil/görünüm tercihlerini depodan yeniden yüklemek için). Hata
  /// asıl sonucu etkilemez.
  final void Function()? afterReopen;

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
      await _reopenWithRetry();
    } catch (error) {
      if (_hiveWasOpen) rethrow;
      debugPrint('[Transfer] reopen skipped (storage was not open): $error');
    } finally {
      PrivateDataResources.invalidateAll();
      try {
        afterReopen?.call();
      } catch (_) {
        // Tercihler bir sonraki açılışta (BootScreen) yeniden yüklenir.
      }
    }
  }

  /// Geçici bir G/Ç hatası çalışan uygulamayı kapalı bırakmasın: bir kez daha
  /// denenir (kaynaklar ve Hive idempotent açılır).
  Future<void> _reopenWithRetry() async {
    try {
      await PrivateDataResources.reopenAll();
      await HiveService.init();
    } catch (_) {
      if (!_hiveWasOpen) rethrow;
      await Future<void>.delayed(const Duration(milliseconds: 300));
      await PrivateDataResources.reopenAll();
      await HiveService.init();
    }
  }
}

/// Taşıma servislerini gerçek dizinlerle kurar. Yeni dosya ya da dizin
/// düzeni icat etmez: belgeler/destek dizini uygulamanın kendi yerleridir.
abstract final class TransferRuntime {
  /// Sürüm okunamazsa başlığa yazılan değer. Başlıktaki sürüm bilgi amaçlıdır
  /// (zorlanan alan veri tabanı şemasıdır); okuyucu herhangi bir metni kabul
  /// eder, bu yüzden bu değer paketi bozmaz ve geri yüklemeyi engellemez.
  static const String unknownAppVersion = 'unknown';

  /// Başlıkta yer alan bilgi amaçlı sürüm: çalışan derlemenin gerçek sürümü
  /// (`pubspec` `version:` → `1.7.0+34`), `package_info_plus` ile çalışma
  /// anında okunur. Okunamaz ya da boş gelirse [unknownAppVersion] döner;
  /// sabit bir sürüm metnine ASLA geri dönülmez.
  static Future<String> resolveAppVersion({
    Future<PackageInfo> Function() loader = PackageInfo.fromPlatform,
  }) async {
    try {
      final info = await loader();
      final version = info.version.trim();
      if (version.isEmpty) return unknownAppVersion;
      final build = info.buildNumber.trim();
      return build.isEmpty ? version : '$version+$build';
    } catch (_) {
      return unknownAppVersion;
    }
  }

  /// Paketin paylaşım için yazıldığı GEÇİCİ dizin (cihaz yedeğine girmeyen
  /// önbellek). Uygulama klasörüne düz dosya yazılmaz.
  static const String outputDirName = 'lifeos_tasima_cikti';

  static Future<TransferExportService> exportService({
    void Function()? afterReopen,
    Future<PackageInfo> Function() packageInfoLoader = PackageInfo.fromPlatform,
  }) async {
    return TransferExportService(
      documentsDir: await getApplicationDocumentsDirectory(),
      supportDir: await getApplicationSupportDirectory(),
      keyStore: const SecureTransferKeyStore(),
      live: AppTransferLiveData(afterReopen: afterReopen),
      appVersion: await resolveAppVersion(loader: packageInfoLoader),
      workDir: await getTemporaryDirectory(),
    );
  }

  static Future<TransferRestoreService> restoreService({
    void Function()? afterReopen,
  }) async {
    return TransferRestoreService(
      documentsDir: await getApplicationDocumentsDirectory(),
      supportDir: await getApplicationSupportDirectory(),
      keyStore: const SecureTransferKeyStore(),
      live: AppTransferLiveData(afterReopen: afterReopen),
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
