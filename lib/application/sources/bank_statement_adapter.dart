/// L2-155 — bank and card statements (CSV and PDF) as a source of the strip
/// (`requests/L2-151.md` sections 3, 5, 10 and 11). Read only: the file is
/// never changed; a broken, encrypted or wrong-format file changes nothing
/// and says why (the status row's error code).
///
/// A row becomes a movement record (type [kBankMovement]) with its keyed id
/// ([fileRowIds], owner key of the secure store), so the same row read again
/// is known, and two equal rows of one file stay two (`#1`, `#2`).
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/domain/capture/capture_candidate_days.dart'
    show ResolvedDay;
import 'package:lifeos/domain/compute/import_parsers/bank_statement_parser.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';

const kBankCsvSourceId = 'file:bank_csv';
const kBankPdfSourceId = 'file:bank_pdf';

/// L2-156: a general money table of another app (a CSV with a header) is
/// read like a statement CSV, with the same rules and one run per file.
const kTableSourceId = 'file:table';

/// L2-160: the transactions export of Monarch, read like a statement CSV.
const kMonarchSourceId = 'file:monarch';
const kBankSourceIds = {
  kBankCsvSourceId,
  kBankPdfSourceId,
  kTableSourceId,
  kMonarchSourceId,
};

/// The one type a statement gives.
const kBankMovement = 'movement';

/// Options a screen puts into [SourceFile.options] after asking the person.
abstract final class BankOption {
  static const sign = 'sign'; // 'negative_out' | 'positive_out' | 'all_in'
  static const currency = 'currency'; // ISO code
  static const decimal = 'decimal'; // 'dot' | 'comma'
  static const monthFirst = 'month_first'; // 'true'

  /// The account the person chose for a file that names none (its own label
  /// or the finance account's id). The file's own mark wins where it has one.
  static const account = 'account';

  /// 'true' only from an adapter whose format says that its account column
  /// names the person's OWN account of each row (an app that exports all
  /// accounts in one file): each row keeps its own account.
  static const ownAccountColumn = 'own_account_column';
}

/// An account mark as one form: case, spaces and dashes do not count.
String normalAccount(String a) =>
    a.toUpperCase().replaceAll(RegExp(r'[\s\-]'), '');

/// Error codes of a statement read besides [BankReadError].
abstract final class BankFileError {
  static const noFile = 'no_file';
  static const notText = 'not_text';
  static const notPdf = 'not_pdf';
  static const encrypted = 'encrypted';
  static const unreadable = 'unreadable';
  static const noTextInPdf = 'no_text_in_pdf';
  static const pdfUnavailable = 'pdf_unavailable';
  static const keyUnavailable = 'key_unavailable';
  static const tooLarge = 'too_large';
}

/// Reject reasons of the adapter besides [BankRowReject].
const kRejectOutsidePeriod = 'outside_period';
const kRejectNoTarget = 'no_target_yet';

/// Why a PDF gave no text: one of [BankFileError].
class StatementTextFailure implements Exception {
  const StatementTextFailure(this.code);
  final String code;
}

/// The text of a PDF statement, line by line; throws
/// [StatementTextFailure]. The app binds it in
/// `lib/app/di/bank_statement_binding.dart`.
abstract interface class StatementTextPort {
  Future<String> pdfText(Uint8List bytes);
}

/// Reasons of a PDF line that has a day but is no movement.
const kRejectUnreadableLine = 'unreadable_line';
const kRejectTwoCurrencies = 'two_currencies';

const _pdfAmount = r"[-+(]?(?:\d{1,3}(?:[.,']\d{3})+|\d+)[.,]\d{2}\)?-?";
const _pdfCurrency = r'(?:TL|TRY|USD|EUR|GBP|CHF|JPY|₺|\$|€|£)';
final _pdfDate = RegExp(
  r'^(\d{4}-\d{1,2}-\d{1,2}|\d{1,2}[./]\d{1,2}[./]\d{4})\s+(.*)$',
);
final _pdfTail = RegExp(
  '^(.*?)\\s+($_pdfAmount)(?:\\s?($_pdfCurrency))?'
  '(?:\\s+($_pdfAmount)(?:\\s?($_pdfCurrency))?)?\\s*\$',
  caseSensitive: false,
);

