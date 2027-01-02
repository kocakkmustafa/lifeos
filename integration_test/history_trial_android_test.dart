// Screen test for the Android emulator (L2-080): the history of saved records,
// as a guest and with an account, and after a new start. It is not run by
// `flutter test`: integration_test/android_history_trial.py builds the app with
// this file as its entry point, starts it once per phase and reads what it
// writes into the app's documents folder:
//   trial_phase   written by the script: what this start has to do
//   trial_shot    written here: "take a picture now"; the script deletes it
//   trial_result  written here: "PASS" or "FAIL: ..."
// The app's own main() runs. The story switch and the kinds that read the
// sentences below are off in the source; the CI job turns them on in its own
// copy before the build. The accounts live on a local stack; all accounts and
// records are invented. What is checked is printed as "history: ..." lines.
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/features/finance/finance_a_parts.dart'
    show FinRow, finMonthName;
import 'package:lifeos/features/finance/finance_transactions_screen.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_finans_a.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/pump_app.dart' show pumpFor;

const _password = 'Sample-pass-1';

/// One start of the app may take only so long: a person's records are walked
/// in two starts, this many in the first.
const _inFirstStart = 2;

/// The first account of a phone takes over what a guest had; it signs in and
/// out before the guest writes, so that the guest's records stay the guest's.
const _first = 'trial-first@example.com';
const _second = 'trial-history@example.com';

enum _State { saved, changed, deleted }

/// One sentence of the chat, how it is corrected and what the card says.
class _Record {
  const _Record(
    this.group,
    this.words, {
    required this.kind,
    required this.field,
    required this.typed,
    required this.before,
    required this.after,
    this.end = _State.changed,
    this.undoCorrection = false,
  });

  final String group;
  final String words;
  final String kind;

  /// The field of the form that is changed, and what is typed into it.
  final String field;
  final String typed;

  /// Text the card holds before and after the correction.
  final String before;
  final String after;

  /// How the record is left for the new start.
  final _State end;

  /// The correction is taken back before the record is deleted.
  final bool undoCorrection;
}

class _Person {
  const _Person(this.name, this.email, this.records, this.fileNote);

  final String name;
  final String? email;
  final List<_Record> records;

  /// The note of the movement that comes from a file.
  final String fileNote;
}

const _guest = _Person('guest', null, [
  _Record(
    'mood',
    'my mood was 4 out of 5 today',
    kind: 'measure',
    field: 'value',
    typed: '2',
    before: '4',
    after: '2',
  ),
  _Record(
    'water',
    'today I drank 2 liters of water',
    kind: 'measure',
    field: 'value',
    typed: '3000',
    before: '2,000',
    after: '3,000',
    undoCorrection: true,
    end: _State.saved,
  ),
  _Record(
    'money',
    'coffee 4 dollars',
    kind: 'expense',
    field: 'amount',
    typed: '7',
    before: '4',
    after: '7',
  ),
  _Record(
    'day',
    'I need to write the report today',
    kind: 'task',
    field: 'title',
    typed: 'send the report',
    before: 'write the report',
    after: 'send the report',
    end: _State.deleted,
  ),
  _Record(
    'body',
    'my weight is 72.4 kg',
    kind: 'body',
    field: 'value',
    typed: '71.9',
    before: '72.4',
    after: '71.9',
  ),
  _Record(
    'life',
    'new category: reading',
    kind: 'category',
    field: 'title',
    typed: 'books',
    before: 'reading',
    after: 'books',
  ),
  _Record(
    'plan of money',
    'set a monthly grocery budget of 400 USD',
    kind: 'finance_budget',
    field: 'amount',
    typed: '450',
    before: '400',
    after: '450',
  ),
], 'Invented bread from a file');

