import 'package:lifeos/features/brain/domain/cell.dart';

/// İlk açılış anketinin yapılandırılmış cevapları → beyni TOHUMLAR.
///
/// "Başta sorduğumuz anketler + kullanıcının verdiği bilgilerle kullanıcıya
/// özel bir beyin" — bu sınıf o ilk profili (hastalık/alerji/ilaç + şu-anki-ben
/// + hayalimdeki-ben + hedefler) hücrelere çevirir. Hepsi `userStated`.
class OnboardingAnswers {
  final List<String> diseases;
  final List<String> allergies;
  final List<String> medications;
  final List<String> supplements;

  /// "Şu anki ben" — mevcut durumun serbest anlatımı.
  final String? currentSelf;

  /// "Hayalimdeki ben" — olmak istenen.
  final String? dreamSelf;

  /// Kullanıcının beyan ettiği hedefler (somut veya soyut).
  final List<String> goals;

  const OnboardingAnswers({
    this.diseases = const [],
    this.allergies = const [],
    this.medications = const [],
    this.supplements = const [],
    this.currentSelf,
    this.dreamSelf,
    this.goals = const [],
  });

  bool get isEmpty =>
      diseases.isEmpty &&
      allergies.isEmpty &&
      medications.isEmpty &&
      supplements.isEmpty &&
      (currentSelf == null || currentSelf!.trim().isEmpty) &&
      (dreamSelf == null || dreamSelf!.trim().isEmpty) &&
      goals.isEmpty;
}

/// PURE: anket cevaplarını beyin hücrelerine çevirir (deterministik). Üst katman
/// bunları repo'ya upsert eder + (AI varsa) embed/indeksler.
List<Cell> seedFromOnboarding(OnboardingAnswers a, {required DateTime now}) {
  final cells = <Cell>[];

  Cell entity(String kind, LifeDomain domain, String label, int i) => Cell(
    id: 'onb:$kind:$i',
    family: CellFamily.entity,
    domain: domain,
    kind: kind,
    label: label,
    occurredAt: now,
    recordedAt: now,
    provenance: Provenance.userStated,
  );

  // Sağlık varlıkları: hastalık / alerji / ilaç / takviye.
  void addAll(List<String> items, String kind) {
    var i = 0;
    for (final raw in items) {
      final label = raw.trim();
      if (label.isEmpty) continue;
      cells.add(entity(kind, LifeDomain.health, label, i++));
    }
  }

  addAll(a.diseases, 'disease');
  addAll(a.allergies, 'allergy');
  addAll(a.medications, 'medication');
  addAll(a.supplements, 'supplement');

  // Kimlik kavramları: şu-anki-ben / hayalimdeki-ben.
  if (a.currentSelf != null && a.currentSelf!.trim().isNotEmpty) {
    cells.add(
      Cell(
        id: 'onb:current_self',
        family: CellFamily.concept,
        domain: LifeDomain.life,
        kind: 'current_self',
        label: a.currentSelf!.trim(),
        occurredAt: now,
        recordedAt: now,
        provenance: Provenance.userStated,
      ),
    );
  }
  if (a.dreamSelf != null && a.dreamSelf!.trim().isNotEmpty) {
    cells.add(
      Cell(
        id: 'onb:dream_self',
        family: CellFamily.concept,
        domain: LifeDomain.life,
        kind: 'dream_self',
        label: a.dreamSelf!.trim(),
        occurredAt: now,
        recordedAt: now,
        provenance: Provenance.userStated,
      ),
    );
  }

  // Beyan edilen hedefler → goal hücreleri (somut/soyut ayrımı sonra AI'la).
  var gi = 0;
  for (final raw in a.goals) {
    final label = raw.trim();
    if (label.isEmpty) continue;
    cells.add(
      Cell(
        id: 'onb:goal:${gi++}',
        family: CellFamily.goal,
        domain: LifeDomain.life,
        kind: 'stated_goal',
        label: label,
        occurredAt: now,
        recordedAt: now,
        provenance: Provenance.userStated,
      ),
    );
  }

  return cells;
}