/// A line that names the statement's account: `IBAN ...`, or an account,
/// card or `hesap` word with `No`, `Number` or a colon right after it
/// (`Hesap No: ...`, `Card number ...`, `Konto: ...`). The mark is letters,
/// digits, spaces, `*` and `-` only, with four digits at least, so a heading
/// ("Account summary", "Account Statement 01 Dec 2026", "Kontoauszug 2026")
/// or a period ("Account: 01.12.2026 - 31.12.2026") is none.
final _pdfAccount = RegExp(
  r'^(?:iban|(?:hesap|kart|card|account|konto)\s*'
  r'(?:no\.?|numaras[ıi]|number|nummer)|kontonummer|'
  r'(?:hesap|kart|card|account|konto)(?=\s*[:#]))(?=[\s:#]|$)'
  r'\s*[:#]?\s*([a-z0-9][a-z0-9 *\-]{3,40})$',
  caseSensitive: false,
);

/// The lines of a PDF statement as CSV rows
/// (`date,description,amount,currency,extra,account`) with the currency
/// beside each amount kept; a line with a day that is no movement is a
/// reject with its line, a line without a day (a heading, a page number) is
/// no row. A line that names the account gives that account to the rows
/// below it, up to the next such line.
({String csv, List<SourceReject> rejects}) statementRowsFromText(String text) {
  final out = StringBuffer('date,description,amount,currency,extra,account\n');
  String? account;
  final rejects = <SourceReject>[];
  // A thin or no-break space between digit groups is a thousands mark; a
  // plain space never is (it would glue a number of the words to the amount).
  final lines = text
      .replaceAll('\u2212', '-')
      .replaceAllMapped(
        RegExp(r'(\d)[\u00A0\u202F](?=\d{3}\b)'),
        (m) => m.group(1)!,
      )
      .split(RegExp(r'\r?\n'));
  String q(String v) =>
      v.contains(RegExp('[",\n]')) ? '"${v.replaceAll('"', '""')}"' : v;
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i].trim().replaceAll(RegExp(r'[ \t]+'), ' ');
    final d = _pdfDate.firstMatch(line);
    if (d == null) {
      final a = _pdfAccount.firstMatch(line)?.group(1)?.trim();
      if (a != null && RegExp(r'\d').allMatches(a).length >= 4) account = a;
      continue;
    }
    final t = _pdfTail.firstMatch(d.group(2)!);
    if (t == null) {
      rejects.add(SourceReject(i + 1, kRejectUnreadableLine));
      continue;
    }
    final c1 = t.group(3);
    final c2 = t.group(5);
    if (c1 != null && c2 != null && _sameCurrency(c1, c2) == false) {
      rejects.add(SourceReject(i + 1, kRejectTwoCurrencies));
      continue;
    }
    out.writeln(
      [
        d.group(1)!,
        t.group(1)!.trim(),
        t.group(2)!,
        c1 ?? '',
        t.group(4) ?? '',
        account ?? '',
      ].map(q).join(','),
    );
  }
  return (csv: out.toString(), rejects: rejects);
}

bool _sameCurrency(String a, String b) {
  String n(String c) => switch (c.toUpperCase()) {
    'TL' || '₺' => 'TRY',
    r'$' => 'USD',
    '€' => 'EUR',
    '£' => 'GBP',
    final x => x,
  };
  return n(a) == n(b);
}

/// What only the person can say about one statement before its preview: the
/// options its read would stop at, all of them at once.
class StatementNeeds {
  const StatementNeeds({
    this.sign = false,
    this.dateOrder = false,
    this.currency = false,
    this.decimal = false,
    this.account = false,
    this.accountMark,
  });

  /// [BankOption.sign], [BankOption.monthFirst], [BankOption.currency],
  /// [BankOption.decimal] and [BankOption.account] in this order.
  final bool sign, dateOrder, currency, decimal, account;

  /// The one account the file names for all its rows: only the suggestion
  /// for the person's answer, so that one real account can keep one mark
  /// across its files.
  final String? accountMark;

  bool get isEmpty => !(sign || dateOrder || currency || decimal || account);
}

