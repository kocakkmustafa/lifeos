import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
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
///  * Etkin kapsam misafirse kayıtlar `guest` altına alınır ve sahiplenme
///    GEÇİCİDİR: yalnız aynı oturumda, oturum geri yüklemesiyle
///    (`ScopeService.isRestoredSession`) gelen gerçek hesap `guest`
///    kayıtlarını devralır; sonraki açılışta ya da elle giriş yapan başkası
///    devralamaz.
/// Her auth değişiminde çağrılması güvenlidir (idempotent).
class ProfileStreakAdoption {
  ProfileStreakAdoption._();

  static const String flagKey = 'profileStreakScopeAdopted';
  static const String adoptedByKey = 'profileStreakAdoptedBy';

  /// `app_meta` içinde profil anahtarı (üst düzeyde kapsamsız; `scopes.<k>`
  /// diliminde hesabın).
  static const String profileKey = 'userProfile';

  static bool _guestAdoptedThisSession = false;

  @visibleForTesting
  static void debugReset() => _guestAdoptedThisSession = false;

  static Future<void> _tail = Future<void>.value();

  /// Depo yeniden başlatılırken çağrılır: yarıda kalmış çağrı yenisini
  /// sonsuza dek bekletmesin.
  static void resetQueue() => _tail = Future<void>.value();

  static Future<void> run({
    required bool ready,
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic>) writeMeta,
    required List<Box<Map>> Function() streakBoxes,
    required void Function() notify,
  }) {
    final next = _tail.then(
      (_) => _run(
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
  @visibleForTesting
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
    required bool ready,
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic>) writeMeta,
    required List<Box<Map>> Function() streakBoxes,
    required void Function() notify,
  }) async {
    if (!ready) return;
    try {
      final meta = readMeta() ?? <String, dynamic>{};
      final scope = ScopeService.currentScope();
      final canClaim =
          meta[adoptedByKey] == ScopeService.guestScope &&
          _guestAdoptedThisSession &&
          ScopeService.isRestoredSession &&
          scope != ScopeService.guestScope;
      if (meta[flagKey] == true && !canClaim) return;

      final from = canClaim ? ScopeService.guestScope : null;
      for (final box in streakBoxes()) {
        await ScopeKeyMove.moveAllInto(box, scope: scope, fromScope: from);
      }
      // Meta okuma ile yazma arasında await yok: eşzamanlı yazımı ezmez.
      final moved = moveProfile(
        readMeta() ?? <String, dynamic>{},
        scope: scope,
        fromScope: from,
      );
      await writeMeta({...moved, flagKey: true, adoptedByKey: scope});
      if (!canClaim && scope == ScopeService.guestScope) {
        _guestAdoptedThisSession = true;
      }
      notify();
    } catch (e) {
      debugPrint('ProfileStreakAdoption: deferred: $e');
    }
  }
}
