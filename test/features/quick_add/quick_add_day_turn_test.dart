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

class _Controller extends QuickAddController {
  final days = <DateTime>[];

  @override
  Future<QuickAddBatchResult> addAll({
    required List<Tracker> trackers,
    required DateTime date,
  }) async {
    days.add(date);
    return const QuickAddBatchResult(entryIds: [], hadInvalid: false);
  }
}

const _tracker = Tracker(
  id: 'tracker-1',
  title: 'Su',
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

  Future<void> pump(WidgetTester t) async {
    turn = DayTurn(evening);
    controller = _Controller();
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          ...turn.overrides,
          pinnedTrackersProvider.overrideWithValue([_tracker]),
          quickAddControllerProvider.overrideWith(() => controller),
        ],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: QuickAddScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  String label(WidgetTester t) => t
      .widgetList<Text>(find.byType(Text))
      .map((w) => w.data ?? '')
      .firstWhere((d) => d.contains('2026'));

  testWidgets('nothing written yet: the new day', (t) async {
    await pump(t);
    final before = label(t);
    turn.midnight(next);
    await t.pumpAndSettle();
    expect(label(t), isNot(before));
    await t.tap(find.byIcon(Icons.playlist_add));
    await t.pumpAndSettle();
    expect(controller.days, [next]);
  });

  testWidgets('begun before midnight: its own day, and the label says so', (
    t,
  ) async {
    await pump(t);
    final before = label(t);
    await t.enterText(find.byType(TextField).first, '250');
    await t.pumpAndSettle();
    turn.midnight(next);
    await t.pumpAndSettle();
    expect(label(t), before);
    await t.tap(find.byIcon(Icons.playlist_add));
    await t.pumpAndSettle();
    expect(controller.days, [evening]);
  });
}