/// The questions of the statement [text] besides those [options] answer.
/// Nothing is taken from the stand-in answers used to look behind the first
/// question; a text that is no statement has no question (its read says
/// why).
StatementNeeds statementNeeds(String text, Map<String, String> options) {
  final o = {...options};
  var sign = false, dateOrder = false, currency = false;
  // Each turn answers one more question: at most one per kind and the
  // second sign rule.
  for (var turn = 0; turn < 6; turn++) {
    final parse = parseBankStatement(
      text,
      optionsOf(o),
      digits: currencyDigits,
    );
    switch (parse.error) {
      case BankReadError.signRuleNeeded:
        sign = true;
        o[BankOption.sign] = 'negative_out';
      case BankReadError.directionUnknown:
        sign = true;
        o[BankOption.sign] = 'positive_out';
      case BankReadError.dateOrderNeeded:
        dateOrder = true;
        o[BankOption.monthFirst] = 'false';
      case BankReadError.currencyNeeded:
        currency = true;
        o[BankOption.currency] = 'XXX';
      case null:
        final decimal =
            options[BankOption.decimal] == null &&
            parse.rejects.any((r) => r.reason == BankRowReject.ambiguousNumber);
        if (parse.rows.isEmpty && !decimal) return const StatementNeeds();
        final own = options[BankOption.ownAccountColumn] == 'true';
        final marks = {
          for (final r in parse.rows) normalAccount(r.account ?? ''),
        };
        return StatementNeeds(
          sign: sign,
          dateOrder: dateOrder,
          currency: currency,
          decimal: decimal,
          account:
              (!own || marks.contains('')) &&
              normalAccount(options[BankOption.account] ?? '').isEmpty,
          accountMark: !own && marks.length == 1 && marks.single.isNotEmpty
              ? parse.rows.first.account
              : null,
        );
      default:
        return const StatementNeeds();
    }
  }
  return const StatementNeeds();
}

/// The ports a statement read needs, bound by the app where the strip opens.
abstract final class BankStatementPorts {
  static StatementTextPort? pdf;
  static SourceRowKeys? keys;
}

class BankStatementAdapter implements SourceAdapter {
  const BankStatementAdapter({
    required this.sourceId,
    this.release = KindRelease.off,
    this.pdf,
    this.keys,
  });

  @override
  final SourceId sourceId;
  @override
  final KindRelease release;

  /// Tests give their own; else [BankStatementPorts].
  final StatementTextPort? pdf;
  final SourceRowKeys? keys;

  bool get _isPdf => sourceId == kBankPdfSourceId;

  @override
  Set<String> get types => const {kBankMovement};

  @override
  Future<Map<String, TypeAccess>> access(Set<String> types) async => {
    for (final t in types)
      t: t == kBankMovement ? TypeAccess.granted : TypeAccess.unavailable,
  };

  @override
  Future<Map<String, TypeAccess>> askAccess(Set<String> types) => access(types);

  /// The questions the person answers before the preview of [file]
  /// ([statementNeeds]); none for a file that gives no text (its read says
  /// why). Reads only.
  Future<StatementNeeds> needs(SourceFile file) async {
    final t = await _textOf(file);
    return t.error == null
        ? statementNeeds(t.text, file.options)
        : const StatementNeeds();
  }

  /// The statement's rows as CSV text, with the PDF lines that are no
  /// movement, or why there is none (a [BankFileError]/[BankReadError]).
  Future<({String text, List<SourceReject> rejects, String? error})> _textOf(
    SourceFile file,
  ) async {
    ({String text, List<SourceReject> rejects, String? error}) none(
      String code,
    ) => (text: '', rejects: const [], error: code);
    if (_isPdf) {
      if (!_looksLikePdf(file.bytes)) return none(BankFileError.notPdf);
      final port = pdf ?? BankStatementPorts.pdf;
      if (port == null) return none(BankFileError.pdfUnavailable);
      try {
        final rows = statementRowsFromText(await port.pdfText(file.bytes));
        // No movement and no line with a day: not a statement we can read.
        if (rows.rejects.isEmpty && !rows.csv.trim().contains('\n')) {
          return none(BankReadError.wrongFormat);
        }
        return (text: rows.csv, rejects: rows.rejects, error: null);
      } on StatementTextFailure catch (e) {
        return none(e.code);
      }
    }
    if (_looksLikePdf(file.bytes)) return none(BankFileError.notText);
    final String text;
    try {
      text = utf8.decode(file.bytes);
    } on FormatException {
      return none(BankFileError.notText);
    }
    if (text.contains('\u0000')) return none(BankFileError.notText);
    return (text: text, rejects: const <SourceReject>[], error: null);
  }