const _account = _Person('account', _second, [
  _Record(
    'mood',
    'my mood was 3 out of 5 today',
    kind: 'measure',
    field: 'value',
    typed: '5',
    before: '3',
    after: '5',
  ),
  _Record(
    'water',
    'today I drank 1 liter of water',
    kind: 'measure',
    field: 'value',
    typed: '4000',
    before: '1,000',
    after: '4,000',
    undoCorrection: true,
    end: _State.saved,
  ),
  _Record(
    'money',
    'lunch 6 dollars',
    kind: 'expense',
    field: 'amount',
    typed: '9',
    before: '6',
    after: '9',
  ),
  _Record(
    'day',
    'I need to prepare the slides today',
    kind: 'task',
    field: 'title',
    typed: 'send the slides',
    before: 'prepare the slides',
    after: 'send the slides',
    end: _State.deleted,
  ),
  _Record(
    'body',
    'my weight is 65.2 kg',
    kind: 'body',
    field: 'value',
    typed: '64.8',
    before: '65.2',
    after: '64.8',
  ),
  _Record(
    'life',
    'new category: gardening',
    kind: 'category',
    field: 'title',
    typed: 'plants',
    before: 'gardening',
    after: 'plants',
  ),
  _Record(
    'plan of money',
    'set a monthly transport budget of 120 USD',
    kind: 'finance_budget',
    field: 'amount',
    typed: '150',
    before: '120',
    after: '150',
  ),
], 'Invented ticket from a file');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('history of saved records', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final phase = (await File(
      '${documents.path}/trial_phase',
    ).readAsString()).trim();
    final result = File('${documents.path}/trial_result');
    final trial = _Trial(tester, documents);
    try {
      expect(
        StoryKinds.live().all.map((k) => k.id),
        containsAll({for (final r in _guest.records) r.kind}),
        reason: 'the job turns the story switch on and releases these kinds',
      );
      await trial.startApp();
      switch (phase) {
        case 'guest':
          await trial.signIn(_first);
          await trial.signOut();
          await trial.walk(_guest);
        case 'guest-more':
          await trial.walkMore(_guest);
        case 'guest-restarted':
          await trial.expectKept(_guest, '3-guest-after-restart');
        case 'account':
          await trial.signIn(_second);
          await trial.expectNothing('4-account-before-writing');
          await trial.walk(_account);
        case 'account-more':
          expect(trial.signedIn(), _second);
          await trial.walkMore(_account);
        case 'account-restarted':
          expect(trial.signedIn(), _second);
          await trial.expectKept(_account, '6-account-after-restart');
          await trial.signOut();
          await trial.expectKept(_guest, '7-guest-after-account');
        default:
          fail('unknown phase $phase');
      }
      // Let the session reach the disk before the app is closed.
      await pumpFor(tester, const Duration(seconds: 2));
      await result.writeAsString('PASS', flush: true);
    } catch (error, stack) {
      // Said first: the picture itself can fail.
      final where = '$stack'
          .split('\n')
          .where((line) => line.contains('history_trial'))
          .join('\n');
      final report = 'FAIL: $error\n$where';
      debugPrint(report);
      try {
        await trial.picture('failed-$phase');
      } catch (noPicture) {
        debugPrint('no picture of the failure: ${noPicture.runtimeType}');
      }
      await result.writeAsString(report, flush: true);
      rethrow;
    }
  });
}

class _Trial {
  _Trial(this.tester, this.documents);

  final WidgetTester tester;
  final Directory documents;

  /// Starts the app as a person does.
  Future<void> startApp() async {
    // main() installs its own error handlers; the test needs its own back.
    final onFlutterError = FlutterError.onError;
    final onPlatformError = PlatformDispatcher.instance.onError;
    await app.main();
    try {
      var opened = false;
      unawaited(DatabaseBootManager.opened.then((_) => opened = true));
      await until('database open', () => opened);
      await pumpFor(tester, const Duration(seconds: 3));
    } finally {
      FlutterError.onError = onFlutterError;
      PlatformDispatcher.instance.onError = onPlatformError;
    }
    await atHome();
  }

  /// Passes the first-run gates of whoever uses the app now (each account
  /// has its own).
  Future<void> atHome() async {
    await HiveService.writeAgeDeclaration('adult');
    await HiveService.writeMedicalDisclaimerAccepted(true);
    await HiveService.writeOnboardingCompleted(true);
    final prefs = await SharedPreferences.getInstance();
    for (final category in MemoryCategoryPreferences.categories) {
      await prefs.setBool(MemoryCategoryPreferences.key(category), true);
    }
    router.go('/home');
    router.refresh();
    await until('home screen', () => _there(find.byType(LifeDock)));
    ProviderScope.containerOf(
      tester.element(find.byType(LifeDock)),
    ).invalidate(memoryCategoryPreferencesProvider);
  }

