import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/age_lock.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/profile_streak_adoption.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';

/// LIFE-247: misafirken (`guest::`) oluşan kayıtlar, o cihazda İLK giriş
/// yapan hesaba bir kez taşınır.
///
/// Kurallar:
///  * Cihazın ilk hesabı [ownerOf]: kayıtlı sahip; yoksa eski (kapsamsız)
///    kayıtları sahiplenen gerçek hesap (LIFE-245/246 işaretleri). İkisi de
///    yoksa giriş yapan ilk hesap sahip olur; sahiplik taşımadan ÖNCE yazılır
///    ki yarıda kalan taşımayı başka bir hesap devralamasın.
///  * Karar HESAP düzeyinde bir kez verilir: hesabın kendi
///    profil, seri ya da sağlık kaydından HERHANGİ biri varsa hiçbir birim
///    taşınmaz (kaydı olan hesaba misafir verisi karıştırılmaz), misafir
///    kayıtları misafirde kalır (silme yok). Karar profil adımında, bütün
///    birim kutularına bakılarak verilir ([claim] `decideWith`); öteki
///    birimler karar yazılmadan taşımaz.
///  * Taşıma [ScopeKeyMove] ile kayıpsızdır. Birim "sürüyor" diye işaretlenir;
///    misafir anahtarı kalmadıkça "bitti" yazılmaz, sonraki çağrı aynı hesapla
///    kaldığı yerden sürer.
///  * İkinci ve sonraki hesaplar misafir verisi almaz.
///  * YENİ-66c: misafirin yarım kalmış silmesi varsa silinmekte olan sağlık
///    kaydı TAŞINMAZ, burada silinir (kullanıcı onaylamıştı); niyeti gün
///    hücresi için misafirde kalır. O günün AYNI türden öteki hızlı kayıtları
///    hesaba kopyalanır, misafirdeki eşleri durur ki silme misafirde bitince
///    gün hücresi doğru hesaplansın ([_heldBack]).
class GuestDataClaim {
  GuestDataClaim._();

  /// `app_meta` üst düzey anahtarı: `{owner: <kapsam>, decision: 'move'|'keep',
  /// <birim>: 'moving'|true}`. Kurulumu anlatır (hangi hesap cihazın ilk
  /// hesabı); silmede korunur.
  static const String metaKey = 'guestDataClaim';
  static const String ownerField = 'owner';
  static const String decisionField = 'decision';
  static const String move = 'move';
  static const String keep = 'keep';
  static const String _moving = 'moving';

  static const String profileUnit = 'profile';
  static const String streakUnit = 'streak';
  static const String healthUnit = 'health';

  /// Ana kutudaki tek anahtarlı birim (`journal_entries`); [claim]
  /// `onlyBaseKey` ile çağrılır, ana kutu `decideWith`e girmez.
  static const String journalUnit = 'journal';

  /// `guestDataClaim` durumunda: eski (kapsamsız) günlük geçici olarak
  /// `guest::` anahtarına alındı; ilk gerçek hesap karara bakmadan alır.
  static const String journalLegacyField = 'journalLegacy';

  /// [meta] bu işareti taşıyor mu (G/Ç yok).
  static bool journalLegacyInGuest(Map<String, dynamic> meta) =>
      _state(meta)[journalLegacyField] == true;

  /// Eski sahiplenme işaretleri: gerçek hesap yazdıysa o, cihazın ilk hesabıdır.
  static const List<String> legacyOwnerKeys = [
    ProfileStreakAdoption.adoptedByKey,
    HealthEntryStore.adoptedByKey,
  ];

  /// Kuruluma ait, silmede korunan bütün sahiplenme işaretleri
  /// (`HiveService._appMetaKeysSurvivingWipe`).
  static const Set<String> installMetaKeys = {
    ...ProfileStreakAdoption.metaFlagKeys,
    ...HealthEntryStore.metaFlagKeys,
    metaKey,
    claimedAtKey,
    behindLockKey,
    brainLegacyMetaKey,
    memoryLegacyMetaKey,
  };

  /// When what the guest had became the first account's: `{owner: <ms>,
  /// <unit>: <ms>}`. [ownerField]: the moment the device got its first account;
  /// a unit: when its claim was settled. Lives with [metaKey].
  static const String claimedAtKey = 'guestDataClaimedAt';

  /// `true`: an account was signed in here while the age lock held. It takes
  /// nothing of the guest's then ([mayClaim]), so no other mark tells of it;
  /// this one names nobody and outlives the lock. Lives with [metaKey].
  static const String behindLockKey = 'accountSeenBehindLock';

  /// Leaves [behindLockKey] when [scope] is an account behind the lock.
  static Future<void> noteBehindLock(
    String scope,
    Map<String, dynamic> meta,
    Future<void> Function(Map<String, dynamic>) writeMeta,
  ) async {
    if (scope == ScopeService.guestScope ||
        !AgeLock.holds(meta) ||
        meta[behindLockKey] == true) {
      return;
    }
    await writeMeta({...meta, behindLockKey: true});
  }

