import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/profile_streak_adoption.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';

/// LIFE-247 (1.6.x uyarlaması): misafirken (`guest`) oluşan kayıtlar, o
/// cihazda İLK giriş yapan hesaba bir kez taşınır.
///
/// 1.6.x'te profil kutuda değil `app_meta.scopes.<kapsam>.userProfile`
/// diliminde durur; seri ve sağlık birimleri `<scope>::` anahtarlı kutulardır.
///
/// Kurallar:
///  * Cihazın ilk hesabı [ownerOf]: kayıtlı sahip; yoksa eski (kapsamsız)
///    kayıtları sahiplenen gerçek hesap (LIFE-245/246 işaretleri). İkisi de
///    yoksa giriş yapan ilk hesap sahip olur; sahiplik taşımadan ÖNCE yazılır
///    ki yarıda kalan taşımayı başka bir hesap devralamasın.
///  * Karar HESAP düzeyinde bir kez verilir: hesabın kendi profil, seri ya da
///    sağlık kaydından HERHANGİ biri varsa hiçbir birim taşınmaz (kaydı olan
///    hesaba misafir verisi karıştırılmaz), misafir kayıtları misafirde
///    kalır (silme yok). Karar `decideWith` verilen ilk çağrıda yazılır.
///  * Kutu birimleri [ScopeKeyMove] ile kayıpsız taşınır; "sürüyor" diye
///    işaretlenir, misafir anahtarı kalmadıkça "bitti" yazılmaz. Profil
///    birimi tek `writeMeta` ile taşınır ve işaretlenir (yarıda kalma yok).
///  * İkinci ve sonraki hesaplar misafir verisi almaz.
class GuestDataClaim {
  GuestDataClaim._();

  /// `app_meta` üst düzey anahtarı: `{owner: <kapsam>, decision: 'move'|'keep',
  /// <birim>: 'moving'|true}`. Kurulumu anlatır; silmede korunur.
  static const String metaKey = 'guestDataClaim';
  static const String ownerField = 'owner';
  static const String decisionField = 'decision';
  static const String move = 'move';
  static const String keep = 'keep';
  static const String _moving = 'moving';

  static const String profileUnit = 'profile';
  static const String streakUnit = 'streak';
  static const String healthUnit = 'health';

  /// Eski sahiplenme işaretleri: gerçek hesap yazdıysa o, cihazın ilk hesabıdır.
  static const List<String> legacyOwnerKeys = [
    ProfileStreakAdoption.adoptedByKey,
    HealthEntryStore.adoptedByKey,
  ];

