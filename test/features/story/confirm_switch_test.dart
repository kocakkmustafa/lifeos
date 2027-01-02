// L2-055 — the confirm switch on screen: the row in Settings and the button
// on a saved card show and change the same stored choice of the owner of now.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart';
import 'package:lifeos/features/story/confirm_switch.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'confirm_strip_view_test.dart' show app;

const _row = ValueKey('confirm-switch-row');
const _card = ValueKey('confirm-switch-card');

class _Strip extends ConfirmStrip {
  _Strip(this._shown) : super(commit: _noCommit(), kinds: _kinds);
  final List<StripItem> _shown;
  @override
  List<StripItem> itemsOf(String ownerRef) => _shown;
}

final _kinds = StoryKinds.forTest([ExpenseKind(), MeasureKind()]);
Never _never() => throw UnimplementedError();
dynamic _noCommit() => buildStoryStrip(
  activeOwner: () => 'acct:a',
  kinds: _kinds,
  isUndone: (_) async => _never(),
).commit;

StripItem _item(
  String text,
  String id, {
  StripItemState state = StripItemState.saved,
  bool temporary = false,
}) {
  final now = DateTime(2026, 3, 10, 21);
  return proposeStory(
    StoryInput(
      inputId: id,
      text: text,
      ownerRef: 'acct:a',
      writtenAt: now,
      appLanguage: 'tr',
      profileCurrency: 'TRY',
      temporary: temporary,
    ),
    _kinds.all,
    now: now,
  ).single.copyWith(state: state, journalId: 'j-$id');
}

void main() {
  final kept = <String, bool>{};
  var fails = false;
  var owner = 'acct:a';
  final en = lookupAppLocalizations(const Locale('en'));

  setUp(() {
    kept.clear();
    fails = false;
    owner = 'acct:a';
    StoryStripSources.debugKinds = _kinds;
    StoryStripSources.askFirst = (o) async => kept[o] ?? true;
    StoryStripSources.setAskFirst = (o, v) async {
      if (fails) throw StateError('closed');
      kept[o] = v;
    };
  });
  tearDown(() {
    StoryStripSources.debugKinds = null;
    StoryStripSources.clear();
  });

  Widget row() => app(ConfirmSwitchRow(ownerRefNow: () => owner));
  bool on(WidgetTester t) => t.widget<SwitchListTile>(find.byKey(_row)).value;
  Widget cards(List<StripItem> items) =>
      app(ConfirmStripView(strip: _Strip(items), ownerRefNow: () => owner));

  testWidgets('the row is on at the start, turns off and on again', (t) async {
    await t.pumpWidget(row());
    await t.pumpAndSettle();
    expect(find.text(en.confirmSwitchTitle), findsOne);
    expect(on(t), isTrue);
    await t.tap(find.byKey(_row));
    await t.pumpAndSettle();
    expect(kept, {'acct:a': false});
    expect(on(t), isFalse);
    await t.tap(find.byKey(_row));
    await t.pumpAndSettle();
    expect(kept, {'acct:a': true});
    expect(on(t), isTrue);
  });

  testWidgets('a choice that was not kept is said, and the row stays on', (
    t,
  ) async {
    fails = true;
    await t.pumpWidget(row());
    await t.pumpAndSettle();
    await t.tap(find.byKey(_row));
    await t.pumpAndSettle();
    expect(on(t), isTrue);
    expect(find.text(en.ritualChoiceNotKept), findsOne);
  });

  testWidgets('another account sees its own choice', (t) async {
    kept['acct:a'] = false;
    await t.pumpWidget(row());
    await t.pumpAndSettle();
    expect(on(t), isFalse);
    owner = 'acct:b';
    ScopeService.setCurrentUserId('b');
    addTearDown(() => ScopeService.setCurrentUserId(null));
    await t.pumpAndSettle();
    expect(on(t), isTrue);
  });

  testWidgets('a tap before the new account is read changes nothing', (
    t,
  ) async {
    await t.pumpWidget(row());
    await t.pumpAndSettle();
    owner = 'acct:b';
    await t.tap(find.byKey(_row));
    await t.pumpAndSettle();
    expect(kept, isEmpty);
  });

  testWidgets('the card of a saved expense turns asking off and on', (t) async {
    await t.pumpWidget(cards([_item('kahveye 250 TL harcadım', 'x')]));
    await t.pumpAndSettle();
    expect(find.text(en.confirmSwitchCardOff), findsOne);
    await t.tap(find.byKey(_card));
    await t.pumpAndSettle();
    expect(kept, {'acct:a': false});
    expect(find.text(en.confirmSwitchSaidOff), findsOne);
    expect(find.text(en.confirmSwitchCardOn), findsOne);
    ScaffoldMessenger.of(t.element(find.byKey(_card))).clearSnackBars();
    await t.pumpAndSettle();
    await t.tap(find.byKey(_card));
    await t.pumpAndSettle();
    expect(kept, {'acct:a': true});
    expect(find.text(en.confirmSwitchSaidOn), findsOne);
  });

  testWidgets('only the last saved card it concerns carries it', (t) async {
    await t.pumpWidget(
      cards([
        _item('kahveye 250 TL harcadım', 'x'),
        _item('taksiye 90 TL harcadım', 'y'),
        _item('dün 2 litre su içtim', 'z'),
        _item('markete 40 TL harcadım', 'w', state: StripItemState.open),
      ]),
    );
    await t.pumpAndSettle();
    expect(find.byKey(_card), findsOne);
    expect(
      find.ancestor(
        of: find.byKey(_card),
        matching: find.byWidgetPredicate(
          (w) => w is StripItemCard && w.item.input.inputId == 'y',
        ),
      ),
      findsOne,
    );
  });

  testWidgets('no card carries it while open, of water, of a temporary chat, '
      'or while the strip is off', (t) async {
    for (final i in [
      _item('kahveye 250 TL harcadım', 'x', state: StripItemState.open),
      _item('dün 2 litre su içtim', 'x'),
      _item('kahveye 250 TL harcadım', 'x', temporary: true),
    ]) {
      await t.pumpWidget(cards([i]));
      await t.pumpAndSettle();
      expect(find.byKey(_card), findsNothing);
    }
    StoryStripSources.debugKinds = null;
    await t.pumpWidget(cards([_item('kahveye 250 TL harcadım', 'x')]));
    await t.pumpAndSettle();
    expect(find.byKey(_card), findsNothing);
  });

  testWidgets('the row and the card fit text at 200 % in every language', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 1600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (final locale in AppLocalizations.supportedLocales) {
      for (final off in [false, true]) {
        kept['acct:a'] = !off;
        await t.pumpWidget(
          app(
            Column(
              children: [
                ConfirmSwitchRow(ownerRefNow: () => owner),
                ConfirmSwitchCardAction(ownerRefNow: () => owner),
              ],
            ),
            scale: 2,
            locale: locale,
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: '$locale');
        // The next one starts with a new state.
        await t.pumpWidget(const SizedBox());
      }
    }
  });
}
