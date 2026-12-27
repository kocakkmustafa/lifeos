// L2-130: a record too large for the server has its own sentence; every other
// code keeps the general one.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/features/settings/sync_failure_snack.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  for (final (code, large) in [
    (kSyncErrRecordTooLarge, true),
    (kSyncErrConflict, false),
    ('', false),
  ]) {
    testWidgets('a run that ended with "$code"', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => ScaffoldMessenger.of(
                  context,
                ).showSnackBar(syncFailureSnackBar(context, code)),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pump();
      expect(
        find.text(en.settingsSyncTooLargeSnack),
        large ? findsOneWidget : findsNothing,
      );
      expect(
        find.textContaining(en.appFailureUnknownWhat),
        large ? findsNothing : findsOneWidget,
      );
    });
  }
}
