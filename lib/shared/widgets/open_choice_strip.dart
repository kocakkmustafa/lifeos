/// The strip of a record with an open choice (L2-230): its values and the last
/// common one, one tap settles it. It writes nothing itself.
///
/// The words come from the caller, so that every list shows the same strip.
library;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/domain/story/currency_digits.dart';
import 'package:lifeos/domain/write_gate/record_choices.dart';
import 'package:lifeos/shared/design/tokens.dart';

class OpenChoiceTexts {
  const OpenChoiceTexts({
    required this.title,
    required this.lastCommon,
    required this.noCommon,
    required this.field,
    required this.word,
  });

  final String title;

  /// The sentence around the last common value.
  final String Function(String value) lastCommon;

  /// Said when there is none.
  final String noCommon;

  /// The name of a part.
  final String Function(String field) field;

  /// The word for a stored value such as a direction or yes/no; null: the
  /// value is shown as a number, date or text.
  final String? Function(String field, Object value) word;
}

class OpenChoiceStrip extends StatelessWidget {
  const OpenChoiceStrip({
    super.key,
    required this.choice,
    required this.texts,
    required this.onPick,
  });

  final RecordChoice choice;
  final OpenChoiceTexts texts;

  /// The index of the tapped value; null while it cannot be written.
  final ValueChanged<int>? onPick;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final common = choice.common;
    final part = choice.values.every((v) => v.length == 1)
        ? choice.values.first.keys.single
        : null;
    // A single named part says which one it is; a single amount does not.
    final title = part != null && part == choice.part
        ? '${texts.title} · ${texts.field(part)}'
        : texts.title;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: LifeType.label(context)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, values) in choice.values.indexed)
                OutlinedButton(
                  key: Key('openChoice_${choice.recordId}_${choice.part}_$i'),
                  onPressed: onPick == null ? null : () => onPick!(i),
                  child: Text(_said(values, locale)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            common == null || common.isEmpty
                ? texts.noCommon
                : texts.lastCommon(_said(common, locale)),
            style: LifeType.caption(context),
          ),
        ],
      ),
    );
  }

  String _said(Map<String, Object?> values, String locale) {
    final currency = values['currency'];
    final unit = values['unit'];
    final parts = <String>[];
    for (final e in values.entries) {
      final value = e.value;
      if (value == null || e.key == 'currency' || e.key == 'unit') continue;
      // The same money twice: the plain amount is the one to read.
      if (e.key == 'amountMinor' && values['amount'] != null) continue;
      final word = texts.word(e.key, value);
      final day = e.key == 'localDay' ? DateTime.tryParse('$value') : null;
      parts.add(
        word ??
            switch (value) {
              final int minor
                  when e.key == 'amountMinor' && currency is String =>
                NumberFormat.decimalPattern(
                  locale,
                ).format(fromMinor(minor, currency)),
              final num n => NumberFormat.decimalPattern(locale).format(n),
              _ when day != null => DateFormat.yMMMd(locale).format(day),
              _ => '$value',
            },
      );
    }
    return [
      parts.join(' · '),
      if (currency is String) currency,
      if (unit is String) unit,
    ].join(' ').trim();
  }
}
