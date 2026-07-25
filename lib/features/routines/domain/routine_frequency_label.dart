import 'package:lifeos/l10n/app_localizations.dart';

/// v2 L-031(b) — rutin `frequency` alanının dilden bağımsız gösterimi.
///
/// Alan serbest metindi ve ekranlar TÜRKÇE ön-dolu değerle ('Her gün')
/// yazıyordu: kullanıcı hangi dilde olursa olsun veritabanına Türkçe kayıt
/// düşüyor, listede de HAM basılıyordu. Yani veri katmanına kalıcı bir dil
/// sızıntısı yazılmıştı.
///
/// Çözüm L-031(a) ile aynı desende: **kanonik anahtar yazılır, etiket
/// çeviriden gelir.** Kullanıcının kendi yazdığı serbest metin (ör. "ayda bir
/// cumartesi") KORUNUR — tanınmayan değer olduğu gibi gösterilir.
class RoutineFrequency {
  const RoutineFrequency._();

  /// Yeni kayıtların yazdığı kanonik anahtarlar.
  static const daily = 'daily';
  static const specificDays = 'specific_days';

  /// Eskiden veritabanına düşmüş dil-bağımlı değerler. Mevcut kullanıcıların
  /// satırları da doğru dilde görünsün diye tanınır (veri geriye dönük
  /// düzeltilmez — okuma tarafında normalize edilir).
  static const _legacyDaily = {
    'daily',
    'her gün',
    'her gun',
    'every day',
    'everyday',
  };

  static const _legacySpecific = {
    'specific_days',
    'specific days',
    'haftada belirli günler',
    'haftada belirli gunler',
    'belirli günler',
  };

  /// [raw] kanonik ya da eski bir değerse lokalize etiket, değilse
  /// kullanıcının kendi metni döner.
  static String label(AppLocalizations l10n, String? raw) {
    final v = (raw ?? '').trim();
    if (v.isEmpty) return '';
    final key = v.toLowerCase();
    if (_legacyDaily.contains(key)) return l10n.routinesFreqDailySegment;
    if (_legacySpecific.contains(key)) {
      return l10n.routinesFreqSpecificDaysSegment;
    }
    return v;
  }

  /// `frequencyType` ('daily' | diğer) → yazılacak kanonik `frequency`.
  static String canonicalFor(String frequencyType) =>
      frequencyType == 'daily' ? daily : specificDays;
}

/// v2 L-031(d) — hafta günü kısaltmalarının tek lokalize kaynağı.
///
/// Üç ayrı dosyada `['Pzt','Sal',…]` sabit Türkçe listesi vardı; biri (rutin
/// analitiği) bu etiketi HESAP KATMANINDA üretip UI'a ham string olarak
/// veriyordu — yani 10 dilde Türkçe basılıyordu.
class WeekdayLabels {
  const WeekdayLabels._();

  /// [weekday] 1 = Pazartesi … 7 = Pazar (DateTime.weekday ile aynı).
  static String short(AppLocalizations l10n, int weekday) => switch (weekday) {
        1 => l10n.todayWeekdayShortMon,
        2 => l10n.todayWeekdayShortTue,
        3 => l10n.todayWeekdayShortWed,
        4 => l10n.todayWeekdayShortThu,
        5 => l10n.todayWeekdayShortFri,
        6 => l10n.todayWeekdayShortSat,
        _ => l10n.todayWeekdayShortSun,
      };

  static List<String> all(AppLocalizations l10n) =>
      [for (var d = 1; d <= 7; d++) short(l10n, d)];
}
