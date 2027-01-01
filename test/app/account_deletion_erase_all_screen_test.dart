// L2-232: the screen of a deletion that stopped on this phone. It offers to
// erase everything, and nothing is erased before the typed word. State and
// actions are stood in for; the erase itself is tested with the real stores in
// test/core/services/account_deletion_erase_all_test.dart.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/private_data_boundary.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  const offer = Key('accountDeletionEraseAll');
  late List<String> calls;

  setUp(() {
    calls = [];
    AccountErasureUi.resetForTesting();
  });
  tearDown(AccountErasureUi.resetForTesting);

  Future<AppLocalizations> stop(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    bool offered = true,
  }) async {
    await tester.pumpWidget(
      PrivateDataBoundary(
        locale: locale,
        child: const Text('private', textDirection: TextDirection.ltr),
      ),
    );
    AccountErasureUi.begin(() async => calls.add('retry'));
    if (offered) {
      AccountErasureUi.offerEraseAll(() async => calls.add('erase-all'));
    }
    AccountErasureUi.finish(false);
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(FilledButton)))!;
  }

  Finder confirmButton(AppLocalizations l10n) =>
      find.widgetWithText(ElevatedButton, l10n.guestEraseButton);

  testWidgets('says what happened and what goes, and erases only after the '
      'typed word', (tester) async {
    final l10n = await stop(tester);
    expect(find.text(l10n.settingsDeleteStoppedBody), findsOneWidget);
    await tester.tap(find.byKey(offer));
    await tester.pumpAndSettle();
    expect(find.text(l10n.settingsEraseEverythingIntro), findsOneWidget);
    expect(find.text(l10n.settingsEraseEverythingOthers), findsOneWidget);
    expect(
      tester.widget<ElevatedButton>(confirmButton(l10n)).onPressed,
      isNull,
    );
    expect(calls, isEmpty);
    await tester.enterText(
      find.byType(TextField),
      l10n.settingsDeleteConfirmWord,
    );
    await tester.pump();
    await tester.ensureVisible(confirmButton(l10n));
    await tester.tap(confirmButton(l10n));
    await tester.pumpAndSettle();
    expect(calls, ['erase-all']);
  });

  testWidgets('cancelled: nothing is erased, both ways stay', (tester) async {
    final l10n = await stop(tester);
    await tester.tap(find.byKey(offer));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      l10n.settingsDeleteConfirmWord,
    );
    await tester.pump();
    await tester.ensureVisible(find.text(l10n.settingsCancelButton));
    await tester.tap(find.text(l10n.settingsCancelButton));
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    expect(find.byKey(offer), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(calls, ['retry']);
  });

  testWidgets('another attempt began while the question was open: the answer '
      'does not count for it', (tester) async {
    final l10n = await stop(tester);
    await tester.tap(find.byKey(offer));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField),
      l10n.settingsDeleteConfirmWord,
    );
    AccountErasureUi.begin(() async => calls.add('retry'));
    AccountErasureUi.finish(false);
    await tester.pump();
    await tester.ensureVisible(confirmButton(l10n));
    await tester.tap(confirmButton(l10n));
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
  });

  testWidgets('any other failure looks as before', (tester) async {
    final l10n = await stop(tester, offered: false);
    expect(
      find.text(l10n.settingsAccountDeleteFailedSnack(l10n.genericError)),
      findsOneWidget,
    );
    expect(find.byKey(offer), findsNothing);
  });

  for (final locale in AppLocale.supported) {
    testWidgets('$locale at the largest text on a small phone: everything can '
        'be read and pressed', (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final l10n = await stop(tester, locale: locale);
      await tester.ensureVisible(find.byKey(offer));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(offer));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        l10n.settingsDeleteConfirmWord,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(confirmButton(l10n));
      await tester.pumpAndSettle();
      await tester.tap(confirmButton(l10n));
      await tester.pumpAndSettle();
      expect(calls, ['erase-all']);
      expect(tester.takeException(), isNull);
    });
  }
}
