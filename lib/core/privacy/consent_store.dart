import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import 'package:lifeos/core/privacy/consent_process_memory.dart';
import 'package:lifeos/core/privacy/consent_queue.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/core/privacy/start_network_gate.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/consent/consent_codec.dart';

/// İzin kayıtlarının yerel, şifreli deposu (LIFE-155).
///
/// Okuma eşzamanlıdır (Sentry kancaları ve açılış eşzamanlı okur) ve
/// kapalı-başarısızdır: okunamayan kayıt "izin yok" demektir. Okuma, diske
/// yazılamayan geri çekmeleri de (örtü, LIFE-225) görür: kapı, kayıt
/// saklanamadı diye yeniden açılmaz.
abstract interface class ConsentStore {
  ConsentSnapshot read();

  /// Depo şu an okunabiliyor mu. `false` iken [read] boş görünür ama diskte
  /// kayıt olabilir: ondan türetilen görüntü YAZILMAZ, "eşit" denmez.
  bool get isReadable;

  /// Yazar ve geri okuyarak doğrular. `false`: kayıt SAKLANAMADI (çağıran
  /// izni açık saymaz). Başarılı yazım bekleyen geri çekme örtüsünü ve
  /// bayrağı temizler; bu yüzden yazılan görüntü `read()`ten türetilmelidir.
  Future<bool> write(ConsentSnapshot snapshot);

  /// Bir GERİ ÇEKME [write] ile yazılmadan ÖNCE çağrılır (niyet önce): [next]
  /// (geri çekmeyi içeren görüntü) bellekte tutulur, `read()` onu görür (kapı
  /// yazım bitmeden kapanır) ve yeniden açılış için içeriksiz bayrak yazılır.
  /// Yazım başarılı olursa örtü ve bayrak silinir; olmazsa (hata, asılma,
  /// süreç ölümü) kalır. `true`: bayrak kalıcı yazıldı (yeniden açılışta da
  /// kapalı); `false`: yalnız bu süreç boyunca kapalı (kalan sınır,
  /// [PendingWithdrawalFlag]).
  Future<bool> holdPendingWithdrawal(ConsentSnapshot next);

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

  /// Diske yazılamayan geri çekmelerin süreç içi örtüsü (LIFE-225). Süreç
  /// geneli: `ConsentLocal` ve Riverpod'un oluşturduğu her örnek aynısını görür.
  static final _pending = PendingWithdrawals();

  /// Yalnız testler: Hive yazımını değiştirir (ör. yazımı yutan sahte).
  @visibleForTesting
  static Future<void> Function(String key, Object? value) secureWriter =
      HiveService.writeSecureSetting;

  /// Tam cihaz silmesinden sonra (`SecureWipeService.wipeAllData`): bellekteki
  /// bekleyen geri çekmeler silinen hesabın kimliğini taşıyabilir; bir sonraki
  /// yazımla temiz depoya geri yazılmasınlar. Bayrak önbelleği ve eşitleme
  /// notları da bırakılır.
  static void forgetPendingAfterErasure() {
    _pending.clear();
    ConsentProcessMemory.clear();
    PendingWithdrawalFlag.forgetAfterErasure();
  }

  /// Yalnız testler: örtüyü ve yazım dikişini sıfırlar. Bayrak önbelleği için
  /// ayrıca `PendingWithdrawalFlag.debugReset()` (kalıcı bayrak silinmez:
  /// "yeni süreç" benzetimi).
  @visibleForTesting
  static void debugReset() {
    _pending.clear();
    secureWriter = HiveService.writeSecureSetting;
  }

  /// Diskteki kayıt (örtüsüz, bayraksız).
  static ConsentSnapshot _disk() =>
      ConsentCodec.decode(HiveService.readSecureSetting(recordsKey));

  @override
  ConsentSnapshot read() =>
      _pending.apply(PendingWithdrawalFlag.closeCarriedOver(_disk()));