  // ── Account ─────────────────────────────────────────────────────────

  String? signedIn() => Supabase.instance.client.auth.currentUser?.email;

  Future<void> signIn(String email) async {
    unawaited(router.push('/auth'));
    await _type(find.byKey(const Key('auth_email')), email);
    await _type(find.byKey(const Key('auth_password')), _password);
    await _tap(find.byKey(const Key('auth_submit')));
    await until(
      'signed in as $email',
      () => signedIn() == email,
      seen: () => 'signed in: ${signedIn()}',
    );
    await pumpFor(tester, const Duration(seconds: 2));
    await atHome();
    _say('signed in as $email');
  }

  Future<void> signOut() async {
    unawaited(router.push('/settings'));
    await until('Settings', () => _there(find.byType(SettingsScreen)));
    await pumpFor(tester);
    await _tap(find.text(_words(SettingsScreen).settingsRowSignOutTitle));
    await _tap(find.byKey(const Key('settingsSignOutConfirm')));
    await until('signed out', () => signedIn() == null);
    await pumpFor(tester, const Duration(seconds: 2));
    await atHome();
    _say('signed out');
  }

  // ── The walk of one person ──────────────────────────────────────────

  Future<void> walk(_Person person) async {
    final step = _step(person);
    await _write(person);
    await _import(person);

    await openHistory();
    final l = _words(StoryHistoryScreen);
    for (final r in person.records) {
      await _expectCard(l, r, _State.saved, r.before);
    }
    await _expectOnly(person);
    await picture('$step-history');

    for (final r in person.records.take(_inFirstStart)) {
      await _walkRecord(l, r, step);
    }
    await _closeHistory();
  }

  /// The rest of the walk, in a start of its own.
  Future<void> walkMore(_Person person) async {
    final step = _step(person);
    await openHistory();
    final l = _words(StoryHistoryScreen);
    for (final r in person.records.skip(_inFirstStart)) {
      await _walkRecord(l, r, step);
    }
    await _closeHistory();

    await _deleteImportedAndUndo(person, '$step-file');
    await openHistory();
    await _expectOnly(person);
    await _closeHistory();
  }

  String _step(_Person person) => person == _guest ? '1-guest' : '5-account';

  /// Corrects, deletes and brings back one record of the open history.
  Future<void> _walkRecord(AppLocalizations l, _Record r, String step) async {
    await _correct(r);
    await _expectCard(l, r, _State.changed, r.after);
    if (r.undoCorrection) {
      await _tapOnCard(r, 'story_history_undo_');
      await _expectCard(l, r, _State.saved, r.before);
      await _correct(r);
      await _expectCard(l, r, _State.changed, r.after);
    }
    await _tapOnCard(r, 'story_history_delete_');
    await _tap(find.byKey(const Key('story_history_delete_yes')));
    await _expectCard(l, r, _State.deleted, null);
    await picture('$step-${r.group.replaceAll(' ', '-')}-deleted');
    await _tapOnCard(r, 'story_history_undo_');
    await _expectCard(l, r, _State.changed, r.after);
    // The newest change that stands is the correction: once more takes it
    // back, so that a record can be left as it was saved.
    switch (r.end) {
      case _State.saved:
        await _tapOnCard(r, 'story_history_undo_');
        await _expectCard(l, r, _State.saved, r.before);
      case _State.deleted:
        await _tapOnCard(r, 'story_history_delete_');
        await _tap(find.byKey(const Key('story_history_delete_yes')));
        await _expectCard(l, r, _State.deleted, null);
      case _State.changed:
    }
  }

  /// Every record and the movement of the file as [person] left them, and
  /// nothing of the other person.
  Future<void> expectKept(_Person person, String name) async {
    await openHistory();
    final l = _words(StoryHistoryScreen);
    for (final r in person.records) {
      await _expectCard(l, r, r.end, switch (r.end) {
        _State.saved => r.before,
        _State.changed => r.after,
        _State.deleted => null,
      });
    }
    await _expectOnly(person);
    await picture(name);
    await _closeHistory();
    await _openTransactions();
    await _expectFileRow(person);
    await picture('$name-money');
    router.go('/home');
    await pumpFor(tester);
  }

