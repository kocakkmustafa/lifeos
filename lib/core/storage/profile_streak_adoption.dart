import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';
import 'package:lifeos/core/storage/user_profile_store.dart';

/// LIFE-245: güncelleme öncesi KAPSAMSIZ profil + seri kayıtlarını, etkin
/// hesaba tek seferlik taşır (`PremiumService.adoptLegacyEntitlementForCurrentScope`
/// ile aynı güvenlik kuralları):
///  * Hive hazır değilse ya da şifreli profil kutusu açılamıyorsa (anahtar
///    yok) HİÇBİR ŞEY yapılmaz ve işaret KONMAZ; sonraki çağrı yeniden dener.
///  * Taşıma: önce yeni anahtara yaz, geri oku, eşitse eski anahtarı sil
///    ([ScopeKeyMove]). İşaret ancak taşıma hatasız bitince yazılır.
///  * Etkin kapsam misafirse kayıtlar `guest::` altına alınır; misafir
///    kayıtları (eski ya da misafirken yazılmış) o cihazda İLK giriş yapan
///    hesaba bir kez geçer (LIFE-247, [GuestDataClaim]).
///  * Hesabın kendi kaydı varsa üzerine yazılmaz.
/// Her auth değişiminde çağrılması güvenlidir (idempotent).
class ProfileStreakAdoption {
  ProfileStreakAdoption._();

  static const String flagKey = 'profileStreakScopeAdopted';
  static const String adoptedByKey = 'profileStreakAdoptedBy';

  /// Silmede korunan, kuruluma ait işaretler (`_appMetaKeysSurvivingWipe`).
  static const Set<String> metaFlagKeys = {flagKey, adoptedByKey};

  @visibleForTesting
  static void debugReset() => resetQueue();

  /// Çağrılar sıraya girer (açılış çağrısı ile auth dinleyicisininki üst üste
  /// binip veriyi iki kapsama kopyalayamaz); her çağrı işareti ve kapsamı
  /// zincirin İÇİNDE, kendi sırası gelince okur.
  static Future<void> _tail = Future<void>.value();

  /// Depo yeniden başlatılırken (`HiveService.init`) çağrılır: kutular
  /// kapanırken yarıda kalmış (hiç dönmeyecek) bir çağrı yeni açılışın
  /// çağrılarını sonsuza dek bekletmesin.
  static void resetQueue() => _tail = Future<void>.value();

  /// [scope] verilmezse ÇAĞRI ANINDAKİ kapsam yakalanır: çağrı sırasını
  /// beklerken hesap değişse de bu çağrının hedefi değişmez (LIFE-247).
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
      // İşaretler zincirin İÇİNDE, sırası gelince okunur (iki çağrı veriyi
      // iki kapsama kopyalayamaz); hedef kapsam çağrı anında yakalandı.
      final meta = readMeta() ?? <String, dynamic>{};
      await GuestDataClaim.noteBehindLock(scope, meta, writeMeta);
      final legacyDone = meta[flagKey] == true;
      const units = [GuestDataClaim.profileUnit, GuestDataClaim.streakUnit];
      if (legacyDone && !GuestDataClaim.mayClaim(meta, scope, units)) return;

      // Şifreli kutu açılamazsa burada fırlar: hiçbir şey taşınmaz/silinmez.
      final profileBox = await UserProfileStore.open();
      final streak = streakBoxes();
      if (!legacyDone) {
        await ScopeKeyMove.moveAllInto(profileBox, scope: scope);
        for (final box in streak) {
          await ScopeKeyMove.moveAllInto(box, scope: scope);
        }
        await writeMeta({...?readMeta(), flagKey: true, adoptedByKey: scope});
      }
      // Hesap düzeyi karar (LIFE-247): profil, seri ve sağlık kutularının
      // HERHANGİ birinde hesabın kendi kaydı varsa hiçbir şey taşınmaz.
      // Sağlık kutusu kapalıysa burada fırlar: karar eksik bilgiyle verilmez,
      // ertelenir (catch).
      final decideWith = <Box<dynamic>>[
        profileBox,
        ...streak,
        Hive.box<Map>(HealthEntryStore.boxName),
      ];
      await GuestDataClaim.claim(
        scope: scope,
        unit: GuestDataClaim.profileUnit,
        boxes: [profileBox],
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
