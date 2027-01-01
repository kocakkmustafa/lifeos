/// L2-155 — a bank or card statement (CSV, or the text rows of a PDF) read
/// into movements with their direction, amount, currency and day. Pure Dart.
///
/// Nothing is guessed:
/// - the direction comes from a debit/credit column pair, a type column, or
///   the sign together with the rule the person chose for this file
///   ([BankSignRule]); without any of them the read stops and asks;
/// - a refund keeps its direction (money in), never becomes a spend;
/// - a number whose separator could be thousands or decimals is a reject
///   until the person picks the separator;
/// - a file without a currency asks the currency; the profile currency is
///   never taken in silence;
/// - every row that is not a movement is counted with its reason.
///
/// Not part of the old import barrel (`requests/L2-151.md` section 10
/// point 9): the old path keeps `generic_finance_parser.dart` as it is.
library;

/// How the sign of a single amount column is read; the person chooses it
/// for a file without a debit/credit pair or a type column.
enum BankSignRule {
  /// Account statement: minus is money out, plus is money in.
  negativeIsOut,

  /// Card statement: plus is a charge (out), minus a refund or a payment (in).
  positiveIsOut,

  /// The person says that no money went out in this file: every amount is
  /// money in. An amount with a minus contradicts it, and the read asks
  /// again ([BankReadError.directionUnknown]).
  allIn,
}

/// The person's choices for one file; null = not chosen.
class BankStatementOptions {
  const BankStatementOptions({
    this.sign,
    this.currency,
    this.decimal = BankDecimal.auto,
    this.monthFirst,
  });

  final BankSignRule? sign;

  /// ISO code for rows without their own currency.
  final String? currency;
  final BankDecimal decimal;

  /// `03/04/2026` is March 4 (true) or April 3 (false); null = not chosen:
  /// the file decides when a day above 12 shows the order, else the read
  /// asks. A dotted date (`03.04.2026`) is always day first.
  final bool? monthFirst;
}

enum BankDecimal { auto, dot, comma }

/// Error codes of a whole read: nothing of the file is taken.
abstract final class BankReadError {
  static const wrongFormat = 'wrong_format';
  static const signRuleNeeded = 'sign_rule_needed';
  static const currencyNeeded = 'currency_needed';
  static const empty = 'empty_file';
  static const dateOrderNeeded = 'date_order_needed';
  static const directionUnknown = 'direction_unknown';

  /// The file names no account for a row and the person chose none: two
  /// accounts could hold the same movement, so the read asks.
  static const accountNeeded = 'account_needed';
}

/// Reasons of one row that is not taken.
abstract final class BankRowReject {
  static const tooFewColumns = 'too_few_columns';
  static const tooManyColumns = 'too_many_columns';
  static const badDate = 'bad_date';
  static const badNumber = 'bad_number';
  static const ambiguousNumber = 'ambiguous_number';
  static const zeroAmount = 'zero_amount';
  static const noAmount = 'no_amount';
  static const bothSides = 'debit_and_credit';
  static const unknownType = 'unknown_type';
  static const badCurrency = 'bad_currency';
}

/// One movement of the statement.
class BankRow {
  const BankRow({
    required this.line,
    required this.day,
    required this.minor,
    required this.currency,
    required this.income,
    required this.note,
    required this.refund,
    required this.cells,
    this.account,
  });

  /// Line in the file (or in the PDF's rows), shown to the person.
  final int line;

  /// 'yyyy-MM-dd'.
  final String day;

  /// Amount in minor units, always above zero; [income] is the direction.
  final int minor;
  final String currency;
  final bool income;
  final String note;

  /// A minus on a card statement, or a type word that says refund.
  final bool refund;

  /// Every column of the row by its header: no field is dropped.
  final Map<String, String> cells;

  /// The account the file names for this row (its account, IBAN or card
  /// column), or null when the file names none.
  final String? account;
}

class BankRowRejected {
  const BankRowRejected(this.line, this.reason, {this.detail});
  final int line;
  final String reason;
  final String? detail;
}

class BankStatementParse {
  const BankStatementParse({
    this.rows = const [],
    this.rejects = const [],
    this.error,
  });

  final List<BankRow> rows;
  final List<BankRowRejected> rejects;

  /// A [BankReadError]; then [rows] is empty.
  final String? error;
}

