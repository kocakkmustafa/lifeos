import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_rutin.dart';

Routine _routine(String id, String name, {String module = 'life'}) {
  final now = DateTime.now();
  return Routine(
    id: id,
    moduleType: module,
    name: name,
    frequency: 'daily',
    frequencyType: 'daily',
    specificDays: '[]',
    critical: false,
    streakType: 'flexible',
    createdAt: now,
    updatedAt: now,
  );
}

Future<void> _pump(
  WidgetTester tester,
  List<RoutineListItem> items, {
  String locale = 'tr',
  double scale = 1,
  double width = 360,
}) async {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [routineListItemsProvider.overrideWith((_) async => items)],
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: const RoutinesListScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final items = [
    RoutineListItem(
      routine: _routine('a', 'Sabah rutini'),
      doneToday: true,
      last7: 6,
    ),
    RoutineListItem(
      routine: _routine(
        'b',
        'Akşam rutini ve çok uzun bir ad ile sarma denemesi',
        module: 'health',
      ),
      doneToday: false,
      last7: 0,
    ),
  ];

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'list shows status as text, no delete/new, chat asks (x$scale)',
      (tester) async {
        await _pump(tester, items, scale: scale, width: 320);
        const s = LifeStrings(true);
        expect(tester.takeException(), isNull);
        expect(find.byType(PopupMenuButton), findsNothing);
        expect(find.byType(FloatingActionButton), findsNothing);
        expect(find.byIcon(Icons.delete_outline), findsNothing);
        expect(find.textContaining(s.routineDoneToday), findsOneWidget);
        expect(find.textContaining(s.routineWaitingToday), findsOneWidget);
        expect(find.text('1 / 2'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text(s.chatAsk),
          200,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(find.text(s.chatAsk), findsOneWidget);
        expect(find.text(s.chatAdd), findsNothing);
        // Tamamlama düğmeleri >= 48 dp.
        for (final b in find.byType(IconButton).evaluate()) {
          final size = tester.getSize(find.byWidget(b.widget));
          expect(size.width, greaterThanOrEqualTo(kLifeTouchTarget - 0.1));
          expect(size.height, greaterThanOrEqualTo(kLifeTouchTarget - 0.1));
        }
      },
    );
  }

  testWidgets('empty state is neutral and offers only ask-in-chat', (
    tester,
  ) async {
    await _pump(tester, const []);
    const s = LifeStrings(true);
    expect(find.text(s.routinesEmptyTitle), findsOneWidget);
    expect(find.text(s.chatAsk), findsOneWidget);
    expect(find.text(s.chatAdd), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('percent helpers survive NaN, Infinity and negatives', () {
    const s = LifeStrings(true);
    expect(s.rutinPct(double.nan), '%0');
    expect(s.rutinPct(double.infinity), '%0');
    expect(s.rutinPct(-1), '%0');
    expect(s.rutinPct(2), '%100');
    expect(s.rutinPctOf100(double.nan), '%0');
    expect(const LifeStrings(false).rutinPct(0.5), '50%');
  });
}
