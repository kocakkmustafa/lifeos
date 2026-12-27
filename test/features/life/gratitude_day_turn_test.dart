// The gratitude list left open over midnight: yesterday's lines are
// yesterday's, and each calendar day has its place.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/life/screens/gratitude_journal_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/day_turn.dart';

void main() {
  testWidgets('the line of the evening moves under yesterday', (t) async {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({
      'gratitude_2026-11-18_l1': 'synthetic evening line',
    });
    final turn = DayTurn(DateTime(2026, 11, 18, 23, 50));
    await t.pumpWidget(
      ProviderScope(
        overrides: turn.overrides,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const GratitudeJournalScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
    final line = find.text('synthetic evening line');
    expect(line, findsOneWidget);
    // A day has a heading only when it has a line.
    expect(find.textContaining('YESTERDAY'), findsNothing);

    turn.midnight(DateTime(2026, 11, 19, 0, 0, 1));
    await t.pumpAndSettle();
    expect(line, findsOneWidget);
    expect(find.textContaining('YESTERDAY'), findsOneWidget);
  });
}
