import 'dart:convert';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:lifeos/core/services/supabase_service.dart';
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

  /// Sunucudaki yapay zekâ rıza kaydının bu HESAP için en son neye eşitlendiği:
  /// `normal,health` gibi kapsam listesi, `''` = sunucuda kayıt yok, `'?'` =
  /// istek gitmiş olabilir ama sonucu bilinmiyor (her zaman yeniden eşitlenir).
  /// Hiç eşitlenmediyse null (`''` ile aynı sayılır: yapacak şey yok).
  String? readSyncedScope(String account);
  Future<bool> writeSyncedScope(String account, String scope);

  /// Hesap silinince o hesabın TÜM rıza olaylarını ve eşitleme kaydını siler
  /// (başka hesapların ve hesapsız kanıtların olayları kalır). `false`: silme
  /// doğrulanamadı (kayıt tutarlı kalır, çağıran yeniden dener). Depo kapalı ve
  /// diskte veri varsa silme YAPILAMAZ: `false` (LIFE-232; "silindi" denmez).
  Future<bool> purgeAccount(String account);

  /// Kayıtta (olaylar + eşitleme) izi olan hesaplar. `null`: depo şu an
  /// okunamıyor ama diskte veri olabilir; hesaplar BİLİNMİYOR (yeniden deneme
  /// kuyruğu bekler, kuyruktan hiçbir şey düşmez).
  Set<String>? knownAccounts();

  /// Okunamayan (bozuk) ham kayıt ya da yedeği var mı: hesap kimliği taşıyor
  /// olabilir, bu yüzden eşleşmeyen bekleyen silme kuyruktan düşürülmez.
  bool get hasUnreadableRecords;
}

/// `secure_settings` (AES şifreli Hive kutusu). Kayıt TEK JSON metni olarak
/// durur: izin kaydı + geri çekme kanıtı; içerik yoktur.
class SecureSettingsConsentStore implements ConsentStore {
  const SecureSettingsConsentStore();

  static const recordsKey = 'consent.records.v1';

  /// Okunamayan (bozuk ya da bilinmeyen şemalı) ham kayıt, üstüne yazılmadan
  /// önce buraya yedeklenir; diğer izinlerin geri çekme kanıtı kaybolmasın.
  static const unreadableKey = 'consent.records.v1.unreadable';
  static const syncedKey = 'consent.server_synced.v1';

  @override
  ConsentSnapshot read() =>
      ConsentCodec.decode(HiveService.readSecureSetting(recordsKey));

  @override
  Future<bool> write(ConsentSnapshot snapshot) async {
    final json = ConsentCodec.encode(snapshot);
    final current = HiveService.readSecureSetting(recordsKey);
    if (current is String &&
        current.isNotEmpty &&
        current != json &&
        current != ConsentCodec.encode(ConsentSnapshot.empty) &&
        ConsentCodec.decode(current) == ConsentSnapshot.empty) {
      await HiveService.writeSecureSetting(unreadableKey, current);
    }
    await HiveService.writeSecureSetting(recordsKey, json);
    return HiveService.readSecureSetting(recordsKey) == json;
  }

  Map<String, String> _synced() {
    final raw = HiveService.readSecureSetting(syncedKey);
    if (raw is! String || raw.isEmpty) return {};
    try {
      final j = jsonDecode(raw);
      if (j is! Map) return {};
      return {
        for (final e in j.entries)
          if (e.key is String && e.value is String)
            e.key as String: e.value as String,
      };
    } catch (_) {
      return {};
    }
  }

  @override
  String? readSyncedScope(String account) => _synced()[account];

  @override
  Future<bool> writeSyncedScope(String account, String scope) async {
    final json = jsonEncode({..._synced(), account: scope});
    await HiveService.writeSecureSetting(syncedKey, json);
    return HiveService.readSecureSetting(syncedKey) == json;
  }

  @override
  Future<bool> purgeAccount(String account) async {
    // LIFE-232: kutu kapalıyken `readSecureSetting` null döner; "silinecek bir
    // şey yok" gibi görünüp `true` dönmek hesabın kayıtlarını diskte bırakırdı.
    // Diskte kutu dosyası varsa silme doğrulanamaz: `false`.
    if (!HiveService.isSecureSettingsOpen) {
      return !HiveService.secureSettingsOnDisk;
    }
    final unreadableOk = await _purgeUnreadable(account);
    final current = read();
    final next = current.purgeAccount(account);
    final map = _synced();
    // Silinecek bir şey yoksa depoya dokunulmaz (kutu açık olmayabilir).
    if (next == current && !map.containsKey(account)) return unreadableOk;
    final recordsOk = next == current || await write(next);
    map.remove(account);
    final json = jsonEncode(map);
    await HiveService.writeSecureSetting(syncedKey, json);
    return unreadableOk &&
        recordsOk &&
        HiveService.readSecureSetting(syncedKey) == json;
  }

