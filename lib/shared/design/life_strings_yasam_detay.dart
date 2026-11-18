// LIFE-UI-04 — Yaşam ayrıntı ekranları (şükran, meditasyon, nefes, yaşam
// tarzı, karakter, vizyon, proje, özgürlük, şablon kütüphanesi) metinleri.
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek. Kaynak: tuval Yasam5..Yasam9.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsYasamDetay on LifeStrings {
  String _y(String t, String e) => tr ? t : e;

  // Şükran
  String get gratitudeScreenTitle => _y('Şükran günlüğü', 'Gratitude journal');
  String get gratitudeWeekLabel => _y('Son 7 gün', 'Last 7 days');
  String gratitudeNoteCount(int n) => _y('$n not', '$n notes');
  String get gratitudeYesterday => _y('Dün', 'Yesterday');
  String get gratitudeEmpty =>
      _y('Henüz şükran notu yok.', 'No gratitude notes yet.');

  // Meditasyon / Nefes
  String get meditationScreenTitle => _y('Meditasyon', 'Meditation');
  String get breathingScreenTitle => _y('Nefes', 'Breathing');

  // Yaşam tarzı
  String get lifestyleActivitiesTitle =>
      _y('Yaşam tarzı', 'Lifestyle activities');
  String get statusTodo => _y('Sırada', 'To do');
  String get statusInProgress => _y('Sürüyor', 'In progress');
  String get statusCompleted => _y('Bitti', 'Done');
  String get statusDropped => _y('Bırakıldı', 'Dropped');
  String get journalNoEntry =>
      _y('Bugün için kayıt yok.', 'No entry for today.');
  String get journalRecent => _y('Son kayıtlar', 'Recent entries');
  String get journalCaffeine => _y('Kafein (fincan)', 'Caffeine (cups)');
  String get journalAlcohol => _y('Alkol (birim)', 'Alcohol (units)');
  String get journalScreen => _y('Ekran süresi', 'Screen time');
  String get journalOutdoor => _y('Dışarıda geçen süre', 'Time outdoors');
  String get journalSocial => _y('Sosyal temas', 'Social contacts');
  String get journalStress => _y('Stres düzeyi', 'Stress level');
  String get journalNotes => _y('Not', 'Note');
  String minutesShort(int m) {
    if (m < 60) return _y('$m dk', '$m min');
    final h = m ~/ 60;
    final r = m % 60;
    return r > 0 ? _y('$h sa $r dk', '${h}h $r min') : _y('$h sa', '${h}h');
  }

  // Karakter / Vizyon / Proje / Özgürlük
  String get characterScreenTitle => _y('Karakter', 'Character');
  String get visionScreenTitle => _y('Vizyon', 'Vision');
  String get visionEmpty =>
      _y('Bu ufuk için henüz vizyon yazılmadı.', 'No vision written yet.');
  String get areaHealth => _y('Sağlık', 'Health');
  String get areaWealth => _y('Para', 'Money');
  String get areaRelationships => _y('İlişkiler', 'Relationships');
  String get areaGrowth => _y('Gelişim', 'Growth');
  String get areaContribution => _y('Katkı', 'Contribution');
  String get areaLifestyle => _y('Yaşam tarzı', 'Lifestyle');
  String get projectScreenTitle => _y('Proje', 'Project');
  String get projectChatUpdate =>
      _y('Projeyi sohbetle güncelleme yakında', 'Updating the project by chat is coming soon');
  String get projectNoSteps => _y('Henüz adım yok.', 'No steps yet.');
  String get projectSteps => _y('Adımlar', 'Steps');
  String get freedomScreenTitle => _y('Özgürlük hesabı', 'Freedom calculator');

  // Şablon kütüphanesi
  String get templatesChatHint => _y(
    'Şablonu sohbetle uygulama yakında.',
    'Applying a template by chat is coming soon.',
  );
}
