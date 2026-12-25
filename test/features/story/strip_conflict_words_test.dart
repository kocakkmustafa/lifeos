// Package 20: an item that meets a saved record, through the real strip of
// the app (ConfirmStripHost). The line over the keep / replace choice is a
// sentence in the app's language with the person's own names and numbers,
// never a stored summary ('expense 25000 TRY 2026-12-23'); the kinds that keep
// one record per name find the saved one before anything is chosen, and a
// writer's refusal reads as its own sentence. Invented values only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show DuplicateVerdict;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'confirm_strip_test.dart' show Gate;

const _owner = 'acct:a';
final _now = DateTime(2026, 12, 23, 10);

class _Movements implements ExpenseMovementPort {
  _Movements(this.on);
  final Map<String, List<ExistingRecord>> on;
  @override
  Future<List<ExistingRecord>> movementsOn(String ownerRef, String day) async =>
      ownerRef == _owner ? on[day] ?? const [] : const [];
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _Budgets implements FinanceBudgetPort {
  _Budgets(this.list);
  final List<BudgetRecord> list;
  @override
  Future<List<BudgetRecord>> budgets(String ownerRef) async =>
      ownerRef == _owner ? list : const [];
  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    BudgetRecord row, {
    required bool create,
  }) async {}
}

class _Goals implements FinanceGoalPort {
  _Goals(this.list);
  final List<FinanceGoalRecord> list;
  int puts = 0;
  @override
  Future<List<FinanceGoalRecord>> goals(String ownerRef) async =>
      ownerRef == _owner ? list : const [];
  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    FinanceGoalRecord row, {
    required bool create,
  }) async => puts++;
}

class _Subscriptions implements FinanceSubscriptionPort {
  _Subscriptions(this.list);
  final List<SubscriptionRecord> list;
  int puts = 0;
  @override
  Future<List<SubscriptionRecord>> subscriptions(String ownerRef) async =>
      ownerRef == _owner ? list : const [];
  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    SubscriptionRecord row, {
    required bool create,
  }) async => puts++;
}

class _Holdings implements FinancePortfolioPort {
  _Holdings(this.list);
  final List<PortfolioRecord> list;
  int puts = 0;
  @override
  Future<String?> currency(String ownerRef) async => 'TRY';
  @override
  Future<List<PortfolioRecord>> holdings(String ownerRef) async =>
      ownerRef == _owner ? list : const [];
  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    PortfolioRecord row, {
    required bool create,
  }) async => puts++;
}

