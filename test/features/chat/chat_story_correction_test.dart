// L2-080 — a correction said in the chat, over the real start and the real
// chat page, AI off: the chat offers what it found as buttons and opens nothing
// by itself, also when only one record fits; a tap opens the form, Save writes.
// None is said so, another owner's record is never shown. Invented values.
@Timeout(Duration(seconds: 120))
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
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
Future<void> _save(
  ChatDesk d,
  String text, {
  DateTime? at,
  String app = 'en',
}) async {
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
      appLanguage: app,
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

Future<List<HistoryRecord>> _find(String words, {String app = 'en'}) =>
    findSaidRecords(
      StoryStripSources.history(_owner)!,
      _owner(),
      RecordWords(words, now: DateTime.now(), languageCode: app),
      appLanguage: app,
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
        expect(amountOf(r.single), const Money(500, 'USD'));
      });

      test("$who: another owner's record is never found", () async {
        ScopeService.setCurrentUserId(user);
        await _save(d, 'coffee 5 dollars');
        ScopeService.setCurrentUserId('user-b');
        expect(await _find('change the coffee to 3 dollars'), isEmpty);
      });
    }

    test('two that fit are not told apart', () async {
      await _save(d, 'coffee 5 dollars', at: yesterday);
      await _save(d, 'coffee 4 dollars');
      final r = await _find('change the coffee to 3 dollars');
      expect(r, hasLength(2));
    });

    test('another day, another name: none', () async {
      await _save(d, 'coffee 5 dollars');
      expect(await _find("make yesterday's coffee 3 dollars"), isEmpty);
      expect(await _find('change the taxi to 3 dollars'), isEmpty);
    });

    test('weight has no name: its kind finds it, not the waist', () async {
      bindBodyStoryPort();
      addTearDown(() => BodyStoryPorts.current = null);
      await _save(d, 'my weight is 72.4 kg');
      await _save(d, 'my waist is 85 cm');
      final r = await _find('change my weight to 71.9 kg');
      expect(r.single.origin.words, contains('weight is 72.4 kg'));
    });

    test('an amount alone has no name and beats no named one', () async {
      await _save(d, 'spent 20 dollars');
      await _save(d, 'coffee 5 dollars');
      final r = await _find('make the coffee 3 dollars');
      expect(amountOf(r.single), const Money(500, 'USD'));
    });

    test('a record without a day is offered for a said day', () async {
      await _save(
        d,
        'my Netflix subscription is 10 USD a month',
        at: DateTime.now().subtract(const Duration(days: 9)),
      );
      expect(await _find("make yesterday's Netflix 12 USD"), hasLength(1));
      expect(await _find('change Netflix to 12 USD'), hasLength(1));
    });

    test('a unit names no record', () async {
      await _save(d, 'studied Python for 45 minutes');
      expect(await _find('change yoga to 50 minutes'), isEmpty);
    });

    test('a word that only begins alike names another thing', () async {
      for (final (app, saved, same, other) in [
        (
          'tr',
          'kahve 5 dolar',
          ['kahveyi 3 dolar yap', 'kahvemi 3 dolar yap', 'kahveleri değiştir'],
          ['kahverengi ceketi 300 lira yap', 'kahvehaneyi 3 dolar yap'],
        ),
        (
          'tr',
          'kira 900 dolar',
          ['kirayı 800 dolar yap', 'kiramı 800 dolar yap'],
          ['kirazı 50 lira yap', 'kiralık arabayı 500 lira yap'],
        ),
        (
          'en',
          'coffee 5 dollars',
          ['change the coffees to 3 dollars', "change the coffee's price"],
          ['change the coffeemaker to 300 dollars'],
        ),
        (
          'en',
          'rent 900 dollars',
          ['change the rent to 800 dollars'],
          ['change the rental to 80 dollars', 'change the parent gift to 9'],
        ),
        (
          'de',
          'Kaffee 5 Dollar',
          ['ändere den Kaffee auf 3 Dollar'],
          ['ändere das Kaffeebudget auf 300 Dollar'],
        ),
        (
          'pl',
          'taksówka 5 dolarów',
          ['zmień taksówka na 3 dolary'],
          ['zmień taksówkarz na 3 dolary'],
        ),
      ]) {
        await _save(d, saved, app: app);
        for (final w in same) {
          expect(await _find(w, app: app), hasLength(1), reason: w);
        }
        for (final w in other) {
          expect(await _find(w, app: app), isEmpty, reason: w);
        }
        await d.tearDown();
        await d.setUp();
      }
    });

    test('the same in scripts without such endings', () {
      bool fits(String app, String name, String words) =>
          RecordWords(
            words,
            now: DateTime(2026, 12, 24),
            languageCode: app,
          ).fits(name) >
          0;
      for (final (app, name, words, same) in [
        ('zh', 'coffee', '把coffee改成3美元', true),
        ('ja', 'coffee', 'coffeeを3ドルに変更', true),
        ('zh', '咖啡', '把咖啡改成3美元', true),
        ('ja', 'コーヒー', 'コーヒーを3ドルに変更', true),
        ('ja', 'コーヒー', 'コーヒーメーカーを300ドルに変更', false),
        ('ko', '커피', '커피를 3달러로 바꿔', true),
        ('ko', '커피', '커피머신을 300달러로 바꿔', false),
        ('ko', '스타벅스', '스타벅스에서 쓴 돈을 3달러로 바꿔', true),
        ('ko', '택시', '택시비를 3달러로 바꿔', true),
        ('ar', 'إيجار', 'عدل إيجاري إلى 900 دولار', true),
        ('en', 'walk', 'change my walking to 20 minutes', true),
        ('en', 'swim', 'change my swimming to 20 minutes', true),
        ('en', 'swim', 'change the swimwear to 20 dollars', false),
        ('ar', 'قهوة', 'عدل القهوة إلى 3 دولار', true),
        ('ar', 'قهوة', 'عدل قهوة إلى 3 دولار', true),
        ('hi', 'कॉफी', 'कॉफी को 3 डॉलर में बदलो', true),
        ('ar', 'قهوة', 'عدل قهوتي إلى 3 دولار', true),
        ('ar', 'قهوة', 'عدل قهوتنا إلى 3 دولار', true),
        ('ar', 'إيجار', 'عدل إيجارنا إلى 900 دولار', true),
        ('ar', 'إيجار', 'عدل إيجارها إلى 900 دولار', true),
        ('ar', 'قهوة', 'عدل القهوجي إلى 3 دولار', false),
        ('it', 'gelato', 'cambia i gelati a 3 dollari', true),
        // The last letter alone can make it another thing.
        ('it', 'pesca', 'cambia il pesce a 8 dollari', false),
        ('it', 'pasta', 'cambia le paste a 8 dollari', false),
        ('it', 'caffè', 'cambia la caffettiera a 30 dollari', false),
        ('es', 'pan dulce', 'cambia los panes dulces a 3 dólares', true),
        ('es', 'lápiz', 'cambia los lápices a 3 dólares', true),
        ('es', 'café', 'cambia la cafetera a 30 dólares', false),
        ('pt', 'refeição', 'muda as refeições para 3 dólares', true),
        ('pt', 'viagem', 'muda as viagens para 3 dólares', true),
        ('pt', 'café', 'muda a cafeteira para 30 dólares', false),
        // Another language's plural is no ending here.
        ('en', 'gelato', 'change the gelati to 3 dollars', false),
      ]) {
        expect(fits(app, name, words), same, reason: '$name | $words');
      }
    });

    test('a tap leads into the form only for a plain order', () {
      for (final (words, order) in [
        ('change the coffee to 3 dollars', true),
        ("change the coffee to 3 dollars. No, don't.", false),
        ("don't change the coffee to 3 dollars", false),
        ('delete the coffee', false),
        ('change the coffee to 3 dollars, I canceled it', false),
        ('الغ قهوة', false),
        ('ألغ القهوة', false),
        // Lunch begins like the Arabic word for cancelling.
        ('عدل الغداء إلى 3 دولار', true),
      ]) {
        expect(
          ordersChange(words, _owner(), DateTime.now(), appLanguage: 'en'),
          order,
          reason: words,
        );
      }
    });

    test('water and sleep are named by their own word', () async {
      await _save(d, 'drank 500 ml water');
      await _save(d, 'slept 7 hours');
      for (final (app, words, saved) in [
        ('en', 'change the water to 700 ml', 'drank 500 ml water'),
        ('en', 'change my sleep to 8 hours', 'slept 7 hours'),
        ('tr', 'suyu 700 ml yap', 'drank 500 ml water'),
        ('tr', 'uykumu 8 saat yap', 'slept 7 hours'),
      ]) {
        final r = await _find(words, app: app);
        expect([for (final x in r) x.origin.words], [saved], reason: words);
      }
      // Another drink, or a price: not the water that was drunk.
      for (final words in ['maden suyunu 30 lira yap', 'suyu 30 lira yap']) {
        expect(await _find(words, app: 'tr'), isEmpty, reason: words);
      }
    });

    test('a swim is not the run', () async {
      bindHealthStoryPort();
      addTearDown(() => HealthStoryPorts.current = null);
      await _save(d, 'swam for 40 minutes');
      expect(await _find('change the run to 60 minutes'), isEmpty);
      expect(await _find('change the swim to 60 minutes'), hasLength(1));
      await _save(d, 'ran for 30 minutes');
      final r = await _find('change the run to 60 minutes');
      expect(r.single.origin.words, 'ran for 30 minutes');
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

    Future<void> say(WidgetTester t, String text, {int rounds = 40}) async {
      await t.enterText(find.byKey(const ValueKey('chat-input')), text);
      await t.pump();
      await t.tap(find.byKey(const ValueKey('chat-send')));
      await ChatDesk.settle(t, rounds: rounds);
    }

    Future<Object?> amount(WidgetTester t) async =>
        amountOf((await t.runAsync(_list))!.single);

    testWidgets(
      'one that fits: a button; the tap opens its form, only Save writes',
      (t) async {
        await start(t, [('coffee 5 dollars', null)]);
        final field = find.byKey(const Key('story_history_field_amount'));
        await say(t, 'change the coffee to 3 dollars');
        await ChatDesk.settleUntil(t, _pills());
        expect(find.byType(StoryHistoryScreen), findsNothing);
        expect(find.text(en.routeChangeAsk), findsOneWidget);
        // The button says what it is, how much and from which day.
        final label = find.descendant(
          of: _pills(),
          matching: find.textContaining('coffee 5 dollars'),
        );
        final shown = t.widget<Text>(label).data!;
        expect(shown, contains(r'$5'));
        expect(shown, contains(DateFormat.yMMMd('en').format(DateTime.now())));
        await t.tap(_pills());
        await ChatDesk.settle(t, rounds: 30);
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
        await end(t);
      },
    );

    // Every way a sentence can go: one fits, two, many, none; an order, a
    // question, a refusal, a deletion; a name, a day or a sort of thing the
    // record does not have; other languages.
    const sentences = [
      'change the coffee to 3 dollars',
      'change the coffee',
      'should I change the coffee to 3 dollars?',
      "don't change the coffee to 3 dollars",
      'change the coffee to 3 dollars. Forget it.',
      'change the coffee to 3 dollars, cancel that',
      'change everything except the coffee to 3 dollars',
      'change the taxi to 10 dollars, not the coffee',
      'change the coffee with Bernard to 3 dollars',
      "change Friday's coffee to 3 dollars",
      "change yesterday's coffee to 3 dollars",
      'change the March coffee to 3 dollars',
      'change the coffee budget to 300 dollars',
      'change the coffee machine to 300 dollars',
      'change the coffeemaker to 300 dollars',
      'change the taxi to 3 dollars',
      'delete the coffee',
      'delete all coffees',
      "coffee'yi 3 dolar yap",
      "coffee'yi 3 dolar yap, boşver",
      "coffee'yi sil",
      'ändere den coffee auf 3 Dollar',
      'cambia el coffee a 3 dólares',
      'change le coffee à 3 dollars',
      '把coffee改成3美元',
      'coffeeを3ドルに変更',
      // Read as a new saying: the strip asks, and waits for a tap too.
      'the coffee was 3 dollars, not 5',
    ];
    for (final (n, from) in [
      (1, 0),
      (1, 7),
      (1, 14),
      (1, 21),
      (2, 0),
      (7, 0),
    ]) {
      testWidgets('$n saved, from $from: nothing without a tap', (t) async {
        t.view.physicalSize = const Size(1200, 9000);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await start(t, [
          for (var i = 0; i < n; i++) ('coffee ${5 + i} dollars', null),
        ]);
        Future<List<String>> stored() async => [
          for (final r in (await t.runAsync(_list))!)
            '${r.recordId} ${amountOf(r)} ${r.canChange}',
        ];
        final before = await stored();
        expect(before, hasLength(n));
        for (final words in sentences.skip(from).take(7)) {
          await say(t, words, rounds: 15);
          expect(
            find.byType(StoryHistoryScreen, skipOffstage: false),
            findsNothing,
            reason: words,
          );
          expect(
            find.byKey(const Key('story_history_save'), skipOffstage: false),
            findsNothing,
            reason: words,
          );
          expect(find.byKey(const ValueKey('chat-input')), findsOneWidget);
          expect(await stored(), before, reason: words);
          // The whole talk is on the screen: this sentence was answered.
          expect(find.text(words), findsWidgets, reason: words);
        }
        expect(_pills(), findsWidgets, reason: 'the records were offered');
        await end(t);
      });
    }

    testWidgets('a deletion tapped shows the record, not its form', (t) async {
      await start(t, [('coffee 5 dollars', null)]);
      await say(t, 'delete the coffee');
      await ChatDesk.settleUntil(t, _pills());
      await t.tap(_pills());
      await ChatDesk.settle(t, rounds: 30);
      expect(find.byType(StoryHistoryScreen), findsOneWidget);
      expect(find.byKey(const Key('story_history_save')), findsNothing);
      expect(await amount(t), const Money(500, 'USD'));
      await end(t);
    });

    testWidgets('two that fit: one button each, nothing opens', (t) async {
      await start(t, [
        ('coffee 5 dollars', DateTime.now().subtract(const Duration(days: 1))),
        ('coffee 4 dollars', null),
      ]);
      await say(t, 'change the coffee to 3 dollars');
      await ChatDesk.settleUntil(t, _pills());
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
      await ChatDesk.settleUntil(t, _pills());
      expect(find.byKey(const Key('story_history_save')), findsNothing);
      expect(_pills(), findsOneWidget);
      expect(await amount(t), const Money(500, 'USD'));
      await end(t);
    });

    testWidgets('an account switch closes the open form', (t) async {
      await start(t, [('coffee 5 dollars', null)]);
      await say(t, 'change the coffee to 3 dollars');
      await ChatDesk.settleUntil(t, _pills());
      await t.tap(_pills());
      await ChatDesk.settle(t, rounds: 30);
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
