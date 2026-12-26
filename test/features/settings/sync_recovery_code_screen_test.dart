// L2-125: the recovery code screen shows a new code once, hides it in the
// background, never copies it, and has it written only after the person typed
// it back correctly; also with very large text and a screen reader.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/features/settings/sync_recovery_code_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late List<PendingRecoveryCode> written;
  late int done;
  late Object? fail;
  late List<MethodCall> clipboard;
  // What the clipboard holds (a password manager put the code there).
  String? held;

  setUp(() {
    held = null;
    written = [];
    done = 0;
    fail = null;
    clipboard = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method.startsWith('Clipboard.')) clipboard.add(call);
          if (held != null && call.method == 'Clipboard.getData') {
            return {'text': held};
          }
          if (held != null && call.method == 'Clipboard.hasStrings') {
            return {'value': true};
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  Future<PendingRecoveryCode> open(
    WidgetTester tester, {
    double textScale = 1,
    Size size = const Size(400, 800),
    Future<void> Function(PendingRecoveryCode code)? write,
    bool afterSeen = false,
    bool asRoute = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final code = SyncRecoveryCodes.makeForTest();
    final screen = SyncRecoveryCodeScreen(
      code: code,
      afterSeen: afterSeen,
      write:
          write ??
          (code) async {
            if (fail != null) throw fail!;
            written.add(code);
          },
      onDone: () => done++,
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: asRoute
            ? Builder(
                builder: (context) => TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => screen),
                  ),
                  child: const Text('open'),
                ),
              )
            : screen,
      ),
    );
    if (asRoute) {
      await tester.tap(find.text('open'));
    }
    await tester.pumpAndSettle();
    return code;
  }

  AppLocalizations l10n(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(SyncRecoveryCodeScreen)))!;

  Future<void> toField(WidgetTester tester) async {
    final l = l10n(tester);
    await tester.ensureVisible(find.text(l.rk1WroteDown));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.rk1WroteDown));
    await tester.pumpAndSettle();
  }

  Future<void> typeBack(WidgetTester tester, String text) async {
    final l = l10n(tester);
    if (find.text(l.rk1WroteDown).evaluate().isNotEmpty) {
      await tester.ensureVisible(find.text(l.rk1WroteDown));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.rk1WroteDown));
      await tester.pumpAndSettle();
    }
    await tester.enterText(
      find.byKey(const ValueKey('recovery-code-typed')),
      text,
    );
    await tester.ensureVisible(find.text(l.rk1Check));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.rk1Check));
    await tester.pumpAndSettle();
  }

  testWidgets('the code is shown once, with what to do with it, and nothing '
      'is written before it was typed back', (tester) async {
    final code = await open(tester);
    final l = l10n(tester);
    expect(find.text(code.text.replaceAll('-', ' ')), findsOneWidget);
    for (final text in [l.rk1Title, l.rk1Why, l.rk1Keep, l.rk1Avoid]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.byType(SelectableText), findsNothing);
    expect(code.seen, isFalse);
    expect(written, isEmpty);
  });

  testWidgets('the right code typed back: confirmed, written once, done', (
    tester,
  ) async {
    final code = await open(tester);
    // Lower case and spaces instead of dashes are the same code.
    await typeBack(tester, code.text.toLowerCase().replaceAll('-', ' '));
    expect(code.seen, isTrue);
    expect(written, [same(code)]);
    expect(done, 1);
  });

  testWidgets('a wrong or broken code: told in plain words, nothing written', (
    tester,
  ) async {
    final code = await open(tester);
    final l = l10n(tester);
    final other = SyncRecoveryCodes.makeForTest().text;
    for (final typed in [other, 'RK1-1234', '']) {
      await typeBack(tester, typed);
      expect(find.text(l.rk1Invalid), findsOneWidget, reason: typed);
    }
    expect(code.seen, isFalse);
    expect(written, isEmpty);
    expect(done, 0);
  });

  testWidgets('a code of a newer app: asked to update, nothing written', (
    tester,
  ) async {
    await open(tester);
    final l = l10n(tester);
    await typeBack(tester, 'RK2-ABCD-EFGH-JKMN-PQRS-TVWX-YZ01-2345-6789');
    expect(find.text(l.rk1Newer), findsOneWidget);
    expect(written, isEmpty);
  });

  testWidgets('a failed write: a plain sentence, never the error text, and '
      'the person can try again', (tester) async {
    final code = await open(tester);
    final l = l10n(tester);
    fail = Exception('server said no-such-table at db.internal');
    await typeBack(tester, code.text);
    expect(find.text(l.rk1NotWritten), findsOneWidget);
    expect(find.textContaining('no-such-table'), findsNothing);
    expect(done, 0);
    fail = null;
    await tester.ensureVisible(find.text(l.rk1Check));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.rk1Check));
    await tester.pumpAndSettle();
    expect(written, [same(code)]);
    expect(done, 1);
  });

  testWidgets('in the background the code and what was typed are hidden', (
    tester,
  ) async {
    final code = await open(tester);
    final l = l10n(tester);
    final shown = find.text(code.text.replaceAll('-', ' '));
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pump();
      expect(shown, findsNothing, reason: '$state');
      expect(find.text(l.rk1Hidden), findsOneWidget);
    }
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(shown, findsOneWidget);

    await tester.ensureVisible(find.text(l.rk1WroteDown));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.rk1WroteDown));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('recovery-code-typed')),
      code.text,
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.text(code.text), findsNothing);
    expect(find.byKey(const ValueKey('recovery-code-typed')), findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
  });

  testWidgets('the code is never put on the clipboard, also after a long '
      'press on it', (tester) async {
    final code = await open(tester);
    await tester.longPress(find.text(code.text.replaceAll('-', ' ')));
    await tester.pumpAndSettle();
    await typeBack(tester, code.text);
    expect(clipboard.where((c) => c.method == 'Clipboard.setData'), isEmpty);
  });

  testWidgets('a screen reader reads the code sign by sign, and the steps '
      'are labelled buttons', (tester) async {
    final semantics = tester.ensureSemantics();
    final code = await open(tester);
    final groups = code.text.split('-');
    final spoken = groups.map((g) => g.split('').join(' ')).join(', ');
    expect(find.bySemanticsLabel(spoken), findsOneWidget);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('very large text on a small phone: everything can be reached', (
    tester,
  ) async {
    final code = await open(tester, textScale: 2.0, size: const Size(320, 568));
    expect(tester.takeException(), isNull);
    final l = l10n(tester);
    await tester.ensureVisible(find.text(l.rk1WroteDown));
    await tester.tap(find.text(l.rk1WroteDown));
    await tester.pumpAndSettle();
    await typeBack(tester, code.text);
    expect(tester.takeException(), isNull);
    expect(done, 1);
  });

  testWidgets('while the code is written the screen cannot be left', (
    tester,
  ) async {
    final going = Completer<void>();
    final code = await open(tester, write: (code) => going.future);
    final l = l10n(tester);
    await tester.ensureVisible(find.text(l.rk1WroteDown));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.rk1WroteDown));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('recovery-code-typed')),
      code.text,
    );
    await tester.ensureVisible(find.text(l.rk1Check));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.rk1Check));
    await tester.pump();
    final popScope = tester.widget<PopScope>(
      find.byWidgetPredicate((w) => w is PopScope),
    );
    expect(popScope.canPop, isFalse);
    going.complete();
    await tester.pumpAndSettle();
    expect(done, 1);
  });

  testWidgets('what was typed offers paste only: no copy, cut, share or '
      'look-up', (tester) async {
    held = 'from-a-password-manager';
    final code = await open(tester);
    final l = l10n(tester);
    await tester.ensureVisible(find.text(l.rk1WroteDown));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.rk1WroteDown));
    await tester.pumpAndSettle();
    final field = find.byKey(const ValueKey('recovery-code-typed'));
    await tester.enterText(field, code.text);
    final state = tester.state<EditableTextState>(find.byType(EditableText));
    state.selectAll(SelectionChangedCause.toolbar);
    await tester.pumpAndSettle();
    final types = state.contextMenuButtonItems.map((i) => i.type).toSet();
    expect(
      types,
      contains(ContextMenuButtonType.copy),
      reason: 'the field itself would offer it',
    );
    state.showToolbar();
    await tester.pumpAndSettle();
    for (final word in [
      'Copy',
      'Cut',
      'Share',
      'Look Up',
      'Search Web',
      'Select all',
    ]) {
      expect(find.text(word), findsNothing, reason: word);
    }
    expect(find.text('Paste'), findsOneWidget);
    expect(clipboard.where((c) => c.method == 'Clipboard.setData'), isEmpty);
  });

  testWidgets('copy, cut and select-all by the keys of a keyboard do nothing '
      'in the field', (tester) async {
    final code = await open(tester);
    await toField(tester);
    final field = find.byKey(const ValueKey('recovery-code-typed'));
    await tester.enterText(field, code.text);
    final state = tester.state<EditableTextState>(find.byType(EditableText));
    state.userUpdateTextEditingValue(
      state.textEditingValue.copyWith(
        selection: TextSelection(
          baseOffset: 0,
          extentOffset: code.text.length,
        ),
      ),
      SelectionChangedCause.keyboard,
    );
    await tester.pump();
    for (final key in [LogicalKeyboardKey.metaLeft, LogicalKeyboardKey.controlLeft]) {
      for (final letter in [LogicalKeyboardKey.keyC, LogicalKeyboardKey.keyX]) {
        await tester.sendKeyDownEvent(key);
        await tester.sendKeyEvent(letter);
        await tester.sendKeyUpEvent(key);
        await tester.pump();
      }
    }
    expect(clipboard.where((c) => c.method == 'Clipboard.setData'), isEmpty);
    expect(state.textEditingValue.text, code.text, reason: 'nothing was cut');
  });

  testWidgets('the field has the focus, again after a failed write', (
    tester,
  ) async {
    fail = StateError('server said no');
    final code = await open(tester);
    await toField(tester);
    final field = find.byKey(const ValueKey('recovery-code-typed'));
    expect(
      tester.widget<TextField>(field).focusNode!.hasFocus,
      isTrue,
    );
    await typeBack(tester, code.text);
    expect(find.text(l10n(tester).rk1NotWritten), findsOneWidget);
    expect(tester.widget<TextField>(field).focusNode!.hasFocus, isTrue);
  });

  testWidgets('a sign-in that is too old: asked to sign in again, not to '
      'retry', (tester) async {
    fail = SyncServerRefused('LS401');
    final code = await open(tester);
    await toField(tester);
    await typeBack(tester, code.text);
    final l = l10n(tester);
    expect(find.text(l.syncKeysSignInAgain), findsOneWidget);
    expect(find.text(l.rk1NotWritten), findsNothing);
    expect(written, isEmpty);
  });

  testWidgets('a code somebody else saw: the screen says what to do first', (
    tester,
  ) async {
    await open(tester, afterSeen: true);
    expect(find.text(l10n(tester).rk1Seen), findsOneWidget);
  });

  testWidgets('a new code without that: no word of a seen code', (
    tester,
  ) async {
    await open(tester);
    expect(find.text(l10n(tester).rk1Seen), findsNothing);
  });

  testWidgets('while the code is written, back does not leave; after it does', (
    tester,
  ) async {
    final going = Completer<void>();
    final code = await open(tester, asRoute: true, write: (c) => going.future);
    await toField(tester);
    await tester.enterText(
      find.byKey(const ValueKey('recovery-code-typed')),
      code.text,
    );
    final l = l10n(tester);
    await tester.ensureVisible(find.text(l.rk1Check));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.rk1Check));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SyncRecoveryCodeScreen), findsOneWidget);
    going.complete();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(SyncRecoveryCodeScreen), findsNothing);
  });

  testWidgets('the shown code cannot be selected', (tester) async {
    await open(tester);
    expect(find.byType(SelectableText), findsNothing);
    expect(find.byType(SelectionArea), findsNothing);
    expect(find.byType(SelectableRegion), findsNothing);
  });

  test('the screen writes nothing of the code to a log or an error', () {
    final source = File(
      'lib/features/settings/sync_recovery_code_screen.dart',
    ).readAsStringSync();
    for (final call in [
      'print(',
      'debugPrint(',
      'log(',
      'Clipboard',
      'toString(',
      'reportError',
      'Sentry',
      'captureException',
      'addBreadcrumb',
      'SelectionArea',
      'SelectableText',
      r'$error',
      r'${error',
    ]) {
      expect(source.contains(call), isFalse, reason: call);
    }
  });
}