  @override
  Future<SourceRead> read(SourceReadRequest r, SourceCancel cancel) async {
    final readAt = DateTime.now();
    SourceRead failed(String code) => SourceRead(
      sourceId: sourceId,
      readAt: readAt,
      records: const [],
      error: code,
    );
    final file = r.file;
    if (file == null) return failed(BankFileError.noFile);

    final (:text, rejects: lineRejects, error: textError) = await _textOf(file);
    if (textError != null) return failed(textError);
    if (cancel.cancelled) return _cancelled(readAt);

    final parse = parseBankStatement(
      text,
      optionsOf(file.options),
      digits: currencyDigits,
    );
    if (parse.error != null) return failed(parse.error!);

    final keyPort = keys ?? BankStatementPorts.keys;
    if (keyPort == null) return failed(BankFileError.keyUnavailable);
    final key = await keyPort.keyFor(r.ownerRef);
    if (cancel.cancelled) return _cancelled(readAt);

    final accounts = statementAccounts(parse.rows, file.options);
    if (accounts == null) return failed(BankReadError.accountNeeded);
    final ids = fileRowIds([
      for (var i = 0; i < parse.rows.length; i++)
        movementIdParts(parse.rows[i], accounts[i]),
    ], key: key);
    final from = _dayOf(r.from);
    final to = _dayOf(r.to);
    final records = <SourceRecord>[];
    final rejects = [
      ...lineRejects,
      for (final x in parse.rejects)
        SourceReject(x.line, x.reason, detail: x.detail),
    ];
    for (var i = 0; i < parse.rows.length; i++) {
      final row = parse.rows[i];
      if (row.day.compareTo(from) < 0 || row.day.compareTo(to) > 0) {
        rejects.add(SourceReject(row.line, kRejectOutsidePeriod));
        continue;
      }
      records.add(
        SourceRecord(
          ref: SourceRecordRef(
            sourceId: sourceId,
            externalId: ids[i],
            readAt: readAt,
            line: row.line,
          ),
          type: kBankMovement,
          day: row.day,
          value: Money(row.minor, row.currency),
          text: row.note,
          fields: {
            'income': row.income,
            'refund': row.refund,
            for (final c in row.cells.entries) 'col:${c.key}': c.value,
          },
        ),
      );
    }
    return SourceRead(
      sourceId: sourceId,
      readAt: readAt,
      records: records,
      access: const {kBankMovement: TypeAccess.granted},
      rejects: rejects,
    );
  }

  SourceRead _cancelled(DateTime at) => SourceRead(
    sourceId: sourceId,
    readAt: at,
    records: const [],
    cancelled: true,
  );

  @override
  Proposal? toProposal(SourceRecord rec, List<StoryKind> kinds) {
    final m = rec.value;
    final income = rec.fields['income'];
    if (rec.type != kBankMovement || m is! Money || income is! bool) {
      return null;
    }
    if (m.minor <= 0) return null;
    if (!kinds.any((k) => k.id == ExpenseKind.kindId)) return null;
    return SourceExpenseProposal(
      ref: rec.ref,
      base: ExpenseProposal(
        partIndex: -1,
        span: const SourceSpan(0, 0),
        income: income,
        amount: SourcedField(
          key: 'amount',
          spec: const MoneySpec(),
          value: m,
          checkFields: const {SourceField.amount, SourceField.currency},
        ),
        day: SourcedField(
          key: 'day',
          spec: const DaySpec(),
          value: rec.day,
          checkFields: const {SourceField.day},
        ),
        note: SourcedField(
          key: 'note',
          spec: const TextSpec(),
          value: rec.text ?? '',
        ),
        writtenAt: rec.ref.readAt,
      ),
    );
  }

  @override
  String rejectReason(SourceRecord rec) => kRejectNoTarget;
}