class _Things implements AssetStoryPort {
  _Things(this.list, [this.dues = const []]);
  final List<AssetThing> list;
  final List<AssetDue> dues;
  @override
  Future<List<AssetThing>> things(String ownerRef) async =>
      ownerRef == _owner ? list : const [];
  @override
  Future<List<AssetDue>> reminders(String ownerRef) async =>
      ownerRef == _owner ? dues : const [];
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

String _own() => _owner;

void main() {
  late ConfirmStrip strip;
  late Gate gate;

  setUp(() {
    StorySurface.onRouted = null;
    gate = Gate();
  });
  tearDown(() => StorySurface.onRouted = null);

  Future<AppLocalizations> show(
    WidgetTester t,
    List<StoryKind> kinds, {
    String lang = 'tr',
  }) async {
    final all = StoryKinds.forTest(kinds);
    strip = ConfirmStrip(
      commit: StoryCommit(
        kinds: all,
        activeOwner: _own,
        isUndone: (_) async => false,
        gate: () => gate,
      ),
      kinds: all,
      clock: () => _now,
    );
    final locale = Locale(lang);
    await t.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ConfirmStripHost(
              key: ObjectKey(strip),
              strip: strip,
              ownerRefNow: _own,
              inputOf: (x, o) => typedStoryInput(
                x,
                o,
                appLanguage: lang,
                profileCurrency: 'TRY',
                now: _now,
              ),
            ),
          ),
        ),
      ),
    );
    return lookupAppLocalizations(locale);
  }

  Future<void> say(WidgetTester t, String text, String lang) async {
    final hook = StorySurface.onRouted;
    expect(hook, isNotNull, reason: 'the host sets the hook');
    await t.runAsync(() => hook!(routeMessage(text, appLanguage: lang), text));
    await t.pumpAndSettle();
    expect(strip.items, isNotEmpty, reason: text);
  }

  List<String> texts(WidgetTester t) => [
    for (final w in t.widgetList<Text>(find.byType(Text)))
      w.data ?? w.textSpan?.toPlainText() ?? '',
  ];

  Finder chip(ConflictChoice c) => find.byKey(
    ValueKey('strip-conflict-${c.name}-${strip.items.single.itemId}'),
  );

  /// The card meets the saved record: [line] over keep (and replace when
  /// [replace]), never keep both, never a stored summary.
  void meets(WidgetTester t, String line, {bool replace = true}) {
    final item = strip.items.single;
    expect(item.duplicate, DuplicateVerdict.likely, reason: line);
    expect(texts(t), contains(line));
    expect(chip(ConflictChoice.keepExisting), findsOneWidget);
    expect(chip(ConflictChoice.keepBoth), findsNothing);
    expect(
      chip(ConflictChoice.replace),
      replace ? findsOneWidget : findsNothing,
    );
    final summary = item.existing!.summary;
    for (final s in texts(t)) {
      expect(s.contains(summary), isFalse, reason: 'stored summary "$s"');
    }
  }

  Future<void> choose(WidgetTester t) async {
    await t.runAsync(
      () => strip.choose(strip.items.single.itemId, ownerRefNow: _owner),
    );
    await t.pumpAndSettle();
  }

  testWidgets('expense: the saved twin reads its amount, not its summary', (
    t,
  ) async {
    final l = await show(t, [
      ExpenseKind(
        port: _Movements({
          '2026-12-23': [
            ExistingRecord(
              recordId: 'm1',
              kindId: ExpenseKind.kindId,
              summary: movementSummary(
                false,
                const Money(25000, 'TRY'),
                '2026-12-23',
              ),
            ),
          ],
        }),
      ),
    ]);
    await say(t, 'bugün 250 TL harcadım', 'tr');
    expect(strip.items.single.duplicate, DuplicateVerdict.likely);
    final shown = texts(t).join('\n');
    expect(shown, isNot(contains('expense')));
    expect(shown, isNot(contains('25000')));
    expect(shown, isNot(contains('2026-12-23')));
    expect(
      texts(t).where(
        (s) => s.startsWith(l.stripAlreadySaved('')) && s.contains('250'),
      ),
      hasLength(1),
    );
  });

  testWidgets('L2-071: a budget of the category is found before choosing', (
    t,
  ) async {
    final l = await show(t, [
      BudgetKind(
        port: _Budgets(const [
          BudgetRecord(
            id: 'b1',
            category: 'market',
            limit: Money(400000, 'TRY'),
          ),
        ]),
        activeOwner: _own,
      ),
    ]);
    await say(t, 'market bütçem aylık 5000 TL olsun', 'tr');
    meets(t, l.storyBudgetExists('market'));
  });

  testWidgets('L2-072: a savings goal of the name is found before choosing', (
    t,
  ) async {
    final l = await show(t, [
      FinanceGoalKind(
        port: _Goals(const [
          FinanceGoalRecord(
            id: 'g1',
            name: 'araba',
            target: Money(100000, 'TRY'),
          ),
        ]),
        activeOwner: _own,
      ),
    ]);
    await say(t, 'araba için 20000 TL biriktirmek istiyorum', 'tr');
    meets(t, l.storyFinanceGoalExists('araba'));
  });

  testWidgets('L2-073: a subscription of the name is found before choosing', (
    t,
  ) async {
    final l = await show(t, [
      SubscriptionKind(
        port: _Subscriptions(const [
          SubscriptionRecord(
            id: 's1',
            name: 'Netflix',
            amount: Money(19900, 'TRY'),
            period: 'monthly',
          ),
        ]),
        activeOwner: _own,
      ),
    ]);
    await say(t, 'Netflix aboneliğim aylık 229 TL', 'tr');
    meets(t, l.storySubscriptionExists('Netflix'));
  });

  testWidgets('L2-079: a holding of the name is found before choosing', (
    t,
  ) async {
    final p = _Holdings(const [
      PortfolioRecord(id: 'h1', name: 'altın', type: 'gold', quantity: 20),
    ]);
    final l = await show(t, [PortfolioKind(port: p, activeOwner: _own)]);
    await say(t, '50 gram altınım var 150.000 TL değerinde', 'tr');
    final name = (strip.items.single.proposal as PortfolioProposal).name!;
    meets(t, l.storyPortfolioExists(name));
  });

  testWidgets('L2-067: a thing of the name: no Replace that writes half', (
    t,
  ) async {
    final l = await show(t, [
      AssetKind(
        port: _Things(const [
          AssetThing(id: 't1', name: 'araba', kind: 'vehicle'),
        ]),
        activeOwner: _own,
      ),
    ]);
    await say(t, 'bugün araba aldım', 'tr');
    final name = (strip.items.single.proposal as AssetProposal).name!;
    meets(t, l.storyAssetThingExists(name), replace: false);
  });

  testWidgets('L2-067: a reminder the thing has is found before choosing', (
    t,
  ) async {
    final l = await show(t, [
      AssetKind(
        port: _Things(
          const [AssetThing(id: 't1', name: 'Kırmızı araba', kind: 'vehicle')],
          const [AssetDue(id: 'd1', assetId: 't1', kind: 'service')],
        ),
        activeOwner: _own,
      ),
    ]);
    await say(t, 'arabanın bakımı cuma', 'tr');
    meets(t, l.storyAssetOneReminder('Kırmızı araba'));
  });

  testWidgets('L2-067: a strip revived after a restart prepares its items', (
    t,
  ) async {
    final port = _Things(
      const [AssetThing(id: 't1', name: 'Kırmızı araba', kind: 'vehicle')],
      const [AssetDue(id: 'd1', assetId: 't1', kind: 'service')],
    );
    final l = await show(t, [AssetKind(port: port, activeOwner: _own)]);
    await say(t, 'arabanın bakımı cuma', 'tr');
    final log = strip.logOf(_owner);
    // The app is cut: a new strip from what was kept, in the real host.
    await show(t, [AssetKind(port: port, activeOwner: _own)]);
    expect(strip.items, isEmpty);
    await t.runAsync(() => strip.revive(log));
    await t.pumpAndSettle();
    expect((strip.items.single.proposal as AssetProposal).thingId, 't1');
    expect(texts(t), isNot(contains(l.storyAssetChooseThing)));
    meets(t, l.storyAssetOneReminder('Kırmızı araba'));
  });

  testWidgets(
    'L2-072: a goal saved after the strip opened: the refusal becomes the '
    'keep / replace choice',
    (t) async {
      final goals = _Goals([]);
      final l = await show(t, [
        FinanceGoalKind(port: goals, activeOwner: _own),
      ]);
      await say(t, 'araba için 20000 TL biriktirmek istiyorum', 'tr');
      expect(strip.items.single.duplicate, DuplicateVerdict.none);
      goals.list.add(
        const FinanceGoalRecord(
          id: 'g1',
          name: 'araba',
          target: Money(100000, 'TRY'),
        ),
      );
      await choose(t);
      expect(goals.puts, 0);
      meets(t, l.storyFinanceGoalExists('araba'));
      expect(texts(t), isNot(contains(l.stripNoteRejected)));
    },
  );

  testWidgets('L2-072: another currency is said before, never offered', (
    t,
  ) async {
    final goals = _Goals(const [
      FinanceGoalRecord(id: 'g1', name: 'araba', target: Money(100000, 'EUR')),
    ]);
    final l = await show(t, [FinanceGoalKind(port: goals, activeOwner: _own)]);
    await say(t, 'araba için 20000 TL biriktirmek istiyorum', 'tr');
    meets(t, l.storyFinanceGoalCurrencyKept('EUR'), replace: false);
    expect(texts(t), isNot(contains(l.storyFinanceGoalExists('araba'))));
  });

  testWidgets('L2-072: a Replace goes back to keep when the amount moves to '
      'another currency', (t) async {
    final goals = _Goals(const [
      FinanceGoalRecord(id: 'g1', name: 'araba', target: Money(100000, 'TRY')),
    ]);
    final l = await show(t, [FinanceGoalKind(port: goals, activeOwner: _own)]);
    await say(t, 'araba için 20000 TL biriktirmek istiyorum', 'tr');
    await t.tap(chip(ConflictChoice.replace));
    await t.pumpAndSettle();
    strip.fix(strip.items.single.itemId, 'amount', const Money(500000, 'EUR'));
    await t.runAsync(() => Future<void>.delayed(Duration.zero));
    await t.pumpAndSettle();
    expect(strip.items.single.conflict, ConflictChoice.keepExisting);
    meets(t, l.storyFinanceGoalCurrencyKept('TRY'), replace: false);
    expect(strip.items.single.canChoose, isFalse);
  });

  testWidgets('L2-072: a refusal is let go when the words change', (t) async {
    final goals = _Goals(const [
      FinanceGoalRecord(id: 'g1', name: 'araba', target: Money(100000, 'EUR')),
    ]);
    final l = await show(t, [FinanceGoalKind(port: goals, activeOwner: _own)]);
    await say(t, 'araba için 20000 TL biriktirmek istiyorum', 'tr');
    // A replace chosen before (a restored choice): the writer refuses it.
    strip.setConflict(strip.items.single.itemId, ConflictChoice.replace);
    await choose(t);
    expect(goals.puts, 0);
    expect(texts(t), contains(l.storyFinanceGoalCurrencyKept('EUR')));
    expect(strip.items.single.refusal, 'currency');
    strip.fix(strip.items.single.itemId, 'amount', const Money(500000, 'EUR'));
    await t.pumpAndSettle();
    expect(strip.items.single.refusal, isNull);
    expect(texts(t), isNot(contains(l.stripNoteRejected)));
  });

  testWidgets('L2-073: another currency is said before, never offered', (
    t,
  ) async {
    final subs = _Subscriptions(const [
      SubscriptionRecord(
        id: 's1',
        name: 'Netflix',
        amount: Money(999, 'USD'),
        period: 'monthly',
      ),
    ]);
    final l = await show(t, [
      SubscriptionKind(port: subs, activeOwner: _own),
    ], lang: 'de');
    await say(t, 'Netflix aboneliğim aylık 229 TL', 'tr');
    meets(t, l.storySubscriptionCurrencyKept('USD'), replace: false);
    expect(subs.puts, 0);
  });

  testWidgets('L2-079: Replace with another type reads why, in words', (
    t,
  ) async {
    final p = _Holdings(const [
      PortfolioRecord(id: 'h1', name: 'altın', type: 'stock', quantity: 3),
    ]);
    final l = await show(t, [PortfolioKind(port: p, activeOwner: _own)]);
    await say(t, '50 gram altınım var 150.000 TL değerinde', 'tr');
    final name = (strip.items.single.proposal as PortfolioProposal).name!;
    expect(strip.items.single.duplicate, DuplicateVerdict.likely);
    await t.tap(chip(ConflictChoice.replace));
    await t.pumpAndSettle();
    await choose(t);
    expect(p.puts, 0);
    expect(texts(t), contains(l.storyPortfolioTypeKept(name)));
    expect(texts(t), isNot(contains(l.stripNoteRejected)));
  });

  testWidgets('a kept currency reads words in every language', (t) async {
    for (final lang in [
      'tr', 'en', 'es', 'pt', 'de', 'fr', 'ja', 'ar', 'it', 'ko', 'id', //
      'pl', 'hi', 'zh', 'es_419', 'pt_BR', 'zh_Hans',
    ]) {
      final goals = _Goals(const [
        FinanceGoalRecord(id: 'g1', name: 'araba', target: Money(1, 'EUR')),
      ]);
      final parts = lang.split('_');
      final locale = parts.length == 1
          ? Locale(lang)
          : parts[1].length == 4
          ? Locale.fromSubtags(languageCode: parts[0], scriptCode: parts[1])
          : Locale(parts[0], parts[1]);
      await show(t, [
        FinanceGoalKind(port: goals, activeOwner: _own),
      ], lang: parts.first);
      await say(t, 'araba için 20000 TL biriktirmek istiyorum', 'tr');
      final l = lookupAppLocalizations(locale);
      final line = l.storyFinanceGoalCurrencyKept('EUR');
      expect(line, isNot(contains('{')), reason: lang);
      if (parts.length == 1) {
        expect(texts(t), contains(line), reason: lang);
      }
    }
  });
}