  /// A new account sees no record of the guest.
  Future<void> expectNothing(String name) async {
    unawaited(router.push('/health/timeline'));
    await _tap(find.byKey(const Key('story_history_open')));
    await until(
      'the history is empty',
      () => _there(find.text(_words(StoryHistoryScreen).storyHistoryEmpty)),
    );
    await picture(name);
    _say('the new account sees an empty history');
    await _closeHistory();
    await _openTransactions();
    for (final back in [1, 0]) {
      await _showMonth(back);
      expect(_fileRow(_guest.fileNote), findsNothing);
      expect(find.byType(FinRow), findsNothing);
    }
    _say('the new account sees no movement');
    router.go('/home');
    await pumpFor(tester);
  }

  /// Says each sentence in the chat and saves what the strip offers.
  Future<void> _write(_Person person) async {
    unawaited(router.push('/chat'));
    final save = _byPrefix('strip-save-');
    for (final r in person.records) {
      await _type(find.byKey(const ValueKey('chat-input')), r.words);
      await _tap(find.byKey(const ValueKey('chat-send')));
      await until('the strip offers "${r.words}"', () => _there(save));
      await _tap(save);
      await until(
        '"${r.words}" is saved',
        () => !_there(save) && _there(_byPrefix('strip-undo-')),
      );
      _say('${person.name} said "${r.words}" and saved it');
    }
    router.go('/home');
    await pumpFor(tester);
  }

