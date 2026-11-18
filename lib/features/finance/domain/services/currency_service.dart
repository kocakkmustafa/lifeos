/// Multi-currency conversion with offline fallback rates.
class CurrencyService {
  final Map<String, double> _ratesToUSD;

  CurrencyService({Map<String, double>? ratesToUSD})
    : _ratesToUSD = ratesToUSD ?? defaultRatesToUSD;

  static const Map<String, double> defaultRatesToUSD = {
    'USD': 1.0,
    'EUR': 1.08,
    'GBP': 1.27,
    'TRY': 0.029,
    'JPY': 0.0067,
    'CHF': 1.13,
    'CAD': 0.74,
    'AUD': 0.65,
    'SEK': 0.096,
    'NOK': 0.093,
    'DKK': 0.145,
    'PLN': 0.25,
    'CZK': 0.043,
    'HUF': 0.0027,
    'RON': 0.22,
    'INR': 0.012,
    'CNY': 0.14,
    'KRW': 0.00075,
    'BRL': 0.20,
    'MXN': 0.058,
    'ZAR': 0.055,
    'SGD': 0.75,
    'HKD': 0.13,
    'NZD': 0.61,
    'AED': 0.27,
    'SAR': 0.27,
    'RUB': 0.011,
  };

  double convert({
    required double amount,
    required String fromCurrency,
    required String toCurrency,
  }) {
    if (fromCurrency == toCurrency) return amount;
    final fromRate = _ratesToUSD[fromCurrency] ?? 1.0;
    final toRate = _ratesToUSD[toCurrency] ?? 1.0;
    return amount * fromRate / toRate;
  }

  double aggregateToBase({
    required List<CurrencyAmount> amounts,
    required String baseCurrency,
  }) {
    return amounts.fold(
      0.0,
      (sum, ca) =>
          sum +
          convert(
            amount: ca.amount,
            fromCurrency: ca.currencyCode,
            toCurrency: baseCurrency,
          ),
    );
  }

  static String symbol(String currencyCode) {
    const symbols = {
      'USD': '\$',
      'EUR': '\u20AC',
      'GBP': '\u00A3',
      'TRY': '\u20BA',
      'JPY': '\u00A5',
      'CHF': 'CHF',
      'CAD': 'C\$',
      'AUD': 'A\$',
      'INR': '\u20B9',
      'CNY': '\u00A5',
      'KRW': '\u20A9',
      'BRL': 'R\$',
      'SEK': 'kr',
      'NOK': 'kr',
      'PLN': 'zl',
      'AED': 'AED',
      'SAR': 'SAR',
    };
    return symbols[currencyCode] ?? currencyCode;
  }

  static const List<String> supportedCurrencies = [
    'TRY',
    'USD',
    'EUR',
    'GBP',
    'JPY',
    'CHF',
    'CAD',
    'AUD',
    'SEK',
    'NOK',
    'DKK',
    'PLN',
    'CZK',
    'HUF',
    'RON',
    'INR',
    'CNY',
    'KRW',
    'BRL',
    'MXN',
    'ZAR',
    'SGD',
    'HKD',
    'NZD',
    'AED',
    'SAR',
  ];
}

class CurrencyAmount {
  final double amount;
  final String currencyCode;
  const CurrencyAmount({required this.amount, required this.currencyCode});
}
