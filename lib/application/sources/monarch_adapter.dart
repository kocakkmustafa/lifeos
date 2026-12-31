/// L2-160 — the transactions export of Monarch (CSV with the columns Date,
/// Merchant, Category, Account, Original Statement, Notes, Amount, Tags) as
/// a source of the strip, read by the statement reader of L2-155 with its
/// rules: one run per file, keyed row ids per owner, the currency asked
/// (the export names none), never taken from the profile in silence.
///
/// What the format says and this reader keeps: a minus is money out, a plus
/// money in (the person may still choose otherwise); the Account column is
/// the person's own account of each row (one export holds all accounts), so
/// each row keeps its own; a move between two own accounts (category
/// Transfer, Credit Card Payment or Balance Adjustments) is no spending and
/// no income: counted as `transfer`, never written. A movement of the bank
/// statement that is already saved is met as a conflict by the expense
/// kind's doubles rule (rule 2), never written a second time by default.
library;

import 'dart:convert';

import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/domain/compute/import_parsers/bank_statement_parser.dart'
    show BankReadError;
import 'package:lifeos/domain/compute/import_parsers/csv_reader.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';

/// A move between two own accounts: no spending, no income.
const kRejectTransfer = 'transfer';

/// Monarch's own categories of moves between accounts.
const _transferCategories = {
  'transfer',
  'credit card payment',
  'balance adjustments',
};

/// Whether the first row of [text] has the columns every Monarch export has.
bool isMonarchHeader(String text) {
  final rows = readCsvRows(text);
  final head = rows.isEmpty
      ? const <String>[]
      : [
          for (final h in rows.first.cells)
            h.replaceAll('\uFEFF', '').trim().toLowerCase(),
        ];
  const columns = ['date', 'merchant', 'category', 'account', 'amount'];
  return columns.every(head.contains);
}

class MonarchAdapter extends BankStatementAdapter {
  const MonarchAdapter({super.release, super.keys})
    : super(sourceId: kMonarchSourceId);

  /// What the format says; the person may still choose the sign.
  SourceFile _withRules(SourceFile file) => SourceFile(
    name: file.name,
    bytes: file.bytes,
    options: {
      BankOption.sign: 'negative_out',
      ...file.options,
      BankOption.ownAccountColumn: 'true',
    },
  );

  @override
  Future<StatementNeeds> needs(SourceFile file) async {
    try {
      if (!isMonarchHeader(utf8.decode(file.bytes))) {
        return const StatementNeeds();
      }
    } on FormatException {
      return const StatementNeeds();
    }
    return super.needs(_withRules(file));
  }

  @override
  Future<SourceRead> read(SourceReadRequest r, SourceCancel cancel) async {
    final file = r.file;
    if (file == null) return super.read(r, cancel);
    String text;
    try {
      text = utf8.decode(file.bytes);
    } on FormatException {
      return super.read(r, cancel); // says not_text
    }
    if (!isMonarchHeader(text)) {
      return SourceRead(
        sourceId: sourceId,
        readAt: DateTime.now(),
        records: const [],
        error: BankReadError.wrongFormat,
      );
    }
    final read = await super.read(
      SourceReadRequest(
        ownerRef: r.ownerRef,
        types: r.types,
        from: r.from,
        to: r.to,
        file: _withRules(file),
      ),
      cancel,
    );
    if (read.error != null || read.cancelled) return read;
    final kept = <SourceRecord>[];
    final rejects = [...read.rejects];
    for (final rec in read.records) {
      final category = rec.fields.entries
          .where((e) => e.key.toLowerCase() == 'col:category')
          .map((e) => '${e.value}'.trim().toLowerCase())
          .firstOrNull;
      if (_transferCategories.contains(category)) {
        rejects.add(SourceReject(rec.ref.line, kRejectTransfer));
      } else {
        kept.add(rec);
      }
    }
    return SourceRead(
      sourceId: read.sourceId,
      readAt: read.readAt,
      records: kept,
      access: read.access,
      rejects: rejects,
    );
  }
}
