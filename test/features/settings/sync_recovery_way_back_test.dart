// L2-125: the screens of the recovery code over the real key service: a code
// screen or an open screen left half way, and an app that starts again, keep
// no key and lose no code; that nobody can open the data without the code is
// said before the code is confirmed and before a start over.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/sync_keys_binding.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_screen.dart';
import 'package:lifeos/features/settings/sync_recovery_code_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../support/sync_recovery_phones.dart';

const _typedBack = ValueKey('recovery-code-typed');
const _typedOpen = ValueKey('sync-keys-code-field');

AppLocalizations _l(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first))!;

Widget _app(Widget home, {Locale locale = const Locale('en')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

/// The app starts on [phone] and shows the screen of the keys.
Future<void> _start(WidgetTester tester, RecoveryPhone phone) async {
  final actions = phone.start();
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [syncKeysActionsProvider.overrideWith((ref) async => actions)],
      child: _app(const SyncKeysScreen()),
    ),
  );
}

/// Runs real async work (crypto) and pumps until [finder] shows.
Future<void> _until(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 200; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) {
      await tester.pumpAndSettle();
      return;
    }
  }
  fail('not shown: $finder');
}

Future<void> _tap(WidgetTester tester, String text) async {
  final f = find.text(text);
  await tester.ensureVisible(f.last);
  await tester.pump();
  await tester.tap(f.last);
  await tester.pump();
}

/// From the screen of the keys to a new code; returns the code shown.
Future<String> _newCode(WidgetTester tester) async {
  await _until(tester, find.text(_l(tester).syncKeysNewCode));
  await _tap(tester, _l(tester).syncKeysNewCode);
  await _until(tester, find.byType(SyncRecoveryCodeScreen));
  return tester
      .widget<SyncRecoveryCodeScreen>(find.byType(SyncRecoveryCodeScreen))
      .code
      .text;
}

Future<void> _typeBack(WidgetTester tester, String code) async {
  final l = _l(tester);
  await _tap(tester, l.rk1WroteDown);
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(_typedBack), code);
  await _tap(tester, l.rk1Check);
}

/// The first phone of the account with its first code.
Future<String> _firstCode(WidgetTester tester, RecoveryPhone phone) async {
  await _start(tester, phone);
  final code = await _newCode(tester);
  await _typeBack(tester, code);
  await _until(tester, find.text(_l(tester).syncKeysReady));
  return code;
}

/// From the screen of the keys to the field of a typed code.
Future<void> _toOpen(WidgetTester tester) async {
  await _until(tester, find.text(_l(tester).syncNeedsPairing));
  await _tap(tester, _l(tester).syncKeysEnterCode);
  await _until(tester, find.byKey(_typedOpen));
}

String _typed(WidgetTester tester, Key field) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.byKey(field),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