/// Reads [text] (CSV with a header; `,`, `;` or tab). [digits] gives the
/// minor digits of a currency (2 for most).
BankStatementParse parseBankStatement(
  String text,
  BankStatementOptions options, {
  required int Function(String currency) digits,
}) {
  final body = text.startsWith('﻿') ? text.substring(1) : text;
  final lines = _rows(body);
  if (lines.isEmpty) {
    return const BankStatementParse(error: BankReadError.empty);
  }
  final header = lines.first;
  final cols = _columns(header.cells);
  if (cols == null) {
    return const BankStatementParse(error: BankReadError.wrongFormat);
  }
  final signed = cols.debit == null && cols.type == null;
  if (signed && options.sign == null) {
    return const BankStatementParse(error: BankReadError.signRuleNeeded);
  }

  final monthFirst = options.monthFirst ?? _dateOrder(lines.skip(1), cols.date);
  if (monthFirst == null) {
    return const BankStatementParse(error: BankReadError.dateOrderNeeded);
  }
  final rows = <BankRow>[];
  final rejects = <BankRowRejected>[];
  var needsCurrency = false;
  var anyNegative = false;
  var negativeAmount = false;
  for (final r in lines.skip(1)) {
    var c = r.cells;
    if (c.every((x) => x.trim().isEmpty)) continue;
    while (c.length > header.cells.length && c.last.trim().isEmpty) {
      c = c.sublist(0, c.length - 1);
    }
    if (c.length > header.cells.length) {
      rejects.add(BankRowRejected(r.line, BankRowReject.tooManyColumns));
      continue;
    }
    if (c.length <= cols.last) {
      rejects.add(BankRowRejected(r.line, BankRowReject.tooFewColumns));
      continue;
    }
    final day = _day(c[cols.date], monthFirst: monthFirst);
    if (day == null) {
      rejects.add(
        BankRowRejected(r.line, BankRowReject.badDate, detail: c[cols.date]),
      );
      continue;
    }

    // Amount and direction.
    _Amount? amount;
    bool? income;
    var refund = false;
    if (cols.debit != null) {
      final d = _amount(c[cols.debit!], options.decimal);
      final k = _amount(c[cols.credit!], options.decimal);
      final dSet = d != null && !d.blank && !d.zero;
      final kSet = k != null && !k.blank && !k.zero;
      final bad = [d, k].firstWhere(
        (a) => a != null && (a.ambiguous || a.invalid),
        orElse: () => null,
      );
      if (bad != null) {
        rejects.add(
          BankRowRejected(
            r.line,
            bad.ambiguous
                ? BankRowReject.ambiguousNumber
                : BankRowReject.badNumber,
            detail: bad.raw,
          ),
        );
        continue;
      }
      if (dSet && kSet) {
        rejects.add(BankRowRejected(r.line, BankRowReject.bothSides));
        continue;
      }
      if (!dSet && !kSet) {
        rejects.add(BankRowRejected(r.line, BankRowReject.noAmount));
        continue;
      }
      amount = dSet ? d : k;
      income = kSet;
    } else {
      amount = _amount(c[cols.amount!], options.decimal);
      if (amount == null || amount.blank) {
        rejects.add(BankRowRejected(r.line, BankRowReject.noAmount));
        continue;
      }
      if (amount.ambiguous || amount.invalid) {
        rejects.add(
          BankRowRejected(
            r.line,
            amount.ambiguous
                ? BankRowReject.ambiguousNumber
                : BankRowReject.badNumber,
            detail: amount.raw,
          ),
        );
        continue;
      }
      if (cols.type != null) {
        final t = _typeOf(c[cols.type!]);
        if (t == null) {
          rejects.add(
            BankRowRejected(
              r.line,
              BankRowReject.unknownType,
              detail: c[cols.type!],
            ),
          );
          continue;
        }
        income = t.$1;
        refund = t.$2;
      } else {
        final negative = amount.negative;
        if (negative) anyNegative = true;
        if (negative && !amount.zero) negativeAmount = true;
        income = switch (options.sign!) {
          BankSignRule.negativeIsOut => !negative,
          BankSignRule.positiveIsOut => negative,
          BankSignRule.allIn => true,
        };
        refund = options.sign == BankSignRule.positiveIsOut && negative;
      }
    }
    if (amount!.zero) {
      rejects.add(BankRowRejected(r.line, BankRowReject.zeroAmount));
      continue;
    }

    // Currency: its column, the code beside the amount, the person's choice.
    String? currency;
    if (cols.currency != null) {
      final raw = c[cols.currency!].trim();
      currency = raw.isEmpty ? null : _currencyCode(raw);
      if (raw.isNotEmpty && currency == null) {
        rejects.add(
          BankRowRejected(r.line, BankRowReject.badCurrency, detail: raw),
        );
        continue;
      }
    }
    currency ??= amount.currency ?? options.currency?.toUpperCase();
    if (currency == null || !_iso.hasMatch(currency)) {
      needsCurrency = true;
      continue;
    }
    final minor = amount.minor(digits(currency));
    if (minor == null) {
      rejects.add(
        BankRowRejected(r.line, BankRowReject.badNumber, detail: amount.raw),
      );
      continue;
    }
    if (minor == 0) {
      rejects.add(BankRowRejected(r.line, BankRowReject.zeroAmount));
      continue;
    }
    rows.add(
      BankRow(
        line: r.line,
        day: day,
        minor: minor,
        currency: currency,
        income: income,
        note: cols.note == null || cols.note! >= c.length
            ? ''
            : c[cols.note!].trim(),
        refund: refund,
        account:
            cols.account == null ||
                cols.account! >= c.length ||
                c[cols.account!].trim().isEmpty
            ? null
            : c[cols.account!].trim(),
        cells: {
          for (var i = 0; i < header.cells.length && i < c.length; i++)
            _headerKey(header.cells[i], i): c[i],
        },
      ),
    );
  }
  if (needsCurrency) {
    return const BankStatementParse(error: BankReadError.currencyNeeded);
  }
  // An account rule over a column without a single minus says nothing about
  // the direction (a PDF row lost its sign, or the file has none): ask.
  if (signed &&
      options.sign == BankSignRule.negativeIsOut &&
      rows.isNotEmpty &&
      !anyNegative) {
    return const BankStatementParse(error: BankReadError.directionUnknown);
  }
  // "All of it came in" over an amount with a minus: the answer does not fit
  // the file, so no row is taken with it.
  if (signed && options.sign == BankSignRule.allIn && negativeAmount) {
    return const BankStatementParse(error: BankReadError.directionUnknown);
  }
  return BankStatementParse(rows: rows, rejects: rejects);
}

