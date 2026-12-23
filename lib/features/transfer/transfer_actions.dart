import 'dart:io';
import 'dart:ui' show Rect;

import 'package:file_selector/file_selector.dart' as selector;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'package:lifeos/core/crypto/human_code.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';
import 'package:lifeos/core/transfer/transfer_format.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/core/transfer/transfer_runtime.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';

/// Üretilen taşıma dosyası ve kodu. Kod YALNIZ bellekte yaşar: diske, günlüğe,
/// panoya ya da kalıcı kayda yazılmaz.
final class TransferPackage {
  const TransferPackage({required this.file, required this.code});
  final File file;

  /// Görünen biçim: `TC1-XXXX-…`.
  final String code;
}

/// Ekranların kullandığı tek yüzey: testte sahteyle değiştirilir.
abstract interface class TransferActions {
  /// Kod üretir, paketi geçici dizine yazar. Hata: `TransferExportException`.
  Future<TransferPackage> createPackage();

  /// Yerel paylaşım sayfasını açar (dosya telefondan YALNIZ kullanıcı
  /// paylaşınca çıkar).
  Future<void> share(File file, {Rect? origin});

  /// Dosya seçici (yeni telefonda taşıma dosyası). İptalde `null`.
  Future<File?> pickPackageFile();

  /// Paylaşım için yazılmış geçici dosyayı siler.
  Future<void> discardOutput();

  /// [codeText]: kullanıcının yazdığı metin. Geçersizse `null` döner ve hiçbir
  /// şeye dokunulmaz.
  Future<TransferRestoreResult?> restore(File package, String codeText);

  /// Sürdürülemeyen yarım geri yüklemeyi bırakır (dosyalar silinmez).
  Future<void> abandonPending();

  /// Yarım kalmış (işaretli) bir geri yükleme var mı? Geri yükleme sırasında
  /// bilinmeyen bir hata gelirse, bağlantılar kapalı kalmış olabilir: arayüz
  /// bu soruyla kilitli "yeniden başlat" yüzeyine geçer. Okunamazsa `true`
  /// (güvenli taraf).
  Future<bool> hasPendingResume();
}

class RealTransferActions implements TransferActions {
  const RealTransferActions({this.onStorageReopened});

  /// Paketleme/geri yükleme girişimi kaynakları kapatıp yeniden açar ve
  /// önbellekleri geçersiz kılar; bu işlev sonra dil/görünüm tercihlerini
  /// yeniden yükler. Ekran kapansa bile çalışır (kapsayıcıya bağlıdır).
  final void Function()? onStorageReopened;

  @override
  Future<TransferPackage> createPackage() async {
    final service = await TransferRuntime.exportService(
      afterReopen: onStorageReopened,
    );
    final codeBytes = TransferCode.generate();
    final outputDir = await TransferRuntime.freshOutputDir();
    try {
      final file = await service.export(code: codeBytes, outputDir: outputDir);
      return TransferPackage(file: file, code: TransferCode.encode(codeBytes));
    } catch (_) {
      await TransferRuntime.deleteOutputDir();
      rethrow;
    }
  }

  @override
  Future<void> share(File file, {Rect? origin}) async {
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], sharePositionOrigin: origin),
    );
  }

  @override
  Future<File?> pickPackageFile() async {
    // Tür süzgeci yok: özel uzantı (.lxt) iOS'ta tanınmayabilir; paket
    // başlığı zaten doğrulanır.
    final picked = await selector.openFile();
    return picked == null ? null : File(picked.path);
  }

  @override
  Future<void> discardOutput() => TransferRuntime.deleteOutputDir();

  @override
  Future<TransferRestoreResult?> restore(File package, String codeText) async {
    final code = TransferCode.parse(codeText);
    if (code == null) {
      if (HumanCode.looksNewer(HumanCodeKind.transfer, codeText)) {
        throw const TransferRestoreException(
          TransferRestoreFailure.packageRejected,
          packageFailure: TransferFailure.newerFormat,
        );
      }
      return null;
    }
    final service = await TransferRuntime.restoreService(
      afterReopen: onStorageReopened,
    );
    return service.restore(package: package, code: code);
  }

  @override
  Future<void> abandonPending() async {
    final service = await TransferRuntime.restoreService();
    await service.abandonPending();
  }

  @override
  Future<bool> hasPendingResume() async {
    try {
      final service = await TransferRuntime.restoreService();
      return service.hasPendingResume;
    } catch (_) {
      return true;
    }
  }
}

final transferActionsProvider = Provider<TransferActions>((ref) {
  // Kapsayıcı: sağlayıcılar geçersiz kılınsa da yaşar.
  final container = ref.container;
  return RealTransferActions(
    onStorageReopened: () {
      container.read(localePreferencesProvider.notifier).hydrateFromStorage();
      container
          .read(appearancePreferencesProvider.notifier)
          .hydrateFromStorage();
    },
  );
});
