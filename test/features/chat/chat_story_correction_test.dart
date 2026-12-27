// L2-080 — a correction said in the chat, over the real start and the real
// chat page, AI off: the chat finds the record the story saved, opens the form
// with the said values, and writes only after Save. Two that fit are offered,
// none is said so, another owner's record is never shown. Invented values.
@Timeout(Duration(seconds: 120))
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/body_story_port_binding.dart';
import 'package:lifeos/app/di/health_story_port_binding.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/story_correction_words.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/features/chat/saved_record_find.dart';
import 'package:lifeos/features/chat/saved_story_find.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart';

import 'chat_strip_desk_harness.dart';

String _owner() => ownerRefForScope(ScopeService.currentScope());

/// Saves the one item of [text] as the strip does; [at] = when it was said.
Future<void> _save(ChatDesk d, String text, {DateTime? at}) async {
  final now = at ?? DateTime.now();
  final kinds = StoryStripSources.debugKinds!;
  final commit = StoryCommit(
    kinds: kinds,
    activeOwner: _owner,
    isUndone: (_) async => false,
    gate: () => JournaledWriters.current,
  );
  final items = proposeStory(
    StoryInput(
      inputId: 'in-$text-${now.microsecondsSinceEpoch}',
      text: text,
      ownerRef: _owner(),
      writtenAt: now,
      appLanguage: 'en',
      profileCurrency: 'USD',
    ),
    kinds.all,
    now: now,
  );
  expect(items, hasLength(1), reason: text);
  final ready = await commit.prepare(items.single, now);
  final r = await commit.choose(ready, ownerRefNow: _owner(), now: now);
  expect(r.state, StripItemState.saved, reason: '$text ${r.note} ${r.refusal}');
}

Future<List<HistoryRecord>> _list() =>
    StoryStripSources.history(_owner)!.list(_owner());

Future<({List<HistoryRecord> found, bool sure})> _find(
  String words, {
  String? message,
}) => findSaidRecords(
  StoryStripSources.history(_owner)!,
  _owner(),
  RecordWords(words, now: DateTime.now(), languageCode: 'en'),
  message: message ?? words,
  appLanguage: 'en',
);

