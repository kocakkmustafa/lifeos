import 'dart:async';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/domain/consent/consent.dart';

typedef _Pair = (ConsentPurpose, String?);

/// Açılışta bayrak yüzünden izinler kapatıldıysa kullanıcıya tek seferlik bilgi
/// (YENİ-55). Arayüz bunu `pendingWithdrawalNoticeProvider`dan okur.
enum PendingWithdrawalNotice {
  none,

  /// "İzinler kapatıldı; istersen yeniden açabilirsin."
  permissionsClosed,

  /// Bayrak silinemediği için yinelenen sessiz kapatma durduruldu; izinleri
  /// kontrol etmesi söylenir.
  loopStopped,
}

/// Whose withdrawals wait to be stored: the guest's, those of accounts. Names
/// no account; so the mark for the next start stays without content.
extension type const WithdrawalOwners._(int _bits) {
  static const none = WithdrawalOwners._(0);
  static const guest = WithdrawalOwners._(1);
  static const accounts = WithdrawalOwners._(2);
  static const all = WithdrawalOwners._(3);

  WithdrawalOwners operator |(WithdrawalOwners other) =>
      WithdrawalOwners._(_bits | other._bits);

  bool covers(WithdrawalOwners other) => _bits & other._bits == other._bits;
}

/// Henüz diske YAZILMAMIŞ (ya da yazılamayan) geri çekmelerin süreç içi örtüsü
/// (LIFE-225).
///
/// Geri çekme kaydı saklanamasa da kapı kapanmak zorundadır; bunun tek
/// kaynağı depo katmanıdır (`ConsentStore.read()` örtüyü birleştirir). Böylece
/// servis, arayüz ve eşzamanlı kapılar (Sentry, sahip değişimi) aynı kapalı
/// kararı görür; hiçbiri diskteki eski "verildi" kaydını görmez. Örtü, yazım
/// başlamadan ÖNCE kurulur: kapı yazım bitmeden kapanır.
///
/// Örtü YALNIZ geri çekme olayı taşır: verme saklanamazsa zaten reddedilir ve
/// hiçbir yerde "verildi" diye tutulmaz. Başarılı her yazım örtüyü temizler;
/// bu yüzden diske yazan herkes `read()` çıktısından türetmelidir (örtü
/// yazılan kaydın içindedir). Örtüyü yazımda yeniden uygulamak çözüm değildir:
/// sonradan verilen izni bayat bir geri çekmeyle yeniden kapatırdı.
class PendingWithdrawals {
  final _events = <_Pair, ConsentEntry>{};

  bool get isEmpty => _events.isEmpty;

  /// [next] (geri çekmeyi içeren, yazılamayan kayıt görüntüsü) içindeki
  /// geri çekme olaylarını örtüye alır (çift başına en yenisi). [before]da
  /// zaten duran HESAPSIZ kanıt alınmaz: o eski bir karardır, bekleyen değil.
  /// Returns whose withdrawals are new in [next].
  WithdrawalOwners hold(ConsentSnapshot next, {ConsentSnapshot? before}) {
    var owners = WithdrawalOwners.none;
    for (final e in next.entries) {
      if (e.granted) continue;
      final known = before?.entry(e.purpose, accountId: e.accountId) == e;
      if (known && e.accountId == null) continue;
      if (!known) {
        owners |= switch (e.accountId) {
          null when e.purpose.accountBound => WithdrawalOwners.accounts,
          null when before?.guestDecided(e.purpose) ?? false =>
            WithdrawalOwners.guest,
          null => WithdrawalOwners.all, // whose it is can not be told
          _ => WithdrawalOwners.accounts,
        };
      }
      _events[(e.purpose, e.accountId)] = e;
    }
    return owners;
  }

