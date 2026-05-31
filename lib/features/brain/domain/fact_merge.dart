/// LifeOS v2 "beyin" — gerçek (fact) birleştirme motoru.
///
/// SAF Dart: yalnız `dart:core` + `cell.dart`'tan [Provenance]. Hiçbir
/// Flutter/data/Drift importu YOK.
///
/// Bu motor mutabakat (reconciliation) motorunun TERSİDİR: orada aynı türden
/// olaylar TOPLANIR (su, kalori, adım). Burada ise gerçek TOPLANAMAZ — tek bir
/// geçerli değer vardır (güncel kilo, kan grubu, güncel diyet). Birden çok
/// gözlem geldiğinde "survivorship" (hayatta kalan kazanır) mantığı uygulanır:
/// en yüksek yetkili kaynak galip gelir, eşitlikte en güncel tarih seçilir.
library;

import 'package:lifeos/features/brain/domain/cell.dart' show Provenance;

/// Tek bir gerçek gözlemi: bir değer + kökeni + gözlem anı.
///
/// [value] türsüzdür (`Object?`): kilo için `double`, kan grubu için `String`,
/// diyet için bir etiket olabilir — motor değeri yorumlamaz, yalnız taşır.
class FactObservation {
  /// Gözlemlenen ham değer (kilo, kan grubu, diyet adı...). Null olabilir.
  final Object? value;

  /// Bu değerin nereden geldiği — yetki sırasını belirler.
  final Provenance provenance;

  /// Gözlemin geçerli olduğu an (eşit yetkide en GEÇ olan kazanır).
  final DateTime at;

  const FactObservation({
    required this.value,
    required this.provenance,
    required this.at,
  });
}

/// [Provenance] için sayısal yetki ağırlığı (büyük = daha güvenilir).
///
/// userStated=4 > apiFetched=3 > aiInferred=2 > deterministic=1.
int _authority(Provenance p) {
  switch (p) {
    case Provenance.userStated:
      return 4;
    case Provenance.apiFetched:
      return 3;
    case Provenance.aiInferred:
      return 2;
    case Provenance.deterministic:
      return 1;
  }
}

/// Toplanamaz gerçekler için survivorship birleştirme.
///
/// Verilen gözlemler arasından TEK bir geçerli gözlemi seçer:
/// 1. En yüksek yetkili kaynak kazanır (manuel beyan > API > AI > deterministik).
/// 2. Yetki eşitse en GEÇ tarihli ([FactObservation.at]) gözlem kazanır.
///
/// Liste boşsa `null` döner. Tek eleman varsa o elemanı döner. Hiçbir değer
/// TOPLANMAZ — bu mutabakat motorunun bilinçli tersidir.
FactObservation? mergeFacts(List<FactObservation> obs) {
  if (obs.isEmpty) return null;

  FactObservation winner = obs.first;
  int winnerAuthority = _authority(winner.provenance);

  for (var i = 1; i < obs.length; i++) {
    final candidate = obs[i];
    final candidateAuthority = _authority(candidate.provenance);

    // Daha yüksek yetki koşulsuz kazanır.
    if (candidateAuthority > winnerAuthority) {
      winner = candidate;
      winnerAuthority = candidateAuthority;
      continue;
    }

    // Eşit yetkide en geç tarih kazanır (kesin eşitlikte ilk gelen korunur).
    if (candidateAuthority == winnerAuthority &&
        candidate.at.isAfter(winner.at)) {
      winner = candidate;
      winnerAuthority = candidateAuthority;
    }
  }

  return winner;
}