String _headerKey(String h, int i) {
  final t = h.trim();
  return t.isEmpty ? 'column_${i + 1}' : t;
}

final _iso = RegExp(r'^[A-Z]{3}$');

// ---- columns ----

class _Columns {
  _Columns({
    required this.date,
    this.amount,
    this.debit,
    this.credit,
    this.type,
    this.note,
    this.currency,
    this.account,
  });
  final int date;
  final int? amount, debit, credit, type, note, currency, account;
  int get last => [
    date,
    amount,
    debit,
    credit,
    type,
    currency,
  ].whereType<int>().reduce((a, b) => a > b ? a : b);
}

String _fold(String s) => s
    .trim()
    .toLowerCase()
    .replaceAll('ı', 'i')
    .replaceAll('İ', 'i')
    .replaceAll('ş', 's')
    .replaceAll('ç', 'c')
    .replaceAll('ğ', 'g')
    .replaceAll('ü', 'u')
    .replaceAll('ö', 'o')
    .replaceAll('ä', 'a')
    .replaceAll('é', 'e')
    .replaceAll('è', 'e');

const _dateWords = ['date', 'tarih', 'datum', 'fecha', 'data'];
const _amountWords = [
  'amount',
  'tutar',
  'betrag',
  'montant',
  'importe',
  'importo',
  'valor',
];
const _debitWords = ['debit', 'borc', 'withdrawal', 'soll', 'cikan'];
const _creditWords = ['credit', 'alacak', 'deposit', 'haben', 'giren'];
const _typeWords = [
  'type',
  'tur',
  'tip',
  'd/c',
  'dc',
  'b/a',
  'debit/credit',
  'credit/debit',
  'borc/alacak',
];
const _noteWords = [
  'description',
  'aciklama',
  'details',
  'memo',
  'payee',
  'merchant',
  'verwendungszweck',
  'libelle',
  'concepto',
  'narrative',
  'extra',
];
const _accountWords = [
  'account',
  'iban',
  'hesap',
  'konto',
  'kontonummer',
  'compte',
  'cuenta',
  'conto',
  'card',
  'kart',
];