  @override
  Set<String>? knownAccounts() {
    if (!HiveService.isSecureSettingsOpen) {
      return HiveService.secureSettingsOnDisk ? null : <String>{};
    }
    return {
      ...read().accountIds(ConsentPurpose.values.toSet()),
      ..._synced().keys,
    };
  }

  @override
  bool get hasUnreadableRecords {
    // Bilinmeyen (yeni) şemalı geçerli kayıt okunamaz sayılmaz: `_purgeUnreadable`
    // onu da silmez (LIFE-224 kararı), kuyrukta sonsuza dek bekletilmez.
    final backup = HiveService.readSecureSetting(unreadableKey);
    if (backup is String && backup.isNotEmpty && !_isUnknownSchema(backup)) {
      return true;
    }
    final raw = HiveService.readSecureSetting(recordsKey);
    return raw is String &&
        raw.isNotEmpty &&
        raw != ConsentCodec.encode(ConsentSnapshot.empty) &&
        !_isUnknownSchema(raw) &&
        ConsentCodec.decode(raw) == ConsentSnapshot.empty;
  }

  /// Okunamayan (bozuk) ham kayıt ve yedeği, hesabın olaylarını taşıyor
  /// olabilir; seçici temizlenemez. Hesap kimliğini içeriyorlarsa hesapla
  /// birlikte silinir (okunamayan kayıt zaten kapalı-başarısız: izin vermez,
  /// yalnız kanıt yedeğiydi). Okunabilir kayıt normal yoldan temizlenir.
  Future<bool> _purgeUnreadable(String account) async {
    if (account.isEmpty) return false;
    // Alt dizgi değil, tam `"acct":"<kimlik>"` alanı aranır (u1 ≠ u10).
    final needle = '"acct":${jsonEncode(account)}';
    var ok = true;
    for (final key in [recordsKey, unreadableKey]) {
      final raw = HiveService.readSecureSetting(key);
      if (raw is! String || !raw.contains(needle)) continue;
      if (key == recordsKey && read() != ConsentSnapshot.empty) continue;
      // Geçerli JSON ama bilinmeyen (yeni) şema: okunamaz değil, yalnız bu
      // sürümün tanımadığı kanıt; silinmez.
      if (_isUnknownSchema(raw)) continue;
      await HiveService.deleteSecureSetting(key);
      ok = ok && HiveService.readSecureSetting(key) == null;
    }
    return ok;
  }

  static bool _isUnknownSchema(String raw) {
    try {
      final j = jsonDecode(raw);
      return j is Map &&
          j['v'] != ConsentCodec.schema &&
          j['v'] != ConsentCodec.legacySchema;
    } catch (_) {
      return false;
    }
  }
}

/// Testler ve arayüz örnekleri için bellekte depo.
class InMemoryConsentStore implements ConsentStore {
  InMemoryConsentStore({ConsentSnapshot initial = ConsentSnapshot.empty})
    : _snapshot = initial;

  ConsentSnapshot _snapshot;

  /// Hesap → son eşitlenen sunucu kapsamı (testlerin okuması için açık).
  final synced = <String, String>{};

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
  String? readSyncedScope(String account) => synced[account];

  @override
  Future<bool> writeSyncedScope(String account, String scope) async {
    if (failWrites) return false;
    synced[account] = scope;
    return true;
  }

  @override
  Future<bool> purgeAccount(String account) async {
    if (failWrites) return false;
    _snapshot = _snapshot.purgeAccount(account);
    synced.remove(account);
    return true;
  }

  @override
  Set<String>? knownAccounts() => {
    ..._snapshot.accountIds(ConsentPurpose.values.toSet()),
    ...synced.keys,
  };

  @override
  bool get hasUnreadableRecords => false;
}

/// Sensörsüz, eşzamanlı sorgular için: Sentry kancaları, açılış.
/// Her çağrıda depodan okur; saklanan değer yoksa KAPALI.
abstract final class ConsentLocal {
  static const ConsentStore _store = SecureSettingsConsentStore();

  /// Şu anki hesap (eşzamanlı). Oturum yoksa ya da okunamazsa null → hesaba
  /// bağlı izinler (R3 dahil) KAPALI. Testler değiştirir.
  @visibleForTesting
  static String? Function() ownerId = _sessionOwnerId;

  static String? _sessionOwnerId() {
    try {
      return SupabaseService.clientOrNull?.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  /// Çökme raporu (R3) için güncel rıza var mı: kayıt bu hesabın olmalı.
  static bool crashReportingConsented() =>
      _store.read().isGranted(ConsentPurpose.crashReport, accountId: ownerId());
}
