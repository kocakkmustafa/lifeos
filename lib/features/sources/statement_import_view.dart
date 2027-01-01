/// L2-155, L2-160 — the parts of the file way in that only a money statement
/// has: the questions before its preview (which account, how money out is
/// marked, the order of the dates, the currency, the decimal sign), and the
/// movements to look at before the yes, with the choice for those that may
/// be saved already (keep the saved one, or keep both; a statement never
/// replaces a saved movement).
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/domain/sources/source_types.dart' show SourceId;
import 'package:lifeos/domain/story/story_duplicates.dart' show ConflictChoice;
import 'package:lifeos/domain/story/story_pipeline.dart' show StripItem;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/currency_sign.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Whether [answers] (keys of [BankOption]) say everything [needs] asks.
bool statementAnswered(StatementNeeds needs, Map<String, String> answers) {
  bool has(String key) => (answers[key] ?? '').trim().isNotEmpty;
  return (!needs.sign || has(BankOption.sign)) &&
      (!needs.dateOrder || has(BankOption.monthFirst)) &&
      (!needs.currency || has(BankOption.currency)) &&
      (!needs.decimal || has(BankOption.decimal)) &&
      (!needs.account ||
          normalAccount(answers[BankOption.account] ?? '').isNotEmpty);
}

/// The questions of one statement. Nothing is chosen for the person: only
/// the account the file names stands in its field as a suggestion.
class StatementQuestionsView extends StatelessWidget {
  const StatementQuestionsView({
    super.key,
    required this.needs,
    required this.answers,
    required this.currencies,
    required this.onAnswer,
  });

  final StatementNeeds needs;
  final Map<String, String> answers;

  /// The codes the app keeps money in.
  final List<String> currencies;
  final void Function(String option, String value) onAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget pick(String option, String question, Map<String, String> choices) =>
        Padding(
          padding: const EdgeInsets.only(bottom: LifeTokens.space3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(question, style: LifeType.body(context)),
              DropdownButton<String>(
                key: ValueKey('src-statement-$option'),
                isExpanded: true,
                value: answers[option],
                hint: const Text('—'),
                items: [
                  for (final MapEntry(key: value, value: label)
                      in choices.entries)
                    DropdownMenuItem(value: value, child: Text(label)),
                ],
                onChanged: (v) {
                  if (v != null) onAnswer(option, v);
                },
              ),
            ],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (needs.account)
          Padding(
            padding: const EdgeInsets.only(bottom: LifeTokens.space3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.srcErrAccount, style: LifeType.body(context)),
                TextFormField(
                  key: const ValueKey('src-statement-account'),
                  initialValue: answers[BankOption.account] ?? '',
                  maxLength: 60,
                  decoration: InputDecoration(
                    labelText: l10n.srcStatementAccount,
                    helperText: l10n.srcStatementAccountHint,
                    helperMaxLines: 4,
                  ),
                  onChanged: (v) => onAnswer(BankOption.account, v),
                ),
              ],
            ),
          ),
        if (needs.sign)
          pick(BankOption.sign, l10n.srcErrSignRule, {
            'negative_out': l10n.srcStatementSignMinus,
            'positive_out': l10n.srcStatementSignPlus,
            'all_in': l10n.srcStatementSignAllIn,
          }),
        if (needs.dateOrder)
          pick(BankOption.monthFirst, l10n.srcErrDateOrder, {
            'false': l10n.srcStatementDayFirst,
            'true': l10n.srcStatementMonthFirst,
          }),
        if (needs.currency)
          pick(BankOption.currency, l10n.srcErrCurrency, {
            for (final c in currencies) c: c,
          }),
        if (needs.decimal)
          pick(BankOption.decimal, l10n.srcStatementDecimal, const {
            'comma': '1.234,56',
            'dot': '1,234.56',
          }),
      ],
    );
  }
}

/// The movements of a statement before the yes: every amount with its sign,
/// the sums, and below them those that may be saved already.
List<Widget> statementMovements(
  BuildContext context, {
  required FilePreview preview,
  required void Function(String itemId, bool keepBoth)? onKeepBoth,
}) {
  final l10n = AppLocalizations.of(context)!;
  final fresh = preview.newMovements;
  final maybe = preview.maybeMovements;
  if (fresh.isEmpty && maybe.isEmpty) return const [];
  var income = 0, expense = 0;
  String? code;
  for (final i in [
    ...fresh,
    ...maybe.where((i) => i.conflict == ConflictChoice.keepBoth),
  ]) {
    final p = i.proposal as ExpenseProposal;
    final m = p.money!;
    code = m.currency;
    p.income ? income += m.minor : expense += m.minor;
  }
  return [
    _text(l10n.srcStatementCheck, LifeType.body(context)),
    if (code != null)
      _text(
        l10n.srcStatementTotals(
          _amount(context, income, code),
          _amount(context, expense, code),
        ),
        LifeType.body(context),
        key: const ValueKey('src-statement-totals'),
      ),
    for (final i in fresh) _MovementRow(i),
    if (maybe.isNotEmpty) ...[
      const SizedBox(height: LifeTokens.space3),
      _text(
        l10n.srcStatementMaybe,
        LifeType.body(context),
        key: const ValueKey('src-statement-maybe'),
      ),
      for (final i in maybe) ...[
        _MovementRow(i),
        DropdownButton<bool>(
          key: ValueKey('src-maybe-${i.itemId}'),
          isExpanded: true,
          value: i.conflict == ConflictChoice.keepBoth,
          items: [
            DropdownMenuItem(value: false, child: Text(l10n.stripKeepExisting)),
            DropdownMenuItem(value: true, child: Text(l10n.stripKeepBoth)),
          ],
          onChanged: onKeepBoth == null
              ? null
              : (v) => onKeepBoth(i.itemId, v ?? false),
        ),
      ],
    ],
    const SizedBox(height: LifeTokens.space3),
  ];
}

/// The line about what the format of [id] cannot tell, or null.
String? statementNote(AppLocalizations l10n, SourceId id) =>
    id == kMonarchSourceId ? l10n.srcMonarchNote : null;

Widget _text(String s, TextStyle style, {Key? key}) => Padding(
  padding: const EdgeInsets.only(bottom: LifeTokens.space3),
  child: Text(s, key: key, style: style),
);

String _amount(
  BuildContext context,
  int minor,
  String code, {
  bool signed = false,
}) => lifeMoney(
  minor < 0 ? -fromMinor(-minor, code) : fromMinor(minor, code),
  symbol: currencySign(code),
  signed: signed,
  locale: Localizations.localeOf(context).toString(),
  fractionDigits: currencyDigits(code),
);

class _MovementRow extends StatelessWidget {
  const _MovementRow(this.item);
  final StripItem item;

  @override
  Widget build(BuildContext context) {
    final p = item.proposal as ExpenseProposal;
    final m = p.money!;
    final day = DateTime.parse(p.dayValue!);
    final note = (p.note.value as String?) ?? '';
    return Padding(
      key: ValueKey('src-movement-${item.itemId}'),
      padding: const EdgeInsets.only(bottom: LifeTokens.space2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              [
                DateFormat.yMd(
                  Localizations.localeOf(context).toString(),
                ).format(day),
                if (note.isNotEmpty) note,
              ].join(' · '),
              style: LifeType.caption(context),
            ),
          ),
          const SizedBox(width: LifeTokens.space2),
          Text(
            _amount(
              context,
              p.income ? m.minor : -m.minor,
              m.currency,
              signed: true,
            ),
            style: LifeType.caption(context),
          ),
        ],
      ),
    );
  }
}
