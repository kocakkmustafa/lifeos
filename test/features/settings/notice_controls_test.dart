// L2-104: the switch for every notice of the app, and the line that says so
// when the phone itself does not allow them.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/notice_store.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/settings/notice_controls.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/app_messenger.dart';

class _Notices extends NoOpRoutineNotificationService {
  _Notices(super.db, {required this.allowed});

  final bool allowed;
  int planned = 0;

  @override
  Future<bool> init({bool requestPermission = true}) async => allowed;

  @override
  Future<void> rehydrateAll() async => planned++;
}

void main() {
  final tile = find.byKey(const ValueKey('notices-switch'));

  late AppDatabase db;
  setUp(() => db = AppDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<_Notices> pump(WidgetTester tester, {required bool allowed}) async {
    SharedPreferences.setMockInitialValues({});
    final notices = _Notices(db, allowed: allowed);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          routineNotificationServiceProvider.overrideWithValue(notices),
        ],
        child: MaterialApp(
          builder: (_, child) => AppMessenger(child: child!),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: NoticeControls()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return notices;
  }

  Future<bool> off() async =>
      NoticeStore.isOff(await SharedPreferences.getInstance());
  AppLocalizations words(WidgetTester tester) =>
      AppLocalizations.of(tester.element(tile))!;

  testWidgets('off and on again, planned anew each time', (tester) async {
    final notices = await pump(tester, allowed: true);
    expect(tester.widget<SwitchListTile>(tile).value, isTrue);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(await off(), isTrue);
    expect(notices.planned, 1);
    expect(tester.widget<SwitchListTile>(tile).value, isFalse);

    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(await off(), isFalse);
    expect(notices.planned, 2);
    expect(find.text(words(tester).settingsNoticesBlocked), findsNothing);
  });

  testWidgets('the phone does not allow notices: it says so', (tester) async {
    await pump(tester, allowed: false);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text(words(tester).settingsNoticesBlocked), findsNothing);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text(words(tester).settingsNoticesBlocked), findsOneWidget);
  });

  testWidgets('blocked, then switched off: the warning is over; blocked again: '
      'shown once', (tester) async {
    await pump(tester, allowed: false);
    Future<void> tap() async {
      await tester.tap(tile);
      await tester.pumpAndSettle();
    }

    await tap(); // off
    await tap(); // on: blocked
    final blocked = find.text(words(tester).settingsNoticesBlocked);
    expect(blocked, findsOneWidget);
    await tap(); // off again: it worked
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(blocked, findsNothing);
    await tap();
    expect(blocked, findsOneWidget);
    await tap();
    await tap();
    expect(blocked, findsOneWidget);
    await tester.tap(find.byKey(const Key('stayingSnackBarClose')));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });
}