  /// The time noted under [field] (a unit or [ownerField]); null: not noted.
  static int? claimedAt(Map<String, dynamic> meta, String field) {
    final raw = meta[claimedAtKey];
    final at = raw is Map ? raw[field] : null;
    return at is int ? at : null;
  }

  /// YENI-78: who may see brain cells written before per-account stamping
  /// (`BrainLegacyClaim`). Describes the install like [metaKey]; it must live
  /// and die with it, so the decision is never recomputed with less data.
  static const String brainLegacyMetaKey = 'brainLegacyClaim';

  /// YENI-80a: who may see AI memory facts written before per-account keys
  /// (`MemoryFactsService`, rule of `LegacyScopeClaim`). Lives with the install.
  static const String memoryLegacyMetaKey = 'memoryLegacyClaim';

  static Map<String, dynamic> _state(Map<String, dynamic> meta) {
    final raw = meta[metaKey];
    return raw is Map ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
  }

  /// Cihazın ilk hesabı; henüz yoksa null.
  static String? ownerOf(Map<String, dynamic> meta) {
    final stored = _state(meta)[ownerField];
    if (stored is String) return stored;
    for (final k in legacyOwnerKeys) {
      final v = meta[k];
      if (v is String && v != ScopeService.guestScope) return v;
    }
    return null;
  }

  /// [scope] bu birimlerden en az birini sahiplenebilir mi (G/Ç yok).
  static bool mayClaim(
    Map<String, dynamic> meta,
    String scope,
    List<String> units,
  ) {
    if (scope == ScopeService.guestScope) return false;
    // A sign-in on the age lock is for deleting the account: what the guest
    // has here stays the guest's.
    if (AgeLock.holds(meta)) return false;
    final owner = ownerOf(meta);
    if (owner != null && owner != scope) return false;
    final state = _state(meta);
    return units.any((u) => state[u] != true);
  }

  /// L2-022: does [scope] have the guest's profile, journal and health
  /// records? The memory question tells the person, so both read as one
  /// decision. [guestHasRecords] and [scopeHasRecords]: such records are there
  /// now. After a finished claim those of the guest were made later and stay:
  /// the claim runs once. Null: undecided, unfinished or nothing to tell.
  static bool? tookGuestRecords(
    Map<String, dynamic> meta,
    String scope, {
    required bool guestHasRecords,
    required bool scopeHasRecords,
  }) {
    final stays = guestHasRecords ? false : null;
    final owner = ownerOf(meta);
    if (owner != null && owner != scope) return stays;
    final state = _state(meta);
    if (state[decisionField] == keep) return stays;
    const units = [profileUnit, journalUnit, healthUnit];
    if (state[decisionField] != move || units.any((u) => state[u] != true)) {
      return null;
    }
    return stays ?? (scopeHasRecords ? true : null);
  }

  static bool _has(Box<dynamic> box, String scope) =>
      box.keys.any((k) => k.toString().startsWith('$scope::'));

  /// Gün hücresi kalan sağlık kayıtlarından hesaplanan silme türleri
  /// (`EraseKind.name` → `TrackerTypes`).
  static const _trackerOf = {'water': 'hydration_ml', 'sleep': 'sleep_tst_min'};

  /// Misafir anahtarları: silinmekte olanlar ve onlarla aynı günün, aynı
  /// türün öteki hızlı kayıtları.
  static ({Set<String> erasing, Set<String> siblings}) _heldBack(
    List<Box<dynamic>> boxes,
    List<CaptureEraseIntent> pending,
  ) {
    final guest = ScopeService.guestScope;
    final erasing = {
      for (final x in pending)
        if (x.entryId != null) '$guest::${x.entryId}',
    };
    final days = {
      for (final x in pending)
        if (_trackerOf[x.kind] case final tracker?) (x.day, tracker),
    };
    final siblings = <String>{};
    for (final box in boxes) {
      for (final key in box.keys) {
        final k = key.toString();
        if (!k.startsWith('$guest::') || erasing.contains(k)) continue;
        final v = box.get(key);
        if (v is! Map || v['source'] != 'quick_capture') continue;
        final day = '${v['date']}'.split('T').first;
        if (days.contains((day, v['trackerType']))) siblings.add(k);
      }
    }
    return (erasing: erasing, siblings: siblings);
  }

  static bool _pending(Box<dynamic> box, String scope) {
    final prefix = '${ScopeService.guestScope}::';
    return box.keys
        .map((k) => k.toString())
        .any(
          (k) =>
              k.startsWith(prefix) &&
              !box.containsKey('$scope::${k.substring(prefix.length)}'),
        );
  }

