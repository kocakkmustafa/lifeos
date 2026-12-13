/// Eski (Drift) değerlerin kayıt defteri zarfına göç dönüştürücüleri
/// (YENİ-14b; Referans Kaydı §5 (b)(c), açık soru 4-5).
///
/// SAF ve deterministik: saat, saat dilimi, para birimi varsayılanı parametre
/// olarak verilir; I/O, Flutter, Drift yok. Uygulama davranışı değişmez; bu
/// dosya henüz hiçbir yerden çağrılmaz (geri doldurma LIFE-099 sonrası).
///
/// Sonuç türü: [ConversionOk] | [ConversionFailed] (kayıp/uydurma olmasın diye
/// reddedilen girdi) | [ConversionNeedsDecision] (insan/üst katman kararı ister).
library;

import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/money.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';

// --------------------------------------------------------------------------
// Sonuç türleri
// --------------------------------------------------------------------------

sealed class ConversionResult<T> {
  const ConversionResult();
}

class ConversionOk<T> extends ConversionResult<T> {
  final T value;
  const ConversionOk(this.value);

  @override
  String toString() => 'ConversionOk($value)';
}

enum ConversionFailure {
  notFinite,
  overflow,
  unknownCurrency,
  invalidDate,
  invalidOffset,
  invalidTimestamp,
  recordedInFuture,
}

class ConversionFailed<T> extends ConversionResult<T> {
  final ConversionFailure reason;
  const ConversionFailed(this.reason);

  @override
  String toString() => 'ConversionFailed($reason)';
}

enum DecisionReason { currencyMissing, currencyInvalid }

class ConversionNeedsDecision<T> extends ConversionResult<T> {
  final DecisionReason reason;
  const ConversionNeedsDecision(this.reason);

  @override
  String toString() => 'ConversionNeedsDecision($reason)';
}

// --------------------------------------------------------------------------
// (a) Para
// --------------------------------------------------------------------------

/// ISO 4217 küçük birim üssü olan kodlar. Üs 2 olanlar [kExponent2CurrencyCodes]; listede
/// olmayan (ama `AAA` biçimli) kod UYDURULMAZ: [ConversionFailure.unknownCurrency].
const Map<String, int> _expNon2 = {
  // 0
  'BIF': 0, 'CLP': 0, 'DJF': 0, 'GNF': 0, 'ISK': 0, 'JPY': 0, 'KMF': 0,
  'KRW': 0, 'PYG': 0, 'RWF': 0, 'UGX': 0, 'UYI': 0, 'VND': 0, 'VUV': 0,
  'XAF': 0, 'XOF': 0, 'XPF': 0,
  // 3
  'BHD': 3, 'IQD': 3, 'JOD': 3, 'KWD': 3, 'LYD': 3, 'OMR': 3, 'TND': 3,
  // 4
  'CLF': 4, 'UYW': 4,
};

const Set<String> kExponent2CurrencyCodes = {
  'AED', 'AFN', 'ALL', 'AMD', 'ANG', 'AOA', 'ARS', 'AUD', 'AWG', 'AZN', //
  'BAM', 'BBD', 'BDT', 'BGN', 'BMD', 'BND', 'BOB', 'BRL', 'BSD', 'BTN',
  'BWP', 'BYN', 'BZD', 'CAD', 'CDF', 'CHF', 'CNY', 'COP', 'CRC', 'CUP',
  'CVE', 'CZK', 'DKK', 'DOP', 'DZD', 'EGP', 'ERN', 'ETB', 'EUR', 'FJD',
  'FKP', 'GBP', 'GEL', 'GHS', 'GIP', 'GMD', 'GTQ', 'GYD', 'HKD', 'HNL',
  'HTG', 'HUF', 'IDR', 'ILS', 'INR', 'IRR', 'JMD', 'KES', 'KGS', 'KHR',
  'KPW', 'KYD', 'KZT', 'LAK', 'LBP', 'LKR', 'LRD', 'LSL', 'MAD', 'MDL',
  'MGA', 'MKD', 'MMK', 'MNT', 'MOP', 'MRU', 'MUR', 'MVR', 'MWK', 'MXN',
  'MYR', 'MZN', 'NAD', 'NGN', 'NIO', 'NOK', 'NPR', 'NZD', 'PAB', 'PEN',
  'PGK', 'PHP', 'PKR', 'PLN', 'QAR', 'RON', 'RSD', 'RUB', 'SAR', 'SBD',
  'SCR', 'SDG', 'SEK', 'SGD', 'SHP', 'SLE', 'SOS', 'SRD', 'SSP', 'STN',
  'SVC', 'SYP', 'SZL', 'THB', 'TJS', 'TMT', 'TOP', 'TRY', 'TTD', 'TWD',
  'TZS', 'UAH', 'USD', 'UYU', 'UZS', 'VES', 'WST', 'XCD', 'YER', 'ZAR',
  'ZMW', 'ZWG',
};

