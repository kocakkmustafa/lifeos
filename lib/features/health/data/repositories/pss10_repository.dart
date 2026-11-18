// LIFE-UI-08d — PSS-10 sonucunun KALICI deposu (Hive healthV2CacheBox).
//
// HealthRepositoryV2.saveMoodRecord kalıbı: listeyi oku → değiştir → yaz. Kayıt
// `healthV2CacheBox` içinde olduğundan hesap silme (HiveService.wipeAllDeviceBoxes,
// DEL-02) kapsamındadır. Soyut HealthRepositoryV2'ye eklenmedi: o arayüzü
// uygulayan test sahteleri bozulmasın diye ayrı küçük depo.
import 'package:lifeos/core/storage/hive_service.dart' as hive;
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';

class Pss10Repository {
  Pss10Repository();

  static const storageKey = 'pss10_list';
  final _lifetime = PrivateDataLifetime();

  /// Kayıtlı sonuçlar, tarihe göre artan. Bozuk kayıt atlanır; kutu açık
  /// değilse boş döner (okuma yolu hiçbir zaman fırlatmaz).
  Future<List<PSS10Result>> getAll() async {
    try {
      _lifetime.checkCurrent();
      final cached = hive.HiveService.healthV2CacheBox.get(storageKey);
      final list = cached?['list'];
      if (list is! List) return [];
      final out = <PSS10Result>[];
      for (final e in list) {
        try {
          final r = PSS10Result.fromJson(Map<String, dynamic>.from(e as Map));
          if (r.responses.length == PSS10Questions.itemCount) out.add(r);
        } catch (_) {}
      }
      out.sort((a, b) => a.date.compareTo(b.date));
      return out;
    } catch (_) {
      return [];
    }
  }

  Future<PSS10Result?> latest() async {
    final all = await getAll();
    return all.isEmpty ? null : all.last;
  }

  /// Aynı `id` ikinci kez yazılırsa üzerine yazar (çift onay çift kayıt üretmez).
  /// Yazılamazsa FIRLATIR; çağıran "yazılmadı" der.
  Future<void> save(PSS10Result result) async {
    final box = hive.HiveService.healthV2CacheBox;
    final raw = <Map<String, dynamic>>[];
    final cached = box.get(storageKey);
    final list = cached?['list'];
    if (cached != null && list is! List) {
      throw StateError('pss10_list bozuk; üzerine yazılmadı.');
    }
    if (list is List) {
      for (final e in list) {
        // getAll gibi toleranslı: Map olmayan öğe atlanır.
        if (e is! Map) continue;
        final m = Map<String, dynamic>.from(e);
        if (m['id'] != result.id) raw.add(m);
      }
    }
    raw.add(result.toJson());
    await _lifetime.run(() => box.put(storageKey, {'list': raw}));
  }
}