/// A column of the other side of a movement, or about the account rather
/// than naming it, is never the statement's own account.
const _otherSideWords = [
  'counterparty',
  'beneficiary',
  'payee',
  'recipient',
  'sender',
  'karsi',
  'alici',
  'gonderen',
  'gegenkonto',
  'empfanger',
  'auftraggeber',
  'beneficiaire',
  'beneficiario',
  'name',
  'adi',
  'holder',
  'owner',
  'sahibi',
  'type',
  'typ',
  'tur',
  'turu',
  'tipi',
  'kind',
  'art',
  'balance',
  'bakiye',
  'bakiyesi',
  'saldo',
  'solde',
  'kontostand',
  'branch',
  'sube',
  'subesi',
];

const _currencyWords = [
  'currency',
  'doviz',
  'para birimi',
  'wahrung',
  'devise',
  'ccy',
  'moneda',
];

bool _isWord(String h, List<String> words) {
  final tokens = h.split(RegExp(r'[^a-z/]+')).where((t) => t.isNotEmpty);
  for (final w in words) {
    if (w.contains(' ') ? h.contains(w) : tokens.contains(w)) return true;
  }
  return false;
}

_Columns? _columns(List<String> header) {
  int? find(List<String> words, {Set<int> not = const {}}) {
    for (var i = 0; i < header.length; i++) {
      if (not.contains(i)) continue;
      if (_isWord(_fold(header[i]), words)) return i;
    }
    return null;
  }

  final currency = find(_currencyWords);
  final taken = {?currency};
  final date = find(_dateWords, not: taken);
  if (date == null) return null;
  taken.add(date);
  final debit = find(_debitWords, not: taken);
  final credit = debit == null
      ? null
      : find(_creditWords, not: {...taken, debit});
  final pair = debit != null && credit != null;
  if (pair) taken.addAll({debit, credit});
  final amount = pair ? null : find(_amountWords, not: taken);
  if (!pair && amount == null) return null;
  if (amount != null) taken.add(amount);
  final type = pair ? null : find(_typeWords, not: taken);
  if (type != null) taken.add(type);
  final note = find(_noteWords, not: taken);
  if (note != null) taken.add(note);
  int? account;
  for (var i = 0; i < header.length && account == null; i++) {
    final h = _fold(header[i]);
    if (!taken.contains(i) &&
        _isWord(h, _accountWords) &&
        !_isWord(h, _otherSideWords)) {
      account = i;
    }
  }
  return _Columns(
    date: date,
    amount: amount,
    debit: pair ? debit : null,
    credit: pair ? credit : null,
    type: type,
    note: note,
    currency: currency,
    account: account,
  );
}

/// (income, refund) of a type cell, or null for a word nobody knows.
(bool, bool)? _typeOf(String raw) {
  final t = _fold(raw);
  const outWords = {
    'debit',
    'd',
    'dr',
    'borc',
    'b',
    'gider',
    'expense',
    'out',
    '-',
    'harcama',
    'soll',
    's',
    'charge',
    'purchase',
  };
  const inWords = {
    'credit',
    'c',
    'cr',
    'alacak',
    'a',
    'gelir',
    'income',
    'in',
    '+',
    'haben',
    'h',
    'payment',
    'odeme',
  };
  const refundWords = {
    'refund',
    'iade',
    'return',
    'erstattung',
    'remboursement',
    'reembolso',
  };
  if (refundWords.contains(t)) return (true, true);
  if (inWords.contains(t)) return (true, false);
  if (outWords.contains(t)) return (false, false);
  return null;
}

// ---- dates ----

final _ymd = RegExp(r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})$');
final _dmy = RegExp(r'^(\d{1,2})[-/.](\d{1,2})[-/.](\d{4})$');

final _slashed = RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})');