/// Kodun küçük birim üssü; bilinmiyorsa null.
int? currencyMinorUnitExponent(String code) {
  final e = _expNon2[code];
  if (e != null) return e;
  return kExponent2CurrencyCodes.contains(code) ? 2 : null;
}

final BigInt _int64Max = BigInt.parse('9223372036854775807');
final BigInt _int64MinAbs = BigInt.parse('9223372036854775808');

/// Eski `RealColumn` tutarını [Money]'ye çevirir.
///
/// Para birimi: [currency] boş/null ise [defaultCurrency]; o da yoksa
/// [DecisionReason.currencyMissing]. `AAA` biçimine uymayan değer
/// [DecisionReason.currencyInvalid] (büyük/küçük harf düzeltmesi YAPILMAZ,
/// yalnız baştaki/sondaki boşluk kırpılır).
///
/// Yuvarlama KARARI: double'ın en kısa ondalık metni (`toString`) üzerinden,
/// küçük birime YARIM-UZAĞA (|x| 0.5'te sıfırdan uzağa). İkili kayan nokta
/// değerine değil kullanıcının gördüğü ondalık değere bakılır: 0.1+0.2 →
/// "0.30000000000000004" → 30; 2.675 → "2.675" → 268 (ikili değer 2.67499..
/// olsa da kullanıcı 2.675 görmüştü). Eksi tutar işaretiyle korunur (-2.675 →
/// -268); yön ayrı alan olan türlerde işareti eşlemeyi yapan katman çözer.
/// NaN/sonsuz → [ConversionFailure.notFinite]; int64 dışı → overflow.
ConversionResult<Money> convertLegacyMoney(
  double amount, {
  required String? currency,
  String? defaultCurrency,
}) {
  var code = currency?.trim() ?? '';
  if (code.isEmpty) code = defaultCurrency?.trim() ?? '';
  if (code.isEmpty) {
    return const ConversionNeedsDecision(DecisionReason.currencyMissing);
  }
  if (!isIsoCurrencyCode(code)) {
    return const ConversionNeedsDecision(DecisionReason.currencyInvalid);
  }
  final exp = currencyMinorUnitExponent(code);
  if (exp == null) {
    return const ConversionFailed(ConversionFailure.unknownCurrency);
  }
  if (amount.isNaN || amount.isInfinite) {
    return const ConversionFailed(ConversionFailure.notFinite);
  }

  final negative = amount < 0; // -0.0 < 0 yanlış: sıfır eksi sayılmaz
  final minor = _roundHalfAwayScaled(amount.abs().toString(), exp);
  final signed = int64FromMagnitude(minor, negative: negative);
  if (signed == null) {
    return const ConversionFailed(ConversionFailure.overflow);
  }
  // Sıfırdan farklı tutarın 0'a yuvarlanması (0.004 -> 0) sessiz Ok(0)'dır;
  // movement doğrulayıcısı amountMinor > 0 istediği için üst katman reddeder.
  return ConversionOk(Money(amountMinor: signed, currency: code));
}

/// Büyüklük + işaret → int64; sınır dışıysa null. Eksi sınır -2^63 kabul,
/// artı sınır 2^63 red. (double'ın en kısa metninden bu sınır noktaları
/// üretilemediği için ayrı sınanır.)
int? int64FromMagnitude(BigInt magnitude, {required bool negative}) {
  if (magnitude > (negative ? _int64MinAbs : _int64Max)) return null;
  return (negative ? -magnitude : magnitude).toInt();
}

