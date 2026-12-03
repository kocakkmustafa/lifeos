import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/consent/consent_codec.dart';

/// İzin kayıtlarının yerel, şifreli deposu (LIFE-155).
///
/// Okuma eşzamanlıdır (Sentry kancaları ve açılış eşzamanlı okur) ve
/// kapalı-başarısızdır: okunamayan kayıt "izin yok" demektir.
abstract interface class ConsentStore {
  ConsentSnapshot read();

  /// Yazar ve geri okuyarak doğrular. `false`: kayıt SAKLANAMADI (çağıran
  /// izni açık saymaz).
  Future<bool> write(ConsentSnapshot snapshot);

  /// Sunucudaki rıza kaydı yerel kararla henüz eşleşmeyen hesabın kimliği
  /// (geri çekme gidemediyse ya da kapsam güncellenemediyse). Yoksa null.
  String? readPendingSync();
  Future<bool> writePendingSync(String? accountId);
}

/// `secure_settings` (AES şifreli Hive kutusu). Kayıt TEK JSON metni olarak
/// durur: izin kaydı + geri çekme kanıtı; içerik yoktur.
class SecureSettingsConsentStore implements ConsentStore {
  const SecureSettingsConsentStore();

  static const recordsKey = 'consent.records.v1';
  static const pendingKey = 'consent.server_pending.v1';

  @override
  ConsentSnapshot read() =>
      ConsentCodec.decode(HiveService.readSecureSetting(recordsKey));

  @override
  Future<bool> write(ConsentSnapshot snapshot) async {
    final json = ConsentCodec.encode(snapshot);
    await HiveService.writeSecureSetting(recordsKey, json);
    return HiveService.readSecureSetting(recordsKey) == json;
  }

  @override
  String? readPendingSync() {
    final v = HiveService.readSecureSetting(pendingKey);
    return v is String && v.isNotEmpty ? v : null;
  }

  @override
  Future<bool> writePendingSync(String? accountId) async {
    await HiveService.writeSecureSetting(pendingKey, accountId);
    return HiveService.readSecureSetting(pendingKey) == accountId;
  }
}

/// Testler ve arayüz örnekleri için bellekte depo.
class InMemoryConsentStore implements ConsentStore {
  InMemoryConsentStore({
    ConsentSnapshot initial = ConsentSnapshot.empty,
    this.pending,
  }) : _snapshot = initial;

  ConsentSnapshot _snapshot;

  /// Bekleyen sunucu eşlemesi işareti (testlerin okuması için açık).
  String? pending;

  /// Yazma başarısızlığını denemek için.
  bool failWrites = false;

  @override
  ConsentSnapshot read() => _snapshot;

  @override
  Future<bool> write(ConsentSnapshot snapshot) async {
    if (failWrites) return false;
    _snapshot = snapshot;
    return true;
  }

  @override
  String? readPendingSync() => pending;

  @override
  Future<bool> writePendingSync(String? accountId) async {
    if (failWrites) return false;
    pending = accountId;
    return true;
  }
}

/// Sensörsüz, eşzamanlı sorgular için: Sentry kancaları, açılış.
/// Her çağrıda depodan okur; saklanan değer yoksa KAPALI.
abstract final class ConsentLocal {
  static const ConsentStore _store = SecureSettingsConsentStore();

  /// Çökme raporu (R3) için güncel rıza var mı. Hesap gerekmez.
  static bool crashReportingConsented() =>
      _store.read().isGranted(ConsentPurpose.crashReport);
}