Finder _pills() => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('chat-said-'),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final en = AppLocalizationsEn();
  final d = ChatDesk();

  Object? amountOf(HistoryRecord r) => r.proposal!.field('amount')?.value;

  group('which record is meant', () {
    setUp(d.setUp);
    tearDown(d.tearDown);

    final yesterday = DateTime.now().subtract(const Duration(days: 1));

    for (final user in [null, 'user-a']) {
      final who = user == null ? 'guest' : 'account';
      test('$who: the one of the said day, with its new value', () async {
        ScopeService.setCurrentUserId(user);
        await _save(d, 'coffee 5 dollars', at: yesterday);
        await _save(d, 'coffee 4 dollars');
        final r = await _find("make yesterday's coffee 3 dollars");
        expect(r.sure, isTrue);
        expect(amountOf(r.found.single), const Money(500, 'USD'));
      });

      test("$who: another owner's record is never found", () async {
        ScopeService.setCurrentUserId(user);
        await _save(d, 'coffee 5 dollars');
        ScopeService.setCurrentUserId('user-b');
        expect((await _find('change the coffee to 3 dollars')).found, isEmpty);
      });
    }

    test('two that fit are not told apart', () async {
      await _save(d, 'coffee 5 dollars', at: yesterday);
      await _save(d, 'coffee 4 dollars');
      final r = await _find('change the coffee to 3 dollars');
      expect(r.sure, isFalse);
      expect(r.found, hasLength(2));
    });

    test('another day, another name: none', () async {
      await _save(d, 'coffee 5 dollars');
      expect((await _find("make yesterday's coffee 3 dollars")).found, isEmpty);
      expect((await _find('change the taxi to 3 dollars')).found, isEmpty);
    });

    test('weight has no name: its kind finds it, not the waist', () async {
      bindBodyStoryPort();
      addTearDown(() => BodyStoryPorts.current = null);
      await _save(d, 'my weight is 72.4 kg');
      await _save(d, 'my waist is 85 cm');
      final r = await _find('change my weight to 71.9 kg');
      expect(r.sure, isTrue);
    });

    test('an amount alone has no name and beats no named one', () async {
      await _save(d, 'spent 20 dollars');
      await _save(d, 'coffee 5 dollars');
      final r = await _find('make the coffee 3 dollars');
      expect(r.sure, isTrue);
      expect(amountOf(r.found.single), const Money(500, 'USD'));
    });

    test('a record without a day is not certain for a said day', () async {
      await _save(
        d,
        'my Netflix subscription is 10 USD a month',
        at: DateTime.now().subtract(const Duration(days: 9)),
      );
      final r = await _find("make yesterday's Netflix 12 USD");
      expect(r.found, hasLength(1));
      expect(r.sure, isFalse);
      expect((await _find('change Netflix to 12 USD')).sure, isTrue);
    });

    test('a unit names no record', () async {
      await _save(d, 'studied Python for 45 minutes');
      expect((await _find('change yoga to 50 minutes')).found, isEmpty);
    });

    test('another sort of thing is never certain', () async {
      await _save(d, 'coffee 5 dollars');
      for (final (words, sure) in [
        ('change the coffee to 3 dollars', true),
        ('change the coffee expense to 3 dollars', true),
        ('change the coffee budget to 300 dollars', false),
        ('change the coffee subscription to 40 dollars', false),
      ]) {
        final r = await _find(words);
        expect(r.found, hasLength(1), reason: words);
        expect(r.sure, sure, reason: words);
      }
    });

    test('a refusal outside the order: not certain', () async {
      await _save(d, 'coffee 5 dollars');
      const order = 'change the coffee to 3 dollars';
      expect((await _find(order)).sure, isTrue);
      expect((await _find(order, message: "$order. No, don't.")).sure, isFalse);
    });

    test('a swim is not the run', () async {
      bindHealthStoryPort();
      addTearDown(() => HealthStoryPorts.current = null);
      await _save(d, 'swam for 40 minutes');
      expect((await _find('change the run to 60 minutes')).found, isEmpty);
      expect(
        (await _find('change the swim to 60 minutes')).found,
        hasLength(1),
      );
      await _save(d, 'ran for 30 minutes');
      final r = await _find('change the run to 60 minutes');
      expect(r.found.single.origin.words, 'ran for 30 minutes');
    });
  });

  group('in the chat', () {
    Future<void> start(WidgetTester t, List<(String, DateTime?)> told) async {
      await t.runAsync(d.setUp);
      await t.runAsync(() async {
        for (final (text, at) in told) {
          await _save(d, text, at: at);
        }
      });
      await d.openChat(t);
    }

    Future<void> end(WidgetTester t) async {
      await d.closeChat(t);
      await t.runAsync(d.tearDown);
    }

    Future<void> say(WidgetTester t, String text) async {
      await t.enterText(find.byKey(const ValueKey('chat-input')), text);
      await t.pump();
      await t.tap(find.byKey(const ValueKey('chat-send')));
      await ChatDesk.settle(t, rounds: 40);
    }

    Future<Object?> amount(WidgetTester t) async =>
        amountOf((await t.runAsync(_list))!.single);

    testWidgets('the form opens as the record stands; only Save writes', (
      t,
    ) async {
      await start(t, [('coffee 5 dollars', null)]);
      final field = find.byKey(const Key('story_history_field_amount'));
      await say(t, 'change the coffee to 3 dollars');
      expect(field, findsOneWidget);
      // No value of the words, right or wrong, stands in it.
      expect(t.widget<TextField>(field).controller!.text, '5');
      await t.enterText(field, '3');
      expect(await amount(t), const Money(500, 'USD'), reason: 'not yet');
      await t.tap(find.byKey(const Key('story_history_save')));
      await ChatDesk.settle(t, rounds: 40);
      expect(await amount(t), const Money(300, 'USD'));

      // Back in the chat the button leads to the record again.
      await t.pageBack();
      await t.pump(const Duration(seconds: 1));
      await ChatDesk.settle(t);
      expect(_pills(), findsOneWidget);
      await t.tap(_pills());
      await ChatDesk.settle(t, rounds: 30);
      expect(find.byType(StoryHistoryScreen), findsOneWidget);
      expect(field, findsNothing);
      await end(t);
    });

    testWidgets('a refused change opens nothing by itself', (t) async {
      await start(t, [('coffee 5 dollars', null)]);
      await say(t, "don't change the coffee to 3 dollars");
      expect(find.byType(StoryHistoryScreen), findsNothing);
      expect(await amount(t), const Money(500, 'USD'));
      await end(t);
    });

    testWidgets('two that fit: one button each, nothing opens', (t) async {
      await start(t, [
        ('coffee 5 dollars', DateTime.now().subtract(const Duration(days: 1))),
        ('coffee 4 dollars', null),
      ]);
      await say(t, 'change the coffee to 3 dollars');
      expect(find.byKey(const Key('story_history_save')), findsNothing);
      expect(_pills(), findsNWidgets(2));
      await end(t);
    });

    testWidgets('none fits: said so, nothing offered or written', (t) async {
      await start(t, [('coffee 5 dollars', null)]);
      await say(t, 'change the taxi to 3 dollars');
      expect(_pills(), findsNothing);
      expect(find.text(en.chatEditNone(en.chatEditAnyKind)), findsOneWidget);
      expect(await amount(t), const Money(500, 'USD'));
      await end(t);
    });

    testWidgets('a deletion is only led to, never done', (t) async {
      await start(t, [('coffee 5 dollars', null)]);
      await say(t, 'delete the coffee');
      expect(find.byKey(const Key('story_history_save')), findsNothing);
      expect(_pills(), findsOneWidget);
      expect(await amount(t), const Money(500, 'USD'));
      await end(t);
    });

    testWidgets('an account switch closes the open form', (t) async {
      await start(t, [('coffee 5 dollars', null)]);
      await say(t, 'change the coffee to 3 dollars');
      expect(find.byKey(const Key('story_history_save')), findsOneWidget);
      ScopeService.setCurrentUserId('user-b');
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await ChatDesk.settle(t);
      expect(find.byKey(const Key('story_history_save')), findsNothing);
      expect(find.byType(StoryHistoryScreen), findsNothing);
      expect(_pills(), findsNothing);
      expect(find.textContaining('coffee 5'), findsNothing);
      ScopeService.setCurrentUserId(null);
      await end(t);
    });

    testWidgets('switch off: the plain answer, no story record', (t) async {
      await start(t, [('coffee 5 dollars', null)]);
      StoryStripSources.debugKinds = null;
      await say(t, 'change the coffee to 3 dollars');
      expect(_pills(), findsNothing);
      expect(find.text(en.routeChangeAsk), findsOneWidget);
      StoryStripSources.debugKinds = StoryKinds.forTest(allListedKinds());
      await end(t);
    });
  });

  test('a new name as each language says it, or none', () {
    const said = {
      'change Netflix to Netflix family': 'Netflix family',
      'ändere den Namen von Netflix in Kino': 'Kino',
      'cambia el nombre de Netflix por Cine': 'Cine',
      'change le nom de Netflix en Cinéma': 'Cinéma',
      'cambia il nome di Netflix in Cinema': 'Cinema',
      'muda o nome do Netflix para Cinema': 'Cinema',
      'zmień nazwę Netflix na Kino': 'Kino',
      'ubah nama Netflix menjadi Bioskop': 'Bioskop',
      "Netflix'in adını Sinema olarak değiştir": 'Sinema',
      'Netflixを「映画」に変更': '映画',
      'Netflix를 "영화"로 바꿔': '영화',
      '把Netflix改成“电影”': '电影',
      // Without a word that calls it a name, a bare word may be anything.
      'change Netflix to Cinema': null,
      'change Netflix': null,
      'change Netflix to 01.03.2029': null,
      'change HBO to Netflix family': null,
    };
    final kind = allListedKinds().firstWhere((k) => k.id == subscriptionKind);
    final saved = kind
        .propose(
          storyContextOf(
            StoryInput(
              inputId: 'i',
              text: 'my Netflix subscription is 10 USD a month',
              ownerRef: 'guest',
              writtenAt: DateTime(2026, 12, 24),
              profileCurrency: 'USD',
            ),
            DateTime(2026, 12, 24),
          ).parts.single,
          storyContextOf(
            StoryInput(
              inputId: 'i',
              text: 'my Netflix subscription is 10 USD a month',
              ownerRef: 'guest',
              writtenAt: DateTime(2026, 12, 24),
              profileCurrency: 'USD',
            ),
            DateTime(2026, 12, 24),
          ),
        )
        .single;
    for (final MapEntry(key: words, value: name) in said.entries) {
      expect(
        CorrectionWords(
          words,
          ownerRef: 'guest',
          now: DateTime(2026, 12, 24),
          appLanguage: 'en',
        ).valuesFor(saved, kind, editable: {'name', 'amount'})['name'],
        name,
        reason: words,
      );
    }
  });
}
