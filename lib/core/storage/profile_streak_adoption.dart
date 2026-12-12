import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';
import 'package:lifeos/core/storage/user_profile_store.dart';

/// LIFE-245: güncelleme öncesi KAPSAMSIZ profil + seri kayıtlarını, etkin
/// hesaba tek seferlik taşır (`PremiumService.adoptLegacyEntitlementForCurrentScope`
/// ile aynı güvenlik kuralları):
///  * Hive hazır değilse ya da şifreli profil kutusu açılamıyorsa (anahtar
///    yok) HİÇBİR ŞEY yapılmaz ve işaret KONMAZ; sonraki çağrı yeniden dener.
///  * Taşıma: önce yeni anahtara yaz, geri oku, eşitse eski anahtarı sil
///    ([ScopeKeyMove]). İşaret ancak taşıma hatasız bitince yazılır.
///  * Etkin kapsam misafirse kayıtlar `guest::` altına alınır ve sahiplenme
///    GEÇİCİDİR: yalnız aynı oturumda, oturum geri yüklemesiyle
///    (`ScopeService.isRestoredSession`) gelen gerçek hesap `guest::`
///    kayıtlarını devralır. Sonraki açılışta ya da elle giriş yapan başka
///    biri devralamaz (paylaşılan cihazda yabancıya profil geçmesin).
///  * Hesabın kendi kaydı varsa üzerine yazılmaz.
/// Her auth değişiminde çağrılması güvenlidir (idempotent).
class ProfileStreakAdoption {
  ProfileStreakAdoption._();

  static const String flagKey = 'profileStreakScopeAdopted';
  static const String adoptedByKey = 'profileStreakAdoptedBy';

  static bool _guestAdoptedThisSession = false;

  @visibleForTesting
  static void debugReset() => _guestAdoptedThisSession = false;

  /// Çağrılar sıraya girer (açılış çağrısı ile auth dinleyicisininki üst üste
  /// binip veriyi iki kapsama kopyalayamaz); her çağrı işareti ve kapsamı
  /// zincirin İÇİNDE, kendi sırası gelince okur.
  static Future<void> _tail = Future<void>.value();

  /// Depo yeniden başlatılırken (`HiveService.init`) çağrılır: kutular
  /// kapanırken yarıda kalmış (hiç dönmeyecek) bir çağrı yeni açılışın
  /// çağrılarını sonsuza dek bekletmesin.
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

      // Şifreli kutu açılamazsa burada fırlar: hiçbir şey taşınmaz/silinmez.
      final profileBox = await UserProfileStore.open();
      final from = canClaim ? ScopeService.guestScope : null;
      await ScopeKeyMove.moveAllInto(profileBox, scope: scope, fromScope: from);
      for (final box in streakBoxes()) {
        await ScopeKeyMove.moveAllInto(box, scope: scope, fromScope: from);
      }
      await writeMeta({...?readMeta(), flagKey: true, adoptedByKey: scope});
      if (!canClaim && scope == ScopeService.guestScope) {
        _guestAdoptedThisSession = true;
      }
      notify();
    } catch (e) {
      debugPrint('ProfileStreakAdoption: deferred: $e');
    }
  }
}