/// `text`: negatif olmayan double.toString() çıktısı (`1.5`, `1e-7`,
/// `1.0e+21`). Değeri 10^[exp] ile çarpıp tamsayıya yarım-uzağa yuvarlar.
BigInt _roundHalfAwayScaled(String text, int exp) {
  final lower = text.toLowerCase();
  final ePos = lower.indexOf('e');
  final mantissa = ePos < 0 ? lower : lower.substring(0, ePos);
  final e10 = ePos < 0 ? 0 : int.parse(lower.substring(ePos + 1));
  final dot = mantissa.indexOf('.');
  final intPart = dot < 0 ? mantissa : mantissa.substring(0, dot);
  final fracPart = dot < 0 ? '' : mantissa.substring(dot + 1);
  final digits = BigInt.parse('$intPart$fracPart');
  // değer = digits * 10^(e10 - fracPart.length); sonra * 10^exp
  final shift = e10 - fracPart.length + exp;
  if (shift >= 0) return digits * BigInt.from(10).pow(shift);
  final div = BigInt.from(10).pow(-shift);
  final q = digits ~/ div;
  final r = digits - q * div;
  return r * BigInt.two >= div ? q + BigInt.one : q;
}

// --------------------------------------------------------------------------
// (b) Sahip
// --------------------------------------------------------------------------

/// `''` (boşluktan ibaret dahil) sahipsiz eski veri → `guest` (A-05); dolu
/// değer aynen (kırpılmadan) korunur.
String convertLegacyOwnerRef(String ownerRef) =>
    ownerRef.trim().isEmpty ? kGuestOwnerRef : ownerRef;

// --------------------------------------------------------------------------
// (c) Zaman
// --------------------------------------------------------------------------

class LegacyTime {
  /// UTC epoch ms.
  final int occurredAt;

  /// UTC epoch ms (eski `createdAt`).
  final int recordedAt;

  /// `YYYY-MM-DD`.
  final String localDay;
  final int utcOffsetMinutes;

  const LegacyTime({
    required this.occurredAt,
    required this.recordedAt,
    required this.localDay,
    required this.utcOffsetMinutes,
  });

  @override
  bool operator ==(Object other) =>
      other is LegacyTime &&
      other.occurredAt == occurredAt &&
      other.recordedAt == recordedAt &&
      other.localDay == localDay &&
      other.utcOffsetMinutes == utcOffsetMinutes;

  @override
  int get hashCode =>
      Object.hash(occurredAt, recordedAt, localDay, utcOffsetMinutes);

  @override
  String toString() =>
      'LegacyTime($occurredAt, $recordedAt, $localDay, $utcOffsetMinutes)';
}

/// Eski `date` metni (`YYYY-MM-DD`; biçimi yazan yer
/// finance_entry_service.dart:116 `_dayStr`, finance_tables.dart:62 yalnız
/// `text()` sütunudur) + `createdAt` → zaman alanları.
///
/// KARAR (yalnız tarih var): `occurredAt` = o yerel günün 00:00:00.000'ı
/// ([utcOffsetMinutes] ofsetiyle UTC ms'e çevrilmiş). Gerekçe: (1) gün
/// sınırı gece yarısıdır (local_day.dart), böylece `localDay` her ofsette
/// kayıpsız geri çıkar; (2) öğle (12:00) uydurma bir saat olurdu ve ±12/14 saat
/// ofsetlerde gün kayması riski taşır; gün başı ise "bu gün, saat bilinmiyor"
/// anlamının en az uydurma karşılığıdır; (3) deterministiktir.
///
/// `recordedAt` = `createdAt` UTC ms. `recordedAt < occurredAt` serbest
/// (geçmişe/ileri tarihe kayıt); `recordedAt > nowMs` hata.
ConversionResult<LegacyTime> convertLegacyTime({
  required String date,
  required DateTime createdAt,
  required int utcOffsetMinutes,
  required int nowMs,
}) {
  if (!isValidUtcOffsetMinutes(utcOffsetMinutes)) {
    return const ConversionFailed(ConversionFailure.invalidOffset);
  }
  final LocalDay day;
  try {
    day = LocalDay.parse(date);
  } on FormatException {
    return const ConversionFailed(ConversionFailure.invalidDate);
  }
  final occurred =
      DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch -
      utcOffsetMinutes * Duration.millisecondsPerMinute;
  final recorded = createdAt.millisecondsSinceEpoch;
  if (occurred < 0 ||
      occurred > kMaxTimestampMs ||
      recorded < 0 ||
      recorded > kMaxTimestampMs) {
    return const ConversionFailed(ConversionFailure.invalidTimestamp);
  }
  if (recorded > nowMs) {
    return const ConversionFailed(ConversionFailure.recordedInFuture);
  }
  return ConversionOk(
    LegacyTime(
      occurredAt: occurred,
      recordedAt: recorded,
      localDay: day.toString(),
      utcOffsetMinutes: utcOffsetMinutes,
    ),
  );
}
