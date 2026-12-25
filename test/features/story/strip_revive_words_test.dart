// Package 20: after a restart the strip replays the person's choices on the
// prepared item, as it was then: a chosen thing and a chosen name of a clash
// come back in words, and the replay goes on to the steps after them.
// Invented values only, through the real ConfirmStripHost.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _owner = 'acct:a';
final _now = DateTime(2026, 12, 23, 10);
String _own() => _owner;

class _Things implements AssetStoryPort {
  _Things([this.dues = const []]);
  final List<AssetDue> dues;
  @override
  Future<List<AssetThing>> things(String ownerRef) async => const [
    AssetThing(id: 't1', name: 'Kırmızı araba', kind: 'vehicle'),
    AssetThing(id: 't2', name: 'Mavi araba', kind: 'vehicle'),
  ];
  @override
  Future<List<AssetDue>> reminders(String ownerRef) async => dues;
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _People implements EntityDirectory {
  @override
  Future<List<EntityRef>> entitiesOf(String ownerRef) async => const [
    EntityRef(kind: EntityKind.person, id: 'p2', label: 'Ali'),
    EntityRef(kind: EntityKind.account, id: 'a1', label: 'Ali'),
  ];
}

void main() {
  late ConfirmStrip strip;

  setUp(() => StorySurface.onRouted = null);
  tearDown(() => StorySurface.onRouted = null);

  Future<AppLocalizations> show(WidgetTester t, List<StoryKind> kinds) async {
    final all = StoryKinds.forTest(kinds);
    strip = ConfirmStrip(
      commit: StoryCommit(
        kinds: all,
        activeOwner: _own,
        isUndone: (_) async => false,
        gate: () => null,
      ),
      kinds: all,
      clock: () => _now,
    );
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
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
                appLanguage: 'tr',
                profileCurrency: 'TRY',
                now: _now,
              ),
            ),
          ),
        ),
      ),
    );
    return lookupAppLocalizations(const Locale('tr'));
  }

  Future<void> say(WidgetTester t, String text) async {
    final hook = StorySurface.onRouted!;
    await t.runAsync(() => hook(routeMessage(text, appLanguage: 'tr'), text));
    await t.pumpAndSettle();
  }

  Future<void> pick(WidgetTester t, String field, String option) async {
    await t.tap(find.text('$field:'));
    await t.pumpAndSettle();
    await t.tap(find.text(option));
    await t.tap(find.byKey(const ValueKey('strip-field-done')));
    await t.pumpAndSettle();
  }

  Future<void> restart(WidgetTester t, List<StoryKind> kinds) async {
    final log = strip.logOf(_owner);
    await show(t, kinds);
    await t.runAsync(() => strip.revive(log));
    await t.pumpAndSettle();
  }

  List<String> texts(WidgetTester t) => [
    for (final w in t.widgetList<Text>(find.byType(Text)))
      w.data ?? w.textSpan?.toPlainText() ?? '',
  ];

  testWidgets('L2-067: a chosen thing comes back with its name', (t) async {
    final l = await show(t, [AssetKind(port: _Things(), activeOwner: _own)]);
    await say(t, 'arabanın bakımı cuma');
    await pick(t, l.stripFieldThing, 'Mavi araba');
    expect(texts(t), contains('Mavi araba'));
    await restart(t, [AssetKind(port: _Things(), activeOwner: _own)]);
    expect((strip.items.single.proposal as AssetProposal).thingId, 't2');
    expect(texts(t), contains('Mavi araba'));
    expect(texts(t), isNot(contains(l.stripValueUnreadable)));
    expect(texts(t), isNot(contains(l.storyAssetChooseThing)));
  });

  testWidgets('L2-067: a Replace chosen after a fix comes back as chosen', (
    t,
  ) async {
    const dues = [AssetDue(id: 'd2', assetId: 't2', kind: 'service')];
    final l = await show(t, [
      AssetKind(port: _Things(dues), activeOwner: _own),
    ]);
    await say(t, 'arabanın bakımı cuma');
    await pick(t, l.stripFieldThing, 'Mavi araba');
    expect(texts(t), contains(l.storyAssetOneReminder('Mavi araba')));
    strip.setConflict(strip.items.single.itemId, ConflictChoice.replace);
    await t.pumpAndSettle();
    await restart(t, [AssetKind(port: _Things(dues), activeOwner: _own)]);
    final it = strip.items.single;
    expect(it.existing?.recordId, 'd2');
    expect(it.conflict, ConflictChoice.replace);
    expect(texts(t), contains(l.storyAssetOneReminder('Mavi araba')));
  });

  testWidgets('L2-063: a chosen name of a clash comes back, and the replay '
      'goes on after it', (t) async {
    final l = await show(t, [ExpenseKind(entities: _People())]);
    await say(t, 'dün Ali ile 120 TL harcadım');
    final chosen = 'Ali · ${l.stripEntityKindAccount}';
    await pick(t, l.stripFieldEntity, chosen);
    strip.drop(strip.items.single.itemId);
    await t.pumpAndSettle();
    await restart(t, [ExpenseKind(entities: _People())]);
    expect(t.takeException(), isNull);
    final it = strip.items.single;
    expect(it.proposal.field('entity')?.value, isA<EntityRef>());
    expect((it.proposal.field('entity')!.value as EntityRef).id, 'a1');
    // The step after the fix was replayed too: the item stays dropped.
    expect(it.state.name, 'dropped');
  });
}
