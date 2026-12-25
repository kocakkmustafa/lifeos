// Package 20: a habit check from a source names the person's own habit, the
// one they matched to the routine; the routine's id is never on the card.
// Invented values only.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/habit_check_kind.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/features/story/strip_words.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  final ref = SourceRecordRef(
    sourceId: 'file:loop',
    externalId: 'x1',
    readAt: DateTime(2026, 12, 23),
  );

  HabitCheckProposal check(String habit) => HabitCheckProposal(
    ref: ref,
    routineId: 'routine-evening-walk',
    habit: habit,
    day: '2026-12-22',
    skipped: false,
  );

  test('the routine field reads the habit\'s name in every language', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final w = StripWords(lookupAppLocalizations(locale), locale.toString());
      final p = check('Akşam yürüyüşü');
      final f = p.fields.firstWhere((f) => f.key == 'routine');
      expect(w.value(p.kindId, f), 'Akşam yürüyüşü', reason: '$locale');
      for (final f in p.fields) {
        final shown = w.value(p.kindId, f) ?? '';
        expect(shown, isNot(contains('routine-')), reason: '$locale');
      }
    }
  });

  test('where a source item came from reads words, never the source id', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final w = StripWords(lookupAppLocalizations(locale), locale.toString());
      for (final id in [
        'file:loop', 'file:daylio', 'file:fuelio', 'file:dayone', //
        'file:mindsera', 'file:monarch', 'file:streaks', 'file:bank_csv',
        'file:bank_pdf', 'file:table', 'file:something_new',
      ]) {
        final name = w.sourceName(
          SourceRecordRef(
            sourceId: id,
            externalId: 'x',
            readAt: DateTime(2026),
          ),
        );
        expect(name, isNot(contains('file:')), reason: '$locale $id');
        expect(name, isNot(contains('_')), reason: '$locale $id');
        expect(name.trim(), isNotEmpty, reason: '$locale $id');
      }
    }
  });

  test('a habit without a name is not said, never its routine id', () {
    final w = StripWords(lookupAppLocalizations(const Locale('en')), 'en');
    final p = check('  ');
    final f = p.fields.firstWhere((f) => f.key == 'routine');
    expect(w.value(p.kindId, f), isNull);
  });
}
