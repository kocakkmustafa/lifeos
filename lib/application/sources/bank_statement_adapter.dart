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
const kBankSourceIds = {kBankCsvSourceId, kBankPdfSourceId};

/// The one type a statement gives.
const kBankMovement = 'movement';

/// Options a screen puts into [SourceFile.options] after asking the person.
abstract final class BankOption {
  static const sign = 'sign'; // 'negative_out' | 'positive_out'
  static const currency = 'currency'; // ISO code
  static const decimal = 'decimal'; // 'dot' | 'comma'
  static const monthFirst = 'month_first'; // 'true'
}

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

/// The lines of a PDF statement as CSV rows
/// (`date,description,amount,currency,extra`) with the currency beside each
/// amount kept; a line with a day that is no movement is a reject with its
/// line, a line without a day (a heading, a page number) is no row.
({String csv, List<SourceReject> rejects}) statementRowsFromText(String text) {
  final out = StringBuffer('date,description,amount,currency,extra\n');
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
    if (d == null) continue;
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

    String text;
    var lineRejects = const <SourceReject>[];
    if (_isPdf) {
      if (!_looksLikePdf(file.bytes)) return failed(BankFileError.notPdf);
      final port = pdf ?? BankStatementPorts.pdf;
      if (port == null) return failed(BankFileError.pdfUnavailable);
      try {
        final rows = statementRowsFromText(await port.pdfText(file.bytes));
        text = rows.csv;
        lineRejects = rows.rejects;
        // No movement and no line with a day: not a statement we can read.
        if (rows.rejects.isEmpty && !rows.csv.trim().contains('\n')) {
          return failed(BankReadError.wrongFormat);
        }
      } on StatementTextFailure catch (e) {
        return failed(e.code);
      }
    } else {
      if (_looksLikePdf(file.bytes)) return failed(BankFileError.notText);
      try {
        text = utf8.decode(file.bytes);
      } on FormatException {
        return failed(BankFileError.notText);
      }
      if (text.contains('\u0000')) return failed(BankFileError.notText);
    }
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

    final ids = fileRowIds([
      for (final row in parse.rows) movementIdParts(row),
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

/// The parts of a movement that make its keyed id: day, amount, currency,
/// direction and words. A changed row is a new id (rule 2 catches it).
List<Object?> movementIdParts(BankRow row) => [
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
/// finance import run (letters and digits). The same bytes give the same id.
String statementBatchId(Uint8List bytes, List<int> key) => Hmac(
  sha256,
  key,
).convert([...utf8.encode('bank-run\u001f'), ...bytes]).toString();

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
