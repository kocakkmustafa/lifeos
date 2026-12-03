import 'package:lifeos/core/storage/hive_service.dart';

/// Taşıma geri yüklemesi "bu telefonda zaten veri var" diye reddedildiğinde,
/// HANGİ tablo/kutu/anahtar ADININ "dolu" hükmünü doğurduğunu uygulamanın
/// mevcut tanılama günlüğüne (`HiveService.appendLog`) yazar (LIFE-226 kararı
/// (c)). Yalnız AD yazılır; satır, kutu ya da anahtar DEĞERİ asla: ad listesi
/// kod sabitlerinden gelir, kapsam (hesap) kimliği bile `scopes.*` olarak
/// maskelenir. Günlük kutusu (`app_health_logs`) sistem kutusudur; buraya
/// yazmak sonraki denetimde yerel veriyi "dolu" yapmaz.
abstract final class TransferRefusalLog {
  /// Günlük girdisi. [names] boşsa null (yazılacak bir şey yok).
  static Map<String, dynamic>? entry(List<String> names, {DateTime? at}) {
    if (names.isEmpty) return null;
    return {
      'level': 'warn',
      'tag': 'transfer',
      'message': 'restore refused: local data counted as full',
      'timestamp': (at ?? DateTime.now()).toIso8601String(),
      'data': {'because': List<String>.unmodifiable(names)},
    };
  }

  /// Varsayılan alıcı: günlük hiçbir zaman geri yüklemenin sonucunu bozmaz.
  static Future<void> write(List<String> names) async {
    try {
      final e = entry(names);
      if (e != null) await HiveService.appendLog(e);
    } catch (_) {}
  }
}
