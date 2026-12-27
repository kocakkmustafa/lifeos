// Package 20: each returned row through the real strip of the app
// (ConfirmStripHost, as the surfaces build it, no hand-made label): the card
// of an asset (L2-067), a category rule (L2-070), a budget (L2-071), a
// savings goal (L2-072), a subscription (L2-073), a holding (L2-079) and a
// name clash (L2-063) reads words in the app's language, the person's own
// names, and never an id or a key. Invented values only.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _owner = 'acct:a';
final _now = DateTime(2026, 12, 23, 10);

/// Ids, option keys and field keys of these kinds: never on screen.
const _ids = {
  'asset', 'vehicle', 'appliance', 'electronics', 'service', 'thing', //
  'finance_rule', 'pattern', 'preview', 'category', 'finance_budget', //
  'period', 'month', 'monthly', 'finance_goal', 'finance_subscription', //
  'next', 'finance_asset', 'gold', 'gram', 'role', 'value', 'type', //
  'quantity', 'kind', 'name', 'amount', 'day', 'entity', 'expense', 'note',
};

/// What a person must never read.
String? _raw(String shown) {
  final t = shown.trim();
  if (t.isEmpty) return null;
  if (_ids.contains(t) || _ids.contains(t.replaceAll(':', ''))) return 'id';
  if (t.contains('{') || t.contains('}')) return 'placeholder';
  if (RegExp(r'\b(?:story|strip)[A-Z]\w*').hasMatch(t)) return 'text key';
  if (RegExp(r'\b(?:asset|entity):').hasMatch(t)) return 'option key';
  if (RegExp(r'\b[a-z]+_[a-z0-9_]+\b').hasMatch(t)) return 'snake id';
  if (RegExp(r'\b[a-z]+[A-Z][A-Za-z]*\b').hasMatch(t)) return 'camel id';
  if (t.contains('EntityRef(') || t.contains('Instance of')) return 'object';
  return null;
}