/// Order of slashed dates as the file shows it: true month first, false day
/// first, null when no row tells and one is ambiguous (or rows disagree).
bool? _dateOrder(Iterable<_Line> rows, int col) {
  var dayFirst = false, monthFirst = false, ambiguous = false;
  for (final r in rows) {
    if (col >= r.cells.length) continue;
    final m = _slashed.firstMatch(r.cells[col].trim());
    if (m == null) continue;
    final a = int.parse(m.group(1)!);
    final b = int.parse(m.group(2)!);
    if (a > 12) dayFirst = true;
    if (b > 12) monthFirst = true;
    if (a <= 12 && b <= 12 && a != b) ambiguous = true;
  }
  if (dayFirst && monthFirst) return null;
  if (dayFirst != monthFirst) return monthFirst;
  return ambiguous ? null : false;
}

String? _day(String raw, {required bool monthFirst}) {
  final s = raw.trim().split(RegExp(r'[ T]')).first;
  int y, m, d;
  var x = _ymd.firstMatch(s);
  if (x != null) {
    y = int.parse(x.group(1)!);
    m = int.parse(x.group(2)!);
    d = int.parse(x.group(3)!);
  } else if ((x = _dmy.firstMatch(s)) != null) {
    final a = int.parse(x!.group(1)!);
    final b = int.parse(x.group(2)!);
    y = int.parse(x.group(3)!);
    final dotted = s.contains('.');
    (d, m) = monthFirst && !dotted ? (b, a) : (a, b);
  } else {
    return null;
  }
  if (m < 1 || m > 12 || d < 1 || d > 31) return null;
  final t = DateTime(y, m, d);
  if (t.year != y || t.month != m || t.day != d) return null;
  String two(int n) => n.toString().padLeft(2, '0');
  return '$y-${two(m)}-${two(d)}';
}

// ---- amounts ----

const _symbols = {
  '₺': 'TRY',
  'TL': 'TRY',
  '€': 'EUR',
  r'$': 'USD',
  '£': 'GBP',
  '¥': 'JPY',
};

String? _currencyCode(String raw) {
  final t = raw.trim();
  final s = _symbols[t] ?? _symbols[t.toUpperCase()];
  if (s != null) return s;
  final u = t.toUpperCase();
  return _iso.hasMatch(u) ? u : null;
}

class _Amount {
  _Amount(
    this.raw, {
    this.digits = '',
    this.fraction = '',
    this.negative = false,
    this.currency,
    this.blank = false,
    this.invalid = false,
    this.ambiguous = false,
  });
  final String raw;
  final String digits;
  final String fraction;
  final bool negative;
  final String? currency;
  final bool blank;
  final bool invalid;
  final bool ambiguous;

  bool get zero =>
      !blank &&
      !invalid &&
      !ambiguous &&
      RegExp(r'^0*$').hasMatch(digits) &&
      RegExp(r'^0*$').hasMatch(fraction);

  /// Minor units with [d] digits; null when the amount has more digits after
  /// the point than the currency (never rounded in silence).
  int? minor(int d) {
    var f = fraction;
    while (f.length > d && f.endsWith('0')) {
      f = f.substring(0, f.length - 1);
    }
    if (f.length > d) return null;
    f = f.padRight(d, '0');
    final v = int.tryParse('${digits.isEmpty ? '0' : digits}$f');
    return v;
  }
}

final _codeAround = RegExp(r'^([A-Za-z]{3}|TL)\s*|\s*([A-Za-z]{3}|TL)$');