  /// [disk] görüntüsüne bekleyen geri çekmeleri ekler. Diskte o çiftin son
  /// kararı zaten geri çekme ise dokunulmaz (kanıt çoğalmaz). Hesapsız bekleyen
  /// geri çekme (oturum yokken, depo kapalıyken verilmiş karar) diskte açık
  /// olan HER hesabı kapatır: o an hesaplar okunamadığı için yazılamamıştı.
  /// Not where the guest has decided for themselves: then it is the guest's
  /// own and closes nobody else, as in [ConsentSnapshot.withWithdrawal].
  ConsentSnapshot apply(ConsentSnapshot disk) {
    if (_events.isEmpty) return disk;
    final add = [
      for (final e in _events.values)
        if (disk.entry(e.purpose, accountId: e.accountId)?.granted != false) e,
      for (final open in disk.entries)
        if (open.granted &&
            open.accountId != null &&
            !disk.guestDecided(open.purpose))
          if (_events[(open.purpose, null)] case final e?
              when !_events.containsKey((open.purpose, open.accountId)))
            ConsentEntry(
              purpose: e.purpose,
              granted: false,
              textVersion: e.textVersion,
              scopeVersion: e.scopeVersion,
              decidedAt: e.decidedAt,
              source: e.source,
              accountId: open.accountId,
            ),
    ];
    if (add.isEmpty) return disk;
    return ConsentSnapshot([...disk.log, ...add]);
  }

  void clear() => _events.clear();
}

/// Yeniden açılış için İÇERİKSİZ bayrak (Q2).
///
/// Her geri çekmede, ana kayıt (`secure_settings`) yazılmadan ÖNCE (niyet
/// önce) ikinci, BAĞIMSIZ depoya (SharedPreferences) tek bir bayrak yazılır;
/// yazım başarılı olursa bayrak silinir. Böylece yazım hata verse, asılsa ya
/// da süreç yazımın ortasında ölse bile bayrak kalır. Bayrak hesap, izin türü
/// TAŞIMAZ; yalnız yükseltme zamanı ve uygulanma sayacı vardır (YENİ-55,
/// döngü sınırı): "bitmemiş bir geri çekme olabilir" der. Besides that only
/// whether it was the guest's (`:guest`), an account's (no mark) or both
/// (`:all`): the guest's closes only the guest's consents at the next start, an
/// account's only those of accounts (which one is not known). A value that can
/// not be read stands for both (L2-173). Bayrak
/// varken uygulama açılırsa bu kapsamdaki HER verili izin kapalı sayılır
/// (güvenli yön: hangi iznin geri çekildiği bilinmez) ve kullanıcı yeniden
/// karar verene dek açılmaz. Sonraki başarılı kayıt yazımı bayrağı siler;
/// kapatma kararı o yazımla diske işlenmiş olur.
///
/// Kalan sınır (belgeli, testle sabit): bayrak yazımı da başarısızsa (ör.
/// disk dolu) ve ana kayıt da yazılamazsa kapanma yalnız o süreç boyunca
/// sürer; yeniden açılışta disk eski haliyle görünebilir (sunucu eşitlemesi
/// de eski kayıtla yeniden denenebilir).
abstract final class PendingWithdrawalFlag {
  static const key = 'consent.pending_withdrawal.v1';

  /// Aynı bayrak için açılışta uygulanabilecek en çok geri çekme (YENİ-55).
  /// Bayrak silinemiyorsa her açılış izinleri sessizce yeniden kapatırdı;
  /// bu sayıdan sonra bayrak "uygulandı" sayılır ve döngü biter.
  static const maxApplications = 3;

  /// Sayaç kalıcı yazılamıyorsa (prefs bozuk) açılış kapatmalarının izi,
  /// izin kaydındaki [recoverySource] olaylarından sayılır; bu pencere içinde.
  static const _logWindow = Duration(days: 30);

  /// Kullanıcıya gösterilecek bilgi durumu (yeni ekran yok; sağlayıcı okur).
  static PendingWithdrawalNotice _notice = PendingWithdrawalNotice.none;
  static PendingWithdrawalNotice get notice => _notice;
  static void acknowledgeNotice() => _notice = PendingWithdrawalNotice.none;

  /// Bayrak değeri: `v2:<yükseltme ms>:<uygulanan>[:done][:guest|:all]`. Eski sürümün
  /// `true` değeri ve tanınmayan her değer sayaçsız (eski) sayılır.
  static int _raisedAtMs = 0;
  static int _applied = 0;
  static bool _done = false;
  static bool _counterKnown = false;
  static bool _decided = false;
  static WithdrawalOwners _owners = WithdrawalOwners.none;

  static String _encode() {
    final owners = switch (_owners) {
      WithdrawalOwners.guest => ':guest',
      WithdrawalOwners.accounts => '',
      _ => ':all',
    };
    return 'v2:$_raisedAtMs:$_applied${_done ? ':done' : ''}$owners';
  }

