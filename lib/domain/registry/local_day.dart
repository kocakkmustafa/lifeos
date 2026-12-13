/// Yerel takvim günü `YYYY-MM-DD` (LIFE-101a).
///
/// Kural (geçici karar, Referans Kaydı §9 açık soru 4): gün sınırı gece yarısıdır
/// (takvim günü). "Gün 04:00'da başlasın" gibi kullanıcı ayarı bu dilimde YOK;
/// ayar gelirse yalnız [LocalDay.fromUtc] içindeki kaydırma genişler, biçim aynı
/// kalır. Gün, bir UTC anı + dakika cinsinden UTC ofsetinden türetilir
/// (`yerel = UTC + ofset`); istemci hesaplayıp kayda yazar, doğrulayıcı yalnız
/// tutarlılığa bakar. Saat dilimi veritabanı kullanılmaz.
library;

/// Desteklenen ofset aralığı: UTC-12:00 .. UTC+14:00 (dakika).
const int kMinUtcOffsetMinutes = -12 * 60;
const int kMaxUtcOffsetMinutes = 14 * 60;

bool isValidUtcOffsetMinutes(int minutes) =>
    minutes >= kMinUtcOffsetMinutes && minutes <= kMaxUtcOffsetMinutes;

final RegExp _dayPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

class LocalDay {
  final int year;
  final int month;
  final int day;

  /// Gerçek bir takvim günü değilse (ör. 2026-02-30) [FormatException] atar.
  factory LocalDay(int year, int month, int day) {
    if (year < 1 || year > 9999) {
      throw FormatException('yıl aralık dışı: $year');
    }
    final check = DateTime.utc(year, month, day);
    if (check.year != year || check.month != month || check.day != day) {
      throw FormatException('geçersiz takvim günü: $year-$month-$day');
    }
    return LocalDay._(year, month, day);
  }

  const LocalDay._(this.year, this.month, this.day);

  /// Yalnız `YYYY-MM-DD` kabul edilir.
  factory LocalDay.parse(String text) {
    final m = _dayPattern.firstMatch(text);
    if (m == null) {
      throw FormatException('YYYY-MM-DD bekleniyordu: "$text"');
    }
    return LocalDay(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }

  /// `utcMs` (UTC epoch ms) + `utcOffsetMinutes` → yerel takvim günü.
  factory LocalDay.fromUtc(int utcMs, int utcOffsetMinutes) {
    if (!isValidUtcOffsetMinutes(utcOffsetMinutes)) {
      throw FormatException('ofset aralık dışı: $utcOffsetMinutes');
    }
    final local = DateTime.fromMillisecondsSinceEpoch(
      utcMs + utcOffsetMinutes * Duration.millisecondsPerMinute,
      isUtc: true,
    );
    return LocalDay(local.year, local.month, local.day);
  }

  /// Metin çözülemezse null.
  static LocalDay? tryParse(String text) {
    try {
      return LocalDay.parse(text);
    } on FormatException {
      return null;
    }
  }

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is LocalDay &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);
}