_Amount? _amount(String raw, BankDecimal decimal) {
  var s = raw
      .replaceAll('−', '-')
      .replaceAll(' ', ' ')
      .replaceAll(' ', ' ')
      .trim();
  if (s.isEmpty) return _Amount(raw, blank: true);
  String? currency;
  for (final e in _symbols.entries) {
    if (e.key.length == 1 && s.contains(e.key)) {
      currency = e.value;
      s = s.replaceAll(e.key, '').trim();
    }
  }
  final code = _codeAround.firstMatch(s);
  if (code != null) {
    final c = _currencyCode(code.group(1) ?? code.group(2)!);
    if (c == null) return _Amount(raw, invalid: true);
    currency = c;
    s = s.replaceFirst(_codeAround, '').trim();
  }
  var negative = false;
  if (s.startsWith('(') && s.endsWith(')')) {
    negative = true;
    s = s.substring(1, s.length - 1).trim();
  }
  if (s.startsWith('-') || s.startsWith('+')) {
    if (s.startsWith('-')) negative = true;
    s = s.substring(1).trim();
  } else if (s.endsWith('-') || s.endsWith('+')) {
    if (s.endsWith('-')) negative = true;
    s = s.substring(0, s.length - 1).trim();
  }
  s = s.replaceAll(' ', '').replaceAll("'", '');
  if (!RegExp(r'^[0-9.,]+$').hasMatch(s) || !RegExp(r'\d').hasMatch(s)) {
    return _Amount(raw, invalid: true);
  }
  String? decimalSep;
  switch (decimal) {
    case BankDecimal.dot:
      decimalSep = '.';
    case BankDecimal.comma:
      decimalSep = ',';
    case BankDecimal.auto:
      final lastComma = s.lastIndexOf(',');
      final lastDot = s.lastIndexOf('.');
      if (lastComma >= 0 && lastDot >= 0) {
        decimalSep = lastComma > lastDot ? ',' : '.';
      } else if (lastComma >= 0 || lastDot >= 0) {
        final sep = lastComma >= 0 ? ',' : '.';
        final count = sep.allMatches(s).length;
        final after = s.length - s.lastIndexOf(sep) - 1;
        if (count > 1) {
          decimalSep = null; // only thousands: 1.234.567
        } else if (after == 3) {
          return _Amount(raw, ambiguous: true);
        } else {
          decimalSep = sep;
        }
      }
  }
  final thousands = decimalSep == ',' ? '.' : ',';
  String whole, fraction = '';
  if (decimalSep != null && s.contains(decimalSep)) {
    final at = s.lastIndexOf(decimalSep);
    whole = s.substring(0, at);
    fraction = s.substring(at + 1);
    if (fraction.contains(RegExp('[.,]'))) return _Amount(raw, invalid: true);
  } else {
    whole = s;
  }
  // Thousands groups are three digits; anything else is not a number.
  if (whole.contains(thousands) ||
      (decimalSep == null && whole.contains(RegExp('[.,]')))) {
    final groups = whole.split(RegExp('[.,]'));
    if (groups.first.isEmpty ||
        groups.first.length > 3 ||
        groups.skip(1).any((g) => g.length != 3)) {
      return _Amount(raw, invalid: true);
    }
    whole = groups.join();
  }
  if (whole.contains(RegExp('[^0-9]'))) return _Amount(raw, invalid: true);
  return _Amount(
    raw,
    digits: whole,
    fraction: fraction,
    negative: negative,
    currency: currency,
  );
}

// ---- rows with their delimiter ----

class _Line {
  _Line(this.cells, this.line);
  final List<String> cells;
  final int line;
}

/// RFC 4180 rows with the delimiter of the header line (`,`, `;` or tab).
List<_Line> _rows(String text) {
  final firstLine = text
      .split(RegExp(r'\r?\n'))
      .firstWhere((l) => l.trim().isNotEmpty, orElse: () => '');
  if (firstLine.isEmpty) return const [];
  int outside(String ch) {
    var n = 0;
    var q = false;
    for (final c in firstLine.split('')) {
      if (c == '"') q = !q;
      if (!q && c == ch) n++;
    }
    return n;
  }

  final delim = [
    ';',
    '\t',
    ',',
  ].reduce((a, b) => outside(b) > outside(a) ? b : a);
  final out = <_Line>[];
  var cells = <String>[];
  final buf = StringBuffer();
  var q = false;
  var line = 1;
  var start = 1;
  var any = false;
  void endCell() {
    cells.add(buf.toString());
    buf.clear();
  }

  void endRow() {
    endCell();
    if (any || cells.any((c) => c.isNotEmpty)) out.add(_Line(cells, start));
    cells = <String>[];
    any = false;
  }

  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (q) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          buf.write('"');
          i++;
        } else {
          q = false;
        }
      } else {
        if (c == '\n') line++;
        buf.write(c);
      }
      continue;
    }
    if (c == '"') {
      q = true;
      any = true;
    } else if (c == delim) {
      endCell();
      any = true;
    } else if (c == '\r') {
      continue;
    } else if (c == '\n') {
      endRow();
      line++;
      start = line;
    } else {
      buf.write(c);
    }
  }
  if (buf.isNotEmpty || cells.isNotEmpty) endRow();
  // Blank lines are no rows at all.
  return [
    for (final l in out)
      if (l.cells.any((c) => c.trim().isNotEmpty)) l,
  ];
}
