import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';

/// LIFE-245 (1.6.x): güncelleme öncesi KAPSAMSIZ profil + seri kayıtlarını,
/// etkin hesaba tek seferlik taşır (`PremiumService.adoptLegacyEntitlementForCurrentScope`
/// ile aynı güvenlik kuralları).
///
/// 1.6.x'te profil `app_meta` içindedir: kapsamsız kopya üst düzey
/// `userProfile`, hesabın kopyası `scopes.<kapsam>.userProfile` ([profileKey]).
///  * Hive hazır değilse HİÇBİR ŞEY yapılmaz ve işaret KONMAZ.
///  * Seri kutularında taşıma: yaz, oku, eşitse eski anahtarı sil
///    ([ScopeKeyMove]). Profilde: hesabın dilimine yaz, yalnız eşitse üst
///    düzeyi kaldır; hesabın kendi profili farklıysa o kazanır ve eski kopya
///    SİLİNMEDEN kalır. İşaret ancak seri taşıması hatasız bitince yazılır.
///  * Etkin kapsam misafirse kayıtlar `guest` altına alınır; misafir kayıtları
///    o cihazda İLK giriş yapan hesaba bir kez geçer (LIFE-247,
///    [GuestDataClaim]).
/// Her auth değişiminde çağrılması güvenlidir (idempotent).
class ProfileStreakAdoption {
  ProfileStreakAdoption._();

  static const String flagKey = 'profileStreakScopeAdopted';
  static const String adoptedByKey = 'profileStreakAdoptedBy';

  /// `app_meta` içinde profil anahtarı (üst düzeyde kapsamsız; `scopes.<k>`
  /// diliminde hesabın).
  static const String profileKey = 'userProfile';

  /// Silmede korunan, kuruluma ait işaretler (`_appMetaKeysSurvivingWipe`).
  static const Set<String> metaFlagKeys = {flagKey, adoptedByKey};

  @visibleForTesting
  static void debugReset() => resetQueue();

  static Future<void> _tail = Future<void>.value();

  /// Depo yeniden başlatılırken çağrılır: yarıda kalmış çağrı yenisini
  /// sonsuza dek bekletmesin.
  static void resetQueue() => _tail = Future<void>.value();

  /// [scope] verilmezse ÇAĞRI ANINDAKİ kapsam yakalanır: sırayı beklerken
  /// hesap değişse de bu çağrının hedefi değişmez (LIFE-247).
  static Future<void> run({
    String? scope,
    required bool ready,
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic>) writeMeta,
    required List<Box<Map>> Function() streakBoxes,
    required void Function() notify,
  }) {
    final target = scope ?? ScopeService.currentScope();
    final next = _tail.then(
      (_) => _run(
        scope: target,
        ready: ready,
        readMeta: readMeta,
        writeMeta: writeMeta,
        streakBoxes: streakBoxes,
        notify: notify,
      ),
    );
    _tail = next.catchError((Object _) {});
    return next;
  }

  /// [meta]'daki profili [from] kaynağından [scope] dilimine taşır; yeni
  /// haritayı döner (değişiklik yoksa aynı harita).
  static Map<String, dynamic> moveProfile(
    Map<String, dynamic> meta, {
    required String scope,
    String? fromScope,
  }) {
    final scopes = Map<String, dynamic>.from((meta['scopes'] as Map?) ?? {});
    Map<String, dynamic> sliceOf(String s) =>
        Map<String, dynamic>.from((scopes[s] as Map?) ?? {});

    final Object? legacy = fromScope == null
        ? meta[profileKey]
        : sliceOf(fromScope)[profileKey];
    if (legacy is! Map) return meta;
    final target = sliceOf(scope);
    final existing = target[profileKey];
    final movable = existing is! Map || ScopeKeyMove.deepEq(existing, legacy);
    if (existing is! Map) {
      target[profileKey] = Map<String, dynamic>.from(legacy);
      scopes[scope] = target;
    }
    if (!movable) return meta; // hesabın kendi profili kazanır, eski kalır
    final out = Map<String, dynamic>.of(meta);
    if (fromScope == null) {
      out.remove(profileKey);
    } else {
      final src = sliceOf(fromScope)..remove(profileKey);
      scopes[fromScope] = src;
    }
    out['scopes'] = scopes;
    return out;
  }

  static Future<void> _run({
    required String scope,
    required bool ready,
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic>) writeMeta,
    required List<Box<Map>> Function() streakBoxes,
    required void Function() notify,
  }) async {
    if (!ready) return;
    try {
      // İşaretler zincirin İÇİNDE okunur; hedef kapsam çağrı anında yakalandı.
      final meta = readMeta() ?? <String, dynamic>{};
      final legacyDone = meta[flagKey] == true;
      const units = [GuestDataClaim.profileUnit, GuestDataClaim.streakUnit];
      if (legacyDone && !GuestDataClaim.mayClaim(meta, scope, units)) return;

      final streak = streakBoxes();
      if (!legacyDone) {
        for (final box in streak) {
          await ScopeKeyMove.moveAllInto(box, scope: scope);
        }
        // Meta okuma ile yazma arasında await yok: eşzamanlı yazımı ezmez.
        final moved = moveProfile(
          readMeta() ?? <String, dynamic>{},
          scope: scope,
        );
        await writeMeta({...moved, flagKey: true, adoptedByKey: scope});
      }
      // Hesap düzeyi karar (LIFE-247): profil, seri ve sağlık biriminin
      // HERHANGİ birinde hesabın kendi kaydı varsa hiçbir şey taşınmaz.
      // Sağlık kutusu kapalıysa burada fırlar: karar eksik bilgiyle
      // verilmez, ertelenir (catch).
      final List<Box<dynamic>> decideWith;
      try {
        decideWith = <Box<dynamic>>[
          ...streak,
          Hive.box<Map>(HealthEntryStore.boxName),
        ];
      } catch (_) {
        // Karar ertelenir ama sahiplik yazılır: sonra giren başka hesap
        // cihazın ilk hesabı sayılmasın.
        await GuestDataClaim.claimProfile(
          scope: scope,
          readMeta: readMeta,
          writeMeta: writeMeta,
        );
        rethrow;
      }
      await GuestDataClaim.claimProfile(
        scope: scope,
        readMeta: readMeta,
        writeMeta: writeMeta,
        decideWith: decideWith,
      );
      await GuestDataClaim.claim(
        scope: scope,
        unit: GuestDataClaim.streakUnit,
        boxes: streak,
        readMeta: readMeta,
        writeMeta: writeMeta,
        decideWith: decideWith,
      );
      notify();
    } catch (e) {
      debugPrint('ProfileStreakAdoption: deferred: $e');
    }
  }
}
