/// Parses an amount using the active, shipped UI locale, without guessing a
/// different locale or dropping separators from an otherwise invalid number.
///
/// The eight approved languages use their own decimal/group separators.
/// French accepts narrow/no-break and ordinary grouping spaces explicitly;
/// Arabic accepts Latin or Arabic separators and either Arabic digit family,
/// while rejecting mixed digit families or separator systems. Grouping is optional,
/// but every group after the first must contain exactly three digits. Scientific
/// notation, currency symbols and non-finite values are not form input formats.
double? parseFinanceAmount(String input, {required String locale}) {
  final language = locale.toLowerCase().split(RegExp('[-_]')).first;
  if (!_financeLanguages.contains(language)) return null;

  var text = input.trim();
  if (text.isEmpty) return null;
  var sign = '';
  if (text.startsWith('-') || text.startsWith('+')) {
    sign = text[0];
    text = text.substring(1);
  }

  var decimal = _commaDecimal.contains(language) ? ',' : '.';
  var group = switch (language) {
    'fr' => '\u202f',
    'pl' => '\u00a0',
    _ => decimal == ',' ? '.' : ',',
  };
  if (language == 'fr' || language == 'pl') {
    text = text
        .replaceAll('\u00a0', group)
        .replaceAll('\u202f', group)
        .replaceAll(' ', group);
  }
  if (language == 'hi') {
    final families = <int>{};
    final normalized = StringBuffer();
    for (final code in text.runes) {
      if (code >= 0x30 && code <= 0x39) families.add(0);
      if (code >= 0x966 && code <= 0x96f) families.add(1);
      normalized.writeCharCode(
        code >= 0x966 && code <= 0x96f ? code - 0x966 + 0x30 : code,
      );
    }
    if (families.length > 1) return null;
    text = normalized.toString();
  }
  if (language == 'ar') {
    final families = <int>{};
    final normalized = StringBuffer();
    for (final code in text.runes) {
      if (code >= 0x30 && code <= 0x39) {
        families.add(0);
      } else if (code >= 0x660 && code <= 0x669) {
        families.add(1);
      } else if (code >= 0x6f0 && code <= 0x6f9) {
        families.add(2);
      }
      normalized.writeCharCode(
        code >= 0x660 && code <= 0x669
            ? code - 0x660 + 0x30
            : code >= 0x6f0 && code <= 0x6f9
            ? code - 0x6f0 + 0x30
            : code,
      );
    }
    if (families.length > 1) return null;
    text = normalized.toString();
    if (text.contains('\u066b') || text.contains('\u066c')) {
      decimal = '\u066b';
      group = '\u066c';
    }
  }
  final parts = text.split(decimal);
  if (parts.length > 2) return null;
  // A leading decimal separator is explicit in the selected locale: .5 / ,5.
  final integer = parts.first.isEmpty && parts.length == 2 ? '0' : parts.first;
  final groupedInteger = RegExp(
    language == 'hi'
        ? '^\\d{1,2}(?:,\\d{2})*,\\d{3}\$'
        : '^\\d{1,3}(?:${RegExp.escape(group)}\\d{3})+\$',
  );
  if (!RegExp(r'^\d+$').hasMatch(integer) &&
      !groupedInteger.hasMatch(integer)) {
    return null;
  }
  if (parts.length == 2 && !RegExp(r'^\d+$').hasMatch(parts[1])) {
    return null;
  }

  final normalized =
      '$sign${integer.replaceAll(group, '')}'
      '${parts.length == 2 ? '.${parts[1]}' : ''}';
  final amount = double.tryParse(normalized);
  if (amount == null || !amount.isFinite) return null;
  // An out-of-range fractional input must not become an accepted zero amount.
  if (amount == 0 && RegExp('[1-9]').hasMatch(normalized)) return null;
  return amount;
}

/// Keeps the stored double's round-trip precision when an existing form opens.
/// This is intentionally separate from rounded, grouped summary presentation.
String formatFinanceAmountInput(double amount, {required String locale}) {
  final language = locale.toLowerCase().split(RegExp('[-_]')).first;
  if (!_financeLanguages.contains(language)) {
    throw ArgumentError.value(
      locale,
      'locale',
      'Unsupported finance UI locale',
    );
  }
  var text = amount.toString();
  if (amount.isFinite) {
    final exponentParts = text.toLowerCase().split('e');
    if (exponentParts.length == 2) {
      var coefficient = exponentParts[0];
      final negative = coefficient.startsWith('-');
      if (negative) coefficient = coefficient.substring(1);
      final dot = coefficient.indexOf('.');
      final digits = coefficient.replaceAll('.', '');
      final decimalPosition =
          (dot < 0 ? coefficient.length : dot) + int.parse(exponentParts[1]);
      if (decimalPosition <= 0) {
        text = '0.${'0' * -decimalPosition}$digits';
      } else if (decimalPosition >= digits.length) {
        text = '$digits${'0' * (decimalPosition - digits.length)}';
      } else {
        text =
            '${digits.substring(0, decimalPosition)}.'
            '${digits.substring(decimalPosition)}';
      }
      if (negative) text = '-$text';
    } else if (text.endsWith('.0')) {
      text = text.substring(0, text.length - 2);
    }
  }
  return _commaDecimal.contains(language) ? text.replaceAll('.', ',') : text;
}

/// A field validator shares exactly the parser used by the submit callback.
/// Zero is only valid for explicitly zero-capable goal fields, never a fallback.
String? financeAmountValidationError(
  String? input, {
  required String locale,
  required String invalidMessage,
  bool allowZero = false,
}) {
  final amount = parseFinanceAmount(input ?? '', locale: locale);
  if (amount == null || (allowZero ? amount < 0 : amount <= 0)) {
    return invalidMessage;
  }
  return null;
}

const _financeLanguages = {
  'tr',
  'en',
  'es',
  'pt',
  'de',
  'fr',
  'ja',
  'ar',
  'it',
  'ko',
  'id',
  'pl',
  'hi',
  'zh',
};
const _commaDecimal = {'tr', 'pt', 'de', 'fr', 'it', 'id', 'pl'};
