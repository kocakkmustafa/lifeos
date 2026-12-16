import 'package:lifeos/core/models/identity_models.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

/// İlk-açılış kimlik profilini ([UserIdentity]) → beyin hücrelerine TOHUMLAR.
///
/// Denetim bulgusu: zengin onboarding (yaş/cinsiyet/boy/kilo/uyku/ilaç/aktivite)
/// Hive'a yazılıyordu ama beyne HİÇ ulaşmıyordu → beyin demografiye kördü
/// (yaşa-uygun doz/eşik, kalori/HR hedefi imkansızdı). Bu SAF eşleyici o boşluğu
/// kapatır: [seedFromOnboarding] ile aynı desen (hepsi `userStated`, kararlı id).
///
/// SAF domain: yalnız identity modeli + brain cell importu. Üst katman upsert +
/// (AI varsa) index eder. Kararlı `idn:<kind>` id'leri → idempotent (yeniden
/// tohumlama güvenli, üzerine yazar).
List<Cell> seedCellsFromIdentity(UserIdentity id, {required DateTime now}) {
  final cells = <Cell>[];

  Cell make({
    required String idStr,
    required CellFamily family,
    required LifeDomain domain,
    required String kind,
    required String label,
    Map<String, Object?> data = const {},
  }) => Cell(
    id: 'idn:$idStr',
    family: family,
    domain: domain,
    kind: kind,
    label: label,
    occurredAt: now,
    recordedAt: now,
    provenance: Provenance.userStated,
    data: data,
  );

  // ── Demografi / biyometri (beynin EN ÇOK ihtiyaç duyduğu, daha önce HİÇ
  //    ulaşmayan veri) ────────────────────────────────────────────────────
  final bio = id.biometrics;
  if (bio.age > 0) {
    cells.add(
      make(
        idStr: 'age',
        family: CellFamily.concept,
        domain: LifeDomain.health,
        kind: 'age',
        label: '${bio.age} yaşında',
        data: {'value': bio.age},
      ),
    );
  }
  if (bio.gender.trim().isNotEmpty) {
    cells.add(
      make(
        idStr: 'sex',
        family: CellFamily.concept,
        domain: LifeDomain.health,
        kind: 'sex',
        label: bio.gender.trim(),
        data: {'value': bio.gender.trim()},
      ),
    );
  }
  if (bio.height > 0) {
    cells.add(
      make(
        idStr: 'height',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: 'height',
        label: 'Boy',
        data: {'value': bio.height, 'unit': 'cm'},
      ),
    );
  }
  if (bio.weight > 0) {
    cells.add(
      make(
        idStr: 'weight',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: 'weight',
        label: 'Kilo',
        data: {'value': bio.weight, 'unit': 'kg'},
      ),
    );
  }

  // ── Sağlık varlıkları (kullanıcı brain-anketini açmasa da onboarding'den
  //    gelir → beyin hastalık/ilaç/alerjiyi bilir) ──────────────────────────
  void addAll(List<String> items, String kind) {
    var i = 0;
    for (final raw in items) {
      final label = raw.trim();
      if (label.isEmpty) continue;
      cells.add(
        make(
          idStr: '$kind:${i++}',
          family: CellFamily.entity,
          domain: LifeDomain.health,
          kind: kind,
          label: label,
        ),
      );
    }
  }

  addAll(id.health.conditions, 'disease');
  addAll(id.health.medications, 'medication');
  addAll(id.health.supplements, 'supplement');
  addAll(id.health.allergies, 'allergy');

  // ── Uyku temeli + aktivite + hedef (alanlar-arası akıl yürütme girdileri) ──
  if (id.sleep.targetSleepHours > 0) {
    cells.add(
      make(
        idStr: 'sleep_target',
        family: CellFamily.concept,
        domain: LifeDomain.health,
        kind: 'sleep_target',
        label: 'Hedef uyku: ${id.sleep.targetSleepHours} saat',
        data: {'value': id.sleep.targetSleepHours, 'unit': 'saat'},
      ),
    );
  }
  cells.add(
    make(
      idStr: 'activity_level',
      family: CellFamily.concept,
      domain: LifeDomain.health,
      kind: 'activity_level',
      label: id.fitness.activityLevel.name,
      data: {'value': id.fitness.activityLevel.name},
    ),
  );
  cells.add(
    make(
      idStr: 'fitness_goal',
      family: CellFamily.goal,
      domain: LifeDomain.health,
      kind: 'fitness_goal',
      label: id.fitness.goalType.name,
      data: {'value': id.fitness.goalType.name},
    ),
  );

  // ── Türetilmiş kalori hedefi (bağlam) ──────────────────────────────────
  if (id.calculatedTargets.dailyCalories > 0) {
    cells.add(
      make(
        idStr: 'calorie_target',
        family: CellFamily.concept,
        domain: LifeDomain.health,
        kind: 'calorie_target',
        label:
            'Günlük kalori hedefi: ${id.calculatedTargets.dailyCalories} kcal',
        data: {
          'value': id.calculatedTargets.dailyCalories,
          'protein': id.calculatedTargets.proteinGrams,
          'unit': 'kcal',
        },
      ),
    );
  }

  return cells;
}
