// The questions of the record search screen test and what each must show,
// asked through the search screen. Used on the simulator
// (integration_test/record_search_trial_test.dart) and on the host
// (test/features/search/record_search_trial_steps_test.dart), so a question
// that stops being answered is seen without a Mac.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/search/records/record_search_views.dart';
import 'package:lifeos/features/search/search_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'enter_text_with_focus.dart';

const _water = 'health:log:log-1:water_ml';
const _sleep = 'health:log:log-1:sleep_hours';
const _food = 'money:tx-food';
const _gym = 'money:tx-gym';
const _study = 'table:study_daily_logs:study-1';
const _run = 'table:routines:routine-1';
const _bike = 'table:physical_assets:bike-1';

/// Question and the records it must show; an empty set: nothing is found.
const Map<String, List<(String, Set<String>)>> recordSearchQuestions = {
  'tr': [
    // What was eaten and drunk.
    ('mercimek çorbası ne zaman yedim', {_food}),
    ('ne kadar su içtim', {_water}),
    // What was spent.
    ('bugün ne kadar harcadım', {_food, _gym}),
    // When something was done.
    ('en son ne zaman ders çalıştım', {_study}),
    ('en son ne zaman koşu yaptım', {_run}),
    ('kaç saat uyudum', {_sleep}),
    // A thing that is owned.
    ('bisiklet', {_bike}),
    ('zeplin', {}),
  ],
  'en': [
    ('when did I eat lentil soup', {_food}),
    ('how much water did I drink', {_water}),
    ('how much did I spend today', {_food, _gym}),
    ('when did I last study', {_study}),
    ('when did I last go for a run', {_run}),
    ('how many hours did I sleep', {_sleep}),
    ('bicycle', {_bike}),
    ('zeppelin', {}),
  ],
};

const String _hitKey = 'record-hit-';

final Finder _hits = find.byWidgetPredicate((w) {
  final key = w.key;
  return key is ValueKey<String> && key.value.startsWith(_hitKey);
}, skipOffstage: false);

/// The records the screen holds now, also those scrolled out of sight.
Set<String> _shown() => {
  for (final element in _hits.evaluate())
    (element.widget.key! as ValueKey<String>).value.substring(_hitKey.length),
};

/// Asks every question of [language] on the open search screen, opens one
/// record from its result and comes back. [settle] lets the screen work a
/// short while; [picture] takes a picture of what is there.
Future<void> askRecordSearch(
  WidgetTester tester,
  String language, {
  required Future<void> Function() settle,
  Future<void> Function(String name)? picture,
}) async {
  Future<void> until(String what, bool Function() done) async {
    for (var i = 0; i < 60; i++) {
      if (done()) return;
      await settle();
    }
    fail('not reached: $what; on the screen: ${_shown()}');
  }

  Future<void> ask(String question) async {
    final field = find.byType(TextField, skipOffstage: false).first;
    // Seeing an answer may have scrolled the field away: back to the top.
    tester
        .state<NestedScrollViewState>(find.byType(NestedScrollView))
        .outerController
        .jumpTo(0);
    await settle();
    // Back from a record the field has no connection to the keyboard; the
    // helper taps it first.
    await enterTextWithFocus(tester, field, '');
    await until('empty before "$question"', () => _shown().isEmpty);
    await enterTextWithFocus(tester, field, question);
    await settle();
    // The keyboard would cover the answers in the pictures.
    FocusManager.instance.primaryFocus?.unfocus();
    await settle();
  }

  await until(
    'search screen',
    () => find.byType(TextField).evaluate().isNotEmpty,
  );
  final l10n = AppLocalizations.of(tester.element(find.byType(SearchScreen)))!;
  var number = 0;
  for (final (question, expected) in recordSearchQuestions[language]!) {
    number++;
    debugPrint('trial: question $number: $question');
    await ask(question);
    if (expected.isEmpty) {
      await until(
        'nothing found for "$question"',
        () => find.text(l10n.searchNoResultsMessage).evaluate().isNotEmpty,
      );
      expect(_shown(), isEmpty, reason: question);
      await picture?.call('$number-nothing-found');
      continue;
    }
    await until(
      '"$question" shows $expected',
      () => _shown().containsAll(expected),
    );
    expect(_shown(), expected, reason: question);
    await tester.ensureVisible(_hits.first);
    await settle();
    await picture?.call('$number-answer');

    // Open the first answer: what was eaten.
    if (number == 1) {
      final hit = find.byKey(const ValueKey('$_hitKey$_food'));
      await tester.ensureVisible(hit);
      await settle();
      await tester.tap(hit);
      await settle();
      final words = find.byWidgetPredicate(
        (w) => w is SelectableText && (w.data ?? '').contains('mercimek'),
      );
      await until('the opened record', () => words.evaluate().isNotEmpty);
      await picture?.call('$number-opened');
      GoRouter.of(tester.element(find.byType(RecordSearchView))).pop();
      await until(
        'back at the answers',
        () => find.byType(RecordSearchView).evaluate().isEmpty,
      );
    }
  }
}