  @override
  bool get isReadable =>
      HiveService.isSecureSettingsOpen || !HiveService.secureSettingsOnDisk;

  /// Bu süreçte diske yazılamamış bir geri çekme var mı.
  static bool get hasUnsavedWithdrawal => !_pending.isEmpty;

  @override
  Future<bool> write(ConsentSnapshot snapshot) async {
    final json = ConsentCodec.encode(snapshot);
    final current = HiveService.readSecureSetting(recordsKey);
    if (current is String &&
        current.isNotEmpty &&
        current != json &&
        current != ConsentCodec.encode(ConsentSnapshot.empty) &&
        ConsentCodec.decode(current) == ConsentSnapshot.empty) {
      await secureWriter(unreadableKey, current);
    }
    await secureWriter(recordsKey, json);
    final saved = HiveService.readSecureSetting(recordsKey) == json;
    if (saved) {
      // Kapatma artık diskte (yazılan görüntü örtüyü içerir): örtü ve bayrak
      // gider; bundan sonraki kararlar normal yoldan.
      _pending.clear();
      await PendingWithdrawalFlag.clear();
    }
    return saved;
  }

  /// Açılışta bayrak kapatma uyguluyorsa kapatma görüntüsünü bir kez diske
  /// yazar (YENİ-55); başarılı yazım bayrağı da temizler. Yazılamazsa kapatma
  /// bellekte her açılışta sürer (güvenli yön). `true`: yazıldı ya da gerek yok.
  /// Depo kapalıyken bellekte kalmış geri çekme de burada diske işlenir.
  /// Kararlarla aynı sırada koşar: eski görüntüyle yeni bir izni ezmez.
  ///
  /// Açılışın izin kayıtlarını okuduğu yer burasıdır (`onConsentReadable`):
  /// ikisi de okunabildiyse ağ kapısı açılır (L2-024).
  static Future<bool> persistBootClosure() async {
    StartNetworkGate.openAfterRead();
    if (!PendingWithdrawalFlag.carriedOver && !hasUnsavedWithdrawal) {
      return true;
    }
    return ConsentQueue.records.run(_persistClosure);
  }

  static Future<bool> _persistClosure() async {
    try {
      if (!PendingWithdrawalFlag.carriedOver && !hasUnsavedWithdrawal) {
        return true;
      }
      if (!const SecureSettingsConsentStore().isReadable) return false;
      const store = SecureSettingsConsentStore();
      final closed = store.read();
      if (closed == _disk()) {
        // Kapatma zaten diskte (ya da açık izin yok): bayrak gereksiz kalmış.
        // Temizlenir; gereksiz "kapatıldı"/döngü bildirimi çıkmasın.
        _pending.clear();
        await PendingWithdrawalFlag.clear();
        PendingWithdrawalFlag.acknowledgeNotice();
        return true;
      }
      return await store.write(closed);
    } catch (e) {
      // Açılışı etkilemez; kapatma bellekte sürer (güvenli yön).
      debugPrint('persistBootClosure: $e');
      return false;
    }
  }

