import 'package:lifeos/core/storage/user_profile_store.dart';

/// `app_meta` içindeki profiller → şifreli `user_profile` kutusu. Her profil
/// [UserProfileStore.migrateFrom] ile taşınır: yaz, geri oku, eşitse eski
/// kopyayı sil; kutuda farklı profil varsa o kalır, eski kopyaya dokunulmaz.
abstract final class AppMetaProfileMigration {
  static const String _key = 'userProfile';

  /// L2-018: 1.6.2 her hesabın profilini `scopes.<kapsam>.userProfile`
  /// diliminde tutar. ÖNCE bunlar taşınır: üst düzeyde kalmış kopya
  /// (YENİ-10a) daha eskidir ve onların yerini alamaz.
  static Future<void> run({
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic> meta) writeMeta,
    required Future<void> Function() compactMeta,
    required String? Function() topLevelOwner,
  }) async {
    Map<String, dynamic> scopes() => _map(readMeta()?['scopes']) ?? {};
    for (final scope in scopes().keys.toList()) {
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
    }
    await UserProfileStore.migrateFrom(
      readLegacy: () => _map(readMeta()?[_key]),
      adoptedBy: topLevelOwner,
      deleteLegacy: () async {
        await writeMeta({...?readMeta()}..remove(_key));
        await compactMeta();
      },
    );
  }

  static Map<String, dynamic>? _map(Object? raw) =>
      raw is Map ? Map<String, dynamic>.from(raw) : null;
}