  /// One movement that came from a file, through the import's own service.
  Future<void> _import(_Person person) async {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(LifeDock)),
    );
    final service = container.read(importApplyServiceProvider);
    final plan = await service.planImport([
      ImportRow(
        kind: ImportRowKind.financeExpense,
        date: DateTime.now(),
        sourceLine: 2,
        amount: 12,
        note: person.fileNote,
      ),
    ]);
    final done = await service.apply(plan);
    expect(done.written, 1, reason: 'one movement of the file');
    await pumpFor(tester);
  }

  /// The movement of the file offers only "Delete"; the delete is undone.
  Future<void> _deleteImportedAndUndo(_Person person, String name) async {
    await _openTransactions();
    await _expectFileRow(person);
    await _tap(_fileRow(person.fileNote));
    final delete = find.byKey(const Key('saved_record_delete'));
    await until('the movement offers delete', () => _there(delete));
    expect(find.byKey(const Key('saved_record_correct')), findsNothing);
    _say('${person.name}: the movement of the file offers delete only');
    await picture('$name-delete-only');
    await _tap(delete);
    await _tap(find.byKey(const Key('saved_record_delete_yes')));
    final l = _words(FinanceTransactionsScreen);
    await until(
      'the movement of the file is gone',
      () =>
          !_there(_fileRow(person.fileNote)) && _there(find.text(l.stripUndo)),
    );
    _say('${person.name}: the movement of the file is deleted');
    await _tap(find.text(l.stripUndo));
    await _expectFileRow(person);
    _say('${person.name}: undo brought the movement of the file back');
    router.go('/home');
    await pumpFor(tester);
  }

  // ── The history ─────────────────────────────────────────────────────

  Future<void> openHistory() async {
    unawaited(router.push('/health/timeline'));
    await _tap(find.byKey(const Key('story_history_open')));
    await until(
      'the history is open',
      () => _there(find.byType(StoryHistoryScreen)) && _there(_cards()),
    );
  }

  Future<void> _closeHistory() async {
    router.pop();
    await pumpFor(tester);
    router.go('/home');
    await pumpFor(tester);
  }

  Finder _cards() => find.byWidgetPredicate((w) {
    final key = w.key;
    return w is LifeCard &&
        key is ValueKey<String> &&
        key.value.startsWith('story_history_');
  });

  ScrollPosition _list() => tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.descendant(
                of: find.byType(StoryHistoryScreen),
                matching: find.byType(ListView),
              ),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position;

  /// The card of [r], scrolled to from the top: a long list builds only what
  /// is near.
  Future<Finder> _card(_Record r) async {
    final card = find.ancestor(
      of: find.text('"${r.words}"'),
      matching: _cards(),
    );
    await until(
      'the history is read',
      () => !_there(find.byType(CircularProgressIndicator)) && _there(_cards()),
    );
    _list().jumpTo(0);
    await pumpFor(tester, const Duration(milliseconds: 300));
    for (var i = 0; i < 60 && !_there(card); i++) {
      final at = _list();
      at.jumpTo(math.min(at.pixels + 200, at.maxScrollExtent));
      await pumpFor(tester, const Duration(milliseconds: 200));
    }
    if (!_there(card)) {
      fail('no card for "${r.words}"; on the screen: ${_texts()}');
    }
    await tester.ensureVisible(card);
    await pumpFor(tester, const Duration(milliseconds: 300));
    return card;
  }

  /// The card says [state], holds [value] (none once deleted) and offers what
  /// that state allows.
  Future<void> _expectCard(
    AppLocalizations l,
    _Record r,
    _State state,
    String? value,
  ) async {
    final word = switch (state) {
      _State.saved => l.storyHistorySaved,
      _State.changed => l.storyHistoryChanged,
      _State.deleted => l.storyHistoryDeleted,
    };
    var line = '';
    var seen = '';
    for (var i = 0; i < 100; i++) {
      final card = await _card(r);
      final texts = [
        for (final t in tester.widgetList<Text>(
          find.descendant(of: card, matching: find.byType(Text)),
        ))
          ?t.data,
      ];
      // The words of the record come first, its state and values second.
      line = texts.length > 1 ? texts[1] : '';
      seen = '$texts';
      final parts = line.split(' · ');
      final values = parts.skip(1).join(' · ');
      final right =
          parts.first == word &&
          (value == null ? values.isEmpty : _holds(values, value));
      if (right) break;
      await pumpFor(tester, const Duration(milliseconds: 300));
      line = '';
    }
    if (line.isEmpty) {
      fail('${r.group}: wanted "$word" with "$value", the card says $seen');
    }
    final card = await _card(r);
    Finder offer(String prefix) =>
        find.descendant(of: card, matching: _byPrefix(prefix));
    final deleted = state == _State.deleted;
    expect(
      offer('story_history_delete_'),
      deleted ? findsNothing : findsOneWidget,
      reason: '${r.group}: delete',
    );
    expect(
      offer('story_history_correct_'),
      deleted ? findsNothing : findsOneWidget,
      reason: '${r.group}: correct',
    );
    expect(
      offer('story_history_undo_'),
      state == _State.saved ? findsNothing : findsOneWidget,
      reason: '${r.group}: undo',
    );
    _say('${r.group}: $line');
  }

  /// [values] holds [wanted] as a whole number or word, not as a part of a
  /// longer number.
  /// A day ("Jan 2, 2027") and the scale of a mood ("of 5") are no values:
  /// they would pass a value that was not written.
  bool _holds(String values, String wanted) =>
      RegExp(
        '(^|[^0-9.,])${RegExp.escape(wanted)}([.,]0+)?(\$|[^0-9.,]|[.,](\$|\\s))',
      ).hasMatch(
        values
            .replaceAll(RegExp(r'[A-Z][a-z]{2} \d{1,2}, \d{4}'), '')
            .replaceAll(RegExp(r' of \d+'), ''),
      );

  /// The history holds [person]'s records, each once, and no other. A long
  /// list builds only the cards near the view, so all of it is walked.
  Future<void> _expectOnly(_Person person) async {
    await until(
      'the history is read',
      () => !_there(find.byType(CircularProgressIndicator)) && _there(_cards()),
    );
    final seen = <Key, String>{};
    _list().jumpTo(0);
    for (var i = 0; ; i++) {
      await pumpFor(tester, const Duration(milliseconds: 300));
      for (final card in _cards().evaluate()) {
        final texts = find.descendant(
          of: find.byWidget(card.widget),
          matching: find.byType(Text),
        );
        // The first text of a card is the words of its record.
        seen[card.widget.key!] = tester.widget<Text>(texts.first).data ?? '';
      }
      final at = _list();
      if (at.pixels >= at.maxScrollExtent) break;
      if (i >= 100) fail('the end of the history is not reached');
      at.jumpTo(math.min(at.pixels + 200, at.maxScrollExtent));
    }
    expect(
      seen.values,
      unorderedEquals([for (final r in person.records) '"${r.words}"']),
      reason: 'the history of ${person.name}',
    );
    _say('${person.name}: the history holds ${seen.length} records, no other');
  }

  Future<void> _tapOnCard(_Record r, String prefix) async {
    final card = await _card(r);
    await _tap(find.descendant(of: card, matching: _byPrefix(prefix)));
    await pumpFor(tester, const Duration(seconds: 1));
  }

  Future<void> _correct(_Record r) async {
    await _tapOnCard(r, 'story_history_correct_');
    await _type(find.byKey(Key('story_history_field_${r.field}')), r.typed);
    await _tap(find.byKey(const Key('story_history_save')));
    await until(
      'the form is closed',
      () => !_there(find.byKey(const Key('story_history_save'))),
    );
    await pumpFor(tester, const Duration(seconds: 1));
  }

  // ── Movements ───────────────────────────────────────────────────────

  Future<void> _openTransactions() async {
    unawaited(router.push('/finance/transactions'));
    await until(
      'the list of movements is open',
      () => _there(find.byType(FinanceTransactionsScreen)),
    );
  }

  Finder _fileRow(String note) => find.byWidgetPredicate(
    (w) => w is FinRow && '${w.title} ${w.subtitle}'.contains(note),
  );

  /// The list of the month [back] months ago, once it is read.
  Future<void> _showMonth(int back) async {
    final screen = find.byType(FinanceTransactionsScreen);
    final now = DateTime.now();
    final name = finMonthName(
      tester.element(screen),
      DateTime(now.year, now.month - back),
    );
    await _tap(find.widgetWithText(LifeChip, name));
    await pumpFor(tester, const Duration(seconds: 1));
    await until(
      'the movements of $name are read',
      () =>
          _there(find.byType(FinRow)) ||
          _there(
            find.text(LifeStrings.of(tester.element(screen)).finNoTxMonth),
          ),
    );
  }

  /// The list holds [person]'s movement of the file once, none of the other,
  /// and stays on the month that has it. A run may pass the end of a month
  /// between the write and the look: this month and the one before count.
  Future<void> _expectFileRow(_Person person) async {
    final other = person == _guest ? _account : _guest;
    var mine = 0, theirs = 0, month = 0;
    for (var i = 0; i < 10 && mine == 0; i++) {
      for (final back in [1, 0]) {
        await _showMonth(back);
        final here = _fileRow(person.fileNote).evaluate().length;
        if (here > 0) month = back;
        mine += here;
        theirs += _fileRow(other.fileNote).evaluate().length;
      }
    }
    expect(mine, 1, reason: 'the movement "${person.fileNote}" is listed once');
    expect(theirs, 0, reason: 'none of "${other.fileNote}"');
    await _showMonth(month);
    _say('${person.name}: "${person.fileNote}" is listed once');
  }

  // ── Hands ───────────────────────────────────────────────────────────

  void _say(String what) => debugPrint('history: $what');

  Future<void> _type(Finder field, String words) async {
    await _find(field);
    await tester.ensureVisible(field);
    await tester.tap(field);
    await pumpFor(tester, const Duration(milliseconds: 500));
    await tester.enterText(field, words);
    await pumpFor(tester, const Duration(milliseconds: 500));
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFor(tester);
  }

  Future<void> _tap(Finder finder) async {
    await _find(finder);
    // A screen that is still sliding in, or a closing keyboard, would take
    // the tap: wait until the thing itself is hit. The screen may also move
    // it while it settles, so it is brought into view again on every look,
    // as a person's eyes would follow it. 150 looks of 400 ms: 60 seconds.
    for (var i = 0; i < 150; i++) {
      if (_there(finder)) {
        await tester.ensureVisible(finder.first);
      } else {
        _scrollOn();
      }
      await pumpFor(tester, const Duration(milliseconds: 400));
      if (_there(finder) && _there(finder.first.hitTestable())) {
        await tester.tap(finder.first);
        await pumpFor(tester);
        return;
      }
    }
    var why = '';
    try {
      why = _whyNotHit(finder);
    } catch (error) {
      why = 'no detail: ${error.runtimeType}';
    }
    fail('not reached within 60 seconds: ${_name(finder)} can be tapped\n$why');
  }

  /// One step through the list on top, from its end back to its start: a
  /// long list drops what was scrolled far out of view.
  void _scrollOn() {
    final list = find.byType(ListView);
    if (!_there(list)) return;
    final position = tester
        .state<ScrollableState>(
          find
              .descendant(of: list.last, matching: find.byType(Scrollable))
              .first,
        )
        .position;
    position.jumpTo(
      position.pixels >= position.maxScrollExtent
          ? 0
          : math.min(position.pixels + 200, position.maxScrollExtent),
    );
  }

  /// What is on the screen where the tap would go, for the job's log. Asked
  /// only after a failure; the data on the screen is invented.
  String _whyNotHit(Finder finder) {
    final view = tester.view;
    final ratio = view.devicePixelRatio;
    final lines = <String>[
      'route ${router.routerDelegate.currentConfiguration.uri}',
      'screen ${view.physicalSize / ratio}, keyboard '
          '${view.viewInsets.bottom / ratio}',
      'matches ${finder.evaluate().length}, barriers '
          '${find.byType(ModalBarrier).evaluate().length}, dialogs '
          '${find.byType(Dialog).evaluate().length}',
    ];
    if (_there(finder)) {
      final box = tester.renderObject<RenderBox>(finder.first);
      final rect = box.localToGlobal(Offset.zero) & box.size;
      lines.add('target $rect');
      final hit = HitTestResult();
      tester.binding.hitTestInView(hit, rect.center, view.viewId);
      for (final entry in hit.path.take(6)) {
        final target = entry.target;
        final made = target is RenderObject ? '${target.debugCreator}' : '';
        final cut = made.length > 300 ? made.substring(0, 300) : made;
        lines.add('hit ${target.runtimeType} $cut');
      }
    }
    lines.add('texts ${_texts()}');
    return lines.join('\n');
  }

  /// The first words on the screen, for whoever has only the log.
  List<String> _texts() => [
    for (final text in tester.widgetList<Text>(find.byType(Text).hitTestable()))
      ?text.data,
  ].take(30).toList();

  /// Waits for [finder]; a long list builds its lower part only when scrolled.
  Future<void> _find(Finder finder) async {
    for (var i = 0; i < 50 && !_there(finder); i++) {
      await pumpFor(tester, const Duration(milliseconds: 200));
    }
    if (_there(finder)) return;
    final missing = 'not on the screen: ${_name(finder)}';
    // The screen on top is the last list; its own scrollable comes first,
    // before those of its text fields.
    final list = find.byType(ListView);
    if (!_there(list)) fail('$missing; there is: ${_texts()}');
    try {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find
            .descendant(of: list.last, matching: find.byType(Scrollable))
            .first,
        maxScrolls: 30,
      );
    } on StateError {
      fail('$missing; there is: ${_texts()}');
    }
  }

  Finder _byPrefix(String prefix) => find.byWidgetPredicate((w) {
    final key = w.key;
    return key is ValueKey<String> && key.value.startsWith(prefix);
  });

  AppLocalizations _words(Type screen) =>
      AppLocalizations.of(tester.element(find.byType(screen).first))!;

  bool _there(Finder finder) => finder.evaluate().isNotEmpty;

  /// What [finder] looks for, without what an earlier search found: printing
  /// that fails once the screen was built anew.
  String _name(Finder finder) => finder.toString(describeSelf: true);

  /// Waits until [done]. [seen] adds to the failure line; it is asked only
  /// then, and a fault in it never takes the place of the failure.
  Future<void> until(
    String what,
    bool Function() done, {
    String Function()? seen,
  }) async {
    for (var i = 0; i < 300; i++) {
      if (done()) return;
      await pumpFor(tester, const Duration(milliseconds: 200));
    }
    var more = '';
    try {
      if (seen != null) more = ' (${seen()})';
      more += '; on the screen: ${_texts()}';
    } catch (error) {
      more += ' (no detail: ${error.runtimeType})';
    }
    fail('not reached within 60 seconds: $what$more');
  }

  /// Asks the host for a picture of the whole screen.
  Future<void> picture(String name) async {
    await pumpFor(tester, const Duration(milliseconds: 500));
    final request = File('${documents.path}/trial_shot');
    await request.writeAsString(name, flush: true);
    await until('picture $name', () => !request.existsSync());
  }
}