  @override
  Future<bool> holdPendingWithdrawal(ConsentSnapshot next) {
    final owners = _pending.hold(next, before: read());
    return PendingWithdrawalFlag.raise(owners);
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
  Future<bool> writeSyncedScope(String account, String scope) =>
      // Harita sırayla okunup yazılır: iç içe iki yazım birbirinin hesabını
      // ezmez, silinmiş bir hesabı da geri getirmez.
      ConsentQueue.synced.run(() async {
        final json = jsonEncode({..._synced(), account: scope});
        await secureWriter(syncedKey, json);
        return _synced()[account] == scope;
      });

  @override
  Future<bool> purgeAccount(String account) async {
    // LIFE-232: kutu kapalıyken `readSecureSetting` null döner; "silinecek bir
    // şey yok" gibi görünüp `true` dönmek hesabın kayıtlarını diskte bırakırdı.
    // Diskte kutu dosyası varsa silme doğrulanamaz: `false`.
    if (!HiveService.isSecureSettingsOpen) {
      return !HiveService.secureSettingsOnDisk;
    }
    final unreadableOk = await _purgeUnreadable(account);
    // `read()` örtüyü içerir: yazılan görüntü bekleyen geri çekmeleri de
    // taşır (başarılı yazım onları diske işler, kapı yeniden açılmaz).
    final current = read();
    final next = current.purgeAccount(account);
    // Kutu silme sürerken kapanabilir: kapalı kutuda her okuma boştur, bu
    // yüzden "silindi" ancak kutu hâlâ açıksa söylenir.
    if (next == current && !_synced().containsKey(account)) {
      return unreadableOk && HiveService.isSecureSettingsOpen;
    }
    final recordsOk = next == current || await write(next);
    final syncedOk = await ConsentQueue.synced.run(() async {
      final json = jsonEncode(_synced()..remove(account));
      await secureWriter(syncedKey, json);
      return HiveService.readSecureSetting(syncedKey) == json;
    });
    return unreadableOk &&
        recordsOk &&
        syncedOk &&
        HiveService.isSecureSettingsOpen;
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
    if (!isReadable) return true;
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
      // Örtüsüz disk görüntüsü: bekleyen geri çekme, kayıt okunabilir demek değil.
      if (key == recordsKey && _disk() != ConsentSnapshot.empty) continue;
      // Geçerli JSON ama bilinmeyen (yeni) şema: okunamaz değil, yalnız bu
      // sürümün tanımadığı kanıt; silinmez.
      if (_isUnknownSchema(raw)) continue;
      await secureWriter(key, null);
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

  /// Bekleyen geri çekme örtüsü (gerçek depodaki gibi; örnek başına).
  final _pending = PendingWithdrawals();

  /// Yeniden açılış bayrağı kalıcı yazıldı mı (gerçek depoda SharedPreferences).
  bool pendingFlagRaised = false;

  /// Bayrak yazımının da başarısız olduğu GERÇEK çift hatayı denemek için.
  bool failFlag = false;

  @override
  ConsentSnapshot read() => _pending.apply(_snapshot);

  @override
  bool get isReadable => true;

  @override
  Future<bool> write(ConsentSnapshot snapshot) async {
    if (failWrites) return false;
    _snapshot = snapshot;
    _pending.clear();
    pendingFlagRaised = false;
    return true;
  }

  @override
  Future<bool> holdPendingWithdrawal(ConsentSnapshot next) async {
    _pending.hold(next, before: read());
    if (failFlag) return false;
    pendingFlagRaised = true;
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
    // Gerçek depodaki gibi: görüntü örtüyü içerir, başarılı yazım örtüyü siler.
    _snapshot = read().purgeAccount(account);
    _pending.clear();
    pendingFlagRaised = false;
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
/// Her çağrıda depodan okur (bekleyen geri çekme örtüsü dahil: yazılamayan
/// geri çekme sonrası sahip değişimi kapıyı yeniden açmaz, LIFE-225);
/// saklanan değer yoksa KAPALI.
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

  /// Oturumdaki hesap DIŞINDA bir hesabın kayıtlı, geçerli R3 izni var mı.
  /// Yazılamamış bir geri çekme varken `false`: diskteki eski kayda
  /// güvenilmez, yerel bayrak ikinci güvence olarak kapanır.
  static bool crashConsentedElsewhere() {
    if (SecureSettingsConsentStore.hasUnsavedWithdrawal) return false;
    final s = _store.read();
    final owner = ownerId();
    return s
        .accountIds({ConsentPurpose.crashReport})
        .any(
          (id) =>
              id != owner &&
              s.isGranted(ConsentPurpose.crashReport, accountId: id),
        );
  }
}
