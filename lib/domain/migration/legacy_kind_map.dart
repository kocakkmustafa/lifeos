/// Eski depo tipleri → çekirdek tür eşleme tablosu (YENİ-14a, göç M0;
/// Referans Kaydı LIFE-101 açık soru 3).
///
/// SAF ve `const`: hiçbir depoyu açmaz, hiçbir veri taşımaz. Dönüştürücüler
/// YENİ-14b, geri doldurma ve yazar geçişi LIFE-099 sonrasıdır. Hedef `kind`
/// değerleri `lib/domain/registry/kind_registry.dart` sözlüğünden gelir; tür
/// eklenmez, eksik tür gerekiyorsa giriş `needsDecision` olur.
///
/// Kaynak envanteri testle kilitlidir (`legacy_kind_map_test.dart`): kaynak
/// ağacındaki her `@HiveType` sınıfı/enum'u ve her Drift tablo sınıfı tabloda
/// TAM bir kez bulunur; fazla ya da eksik giriş testi düşürür.
library;

import 'package:lifeos/domain/registry/kind_registry.dart';

/// Eski verinin yaşadığı depo.
enum LegacyStore {
  /// `@HiveType` sınıfı ya da enum'u (ad = Dart tip adı).
  hive,

  /// Drift tablo sınıfı (AppDatabase ve BrainDatabase; ad = tablo sınıfı).
  drift,

  /// Brain `CellFamily` değeri (ad = enum değeri; Drift `Cells.family`).
  brain,
}

/// Bir girdinin sonucu.
enum LegacyOutcome {
  /// Bir çekirdek türe eşlenir (`kind` dolu).
  mapped,

  /// Kayıt değil: ayar, önbellek, türetilmiş ya da yeniden hesaplanır.
  excluded,

  /// Eşleme belirsiz; Yönetim/Üst kararı gerekir (uydurma yok).
  needsDecision,
}

class LegacyKindEntry {
  final LegacyStore store;
  final String name;
  final LegacyOutcome outcome;

  /// Yalnız `mapped` için: `kKindRegistry` anahtarı (8 çekirdek tür).
  final String? kind;

  /// `excluded` gerekçesi, `needsDecision` notu ya da `mapped` ek notu.
  final String note;

  const LegacyKindEntry.mapsTo(
    this.store,
    this.name,
    String this.kind, [
    this.note = '',
  ]) : outcome = LegacyOutcome.mapped;

  const LegacyKindEntry.excluded(this.store, this.name, String reason)
    : outcome = LegacyOutcome.excluded,
      kind = null,
      note = reason;

  const LegacyKindEntry.needsDecision(this.store, this.name, String not)
    : outcome = LegacyOutcome.needsDecision,
      kind = null,
      note = not;
}

const LegacyStore _h = LegacyStore.hive;
const LegacyStore _d = LegacyStore.drift;
const LegacyStore _b = LegacyStore.brain;

const String _settings = 'ayar/profil; kayıt değil';
const String _derived = 'türetilmiş; kaynak günlüklerden yeniden hesaplanır';
const String _enumField = 'enum; bağımsız kayıt değil, alan değeri';
const String _writeJournal =
    'LIFE-099 yazma kapısı işlem günlüğü; yalnız yerel, kayıt değil';

