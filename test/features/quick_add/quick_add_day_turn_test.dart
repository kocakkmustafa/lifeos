// Quick add left open over midnight: an empty form is of the new day, rows
// begun before keep their day, and the label says which one it is.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/features/quick_add/presentation/quick_add_provider.dart';
import 'package:lifeos/features/quick_add/quick_add_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/day_turn.dart';

/// Notes with which day each row would be stored.
class _Controller extends QuickAddController {
  final days = <String, DateTime>{};

  @override
  Future<QuickAddResult> addOne({
    required Tracker tracker,
    required DateTime date,
  }) async {
    days[tracker.id] = date;
    return QuickAddResult(entryId: 'entry-${tracker.id}', error: null);
  }
}

Tracker _tracker(String id) => Tracker(
  id: id,
  title: id,
  icon: 'water_drop',
  colorHex: '#2196F3',
  sortOrder: 0,
  isArchived: false,
  pinnedRank: 0,
  valueType: TrackerValueType.numeric,
  unit: 'ml',
  createdAtEpochMs: 0,
  updatedAtEpochMs: 0,
);

void main() {
  final evening = DateTime(2026, 11, 18, 23, 50);
  final next = DateTime(2026, 11, 19, 0, 10);
  late DayTurn turn;
  late _Controller controller;

  Widget app({required bool open}) => ProviderScope(
    overrides: [
      ...turn.overrides,
      pinnedTrackersProvider.overrideWithValue([
        _tracker('first'),
        _tracker('second'),
      ]),
      quickAddControllerProvider.overrideWith(() => controller),
    ],
    child: MaterialApp(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: open ? const QuickAddScreen() : const SizedBox(),
    ),
  );

  Future<void> pump(WidgetTester t) async {
    turn = DayTurn(evening);
    controller = _Controller();
    await t.pumpWidget(app(open: true));
    await t.pumpAndSettle();
  }

  /// Every date on the screen, from top to bottom.
  List<String> labels(WidgetTester t) => t
      .widgetList<Text>(find.byType(Text))
      .map((w) => w.data ?? '')
      .where((d) => d.contains('2026'))
      .toList();

  Finder inRow(String id, Type type) => find.descendant(
    of: find.ancestor(of: find.textContaining(id), matching: find.byType(Card)),
    matching: find.byType(type),
  );
  Finder field(String id) => inRow(id, TextField);

  Future<void> addAll(WidgetTester t) async {
    await t.tap(find.byIcon(Icons.playlist_add));
    await t.pumpAndSettle();
  }

  testWidgets('nothing written before midnight: the new day', (t) async {
    await pump(t);
    final before = labels(t);
    turn.midnight(next);
    await t.pumpAndSettle();
    expect(labels(t), hasLength(1));
    expect(labels(t), isNot(before));
    await t.enterText(field('first'), '250');
    await t.pumpAndSettle();
    await addAll(t);
    expect(controller.days, {'first': next});
  });

  testWidgets('begun before midnight: its own day, and the label says so', (
    t,
  ) async {
    await pump(t);
    final before = labels(t);
    await t.enterText(field('first'), '250');
    await t.pumpAndSettle();
    turn.midnight(next);
    await t.pumpAndSettle();
    expect(labels(t), before);
    await addAll(t);
    expect(controller.days, {'first': evening});
  });

  testWidgets('left and opened again after midnight: still its own day', (
    t,
  ) async {
    await pump(t);
    final before = labels(t);
    await t.enterText(field('first'), '250');
    await t.pumpAndSettle();
    await t.pumpWidget(app(open: false));
    await t.pumpAndSettle();
    turn.midnight(next);
    await t.pumpWidget(app(open: true));
    await t.pumpAndSettle();
    expect(find.text('250'), findsOneWidget);
    expect(labels(t), before);
    await t.tap(inRow('first', FilledButton));
    await t.pumpAndSettle();
    expect(controller.days, {'first': evening});
    // Stored: the form is of the new day.
    expect(labels(t).single, isNot(before.single));
  });

  testWidgets('one row of yesterday, one of today: each says and keeps its '
      'own day', (t) async {
    await pump(t);
    final old = labels(t).single;
    await t.enterText(field('first'), '250');
    await t.pumpAndSettle();
    turn.midnight(next);
    await t.pumpAndSettle();
    await t.enterText(field('second'), '3');
    await t.pumpAndSettle();
    expect(labels(t), hasLength(2));
    expect(labels(t).first, old);
    expect(labels(t).last, isNot(old));
    await addAll(t);
    expect(controller.days, {'first': evening, 'second': next});
  });

  testWidgets('erased and written again after midnight: the new day', (
    t,
  ) async {
    await pump(t);
    await t.enterText(field('first'), '250');
    await t.enterText(field('first'), '');
    turn.midnight(next);
    await t.pumpAndSettle();
    await t.enterText(field('first'), '300');
    await t.pumpAndSettle();
    await addAll(t);
    expect(controller.days, {'first': next});
  });
}
