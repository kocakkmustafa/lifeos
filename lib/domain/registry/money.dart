/// Para değeri: tamsayı küçük birim + ISO 4217 para birimi (LIFE-101a, A-09).
///
/// `double` kurucusu bilinçli olarak YOK. Kur çevirisi 2.0 kapsamı dışıdır;
/// toplama yalnız aynı para biriminde yapılır ve taşma denetlenir.
/// Taşma denetimi 64 bit `int`e dayanır: yalnız VM/AOT; web hedefi kaldırılıyor
/// (YENİ-17a), bu yüzden ±2^53 sınırı konmadı.
/// Not: Rust doğrulayıcı ve şema JSON dosyası sonraki dilimdedir (LIFE-203/204).
library;

/// Para birimi kodu ya da tutar geçersizse atılır.
class MoneyException implements Exception {
  final String message;
  const MoneyException(this.message);

  @override
  String toString() => 'MoneyException: $message';
}

final RegExp _currencyPattern = RegExp(r'^[A-Z]{3}$');

/// Para birimi ISO 4217 biçiminde mi (üç büyük harf)? Kod listesi denetlenmez.
bool isIsoCurrencyCode(String code) => _currencyPattern.hasMatch(code);

/// `amountMinor` küçük birimdir (ör. kuruş). Eksi değer iade/ters kayıt için
/// geçerlidir; yön/işaret kuralı tür doğrulayıcısındadır.
class Money {
  final int amountMinor;
  final String currency;

  Money({required this.amountMinor, required this.currency}) {
    if (!isIsoCurrencyCode(currency)) {
      throw MoneyException(
        'currency ISO 4217 üç büyük harf olmalı: "$currency"',
      );
    }
  }

  /// Tamsayı olmayan girdi (ör. double) reddedilir.
  static Money fromJson(Map<String, Object?> json) {
    final amount = json['amountMinor'];
    final currency = json['currency'];
    if (amount is! int) {
      throw const MoneyException('amountMinor tamsayı olmalı');
    }
    if (currency is! String) {
      throw const MoneyException('currency metin olmalı');
    }
    return Money(amountMinor: amount, currency: currency);
  }

  Map<String, Object?> toJson() => {
    'amountMinor': amountMinor,
    'currency': currency,
  };

  /// Aynı para biriminde toplar; farklı birim ya da 64 bit taşması atar.
  Money operator +(Money other) {
    if (other.currency != currency) {
      throw MoneyException(
        'para birimleri farklı: $currency ≠ ${other.currency}',
      );
    }
    final a = amountMinor;
    final b = other.amountMinor;
    final r = a + b;
    // İşaretleri aynı iki terimin toplamı işaret değiştirdiyse taşmıştır.
    if ((a >= 0) == (b >= 0) && (r >= 0) != (a >= 0)) {
      throw const MoneyException('toplama taşması');
    }
    return Money(amountMinor: r, currency: currency);
  }

  @override
  bool operator ==(Object other) =>
      other is Money &&
      other.amountMinor == amountMinor &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(amountMinor, currency);

  @override
  String toString() => 'Money($amountMinor $currency)';
}