/// The account of each row of a statement for its id. Two accounts can
/// hold the same movement on the same day, so it is part of the id. The
/// person's choice wins. Without one, the file's own mark is taken only when
/// every row has it and it is one mark for the whole file: a column whose
/// values differ (it may name the other side of each movement) or a file
/// with two accounts asks. A format whose account column names the own
/// account of each row ([BankOption.ownAccountColumn]) keeps each row's; the
/// person's choice stands only for its rows that name none.
/// Null = ask; a row is never taken without an account.
List<String>? statementAccounts(
  List<BankRow> rows,
  Map<String, String> options,
) {
  if (rows.isEmpty) return const [];
  final chosen = normalAccount(options[BankOption.account] ?? '');
  if (options[BankOption.ownAccountColumn] == 'true') {
    final each = [
      for (final r in rows)
        if (normalAccount(r.account ?? '') case final a when a.isNotEmpty)
          a
        else
          chosen,
    ];
    return each.any((a) => a.isEmpty) ? null : each;
  }
  if (chosen.isNotEmpty) return List.filled(rows.length, chosen);
  final marks = {for (final r in rows) normalAccount(r.account ?? '')};
  if (marks.length != 1 || marks.single.isEmpty) return null;
  return List.filled(rows.length, marks.single);
}

/// The parts of a movement that make its keyed id: account, day, amount,
/// currency, direction and words. A changed row is a new id (rule 2 catches
/// it); the same fee of two accounts on one day is two ids.
List<Object?> movementIdParts(BankRow row, String account) => [
  account,
  row.day,
  row.minor,
  row.currency,
  row.income ? 'in' : 'out',
  row.note,
];

/// The person's choices of [SourceFile.options].
BankStatementOptions optionsOf(Map<String, String> o) => BankStatementOptions(
  sign: switch (o[BankOption.sign]) {
    'negative_out' => BankSignRule.negativeIsOut,
    'positive_out' => BankSignRule.positiveIsOut,
    'all_in' => BankSignRule.allIn,
    _ => null,
  },
  currency: o[BankOption.currency],
  decimal: switch (o[BankOption.decimal]) {
    'dot' => BankDecimal.dot,
    'comma' => BankDecimal.comma,
    _ => BankDecimal.auto,
  },
  monthFirst: switch (o[BankOption.monthFirst]) {
    'true' => true,
    'false' => false,
    _ => null,
  },
);

/// Keyed id of one statement file for [ownerRef]'s key: the batch id of its
/// finance import run (letters and digits). The same bytes with the same
/// chosen [account] give the same id; equal bytes of two accounts do not.
String statementBatchId(Uint8List bytes, List<int> key, {String? account}) =>
    Hmac(sha256, key).convert([
      ...utf8.encode('bank-run\u001f'),
      if (account != null && normalAccount(account).isNotEmpty)
        ...utf8.encode('account\u001f${normalAccount(account)}\u001f'),
      ...bytes,
    ]).toString();

/// Row id of a record inside its run (letters and digits only).
String statementRowId(SourceRecordRef ref) =>
    ref.externalId.replaceAll('#', 'n');

bool _looksLikePdf(Uint8List b) =>
    b.length >= 5 &&
    b[0] == 0x25 &&
    b[1] == 0x50 &&
    b[2] == 0x44 &&
    b[3] == 0x46 &&
    b[4] == 0x2D;

String _dayOf(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}-${two(d.month)}-${two(d.day)}';
}

/// An expense proposal that came from a statement row: it names the row and
/// keeps it through a fix.
class SourceExpenseProposal extends ExpenseProposal {
  SourceExpenseProposal({required this.ref, required ExpenseProposal base})
    : super(
        partIndex: base.partIndex,
        span: base.span,
        income: base.income,
        amount: base.amount,
        day: base.day,
        note: base.note,
        writtenAt: base.writtenAt,
      );

  final SourceRecordRef ref;

  @override
  SourceRecordRef? get source => ref;

  @override
  Proposal withField(String key, Object? value) => SourceExpenseProposal(
    ref: ref,
    base: super.withField(key, value) as ExpenseProposal,
  );

  @override
  Proposal withDay(ResolvedDay day) => this;

  @override
  Map<String, Object?> toJson() => {
    ...super.toJson(),
    'source': '${ref.sourceId}/${ref.externalId}',
  };
}