  /// Kuruluma ait, silmede korunan bütün sahiplenme işaretleri.
  static const Set<String> installMetaKeys = {
    ...ProfileStreakAdoption.metaFlagKeys,
    ...HealthEntryStore.metaFlagKeys,
    metaKey,
  };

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
    final owner = ownerOf(meta);
    if (owner != null && owner != scope) return false;
    final state = _state(meta);
    return units.any((u) => state[u] != true);
  }

  static bool _has(Box<dynamic> box, String scope) =>
      box.keys.any((k) => k.toString().startsWith('$scope::'));

  static Map<String, dynamic> _slice(Map<String, dynamic> meta, String scope) {
    final scopes = meta['scopes'];
    final slice = scopes is Map ? scopes[scope] : null;
    return slice is Map ? Map<String, dynamic>.from(slice) : {};
  }

  /// Hesabın kendi profili (app_meta dilimi) var mı.
  static bool _hasOwnProfile(Map<String, dynamic> meta, String scope) =>
      _slice(meta, scope)[ProfileStreakAdoption.profileKey] is Map;

  static bool _hasGuestProfile(Map<String, dynamic> meta) =>
      _slice(meta, ScopeService.guestScope)[ProfileStreakAdoption.profileKey]
          is Map;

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

  /// Oku → yaz arasında bekleme yok: Hive bellek kaydını yazımın ilk
  /// beklemesinden önce günceller, eşzamanlı çağrılar birbirini ezmez.
  static Future<void> _mark(
    String scope,
    Map<String, dynamic>? Function() readMeta,
    Future<void> Function(Map<String, dynamic>) writeMeta,
    Map<String, Object> fields,
  ) async {
    final fresh = readMeta() ?? <String, dynamic>{};
    final s = _state(fresh);
    await writeMeta({
      ...fresh,
      metaKey: {...s, ownerField: scope, ...fields},
    });
  }

  /// Karar yoksa verir ve kalıcı yazar; karar yoksa ve [decideWith] null ise
  /// yalnız sahipliği yazar, null döner. [scope] çağıran tarafından BİR KEZ
  /// yakalanmış olmalıdır.
  static Future<String?> _decide(
    String scope,
    Map<String, dynamic> meta,
    List<Box<dynamic>>? decideWith,
    Map<String, dynamic>? Function() readMeta,
    Future<void> Function(Map<String, dynamic>) writeMeta,
  ) async {
    final state = _state(meta);
    final existing = state[decisionField];
    if (existing is String) return existing;
    if (decideWith == null) {
      // Karar henüz yok: yalnız sahiplik yazılır ki sonra giren başka hesap
      // ilk hesap sayılmasın.
      if (state[ownerField] == null) {
        await _mark(scope, readMeta, writeMeta, const {});
      }
      return null;
    }
    final own =
        _hasOwnProfile(meta, scope) || decideWith.any((b) => _has(b, scope));
    final decision = own ? keep : move;
    // Sahiplik ve karar taşımadan ÖNCE, birlikte kalıcı.
    await _mark(scope, readMeta, writeMeta, {decisionField: decision});
    return decision;
  }

  /// Profil birimini [scope] için sahiplenir (app_meta dilimi).
  static Future<void> claimProfile({
    required String scope,
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic>) writeMeta,
    List<Box<dynamic>>? decideWith,
  }) async {
    final meta = readMeta() ?? <String, dynamic>{};
    if (!mayClaim(meta, scope, [profileUnit])) return;
    final decision = await _decide(
      scope,
      meta,
      decideWith,
      readMeta,
      writeMeta,
    );
    if (decision == null) return;
    if (decision != move) {
      await _mark(scope, readMeta, writeMeta, {profileUnit: true});
      return;
    }
    // Taşıma ve "bitti" işareti TEK yazımda (okuma ile yazma arasında await
    // yok); hesabın kendi profili sonradan belirmişse moveProfile ezmez.
    final fresh = readMeta() ?? <String, dynamic>{};
    final moved = _hasGuestProfile(fresh)
        ? ProfileStreakAdoption.moveProfile(
            fresh,
            scope: scope,
            fromScope: ScopeService.guestScope,
          )
        : fresh;
    final s = _state(fresh);
    await writeMeta({
      ...moved,
      metaKey: {...s, ownerField: scope, profileUnit: true},
    });
  }

  /// Kutu tabanlı birimi (seri, sağlık) [scope] için sahiplenir. [decideWith]:
  /// hesap düzeyi karar henüz yoksa ona bakılacak BÜTÜN birim kutuları; null
  /// ise karar yokken bu çağrı hiçbir şey taşımaz.
  static Future<void> claim({
    required String scope,
    required String unit,
    required List<Box<dynamic>> boxes,
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic>) writeMeta,
    List<Box<dynamic>>? decideWith,
  }) async {
    final meta = readMeta() ?? <String, dynamic>{};
    if (!mayClaim(meta, scope, [unit])) return;
    final guest = ScopeService.guestScope;

    final decision = await _decide(
      scope,
      meta,
      decideWith,
      readMeta,
      writeMeta,
    );
    if (decision == null) return;
    if (decision != move) {
      await _mark(scope, readMeta, writeMeta, {unit: true});
      return;
    }
    final state = _state(readMeta() ?? <String, dynamic>{});
    if (state[unit] != _moving) {
      if (!boxes.any((b) => _has(b, guest))) {
        await _mark(scope, readMeta, writeMeta, {unit: true});
        return;
      }
      await _mark(scope, readMeta, writeMeta, {unit: _moving});
    }
    for (final box in boxes) {
      await ScopeKeyMove.moveAllInto(box, scope: scope, fromScope: guest);
    }
    // Hedefte karşılığı OLMAYAN misafir anahtarı kaldıysa taşıma yarıda:
    // sonra yeniden. Karşılığı olan misafirde kalır; ezilmez, silinmez.
    if (boxes.any((b) => _pending(b, scope))) return;
    await _mark(scope, readMeta, writeMeta, {unit: true});
  }
}
