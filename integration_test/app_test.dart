import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/pump_app.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MVP Gate flow', (tester) async {
    await pumpApp(tester);

    // Auth
    await _signIn(tester);
    await _waitForText(tester, 'Home');

    // Trackers create/edit/archive/unarchive
    await tester.tap(find.text('Trackers'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracker_add_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('tracker_title_input')),
      'Workout',
    );
    await tester.tap(find.byKey(const Key('tracker_save_button')));
    await tester.pumpAndSettle();
    expect(find.text('Workout'), findsOneWidget);

    await tester.tap(
      find.byWidgetPredicate((w) => w is PopupMenuButton).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('tracker_title_input')),
      'Workout Edited',
    );
    await tester.tap(find.byKey(const Key('tracker_save_button')));
    await tester.pumpAndSettle();
    expect(find.text('Workout Edited'), findsOneWidget);

    await tester.tap(
      find.byWidgetPredicate((w) => w is PopupMenuButton).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Archived'));
    await tester.pumpAndSettle();
    expect(find.text('Workout Edited'), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate((w) => w is PopupMenuButton).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unarchive'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Active'));
    await tester.pumpAndSettle();

    // Entries: multi-entry, note, negative value
    await tester.tap(find.text('Active'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tracker_add_button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('tracker_title_input')),
      'Finance',
    );
    await tester.tap(find.byKey(const Key('tracker_save_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Finance'));
    await tester.pumpAndSettle();

    for (int i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const Key('tracker_add_entry')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('entry_value_input')), '-10');
      await tester.enterText(find.byKey(const Key('entry_note_input')), 'note $i');
      await tester.tap(find.byKey(const Key('entry_save_button')));
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('-10'), findsWidgets);

    // Analytics toggle
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    final analyticsScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('By Tracker'),
      300,
      scrollable: analyticsScroll,
    );
    expect(find.text('By Tracker'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Last 7 days'),
      300,
      scrollable: analyticsScroll,
    );
    expect(find.text('Last 7 days'), findsWidgets);

    // Weekly / Monthly open
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    final homeScroll = find.byKey(const Key('home_scroll'));
    final weeklyButton = find.text('Weekly').first;
    await tester.drag(homeScroll, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(weeklyButton);
    await tester.pumpAndSettle();
    expect(find.text('Weekly Summary'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    final monthlyButton = find.text('Monthly').first;
    await tester.drag(homeScroll, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(monthlyButton);
    await tester.pumpAndSettle();
    expect(find.textContaining('Monthly •'), findsOneWidget);
  });
}

Future<void> _signIn(WidgetTester tester) async {
  if (find.byKey(const Key('auth_email')).evaluate().isEmpty) return;
  await tester.enterText(find.byKey(const Key('auth_email')), 'e2e@test.com');
  await tester.enterText(find.byKey(const Key('auth_password')), 'password123');
  await tester.tap(find.byKey(const Key('auth_submit')));
  await tester.pumpAndSettle();
}

Future<void> _waitForText(WidgetTester tester, String text) async {
  for (int i = 0; i < 20; i++) {
    if (find.text(text).evaluate().isNotEmpty) {
      return;
    }
    await tester.pump(const Duration(milliseconds: 200));
  }
}
