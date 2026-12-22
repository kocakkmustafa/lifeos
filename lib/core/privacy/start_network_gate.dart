import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;

import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// L2-024: açılışta hiçbir bağlantı, izin kayıtları ve hata günlüğü ayarı
/// OKUNMADAN kurulmaz.
///
/// Kapı kapalı başlar ve yalnız [openAfterRead] açar: iki kutu da gerçekten
/// açık ve okunabiliyorsa. Depo kilitliyse, açılamıyorsa ya da anahtarı yoksa
/// kapalı kalır; kurtarma ekranındaki «Tekrar dene» başarılı olunca açılır.
/// Açıldıktan sonra süreç boyunca açıktır: bundan sonrasını her özelliğin kendi
/// izin kapısı yönetir.
///
/// Tek bir izin kaydının çözülememesi kapıyı kapatmaz: o izin zaten kapalı
/// sayılır (`ConsentCodec`), oturum yenileme gibi izne bağlı olmayan işler sürer.
abstract final class StartNetworkGate {
  static Completer<void> _opened = Completer<void>();

  static bool get isOpen => _opened.isCompleted;

  /// Kapı açılınca tamamlanır; okuma hiç başarılı olmazsa tamamlanmaz.
  static Future<void> get opened => _opened.future;

  /// İki kaydı okur; ikisi de okunabildiyse kapıyı açar.
  static bool openAfterRead() {
    if (isOpen) return true;
    // `ConsentStore.isReadable` yetmez: kutu dosyası henüz yokken de "okunabilir"
    // der. Burada kutunun AÇIK olması gerekir.
    if (!HiveService.isSecureSettingsOpen || !Hive.isBoxOpen('app_meta')) {
      return false;
    }
    try {
      const SecureSettingsConsentStore().read();
      HiveService.readAppMeta(orThrow: true);
    } catch (e) {
      debugPrint('StartNetworkGate: ${e.runtimeType}');
      return false;
    }
    _opened.complete();
    return true;
  }

  @visibleForTesting
  static void debugReset() => _opened = Completer<void>();
}

/// [StartNetworkGate] kapalıyken ağa çıkmayan HTTP istemcisi.
///
/// Bekleyen istek kapı açılınca aynı sırayla gider. Beklerken cihaz verisi
/// silinirse gitmez: silmeden önceki bir giriş bağlantısı silinen cihazda
/// oturum açamaz. Silme sürerken yapılan istek de beklemez, hemen düşer.
class StartGatedHttpClient extends http.BaseClient {
  StartGatedHttpClient([http.Client? inner])
    : _inner = inner ?? http.Client(),
      _holds = true;

  /// Bekletmez, hemen hata verir. Sırası önemli olan istekler için: çağıran
  /// vazgeçtikten sonra giden eski bir istek yeni bir kararı ezerdi.
  StartGatedHttpClient.failing([http.Client? inner])
    : _inner = inner ?? http.Client(),
      _holds = false;

  final http.Client _inner;
  final bool _holds;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (!StartNetworkGate.isOpen) {
      final erasure = BackupLifecycle.erasureRevision;
      if (_holds && !BackupLifecycle.isWiping) await StartNetworkGate.opened;
      if (!StartNetworkGate.isOpen ||
          BackupLifecycle.erasureRevision != erasure) {
        throw http.ClientException('Start network gate closed', request.url);
      }
    }
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}
