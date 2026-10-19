/// Parses an amount using the active, shipped UI locale, without guessing a
/// different locale or dropping separators from an otherwise invalid number.
///
/// English accepts `1,500.50`; Turkish accepts `1.500,50`. Grouping is optional,
/// but every group after the first must contain exactly three digits. Scientific
/// notation, currency symbols and non-finite values are not form input formats.
double? parseFinanceAmount(String input, {required String locale}) {
  final language = locale.toLowerCase().split(RegExp('[-_]')).first;
  if (language != 'en' && language != 'tr') return null;

  var text = input.trim();
  if (text.isEmpty) return null;
  var sign = '';
  if (text.startsWith('-') || text.startsWith('+')) {
    sign = text[0];
    text = text.substring(1);
  }

  final decimal = language == 'tr' ? ',' : '.';
  final group = language == 'tr' ? '.' : ',';
  final parts = text.split(decimal);
  if (parts.length > 2) return null;
  // A leading decimal separator is explicit in the selected locale: .5 / ,5.
  final integer = parts.first.isEmpty && parts.length == 2 ? '0' : parts.first;
  final groupedInteger = RegExp(
    '^\\d{1,3}(?:${RegExp.escape(group)}\\d{3})+\$',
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
  if (language != 'en' && language != 'tr') {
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
  return language == 'tr' ? text.replaceAll('.', ',') : text;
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
