/// The strip of a record with an open choice (L2-230): its values and the last
/// common one, one tap settles it. It writes nothing itself.
///
/// The words come from the caller, so that every list shows the same strip.
library;

import 'package:flutter/material.dart';
import 'package:lifeos/domain/write_gate/record_choices.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/record_value_words.dart';

class OpenChoiceTexts {
  const OpenChoiceTexts({
    required this.title,
    required this.lastCommon,
    required this.noCommon,
    required this.field,
    required this.word,
    this.code,
  });

  /// The app's own words.
  factory OpenChoiceTexts.of(AppLocalizations l) => OpenChoiceTexts(
    title: l.openChoiceTitle,
    lastCommon: l.openChoiceLastCommon,
    noCommon: l.openChoiceNoCommon,
    field: (f) => recordFieldName(l, f),
    word: (v) => recordValueWord(l, v),
    code: (f, v) => recordCodeWord(l, f, v),
  );

  final String title;

  /// The sentence around the last common value.
  final String Function(String value) lastCommon;

  /// Said when there is none.
  final String noCommon;

  /// The name of a field ([recordFieldName]).
  final String? Function(String field) field;

  /// The word for a stored value ([recordValueWord]).
  final String? Function(Object? value) word;

  /// The word for a code of the app in a field ([recordCodeWord]).
  final String? Function(String field, String value)? code;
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
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(texts.title, style: LifeType.label(context)),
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
    final text = recordValuesText(
      values,
      locale: locale,
      name: texts.field,
      word: texts.word,
      code: texts.code,
    );
    // No button is ever empty.
    return text.isEmpty ? texts.word(null)! : text;
  }
}