const List<LegacyKindEntry> kLegacyKindMap = [
  // ---- Hive: today/domain/models/daily_models.dart ----
  LegacyKindEntry.needsDecision(
    _h,
    'DailySummary',
    'günlük kapsayıcı; TrackedValue.manual kullanıcı girdisi taşıyabilir, '
        'kalıcı kutusu ve yeniden hesap sınırı doğrulanmadı',
  ),
  LegacyKindEntry.needsDecision(
    _h,
    'TrackedValue',
    'manual/auto/ai üçlü değer; tek ölçüm değil, kaynak ayrımı kararı gerekir',
  ),
  LegacyKindEntry.excluded(_h, 'ComputedStress', _derived),
  LegacyKindEntry.excluded(_h, 'StressFactor', _derived),
  LegacyKindEntry.needsDecision(
    _h,
    'DailyHealthData',
    'karma günlük sağlık kapsayıcısı (ölçüm + olay + hedef); bölünme kararı',
  ),
  LegacyKindEntry.mapsTo(_h, 'DailyMeal', kKindEvent, 'öğün (isCompleted)'),
  LegacyKindEntry.needsDecision(
    _h,
    'WorkoutExercise',
    'program kalemi mi yapılmış set mi belirsiz',
  ),
  LegacyKindEntry.mapsTo(_h, 'DailyMed', kKindEvent, 'ilaç alındı (takenAt)'),
  LegacyKindEntry.excluded(_h, 'DailyEducationData', _derived),
  LegacyKindEntry.mapsTo(_h, 'DailyTask', kKindIntent),
  LegacyKindEntry.excluded(_h, 'DailyFinanceData', _derived),
  LegacyKindEntry.needsDecision(
    _h,
    'DailyLifeData',
    'alignmentScore türetilmiş, aiComment çıkarım olabilir; ayrım kararı',
  ),
  // ---- Hive: education/models/education_models.dart ----
  LegacyKindEntry.excluded(_h, 'CoursePriority', _enumField),
  LegacyKindEntry.excluded(_h, 'TaskStatus', _enumField),
  LegacyKindEntry.excluded(_h, 'SkillMasteryLevel', _enumField),
  LegacyKindEntry.needsDecision(
    _h,
    'SkillNode',
    'beceri grafiği düğümü; 8 türde karşılığı yok (tür eklenmez)',
  ),
  LegacyKindEntry.mapsTo(_h, 'EducationTask', kKindIntent),
  LegacyKindEntry.needsDecision(
    _h,
    'EducationLesson',
    'müfredat yapısı; 8 türde karşılığı yok',
  ),
  LegacyKindEntry.needsDecision(
    _h,
    'EducationModule',
    'müfredat yapısı; 8 türde karşılığı yok',
  ),
  LegacyKindEntry.needsDecision(
    _h,
    'EducationCourse',
    'ders tanımı: intent mi asset mi belirsiz',
  ),
  LegacyKindEntry.mapsTo(_h, 'FocusSession', kKindEvent, 'süre = durationMs'),
  LegacyKindEntry.excluded(_h, 'EducationDailySnapshot', _derived),
  LegacyKindEntry.mapsTo(_h, 'PlannedScheduleItem', kKindIntent),
  // ---- Hive: education/data/models ----
  LegacyKindEntry.mapsTo(_h, 'GrowthRecommendationModel', kKindInference),
  LegacyKindEntry.mapsTo(_h, 'SkillMetricModel', kKindMeasurement),
  LegacyKindEntry.needsDecision(
    _h,
    'GrowthProfileModel',
    'profil mi türetilmiş özet mi belirsiz',
  ),

  // ---- Drift: AppDatabase ----
  LegacyKindEntry.excluded(_d, 'UserProfiles', _settings),
  LegacyKindEntry.excluded(_d, 'AppSettings', 'ayar'),
  LegacyKindEntry.excluded(_d, 'OnboardingStates', 'ilk kurulum durumu; ayar'),
  LegacyKindEntry.excluded(_d, 'TodayCardConfigs', 'arayüz yapılandırması'),
  LegacyKindEntry.needsDecision(
    _d,
    'HealthProfiles',
    'bmr/tdee türetilmiş, goalType niyet olabilir; ayrım kararı',
  ),
  LegacyKindEntry.needsDecision(
    _d,
    'WorkoutPrograms',
    'program şablonu; 8 türde karşılığı yok',
  ),
  LegacyKindEntry.needsDecision(
    _d,
    'WorkoutExercises',
    'program kalemi şablonu; 8 türde karşılığı yok',
  ),
  LegacyKindEntry.mapsTo(_d, 'DietTargets', kKindIntent, 'hedef'),
  LegacyKindEntry.mapsTo(_d, 'HydrationTargets', kKindIntent, 'hedef'),
  LegacyKindEntry.mapsTo(_d, 'SleepTargets', kKindIntent, 'hedef'),
  LegacyKindEntry.needsDecision(
    _d,
    'SupplementLists',
    'takviye listesi: intent mi asset mi belirsiz',
  ),
  LegacyKindEntry.mapsTo(_d, 'HealthDailyLogs', kKindMeasurement),
  LegacyKindEntry.needsDecision(
    _d,
    'EducationProfiles',
    'weeklyTargetHours niyet olabilir; profil mi hedef mi belirsiz',
  ),
  LegacyKindEntry.needsDecision(
    _d,
    'Courses',
    'ders tanımı: intent mi asset mi belirsiz',
  ),
  LegacyKindEntry.needsDecision(
    _d,
    'StudyPrograms',
    'çalışma programı şablonu; 8 türde karşılığı yok',
  ),
  LegacyKindEntry.mapsTo(_d, 'StudyDailyLogs', kKindEvent, 'çalışma süresi'),
  LegacyKindEntry.needsDecision(
    _d,
    'FinanceProfiles',
    'aylık gelir/gider ayarı mı ölçüm mü belirsiz; riskProfile ayar',
  ),
  LegacyKindEntry.mapsTo(_d, 'Assets', kKindAsset),
  LegacyKindEntry.mapsTo(
    _d,
    'FinanceTransactions',
    kKindMovement,
    'amount real → amountMinor i64 ve currency göçte türetilir (Referans §7)',
  ),
  LegacyKindEntry.needsDecision(
    _d,
    'PortfolioSnapshots',
    'anlık görüntü: measurement mi türetilmiş mi belirsiz',
  ),
  LegacyKindEntry.mapsTo(_d, 'FinanceBudgets', kKindIntent, 'bütçe hedefi'),
  LegacyKindEntry.mapsTo(_d, 'FinanceGoals', kKindIntent),
  LegacyKindEntry.needsDecision(
    _d,
    'Subscriptions',
    'tekrarlı ödeme: intent mi asset mi movement şablonu mu belirsiz',
  ),
  LegacyKindEntry.mapsTo(_d, 'PhysicalAssets', kKindAsset),
  LegacyKindEntry.mapsTo(_d, 'AssetMaintenanceRecords', kKindEvent, 'bakım'),
  LegacyKindEntry.mapsTo(_d, 'AssetReminders', kKindIntent, 'hatırlatıcı'),
  LegacyKindEntry.needsDecision(
    _d,
    'LifeProfiles',
    'lifeScore türetilmiş, kimlik metinleri anı olabilir; ayrım kararı',
  ),
  LegacyKindEntry.mapsTo(_d, 'LongTermGoals', kKindIntent),
  LegacyKindEntry.mapsTo(_d, 'GoalProgressLogs', kKindMeasurement),
  LegacyKindEntry.needsDecision(
    _d,
    'DailyAlignmentLogs',
    'öz-puan kullanıcı girdisi olabilir, genel skor türetilmiş; ayrım kararı',
  ),
  LegacyKindEntry.mapsTo(_d, 'Routines', kKindIntent),
  LegacyKindEntry.mapsTo(_d, 'RoutineLogs', kKindEvent),
  LegacyKindEntry.needsDecision(
    _d,
    'Programs',
    'çok günlü program şablonu; 8 türde karşılığı yok',
  ),
  LegacyKindEntry.needsDecision(
    _d,
    'ProgramDays',
    'program günü şablonu; 8 türde karşılığı yok',
  ),
  LegacyKindEntry.mapsTo(
    _d,
    'ProgramEnrollments',
    kKindIntent,
    'kayıt/ilerleme',
  ),
  LegacyKindEntry.needsDecision(
    _d,
    'DailyEntries',
    'içeriği doğrulanmadı; hangi türe gittiği belirsiz',
  ),
  LegacyKindEntry.excluded(_d, 'LegacyWeeklySummaries', _derived),
  LegacyKindEntry.excluded(_d, 'LegacyMonthlySummaries', _derived),
  LegacyKindEntry.needsDecision(
    _d,
    'DailyStatus',
    'günlük durum; kaynak/türetilmiş ayrımı doğrulanmadı',
  ),
  LegacyKindEntry.excluded(_d, 'WeeklySummaries', _derived),
  LegacyKindEntry.excluded(_d, 'MonthlySummaries', _derived),
  LegacyKindEntry.excluded(_d, 'AlignmentDays', _derived),
  LegacyKindEntry.mapsTo(
    _d,
    'CaptureCandidates',
    kKindInference,
    'sourceText/rawText ayrıca capture_input olarak korunur',
  ),
  LegacyKindEntry.mapsTo(_d, 'PendingCaptureDrafts', kKindInference),
  LegacyKindEntry.excluded(_d, 'WriteJournals', _writeJournal),
  LegacyKindEntry.excluded(_d, 'WriteJournalSteps', _writeJournal),

  // ---- Drift: BrainDatabase ----
  LegacyKindEntry.mapsTo(
    _d,
    'Cells',
    kKindMemory,
    'Referans §7; aile ayrımı için brain satırlarına bak',
  ),
  LegacyKindEntry.mapsTo(_d, 'Edges', kKindMemory, 'ilişki = relatedIds'),
  LegacyKindEntry.excluded(
    _d,
    'Vectors',
    'gömme önbelleği; yeniden hesaplanır',
  ),

  // ---- Brain: Cells.family ----
  LegacyKindEntry.mapsTo(_b, 'event', kKindEvent),
  LegacyKindEntry.mapsTo(_b, 'measurement', kKindMeasurement),
  LegacyKindEntry.needsDecision(
    _b,
    'entity',
    'araç/hisse/hastalık/alerji/ilaç/hesap karışık; yalnız bir kısmı asset',
  ),
  LegacyKindEntry.needsDecision(
    _b,
    'concept',
    'ruh hali/etiket/konum karışık; memory mi measurement mı belirsiz',
  ),
  LegacyKindEntry.mapsTo(_b, 'goal', kKindIntent),
  LegacyKindEntry.mapsTo(_b, 'inference', kKindInference),
];

/// (depo, ad) için giriş; yoksa null.
LegacyKindEntry? lookupLegacyKind(LegacyStore store, String name) {
  for (final e in kLegacyKindMap) {
    if (e.store == store && e.name == name) return e;
  }
  return null;
}
