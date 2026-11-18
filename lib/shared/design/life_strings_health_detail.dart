// LIFE-UI-04 — Sağlık ayrıntı ekranları (kan tahlili, toparlanma, stres ve
// zihin, zaman çizelgesi, analiz, Programın) ortak metinleri.
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek (life_strings.dart ile aynı desen).
// life_strings.dart'a dokunulmaz; bu dosya yalnız sağlık ayrıntı alanına aittir.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsHealthDetail on LifeStrings {
  String _t(String t, String e) => tr ? t : e;

  // Kan tahlili
  String bloodLastTest(String date) =>
      _t('Son tahlil · $date', 'Latest test · $date');
  String get bloodValuesWord => _t('değer', 'values');
  String bloodOutOfRangeCaption(int n) => n == 0
      ? _t(
          'Tüm değerler referans aralığında',
          'All values are within the reference range',
        )
      : _t(
          '$n değer referans aralığının dışında',
          '$n values outside the reference range',
        );
  String get bloodOutOfRangeSection => _t('Aralık dışı', 'Out of range');
  String get bloodOtherSection => _t('Diğer değerler', 'Other values');
  String bloodReference(String low, String high, String unit) =>
      _t('referans $low–$high $unit', 'reference $low–$high $unit');
  String get thisValue => _t('Bu değer', 'This value');
  String get consultTag => _t('Doktora danış', 'Talk to a doctor');
  String get bloodEntryBody => _t(
    'Tahlil değerlerini artık sohbette eklersin. Eklediğin değerler '
        'kan tahlili ekranında listelenir.',
    'You now add blood test values in chat. Added values are listed on '
        'the bloodwork screen.',
  );
  String bloodEntryMarker(String name) =>
      _t('Seçili değer: $name', 'Selected value: $name');

  // Toparlanma
  String get recoveryToday => _t('Toparlanma · bugün', 'Recovery · today');
  String recoveryScoreOf100(String score) => '$score / 100';
  String get factors => _t('Etkenler', 'Factors');
  String get recoveryEmptyBody => _t(
    'Uyku, HRV ya da nabız verisi eklendiğinde toparlanma burada görünür. '
        'Veriyi sohbette ekleyebilirsin.',
    'Recovery appears here once sleep, HRV or heart-rate data is added. '
        'You can add it in chat.',
  );

  // Stres ve zihin
  String get stressDailyEmpty =>
      _t('Henüz stres kaydı yok.', 'No stress entries yet.');

  // Zaman çizelgesi
  String get milestoneLab => _t('Tahlil', 'Lab');
  String get milestoneFitness => _t('Kondisyon', 'Fitness');
  String get milestoneInjury => _t('Sakatlık', 'Injury');
  String get milestoneWeight => _t('Kilo', 'Weight');
  String get milestoneRisk => _t('Risk', 'Risk');
  String get milestoneScreening => _t('Tarama', 'Screening');

  // Analiz
  String get analysisHeroLabel => _t('Analiz · son durum', 'Analysis · latest');
  String analysisHeroCaption(int perf, int def) => _t(
    '$perf performans · $def beslenme ve metabolik',
    '$perf performance · $def nutrition and metabolic',
  );
  String get analysisCountWord => _t('içgörü', 'insights');
  String get severityAlert => _t('Uyarı', 'Alert');
  String get severityWarning => _t('Dikkat', 'Attention');
  String get severityNudge => _t('Öneri', 'Suggestion');
  String get severityInfo => _t('Bilgi', 'Info');

  // Programın
  String get programTrainingTab => _t('Antrenman', 'Training');
  String get programNutritionTab => _t('Beslenme', 'Nutrition');
  String get programMedsTab => _t('İlaç', 'Meds');
  String get programRoutineTab => _t('Rutin', 'Routine');
  String get programChange =>
      _t('Programı sohbette değiştir', 'Change the program in chat');
  String get programReadOnlyNote => _t(
    'Bu ekran kayıtlı programını gösterir; ekleme ve değişiklik sohbette yapılır.',
    'This screen shows your saved program; additions and changes are made in chat.',
  );
  String get programActive => _t('Etkin', 'Active');
  String get programPaused => _t('Duraklatıldı', 'Paused');
}