  static void _parse(Object? v) {
    _raisedAtMs = 0;
    _applied = 0;
    _done = false;
    _counterKnown = false;
    _owners = WithdrawalOwners.all;
    if (v is! String) return;
    final parts = v.split(':');
    if (parts.length < 3 || parts.length > 5 || parts[0] != 'v2') return;
    final at = int.tryParse(parts[1]);
    final n = int.tryParse(parts[2]);
    if (at == null || n == null || n < 0) return;
    _raisedAtMs = at;
    _applied = n;
    final marks = parts.sublist(3);
    _done = marks.isNotEmpty && marks.first == 'done';
    if (_done) marks.removeAt(0);
    _counterKnown = true;
    _owners = switch (marks) {
      [] => WithdrawalOwners.accounts,
      ['guest'] => WithdrawalOwners.guest,
      _ => WithdrawalOwners.all,
    };
  }

  static Future<void> _persistState() async {
    try {
      final p = await prefs();
      await p.setString(key, _encode());
    } catch (_) {}
  }

  /// Açılış kapatmalarının izlerinden (ayrı zaman damgası başına bir) sayım.
  static int _loggedApplications(ConsentSnapshot disk) {
    final since = clock().toUtc().subtract(_logWindow);
    return {
      for (final e in disk.log)
        if (!e.granted &&
            e.source == recoverySource &&
            !e.decidedAt.isBefore(since))
          e.decidedAt.millisecondsSinceEpoch,
    }.length;
  }

  /// [p] için açılış kapatması (bu bayrağın döneminde) diskte kayıtlı mı?
  static bool _closurePersisted(ConsentSnapshot disk, ConsentPurpose p) {
    final window = clock().toUtc().subtract(_logWindow);
    return disk.log.any(
      (e) =>
          e.purpose == p &&
          !e.granted &&
          e.source == recoverySource &&
          !e.decidedAt.isBefore(window) &&
          e.decidedAt.millisecondsSinceEpoch >= _raisedAtMs,
    );
  }

  /// Bayrak açılışta ilk kez okunurken, sayaca göre bir kez karar verir.
  static void _decide(ConsentSnapshot disk) {
    _decided = true;
    // Önceki açılışta zaten "uygulandı" işaretlenmiş: sayaç/bildirim yok.
    if (_done) return;
    var n = _applied;
    // Sayaç güvenilmezse (bozuk/eski değer, okunamayan prefs) izden sayılır.
    if (!_counterKnown) {
      final logged = _loggedApplications(disk);
      if (logged > n) n = logged;
    }
    // `done` YALNIZ tekrarlanan sayaç yazımını, bildirimi ve diske işlenmiş
    // kapatmanın yeniden uygulanmasını durdurur; diske işlenMEMİŞ kapatma
    // her açılışta bellekte uygulanır (güvenli yön, bkz. closeCarriedOver).
    if (n >= maxApplications) {
      _applied = n;
      _done = true;
      _notice = PendingWithdrawalNotice.loopStopped;
    } else {
      _applied = n + 1;
      if (n == 0) _notice = PendingWithdrawalNotice.permissionsClosed;
    }
    _counterKnown = true;
    unawaited(_persistState());
  }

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

  /// Açılışta bir kez, izin kaydının ilk okunmasından ÖNCE: yalnız
  /// SharedPreferences'a bağlıdır, bu yüzden Hive açılmadan çağrılır (aksi
  /// halde Hive açıldıktan sonra bayrak yüklenene dek geçen aralıkta kök
  /// dinleyici kapıyı diskten okurdu). Değer `null` ya da `false` ise bayrak
  /// yok; başka her değer ve okunamama VAR sayılır (kapalı-başarısız).
  static Future<void> load() async {
    _decided = false;
    _notice = PendingWithdrawalNotice.none;
    _parse(null);
    try {
      final p = await prefs();
      final v = p.get(key);
      _persisted = v != null && v != false;
      if (_persisted) _parse(v);
    } catch (_) {
      _persisted = true;
    }
    // "uygulandı" işaretli bayrak da kapatır, yeter ki kapatma diske işlenmemiş
    // olsun (closeCarriedOver); döngüyü kesen şey budur, kapıyı açmak değil.
    _carriedOver = _persisted;
    if (_carriedOver) _recoveryAt = clock().toUtc();
  }

