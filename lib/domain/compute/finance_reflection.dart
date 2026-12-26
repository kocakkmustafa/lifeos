/// v2 L4.5 — kakeibo-yansıma + finans-vade bildirim zamanları (SAF kural).
///
/// `reengagement.dart` deseni: Flutter/bildirim bağımsız, top-level saf
/// fonksiyonlar; zamanlama kararı test edilebilir, servis yalnız kurar.
/// Kakeibo'nun özü kategori-kapağı değil YANSIMAdır (araştırma 04): hafta
/// kapanışında "neye, neden harcadım" sorusu — yargısız, veri-kanıtlı.
library;

/// Bir sonraki haftalık yansıma anı: Pazar [hour]:00. Şu an tam o an veya
/// sonrasıysa BİR SONRAKİ haftaya kurar (geriye dönük bildirim yok).
DateTime weeklyReflectionFireTime({
  required DateTime now,
  int weekday = DateTime.sunday,
  int hour = 20,
}) {
  var daysAhead = (weekday - now.weekday) % 7;
  var candidate = DateTime(now.year, now.month, now.day + daysAhead, hour);
  if (!candidate.isAfter(now)) {
    // By the calendar: the hour stays over a change of clocks.
    candidate = DateTime(now.year, now.month, now.day + daysAhead + 7, hour);
  }
  return candidate;
}

/// Vade bildirimi anı: vade gününün sabahı [hour]:00. O an geçtiyse (gecikmiş
/// vade) bir sonraki sabah — hub'daki "vadesi gelenler" kartı zaten görünür,
/// bildirim nazik bir yedektir; geçmişe bildirim kurulmaz.
DateTime financeDueFireTime({
  required DateTime now,
  required DateTime dueDate,
  int hour = 9,
}) {
  final at = DateTime(dueDate.year, dueDate.month, dueDate.day, hour);
  if (at.isAfter(now)) return at;
  // The next nine o'clock, also today's: with "tomorrow" a person who opens
  // the app before nine every day would move it on for ever.
  final today = DateTime(now.year, now.month, now.day, hour);
  return today.isAfter(now)
      ? today
      : DateTime(now.year, now.month, now.day + 1, hour);
}

/// Haftanın Pazartesi-başlangıcı (yansıma penceresi + "bu hafta" hesapları
/// aynı anahtarı kullanır).
DateTime weekStartOf(DateTime d) {
  final day = DateTime(d.year, d.month, d.day);
  return day.subtract(Duration(days: day.weekday - DateTime.monday));
}

/// 'yyyy-MM-dd' hafta anahtarı (Pazartesi) — "bu haftanın yansıması yapıldı"
/// bayrağı bu anahtarla saklanır.
String weekKeyOf(DateTime d) {
  final s = weekStartOf(d);
  return '${s.year.toString().padLeft(4, '0')}-${s.month.toString().padLeft(2, '0')}-${s.day.toString().padLeft(2, '0')}';
}
