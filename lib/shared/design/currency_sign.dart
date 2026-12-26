/// The sign shown for a currency code; the code itself when it has none here.
String currencySign(String currencyCode) =>
    const {
      'USD': r'$',
      'EUR': '€',
      'GBP': '£',
      'TRY': '₺',
      'JPY': '¥',
      'CHF': 'CHF',
      'CAD': r'C$',
      'AUD': r'A$',
      'INR': '₹',
      'CNY': '¥',
      'KRW': '₩',
      'BRL': r'R$',
      'SEK': 'kr',
      'NOK': 'kr',
      'PLN': 'zl',
      'AED': 'AED',
      'SAR': 'SAR',
    }[currencyCode] ??
    currencyCode;
