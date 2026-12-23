import 'package:flutter/foundation.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/profile_streak_adoption.dart';
import 'package:lifeos/core/storage/user_profile_store.dart';

/// `app_meta` içindeki profiller → şifreli `user_profile` kutusu. Her profil
/// [UserProfileStore.migrateFrom] ile taşınır: yaz, geri oku, eşitse eski
/// kopyayı sil; kutuda farklı profil varsa o kalır, eski kopyaya dokunulmaz.
abstract final class AppMetaProfileMigration {
  static const String _key = 'userProfile';

  /// L2-018: 1.6.2 her hesabın profilini `scopes.<kapsam>.userProfile`
  /// diliminde tutar. ÖNCE bunlar taşınır: üst düzeyde kalmış kopya
  /// (YENİ-10a) daha eskidir ve onların yerini alamaz. Taşınamayan hesap
  /// diğerlerini durdurmaz; üst düzey kopya o zaman sonraki açılışa kalır.
  static Future<void> run({
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic> meta) writeMeta,
    required Future<void> Function() compactMeta,
    required String? Function() topLevelOwner,
  }) async {
    Map<String, dynamic> scopes() => _map(readMeta()?['scopes']) ?? {};
    var complete = true;
    for (final scope in scopes().keys.toList()) {
      try {
        await UserProfileStore.migrateFrom(
          readLegacy: () => _map(_map(scopes()[scope])?[_key]),
          adoptedBy: () => scope,
          deleteLegacy: () async {
            final slice = _map(scopes()[scope])!..remove(_key);
            await writeMeta({
              ...?readMeta(),
              'scopes': {...scopes(), scope: slice},
            });
            await compactMeta(); // düz baytlar dosyadan da gitsin
          },
        );
      } catch (e) {
        complete = false;
        debugPrint('AppMetaProfileMigration: deferred: ${e.runtimeType}');
      }
    }
    if (!complete) return;
    await UserProfileStore.migrateFrom(
      readLegacy: () => _map(readMeta()?[_key]),
      adoptedBy: topLevelOwner,
      deleteLegacy: () async {
        await writeMeta({...?readMeta()}..remove(_key));
        await compactMeta();
      },
    );
  }

  /// Hesap silme: [meta], [scope]'un dilimi, ona ait üst düzey profil kopyası
  /// ve (L2-018) eski kişisel kopyalar olmadan. Silinecek bir şey yoksa null.
  static Map<String, dynamic>? withoutAccount(
    Map<String, dynamic> meta,
    String scope,
  ) {
    final scopes = _map(meta['scopes']);
    final hasSlice = scopes?.containsKey(scope) ?? false;
    final ownsCopy =
        meta.containsKey(_key) &&
        meta[ProfileStreakAdoption.adoptedByKey] == scope;
    final copies =
        (GuestDataClaim.ownerOf(meta) ?? ScopeService.guestScope) == scope
        ? meta.keys.where(PersonalMetaBox.personalKeys.contains).toList()
        : const <String>[];
    if (!hasSlice && !ownsCopy && copies.isEmpty) return null;
    final rest = {...meta};
    if (hasSlice) rest['scopes'] = scopes!..remove(scope);
    if (ownsCopy) rest.remove(_key);
    copies.forEach(rest.remove);
    return rest;
  }

  static Map<String, dynamic>? _map(Object? raw) =>
      raw is Map ? Map<String, dynamic>.from(raw) : null;
}