void main() {
  late RecoveryAccount account;
  late RecoveryPhone first;
  late RecoveryPhone second;

  setUp(() {
    account = RecoveryAccount();
    first = RecoveryPhone(account, 'phone-one-0001');
    second = RecoveryPhone(account, 'phone-two-0002');
  });

  tearDown(() => SyncKeyService.setStorage(const FlutterSecureStorage()));

  for (final restart in [false, true]) {
    final how = restart ? 'the app starts again' : 'the person goes back';

    testWidgets('a first code not typed back, $how: no root, no key, and '
        'another code is asked for', (tester) async {
      await _start(tester, first);
      final left = await _newCode(tester);
      await _tap(tester, _l(tester).rk1WroteDown);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(_typedBack), left.substring(0, 9));
      if (restart) {
        await _start(tester, first);
      } else {
        await tester.binding.handlePopRoute();
      }
      await _until(tester, find.byKey(const ValueKey('sync-keys-needs-code')));
      expect(account.roots.claims, isEmpty);
      expect(account.wrappers.rows, isEmpty);
      expect(first.storage.data, isEmpty);

      // The next code is another one, and its field is empty.
      expect(await _newCode(tester), isNot(left));
      await _tap(tester, _l(tester).rk1WroteDown);
      await tester.pumpAndSettle();
      expect(_typed(tester, _typedBack), isEmpty);
    });

    testWidgets('a wrong code, then $how: nothing is kept; the right code '
        'opens the data then', (tester) async {
      final code = await _firstCode(tester, first);
      await _start(tester, second);
      await _toOpen(tester);
      final l = _l(tester);
      final wrong = SyncRecoveryCodes.makeForTest().text;
      await tester.enterText(find.byKey(_typedOpen), wrong);
      await _tap(tester, l.syncKeysOpen);
      await _until(tester, find.text(l.syncKeysCodeNoMatch));
      expect(find.text(l.syncKeysOpened), findsNothing);
      if (restart) {
        await _start(tester, second);
      } else {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await _toOpen(tester);
      expect(second.storage.data, isEmpty);
      expect(_typed(tester, _typedOpen), isEmpty);

      await tester.enterText(find.byKey(_typedOpen), code);
      await _tap(tester, l.syncKeysOpen);
      await _until(tester, find.text(l.syncKeysOpened));
      expect(second.storage.data, isNotEmpty);

      await _start(tester, second);
      await _until(tester, find.text(l.syncKeysReady));
    });

    testWidgets('the right code typed but not sent, then $how: nothing is '
        'kept', (tester) async {
      final code = await _firstCode(tester, first);
      await _start(tester, second);
      await _toOpen(tester);
      await tester.enterText(find.byKey(_typedOpen), code);
      if (restart) {
        await _start(tester, second);
      } else {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await _until(tester, find.text(_l(tester).syncNeedsPairing));
      expect(second.storage.data, isEmpty);
    });
  }

  testWidgets('a new code left half way: the phone still syncs and the code '
      'before it still opens the data', (tester) async {
    final code = await _firstCode(tester, first);
    await _start(tester, first);
    expect(await _newCode(tester), isNot(code));
    await _tap(tester, _l(tester).rk1WroteDown);
    await _start(tester, first);
    await _until(tester, find.text(_l(tester).syncKeysReady));
    expect(account.wrappers.rows, hasLength(1));

    await _start(tester, second);
    await _toOpen(tester);
    await tester.enterText(find.byKey(_typedOpen), code);
    await _tap(tester, _l(tester).syncKeysOpen);
    await _until(tester, find.text(_l(tester).syncKeysOpened));
  });

  testWidgets('while a typed code is checked the screen stays, and says '
      'nothing is open before the account named the key', (tester) async {
    final code = await _firstCode(tester, first);
    await _start(tester, second);
    await _toOpen(tester);
    final l = _l(tester);
    final answer = Completer<void>();
    account.roots.before = (step) =>
        step == 'readClaim' ? answer.future : Future.value();
    await tester.enterText(find.byKey(_typedOpen), code);
    await _tap(tester, l.syncKeysOpen);
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump();
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SyncKeysOpenScreen), findsOneWidget);
    expect(find.text(l.syncKeysOpened), findsNothing);
    expect(second.storage.data, isEmpty);
    answer.complete();
    await _until(tester, find.text(l.syncKeysOpened));
  });

  testWidgets('a new code that was written counts as written when only the '
      'clean-up of the older ones failed', (tester) async {
    await _firstCode(tester, first);
    await _start(tester, first);
    final code = await _newCode(tester);
    account.wrappers.before = (step) async {
      if (step == 'deleteBelow') throw SyncServerRefused('503');
    };
    final l = _l(tester);
    await _typeBack(tester, code);
    await _until(
      tester,
      find.byWidgetPredicate(
        (w) =>
            w is Text &&
            (w.data == l.syncKeysReady || w.data == l.rk1NotWritten),
      ),
    );
    expect(find.text(l.rk1NotWritten), findsNothing);
    expect(find.byType(SyncRecoveryCodeScreen), findsNothing);
    expect(account.wrappers.rows, hasLength(2));
  });

  testWidgets('in every language: with the code the screen says that nobody '
      'can open the data without it, and a start over says it before the '
      'agreement', (tester) async {
    final semantics = tester.ensureSemantics();
    final actions = first.start();
    for (final locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(
        _app(
          SyncRecoveryCodeScreen(
            key: ValueKey('code-$locale'),
            code: SyncRecoveryCodes.makeForTest(),
            write: (_) async {},
            onDone: () {},
          ),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
      final l = _l(tester);
      // Said to a screen reader too, and above the button that goes on.
      expect(find.bySemanticsLabel(l.rk1Lost), findsOneWidget);
      expect(
        tester.getBottomLeft(find.text(l.rk1Lost)).dy,
        lessThan(tester.getTopLeft(find.text(l.rk1WroteDown)).dy),
      );

      for (final older in [false, true]) {
        await tester.pumpWidget(
          _app(
            SyncKeysStartOverScreen(
              key: ValueKey('over-$locale-$older'),
              actions: actions,
              holdsOlderRoot: older,
            ),
            locale: locale,
          ),
        );
        await tester.pumpAndSettle();
        final loss = older
            ? l.syncKeysStartOverOlderBody
            : l.syncKeysStartOverBody;
        expect(find.bySemanticsLabel(loss), findsOneWidget);
        expect(
          tester.getBottomLeft(find.text(loss)).dy,
          lessThan(
            tester.getTopLeft(find.byKey(const ValueKey('sync-keys-agree'))).dy,
          ),
        );
        final go = find.widgetWithText(FilledButton, l.syncKeysStartOver);
        expect(tester.widget<FilledButton>(go).onPressed, isNull);
      }
    }
    expect(first.storage.data, isEmpty);
    expect(account.roots.claims, isEmpty);
    semantics.dispose();
  });
}
