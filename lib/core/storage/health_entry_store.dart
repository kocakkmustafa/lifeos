import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';

/// LIFE-246: sağlık günlüğü kutusu (`health_daily_entries`) HESABA bağlıdır.
///
/// Kutuda iki tür kayıt yaşar, ikisi de `<scope>::<anahtar>` altında tutulur:
///  * platform eşitlemesi özeti: anahtar `<scope>::<dateKey>`
///    (`HiveService.writeHealthEntry`);
///  * `DailyEntryRepository` kayıtları: anahtar `<scope>::<id>`.
/// Okuma/yazma yalnız geçerli kapsamı görür; başka hesabın ve kapsamsız eski
/// kayıtlar görünmez. Dışarıya giden veri (doktor raporu, analiz, dışa
/// aktarım) `dateKey`/`id` ile gider; kapsam öneki yalnız depoda durur.
class HealthEntryStore {
  HealthEntryStore._();

  static const String boxName = 'health_daily_entries';
  static const String flagKey = 'healthEntriesScopeAdopted';
  static const String adoptedByKey = 'healthEntriesAdoptedBy';

  /// Silmeden korunan (kuruluma ait) sahiplenme işaretleri.
  static const Set<String> metaFlagKeys = {flagKey, adoptedByKey};

  static String key(String scope, String id) => '$scope::$id';

  /// [box] içinde yalnız [scope]'a ait anahtarlar.
  static Iterable<dynamic> keysOf(Box<Map> box, String scope) =>
      box.keys.where((k) => k.toString().startsWith('$scope::'));

  /// Son [days] günün kayıtları (`dateKey` değeri eşiğe uyanlar), yalnız
  /// [scope]'un.
  static List<Map<String, dynamic>> recent(
    Box<Map> box,
    String scope,
    int days,
  ) {
    final cutoff = DateTime.now()
        .subtract(Duration(days: days))
        .toIso8601String()
        .split('T')[0];
    final out = <Map<String, dynamic>>[];
    for (final k in keysOf(box, scope)) {
      final value = box.get(k);
      if (value == null) continue;
      final e = Map<String, dynamic>.from(value);
      if ((e['dateKey'] as String? ?? '').compareTo(cutoff) >= 0) out.add(e);
    }
    return out;
  }

  static Map<String, dynamic>? get(Box<Map> box, String scope, String id) {
    final value = box.get(key(scope, id));
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  // ── Eski (kapsamsız) kayıtların tek seferlik sahiplenmesi ──

  static bool _guestAdoptedThisSession = false;
  static Future<void> _tail = Future<void>.value();

  @visibleForTesting
  static void debugReset() => _guestAdoptedThisSession = false;

  /// Depo yeniden başlarken yarıda kalmış çağrı yenilerini bekletmesin.
  static void resetQueue() => _tail = Future<void>.value();

  /// Kapsamsız eski kayıtları etkin hesaba bir kez taşır
  /// (`ProfileStreakAdoption` ile aynı güvenlik kuralları): Hive hazır
  /// değilse hiçbir şey yapılmaz, işaret konmaz; taşıma [ScopeKeyMove] ile
  /// kayıpsızdır (yaz, oku, doğrula, sonra eskiyi sil); hedefte aynı anahtar
  /// varsa hedef KORUNUR, eski kayıt silinmez (kapsamsız kalır, okunmaz);
  /// misafir sahiplenmesi geçicidir, yalnız aynı oturumda oturum geri
  /// yüklemesiyle gelen gerçek hesap devralır. Ayrı işaret kullanır: profil
  /// ve seri sahiplenmesi daha önce bitmiş cihazlarda da çalışır.
  static Future<void> adopt({
    required bool ready,
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic>) writeMeta,
    required Box<Map> Function() box,
    required void Function() notify,
  }) {
    final next = _tail.then((_) async {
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
        await ScopeKeyMove.moveAllInto(box(), scope: scope, fromScope: from);
        await writeMeta({...?readMeta(), flagKey: true, adoptedByKey: scope});
        if (!canClaim && scope == ScopeService.guestScope) {
          _guestAdoptedThisSession = true;
        }
        notify();
      } catch (e) {
        debugPrint('HealthEntryStore: adoption deferred: $e');
      }
    });
    _tail = next.catchError((Object _) {});
    return next;
  }
}
