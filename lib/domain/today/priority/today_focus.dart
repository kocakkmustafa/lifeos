import 'package:lifeos/domain/capture/capture_candidate.dart';

/// LIFE-P0-04b — kullanıcıya görünen "Bugün odak alanları". Yalnız üç tür:
/// fatura, randevu, garanti. Başka tür eklenmez (ADR-0005).
///
/// Boş küme = "genel sıralama": Bugün hiçbir türü öne çıkarmaz.
enum TodayFocusArea {
  bills('bill', CandidateKind.bill),
  appointments('appointment', CandidateKind.appointment),
  warranties('warranty', CandidateKind.warranty);

  const TodayFocusArea(this.storageId, this.kind);

  /// Diskte duran kararlı kimlik (enum adı değişse de bozulmaz).
  final String storageId;

  /// Sıralayıcının `focusKinds` parametresine giden aday türü.
  final CandidateKind kind;

  static TodayFocusArea? fromStorageId(Object? id) {
    for (final area in values) {
      if (area.storageId == id) return area;
    }
    return null;
  }
}

/// Seçilen alanlardan sıralayıcının odak türü kümesi. Boş girdi → boş küme.
Set<CandidateKind> focusKindsFromAreas(Set<TodayFocusArea> areas) => {
  for (final area in areas) area.kind,
};

/// Diskten gelen ham değeri güvenle çözer: liste değilse ya da bilinmeyen
/// kimlik içeriyorsa o kısım yok sayılır; eski kayıtta alan yoksa (null) boş.
Set<TodayFocusArea> decodeTodayFocusAreas(Object? raw) {
  if (raw is! List) return const {};
  return {for (final id in raw) ?TodayFocusArea.fromStorageId(id)};
}

/// Kararlı sırayla (enum sırası) saklanacak kimlik listesi.
List<String> encodeTodayFocusAreas(Set<TodayFocusArea> areas) => [
  for (final area in TodayFocusArea.values)
    if (areas.contains(area)) area.storageId,
];

/// Odak alanı tercihinin saklama arayüzü. Uygulama sahip kapsamlıdır: hesap
/// değişince başka sahibin tercihi görünmez, veri silinince tercih de silinir.
abstract interface class TodayFocusStore {
  /// Kayıt yoksa ya da okunamazsa boş küme.
  Future<Set<TodayFocusArea>> read();

  /// Boş küme, kaydı tamamen kaldırır.
  Future<void> write(Set<TodayFocusArea> areas);
}
