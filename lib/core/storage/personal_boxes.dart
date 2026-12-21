import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';

/// YENİ-10 dilim 2: kişisel Hive kutuları şifreli deftere alınır.
///
/// Göçü yeni bir toplu işlem YAPMAZ; `EncryptedBoxOpener` defteri yapar
/// (kutu başına durum: copying → promoting → true). Düz kaynak ancak şifreli
/// kopya diskten geri okunup içerik eşitliği doğrulandıktan SONRA silinir;
/// yarıda kesilen göç sonraki açılışta güvenle sürer. "Şifreli dene, olmazsa
/// düzden göç" YOK (Hive CE yanlış anahtarla açılan kutuyu sessizce siler).
///
/// Taşınan kutuların hepsi `HiveService.init` içinde, anahtar hazır olduktan
/// sonra açılır; hiçbiri anahtar hazır olmadan eşzamanlı okunmaz.
class PersonalBoxes {
  /// Deletes only [scope]'s `<scope>::` keys of [name] (encrypted opener).
  /// A box that is neither open nor on disk is skipped (0).
  static Future<int> deleteScopeKeys(String name, String scope) async {
    if (!Hive.isBoxOpen(name) && !await Hive.boxExists(name)) return 0;
    return ScopeKeyMove.deleteScope(await open(name), scope);
  }

  /// Deletes the unscoped legacy rows of [name] (key == the row's `id`).
  /// A box that is neither open nor on disk is skipped (0).
  static Future<int> deleteLegacyRows(String name) async {
    if (!Hive.isBoxOpen(name) && !await Hive.boxExists(name)) return 0;
    final box = await open(name);
    final keys = [
      for (final key in box.keys)
        if (key is String && box.get(key)?['id'] == key) key,
    ];
    await box.deleteAll(keys);
    // Erasure: the deleted rows must not linger in the append-only file.
    if (keys.isNotEmpty) await box.compact();
    return keys.length;
  }

  PersonalBoxes._();

  /// `HiveService._openAllBoxes` içinde açılan `Box<Map>` kutuları.
  static const Set<String> names = {
    'lifeos_categories',
    'lifeos_category_plans',
    'lifeos_lifestyle',
    'weekly_insights',
    'streak_day_statuses',
    'streak_user_status',
    'onboarding_flags',
  };

  /// Eski günlük kutusu; `_openAllBoxes` açmaz, yalnız diskte düz dosya kalmış
  /// olabilir.
  static const String legacyDaily = 'lifeos_daily';

  static bool covers(String name) => names.contains(name);

  static Future<Box<Map>> open(String name) =>
      EncryptedBoxOpener.open<Map>(name);

  /// Diskte eski `lifeos_daily` varsa şifreli deftere taşır; yoksa kutu
  /// yaratılmaz. Çağıran anahtarın hazır olduğunu denetler.
  static Future<void> migrateLegacyDaily() async {
    if (!await Hive.boxExists(legacyDaily)) return;
    await open(legacyDaily);
  }
}
