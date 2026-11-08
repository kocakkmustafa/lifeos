import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';

/// [TodayFocusStore]: sahip kapsamlı Hive `app_meta` dilimi (`scopes[<sahip>]`).
///
/// Bu dilim `HiveService.clearAllUserData` içinde sahip için tamamen silinir
/// ("verilerimi sil" / hesap silme akışı); hesap değişince başka sahibin
/// tercihi okunmaz. Yeni Drift şeması yok; ağ yok.
class HiveTodayFocusStore implements TodayFocusStore {
  const HiveTodayFocusStore();

  static const metaKey = 'todayFocusAreas';

  @override
  Future<Set<TodayFocusArea>> read() async {
    try {
      return decodeTodayFocusAreas(HiveService.readScopedMeta()[metaKey]);
    } on Object {
      return const {};
    }
  }

  @override
  Future<void> write(Set<TodayFocusArea> areas) async {
    final meta = HiveService.readScopedMeta();
    if (areas.isEmpty) {
      meta.remove(metaKey);
    } else {
      meta[metaKey] = encodeTodayFocusAreas(areas);
    }
    await HiveService.writeScopedMeta(meta);
    if (decodeTodayFocusAreas(HiveService.readScopedMeta()[metaKey]).length !=
        areas.length) {
      throw StateError('Today focus areas were not saved');
    }
  }
}
