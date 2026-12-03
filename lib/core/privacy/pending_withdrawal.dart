import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/domain/consent/consent.dart';

typedef _Pair = (ConsentPurpose, String?);

/// Diske YAZILAMAYAN geri çekmelerin süreç içi örtüsü (LIFE-225).
///
/// Geri çekme kaydı saklanamasa da kapı kapanmak zorundadır; bunun tek
/// kaynağı depo katmanıdır (`ConsentStore.read()` örtüyü birleştirir). Böylece
/// servis, arayüz ve eşzamanlı kapılar (Sentry, sahip değişimi) aynı kapalı
/// kararı görür; hiçbiri diskteki eski "verildi" kaydını görmez.
///
/// Örtü YALNIZ geri çekme olayı taşır: verme saklanamazsa zaten reddedilir ve
/// hiçbir yerde "verildi" diye tutulmaz. Başarılı her yazım örtüyü temizler;
/// bu yüzden diske yazan herkes `read()` çıktısından türetmelidir (örtü
/// yazılan kaydın içindedir).
class PendingWithdrawals {
  final _events = <_Pair, ConsentEntry>{};

  bool get isEmpty => _events.isEmpty;

  /// [next] (geri çekmeyi içeren, yazılamayan kayıt görüntüsü) içindeki
  /// geri çekme olaylarını örtüye alır (çift başına en yenisi).
  void hold(ConsentSnapshot next) {
    for (final e in next.entries) {
      if (!e.granted) _events[(e.purpose, e.accountId)] = e;
    }
  }

  /// [disk] görüntüsüne bekleyen geri çekmeleri ekler. Diskte o çiftin son
  /// kararı zaten geri çekme ise dokunulmaz (kanıt çoğalmaz).
  ConsentSnapshot apply(ConsentSnapshot disk) {
    if (_events.isEmpty) return disk;
    final add = [
      for (final e in _events.values)
        if (disk.entry(e.purpose, accountId: e.accountId)?.granted != false) e,
    ];
    if (add.isEmpty) return disk;
    return ConsentSnapshot([...disk.log, ...add]);
  }

  void clear() => _events.clear();
}

/// Yeniden açılış için İÇERİKSİZ bayrak (Q2, Orchestration 22:16).
///
/// Ana kayıt (`secure_settings`) bir geri çekmeyi saklayamadığında ikinci,
/// BAĞIMSIZ depoya (SharedPreferences) tek bir bayrak yazılır. Bayrak hesap,
/// izin türü ya da zaman TAŞIMAZ: yalnız "yazılamayan bir geri çekme var"
/// der. Bayrak varken uygulama açılırsa hesaba bağlı HER verili izin kapalı
/// sayılır (güvenli yön: hangi iznin geri çekildiği bilinmez) ve kullanıcı
/// yeniden karar verene dek açılmaz. Sonraki başarılı kayıt yazımı bayrağı
/// siler; kapatma kararı o yazımla diske işlenmiş olur.
///
/// Kalan sınır (belgeli, testle sabit): ana kayıt VE bayrak birlikte
/// yazılamazsa (ör. disk dolu) kapanma yalnız o süreç boyunca sürer; yeniden
/// açılışta disk eski haliyle görünebilir.
abstract final class PendingWithdrawalFlag {
  static const key = 'consent.pending_withdrawal.v1';

  /// Açılışta kapatma için üretilen olayların ekran adı (kullanıcı kararı değil).
  static const recoverySource = 'system.pending_withdrawal';

  /// Testler değiştirir.
  @visibleForTesting
  static Future<SharedPreferences> Function() prefs =
      SharedPreferences.getInstance;
  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  /// Bayrak ÖNCEKİ süreçten kalmış: `read()` verili izinleri kapalı sayar.
  static bool _carriedOver = false;

  /// Bayrak kalıcı depoda var olabilir (silme denenir).
  static bool _persisted = false;
  static DateTime _recoveryAt = DateTime.fromMillisecondsSinceEpoch(
    0,
    isUtc: true,
  );

  /// Açılışta bir kez, ilk izin okumasından ÖNCE (Hive açıldıktan sonra,
  /// Sentry kapısından önce). Okunamazsa bayrak VAR sayılır (kapalı-başarısız).
  static Future<void> load() async {
    try {
      final p = await prefs();
      _persisted = p.containsKey(key);
    } catch (_) {
      _persisted = true;
    }
    _carriedOver = _persisted;
    if (_carriedOver) _recoveryAt = clock().toUtc();
  }

  /// Bayrağı kalıcı yazar. `true`: yeniden açılışta da kapalı kalır.
  static Future<bool> raise() async {
    _persisted = true;
    try {
      final p = await prefs();
      return await p.setBool(key, true);
    } catch (_) {
      return false;
    }
  }

  /// Başarılı kayıt yazımından sonra: kapatma artık diskte. Bellekte hemen
  /// bırakılır; kalıcı silme başarısızsa sonraki başarılı yazım yeniden dener.
  static Future<void> clear() async {
    _carriedOver = false;
    if (!_persisted) return;
    try {
      final p = await prefs();
      if (await p.remove(key)) _persisted = false;
    } catch (_) {}
  }

  /// Önceki süreçten bayrak kaldıysa [disk]teki hesaba bağlı verili her izin
  /// için geri çekme olayı ekler (bellekte; sonraki başarılı yazımla işlenir).
  static ConsentSnapshot closeCarriedOver(ConsentSnapshot disk) {
    if (!_carriedOver) return disk;
    var s = disk;
    for (final p in ConsentPurpose.values) {
      final open = s.entries.any(
        (e) => e.purpose == p && e.granted && e.accountId != null,
      );
      if (open) {
        s = s.withWithdrawal(p, at: _recoveryAt, source: recoverySource);
      }
    }
    return s;
  }

  @visibleForTesting
  static void debugReset() {
    _carriedOver = false;
    _persisted = false;
    prefs = SharedPreferences.getInstance;
    clock = DateTime.now;
  }
}
