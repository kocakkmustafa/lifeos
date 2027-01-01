// L2-194: the two typed-word confirmations before erasing, in all of the app's
// languages at 200 % text on small phones: the word field and both buttons can
// be reached and pressed, nothing overflows or is cut.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/settings/account_deletion_dialog.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'layout_harness.dart';

class _Auth extends Fake implements AuthService {
  @override
  AuthUser? get currentUser =>
      const AuthUser(id: 'user-a', email: 'a@example.com');
}

typedef _Open = Future<Object?> Function(BuildContext context, WidgetRef ref);

final Map<String, (_Open, String Function(AppLocalizations))> _dialogs = {
  'guest erase': (showGuestDataErasure, (l) => l.guestEraseButton),
  'account deletion': (
    (context, ref) => showAccountDeletion(context, ref),
    (l) => l.settingsDeleteAccountButton,
  ),
};

/// Scrolls [finder] into view and expects a finger to reach it there.
Future<void> _reach(WidgetTester t, Finder finder, String what) async {
  expect(finder, findsOneWidget, reason: what);
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  expect(finder.hitTestable(), findsOneWidget, reason: '$what is out of reach');
}

void main() {
  for (final entry in _dialogs.entries) {
    final (open, button) = entry.value;
    for (final size in const [Size(320, 480), Size(320, 568)]) {
      for (final locale in AppLocale.supported) {
        for (final brightness in Brightness.values) {
          testWidgets('${entry.key} ${locale.toLanguageTag()} '
              '${size.height.toInt()} ${brightness.name}', (t) async {
            phone(t, size);
            await t.pumpWidget(
              ProviderScope(
                overrides: [authServiceProvider.overrideWithValue(_Auth())],
                child: layoutApp(
                  locale: locale,
                  brightness: brightness,
                  home: Scaffold(
                    body: Consumer(
                      builder: (context, ref, _) => TextButton(
                        onPressed: () => open(context, ref),
                        child: const Text('open'),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await t.tap(find.text('open'));
            await t.pumpAndSettle();
            final l10n = AppLocalizations.of(
              t.element(find.byType(AlertDialog)),
            )!;
            expect([...thrown(t), ...cutText(t)], isEmpty);
            await _reach(t, find.byType(TextField), 'word field');
            await _reach(
              t,
              find.widgetWithText(TextButton, l10n.settingsCancelButton),
              'cancel',
            );
            await _reach(
              t,
              find.widgetWithText(ElevatedButton, button(l10n)),
              'confirm',
            );
          });
        }
      }
    }
  }
}