  /// Birimi [scope] için sahiplenir. [scope] çağıran tarafından BİR KEZ
  /// yakalanmış olmalıdır (bekleme sırasında hesap değişse de hedef değişmez).
  /// [decideWith]: hesap düzeyi karar henüz yoksa ona bakılacak BÜTÜN birim
  /// kutuları; null ise karar yokken bu çağrı hiçbir şey yazmadan döner
  /// (sonraki çağrıda karar verilmiş olur). [onlyBaseKey]: verilirse yalnız
  /// `guest::<anahtar>` → `<scope>::<anahtar>` denetlenir ve taşınır.
  static Future<void> claim({
    required String scope,
    required String unit,
    required List<Box<dynamic>> boxes,
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic>) writeMeta,
    List<Box<dynamic>>? decideWith,
    String? onlyBaseKey,
    bool forceMove = false,
  }) async {
    final meta = readMeta() ?? <String, dynamic>{};
    if (!mayClaim(meta, scope, [unit])) return;
    final state = _state(meta);
    final guest = ScopeService.guestScope;

    // Oku → yaz arasında bekleme yok: Hive bellek kaydını yazımın ilk
    // beklemesinden önce günceller, eşzamanlı çağrılar birbirini ezmez.
    Future<void> mark(Map<String, Object> fields) async {
      final fresh = readMeta() ?? <String, dynamic>{};
      final s = _state(fresh);
      final now = DateTime.now().millisecondsSinceEpoch;
      final times = fresh[claimedAtKey];
      await writeMeta({
        ...fresh,
        metaKey: {...s, ownerField: scope, ...fields},
        claimedAtKey: {
          if (times is Map) ...Map<String, dynamic>.from(times),
          if (ownerOf(fresh) == null) ownerField: now,
          for (final f in fields.entries)
            if (f.value == true && s[f.key] != true) f.key: now,
        },
      });
    }

    var decision = state[decisionField];
    if (decision == null) {
      if (decideWith == null && !forceMove) {
        // Karar henüz yok (ör. profil kutusu açılamadı): yalnız sahiplik
        // yazılır ki sonra giren başka hesap ilk hesap sayılmasın.
        if (state[ownerField] == null) await mark(const {});
        return;
      }
      // Sahiplik ve karar taşımadan ÖNCE, birlikte kalıcı.
      if (decideWith != null) {
        decision = decideWith.any((b) => _has(b, scope)) ? keep : move;
        await mark({decisionField: decision});
      }
    }
    // [forceMove]: birim misafir değil, yükseltme öncesi kapsamsız kayıttır
    // (geçici olarak misafir anahtarına alınmıştı); hesap düzeyi karar onu
    // engellemez. Hedefte kayıt varsa [ScopeKeyMove.moveKey] hedefi korur.
    if (decision != move && !forceMove) {
      await mark({unit: true}); // kaydı olan hesap: misafir misafirde kalır
      return;
    }
    // [onlyBaseKey] verilmişse birim yalnız o tek anahtardır; kutudaki öteki
    // misafir anahtarlarına dokunulmaz.
    final single = onlyBaseKey;
    final guestKey = single == null ? null : '$guest::$single';
    final scopeKey = single == null ? null : '$scope::$single';
    if (state[unit] != _moving) {
      final hasGuest = guestKey != null
          ? boxes.any((b) => b.containsKey(guestKey))
          : boxes.any((b) => _has(b, guest));
      if (!hasGuest) {
        await mark({unit: true}); // devralınacak bir şey yok
        return;
      }
      await mark({unit: _moving});
    }
    var held = (erasing: const <String>{}, siblings: const <String>{});
    if (unit == healthUnit) {
      final erasures = CaptureEraseIntents.pendingNow(guest);
      // Niyetler okunamıyorsa silinmekte olan kayıt bilinemez: sonra yeniden.
      if (erasures == null) return;
      if (erasures.isNotEmpty) held = _heldBack(boxes, erasures);
    }
    for (final box in boxes) {
      if (guestKey != null && scopeKey != null) {
        await ScopeKeyMove.moveKey(box, guestKey, scopeKey);
      } else if (held.erasing.isNotEmpty || held.siblings.isNotEmpty) {
        final prefix = '$guest::';
        for (final k in held.erasing) {
          await box.delete(k); // yinelenebilir; niyet yerinde
        }
        final keys = [
          for (final k in box.keys)
            if (k.toString().startsWith(prefix)) k.toString(),
        ];
        for (final k in keys) {
          if (held.siblings.contains(k)) continue;
          await ScopeKeyMove.moveKey(
            box,
            k,
            '$scope::${k.substring(prefix.length)}',
          );
        }
        // Kopyalar EN SON, "bitti" işaretinden hemen önce.
        for (final k in keys.where(held.siblings.contains)) {
          final to = '$scope::${k.substring(prefix.length)}';
          if (!box.containsKey(to)) await box.put(to, box.get(k));
        }
        await box.flush();
      } else {
        await ScopeKeyMove.moveAllInto(box, scope: scope, fromScope: guest);
      }
    }
    // Hedefte karşılığı OLMAYAN misafir anahtarı kaldıysa taşıma yarıda:
    // sonra yeniden. Karşılığı olan (hesap bu arada aynı anahtara kendi
    // kaydını yazdı) misafirde kalır; ezilmez, silinmez, birimi bekletmez.
    final pending = guestKey != null && scopeKey != null
        ? boxes.any((b) => b.containsKey(guestKey) && !b.containsKey(scopeKey))
        : boxes.any((b) => _pending(b, scope));
    if (pending) return;
    await mark({unit: true});
  }
}