class _Things implements AssetStoryPort {
  _Things(this.list);
  final List<AssetThing> list;
  @override
  Future<List<AssetThing>> things(String ownerRef) async =>
      ownerRef == _owner ? list : const [];
  @override
  Future<List<AssetDue>> reminders(String ownerRef) async => const [];
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _Rows implements FinanceRulePreviewRows {
  @override
  Future<List<RulePreviewRow>> of(String ownerRef) async => ownerRef == _owner
      ? const [
          RulePreviewRow('m1', 'Tesco Metro', 'groceries'),
          RulePreviewRow('m2', 'tesco express', 'eating out'),
          RulePreviewRow('m3', 'Tesco', ''),
          RulePreviewRow('m4', 'bakery', 'groceries'),
        ]
      : const [];
}

class _RuleStore implements FinanceRuleStore {
  @override
  Future<Map<String, Object?>?> get(String id) async => null;
  @override
  Future<void> put(String id, Map<String, Object?> row) async {}
  @override
  Future<void> remove(String id) async {}
  @override
  Future<List<Map<String, Object?>>> all() async => const [];
}

class _People implements EntityDirectory {
  @override
  Future<List<EntityRef>> entitiesOf(String ownerRef) async => const [
    EntityRef(kind: EntityKind.person, id: 'p2', label: 'Ali'),
    EntityRef(kind: EntityKind.account, id: 'a1', label: 'Ali'),
  ];
}

class _TwoAli implements EntityDirectory {
  @override
  Future<List<EntityRef>> entitiesOf(String ownerRef) async => const [
    EntityRef(kind: EntityKind.person, id: 'p1', label: 'Ali'),
    EntityRef(kind: EntityKind.person, id: 'p2', label: 'Ali'),
  ];
}

class _OneAli implements EntityDirectory {
  @override
  Future<List<EntityRef>> entitiesOf(String ownerRef) async => const [
    EntityRef(kind: EntityKind.person, id: 'p1', label: 'Ali'),
  ];
}

void main() {
  late ConfirmStrip strip;

  setUp(() => StorySurface.onRouted = null);
  tearDown(() => StorySurface.onRouted = null);

  Future<AppLocalizations> show(
    WidgetTester t,
    List<StoryKind> kinds, {
    required String lang,
    double scale = 1,
  }) async {
    final all = StoryKinds.forTest(kinds);
    strip = ConfirmStrip(
      commit: StoryCommit(
        kinds: all,
        activeOwner: () => _owner,
        isUndone: (_) async => false,
        gate: () => null,
      ),
      kinds: all,
      clock: () => _now,
    );
    final parts = lang.split('_');
    final locale = parts.length == 1
        ? Locale(lang)
        : parts[1].length == 4
        ? Locale.fromSubtags(languageCode: parts[0], scriptCode: parts[1])
        : Locale(parts[0], parts[1]);
    await t.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: Scaffold(
              body: SingleChildScrollView(
                child: ConfirmStripHost(
                  key: ObjectKey(strip),
                  strip: strip,
                  ownerRefNow: () => _owner,
                  inputOf: (x, o) => typedStoryInput(
                    x,
                    o,
                    appLanguage: parts.first,
                    profileCurrency: 'TRY',
                    now: _now,
                  ),
                ),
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

  void readsWords(WidgetTester t) {
    for (final s in texts(t)) {
      expect(_raw(s), isNull, reason: 'the card shows "$s"');
    }
  }

  testWidgets('L2-067: a new thing reads its kind, class and fields in words', (
    t,
  ) async {
    final l = await show(t, [AssetKind(port: _Things(const []))], lang: 'tr');
    await say(t, 'arabamı dün aldım', 'tr');
    final shown = texts(t);
    expect(shown, contains(l.stripKindAsset)); // words
    expect(shown, contains(l.assetsKindVehicle)); // words
    expect(shown, contains('${l.stripFieldThingKind}:')); // words
    expect(shown, contains('${l.stripFieldBoughtOn}:')); // words
    readsWords(t);
  });

  testWidgets('L2-067: a reminder names the person\'s own things, not ids', (
    t,
  ) async {
    final l = await show(t, [
      AssetKind(
        port: _Things(const [
          AssetThing(id: 't1', name: 'Kırmızı araba', kind: 'vehicle'),
          AssetThing(id: 't2', name: 'Mavi araba', kind: 'vehicle'),
        ]),
      ),
    ], lang: 'tr');
    await say(t, 'arabanın bakımı cuma', 'tr');
    final shown = texts(t);
    expect(shown, contains(l.storyAssetChooseThing)); // words
    expect(shown, contains(l.assetsReminderKindService)); // words
    readsWords(t);
    // The thing to choose: the person's own names.
    await t.tap(find.text('${l.stripFieldThing}:'));
    await t.pumpAndSettle();
    expect(find.text('Kırmızı araba'), findsOneWidget);
    expect(find.text('Mavi araba'), findsOneWidget);
    expect(find.textContaining('asset:'), findsNothing);
    readsWords(t);
  });

  testWidgets('L2-070: a rule reads its title, notes and the real preview', (
    t,
  ) async {
    final l = await show(t, [
      FinanceRuleKind(store: _RuleStore(), boundRows: _Rows()),
    ], lang: 'en');
    await say(t, 'always put Tesco under groceries', 'en');
    final p = strip.items.single.proposal as FinanceRuleProposal;
    expect(p.previewCurrent, isTrue, reason: 'the strip prepared the rule');
    final shown = texts(t);
    expect(shown, contains(l.stripKindFinanceRule)); // words
    expect(shown, contains(l.storyFinanceRuleTitle('Tesco', 'groceries')));
    expect(
      shown,
      contains(
        l.storyFinanceRulePreview(p.preview!.matching, p.preview!.alreadyThere),
      ),
    );
    expect(p.preview!.matching, 3);
    expect(p.preview!.alreadyThere, 1);
    expect(shown, contains(l.storyFinanceRuleReview(1))); // words
    expect(shown, contains(l.storyFinanceRuleNewOnly)); // words
    expect(shown, isNot(contains(l.storyFinanceRuleNoPreview)));
    readsWords(t);
  });

  testWidgets(
    'L2-070: without the owner\'s movements the rule asks, in words',
    (t) async {
      final l = await show(t, [
        FinanceRuleKind(store: _RuleStore()),
      ], lang: 'de');
      await say(t, 'always put Tesco under groceries', 'en');
      expect(texts(t), contains(l.storyFinanceRuleNoMovements)); // words
      expect(texts(t), isNot(contains(l.storyFinanceRuleNoPreview)));
      readsWords(t);
    },
  );

  testWidgets('L2-071: a budget reads its title, period and note', (t) async {
    final l = await show(t, [BudgetKind()], lang: 'tr');
    await say(t, 'market bütçem aylık 5000 TL olsun', 'tr');
    final shown = texts(t);
    expect(shown, contains(l.stripKindBudget)); // words
    expect(shown, contains(l.categoriesCadenceMonthly)); // words
    expect(shown, contains(l.storyBudgetLimitOnly)); // words
    expect(shown.where((s) => s.startsWith('Bütçe: market')), hasLength(1));
    readsWords(t);
  });

  testWidgets('L2-072: a savings goal reads its title and note', (t) async {
    final l = await show(t, [FinanceGoalKind()], lang: 'tr');
    await say(t, 'araba için 200.000 TL biriktirmek istiyorum', 'tr');
    final shown = texts(t);
    expect(shown, contains(l.stripKindFinanceGoal)); // words
    expect(shown, contains(l.storyFinanceGoalApart)); // words
    expect(shown.where((s) => s.startsWith('Tasarruf hedefi: ')), hasLength(1));
    readsWords(t);
  });

  testWidgets('L2-073: a subscription reads its period, charge day and note', (
    t,
  ) async {
    final l = await show(t, [SubscriptionKind()], lang: 'tr');
    await say(t, 'Netflix aboneliğim aylık 229 TL', 'tr');
    final shown = texts(t);
    expect(shown, contains(l.stripKindSubscription)); // words
    expect(shown, contains(l.categoriesCadenceMonthly)); // words
    expect(shown, contains(l.storySubscriptionRenewal)); // words
    expect(shown, contains(l.storySubscriptionNoDay)); // words
    expect(shown, contains('${l.stripFieldNextCharge}:')); // words
    readsWords(t);
  });

  testWidgets('L2-079: a holding reads its type, quantity and told amount', (
    t,
  ) async {
    final l = await show(t, [PortfolioKind()], lang: 'tr');
    await say(t, '50 gram altınım var 150.000 TL değerinde', 'tr');
    final shown = texts(t);
    expect(shown, contains(l.stripKindPortfolio)); // words
    expect(shown, contains(l.stripPortfolioTypeGold)); // words
    expect(shown, contains(l.stripPortfolioRoleValue)); // words
    expect(shown, contains(l.storyPortfolioToldValue)); // words
    expect(shown, contains('50 g'));
    readsWords(t);
  });

  testWidgets('L2-063: a name clash offers the real names, told apart', (
    t,
  ) async {
    final l = await show(t, [ExpenseKind(entities: _People())], lang: 'en');
    await say(t, 'dün Ali ile 120 TL harcadım', 'tr');
    expect(texts(t), contains(l.stripEntityChoose)); // words
    readsWords(t);
    await t.tap(find.text('${l.stripFieldEntity}:'));
    await t.pumpAndSettle();
    expect(find.text('Ali · ${l.stripEntityKindPerson}'), findsOneWidget);
    expect(find.text('Ali · ${l.stripEntityKindAccount}'), findsOneWidget);
    expect(find.text(l.stripEntityNone), findsOneWidget); // words
    expect(find.textContaining('entity:'), findsNothing);
    readsWords(t);
    // Chosen: the card reads the name, never the option.
    await t.tap(find.text('Ali · ${l.stripEntityKindAccount}'));
    await t.tap(find.byKey(const ValueKey('strip-field-done')));
    await t.pumpAndSettle();
    expect(texts(t), contains('Ali · ${l.stripEntityKindAccount}'));
    readsWords(t);
  });

  testWidgets('L2-063: two of the same name and kind are told apart', (
    t,
  ) async {
    final l = await show(t, [ExpenseKind(entities: _TwoAli())], lang: 'en');
    await say(t, 'dün Ali ile 120 TL harcadım', 'tr');
    await t.tap(find.text('${l.stripFieldEntity}:'));
    await t.pumpAndSettle();
    final kind = l.stripEntityKindPerson;
    expect(find.text('Ali · $kind 1'), findsOneWidget);
    expect(find.text('Ali · $kind 2'), findsOneWidget);
    expect(find.text('Ali · $kind'), findsNothing);
    readsWords(t);
  });

  testWidgets('L2-063: the one linked name can be fixed to itself or none', (
    t,
  ) async {
    final l = await show(t, [ExpenseKind(entities: _OneAli())], lang: 'en');
    await say(t, 'dün Ali ile 120 TL harcadım', 'tr');
    expect(texts(t), contains('Ali'));
    await t.tap(find.text('${l.stripFieldEntity}:'));
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    final inDialog = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('Ali'),
    );
    expect(inDialog, findsOneWidget);
    expect(find.text(l.stripEntityNone), findsOneWidget);
    readsWords(t);
  });

  testWidgets('a unit to choose reads in words, never its id', (t) async {
    final l = lookupAppLocalizations(const Locale('de'));
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: StripFieldDialog(
            field: SourcedField(
              key: 'value',
              spec: QuantitySpec(['percent', 'bpm']),
              value: Quantity(2, 'percent'),
            ),
            name: 'x',
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const ValueKey('strip-field-unit')));
    await t.pumpAndSettle();
    expect(find.text('percent'), findsNothing);
    expect(find.text('bpm'), findsNothing);
    expect(find.text(l.stripUnitBpm('2')), findsWidgets);
    readsWords(t);
  });

  testWidgets('every returned row reads words in all 14 languages', (t) async {
    for (final lang in [
      'tr', 'en', 'es', 'pt', 'de', 'fr', 'ja', 'ar', 'it', 'ko', 'id', //
      'pl', 'hi', 'zh', 'es_419', 'pt_BR', 'zh_Hans',
    ]) {
      await show(t, [
        AssetKind(port: _Things(const [])),
        BudgetKind(),
        FinanceGoalKind(),
        SubscriptionKind(),
        PortfolioKind(),
        FinanceRuleKind(store: _RuleStore(), boundRows: _Rows()),
      ], lang: lang);
      await say(t, 'arabamı dün aldım', 'tr');
      await say(t, 'market bütçem aylık 5000 TL olsun', 'tr');
      await say(t, 'araba için 20000 TL biriktirmek istiyorum', 'tr');
      await say(t, 'Netflix aboneliğim aylık 229 TL', 'tr');
      await say(t, '50 gram altınım var 150.000 TL değerinde', 'tr');
      await say(t, 'always put Tesco under groceries', 'en');
      readsWords(t);
    }
  });

  testWidgets('a card reads as one sentence and fits text at 200 %', (t) async {
    final semantics = t.ensureSemantics();
    final l = await show(t, [BudgetKind()], lang: 'de', scale: 2);
    t.view.physicalSize = const Size(360, 780) * t.view.devicePixelRatio;
    addTearDown(t.view.resetPhysicalSize);
    await say(t, 'monthly grocery budget of 400 TRY', 'en');
    expect(t.takeException(), isNull);
    expect(find.byType(Card), findsOneWidget);
    final sentence = find.bySemanticsLabel(
      RegExp('^${RegExp.escape(l.stripKindBudget)}\\. '),
    );
    expect(sentence, findsOneWidget);
    final label = t.getSemantics(sentence).label;
    expect(
      label,
      contains('${l.stripFieldPeriod}: ${l.categoriesCadenceMonthly}'),
    );
    semantics.dispose();
    expect(_raw(label), isNull, reason: label);
  });
}