  /// Bayrağı kalıcı yazar. `true`: yeniden açılışta da kapalı kalır.
  /// [owners]: whose withdrawal it is; one that still waits is not forgotten.
  static Future<bool> raise([
    WithdrawalOwners owners = WithdrawalOwners.all,
  ]) async {
    _owners = _persisted ? _owners | owners : owners;
    _persisted = true;
    // Yeni gerçek geri çekme: sayaç sıfırdan başlar.
    _raisedAtMs = clock().toUtc().millisecondsSinceEpoch;
    _applied = 0;
    _done = false;
    _counterKnown = true;
    SharedPreferences? p;
    try {
      p = await prefs();
      if (await p.setString(key, _encode())) return true;
    } catch (_) {}
    // Yazılamadı: eski (ör. "uygulandı") bayrak bu yeni geri çekmeyi
    // örtmesin diye geçersiz kılınmaya çalışılır; olmazsa bellekte `_done`
    // false kalır (bu süreçte yeni geri çekme kapatır, done'a takılmaz).
    try {
      await p?.remove(key);
    } catch (_) {}
    return false;
  }

  /// Açılışta bayrak kapatma uyguluyorsa (bellekte), kapatma görüntüsünü
  /// bir kez diske yazmak için çağıran bunu sorar.
  static bool get carriedOver => _carriedOver;

  /// Başarılı kayıt yazımından sonra: kapatma artık diskte. Bellekte hemen
  /// bırakılır. Kalıcı silme başarısızsa değer `false` yazılmaya çalışılır
  /// (açılışta "yok" sayılır); o da olmazsa sonraki başarılı yazım yeniden dener.
  static Future<void> clear() async {
    _carriedOver = false;
    _owners = WithdrawalOwners.none;
    if (!_persisted) return;
    final SharedPreferences p;
    try {
      p = await prefs();
    } catch (_) {
      return;
    }
    // Silme atarsa ya da false dönerse yedek (`false` yaz) AYRI denenir.
    try {
      if (await p.remove(key)) {
        _persisted = false;
        return;
      }
    } catch (_) {}
    try {
      if (await p.setBool(key, false)) _persisted = false;
    } catch (_) {}
  }

  /// Tam cihaz silmesinden sonra (`SecureWipeService.wipeAllData`): kalıcı
  /// bayrak tercih silmesiyle gitti; bellekteki önbellek de bırakılır.
  static void forgetAfterErasure() {
    _carriedOver = false;
    _owners = WithdrawalOwners.none;
    _persisted = false;
  }

  /// Önceki süreçten bayrak kaldıysa [disk]teki hesaba bağlı verili her izin
  /// için geri çekme olayı ekler (bellekte; sonraki başarılı yazımla işlenir).
  static ConsentSnapshot closeCarriedOver(ConsentSnapshot disk) {
    if (!_carriedOver) return disk;
    // Hive açılmadan önceki boş okuma karar vermez (sayılacak iz de yok).
    if (!_decided && disk.log.isEmpty) return disk;
    if (!_decided) _decide(disk);
    var s = disk;
    for (final p in ConsentPurpose.values) {
      // Uygulandı + bu izin için kapatma ZATEN diskte: kullanıcının sonraki
      // verme kararı geçerlidir (döngü biter). Diskte yoksa kapatma sürer.
      if (_done && _closurePersisted(disk, p)) continue;
      for (final e in s.entries) {
        // A record without an account counts only where such a one opens
        // something (the guest's own, L2-173).
        if (e.purpose != p || !e.granted) continue;
        if (e.accountId == null && p.accountBound) continue;
        final owner = e.accountId == null
            ? WithdrawalOwners.guest
            : WithdrawalOwners.accounts;
        if (!_owners.covers(owner)) continue;
        s = s.withWithdrawal(
          p,
          at: _recoveryAt,
          source: recoverySource,
          accountId: e.accountId,
        );
      }
    }
    return s;
  }

  @visibleForTesting
  static void debugReset() {
    _carriedOver = false;
    _persisted = false;
    _notice = PendingWithdrawalNotice.none;
    _raisedAtMs = 0;
    _applied = 0;
    _done = false;
    _counterKnown = false;
    _decided = false;
    _owners = WithdrawalOwners.none;
    prefs = SharedPreferences.getInstance;
    clock = DateTime.now;
  }
}
