// Every message that stays is about one matter: the newer answer takes the
// older one's place, a success ends it, an unrelated short message does not.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/shared/widgets/app_messenger.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

Future<AppMessengerState> _app(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (_, child) => AppMessenger(child: child!),
      home: const Scaffold(body: SizedBox.expand()),
    ),
  );
  return tester.state(find.byType(AppMessenger));
}

Future<void> _wait(WidgetTester tester, [int seconds = 0]) async {
  await tester.pumpAndSettle();
  await tester.pump(Duration(seconds: seconds));
  await tester.pumpAndSettle();
}

final _first = find.text('First failure');
final _second = find.text('Second failure');
final _close = find.byKey(const Key('stayingSnackBarClose'));

void main() {
  for (final matter in Matter.values) {
    SnackBar staying(String text) => stayingSnackBar(text, matter: matter);

    testWidgets('${matter.name}: fail, try again, success', (tester) async {
      final messenger = await _app(tester);
      messenger.showSnackBar(staying('First failure'));
      await _wait(tester, 10);
      messenger
        ..settle(matter)
        ..showSnackBar(const SnackBar(content: Text('Done')));
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsOneWidget);
      await _wait(tester, 10);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('${matter.name}: fail, try again, fail', (tester) async {
      final messenger = await _app(tester);
      messenger.showSnackBar(staying('First failure'));
      await _wait(tester, 10);
      messenger.showSnackBar(staying('Second failure'));
      await tester.pumpAndSettle();
      expect(_second, findsOneWidget);
      await tester.tap(_close);
      await _wait(tester, 10);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('a success ends one that waits behind an unrelated message, and '
      'leaves another matter alone', (tester) async {
    final messenger = await _app(tester);
    messenger
      ..showSnackBar(
        stayingSnackBar('Other matter', matter: (Matter.templateAdd, 'b')),
      )
      ..showSnackBar(
        stayingSnackBar('First failure', matter: (Matter.templateAdd, 'a')),
      )
      ..showSnackBar(const SnackBar(content: Text('Unrelated')));
    await tester.pumpAndSettle();
    messenger.settle((Matter.templateAdd, 'a'));
    await _wait(tester, 5);
    expect(_first, findsNothing);
    expect(find.text('Other matter'), findsOneWidget);
  });

  testWidgets('it stays on another screen until its matter is answered there', (
    tester,
  ) async {
    final messenger = await _app(tester);
    messenger.showSnackBar(
      stayingSnackBar('First failure', matter: Matter.sync),
    );
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(Scaffold))).push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('SECOND')),
      ),
    );
    await _wait(tester, 30);
    expect(_first.hitTestable(), findsOneWidget);
    messenger.settle(Matter.sync);
    await _wait(tester, 30);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a sign-out the app announces keeps its matter until the next '
      'sign-in, and nothing else', (tester) async {
    final messenger = await _app(tester);
    messenger
      ..showSnackBar(stayingSnackBar('Second failure', matter: Matter.sync))
      ..showSnackBar(
        stayingSnackBar('First failure', matter: Matter.accountDeletion),
      )
      ..keepThroughSignOut(Matter.accountDeletion)
      ..dropStaying(signedOut: true);
    await _wait(tester, 30);
    expect(_first, findsOneWidget);
    messenger.dropStaying(signedOut: false);
    await _wait(tester, 30);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('an announcement counts once, and not for a sign-in', (
    tester,
  ) async {
    final messenger = await _app(tester);
    for (final signedOut in [false, true]) {
      messenger
        ..keepThroughSignOut(signedOut ? null : Matter.sync)
        ..showSnackBar(stayingSnackBar('First failure', matter: Matter.sync))
        ..dropStaying(signedOut: signedOut);
      await _wait(tester, 30);
      expect(find.byType(SnackBar), findsNothing);
    }
  });

  testWidgets('an account change leaves short messages their time', (
    tester,
  ) async {
    final messenger = await _app(tester);
    messenger
      ..showSnackBar(const SnackBar(content: Text('Done')))
      ..showSnackBar(stayingSnackBar('First failure', matter: Matter.sync))
      ..dropStaying(signedOut: true);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Done'), findsOneWidget);
    await _wait(tester, 5);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('leaving the account ends every matter', (tester) async {
    final messenger = await _app(tester);
    messenger
      ..showSnackBar(stayingSnackBar('First failure', matter: Matter.sync))
      ..showSnackBar(
        stayingSnackBar('Second failure', matter: Matter.purchase),
      );
    await tester.pumpAndSettle();
    messenger.dropStaying(signedOut: true);
    await _wait(tester, 30);
    expect(find.byType(SnackBar), findsNothing);
  });

  test('every message that stays in the app names its matter, and each matter '
      'that can be answered is ended where it is', () {
    // No later answer exists for these: a newer one of the matter replaces
    // them, and leaving the account or the close button ends them.
    const noSuccess = {
      Matter.signIn,
      Matter.syncBackups,
      Matter.correctionRules,
    };
    final used = <String>{};
    final settled = <String>{};
    for (final file
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final source = file.readAsStringSync();
      if (!file.path.endsWith('staying_snack_bar.dart') &&
          !file.path.endsWith('failure_detail.dart')) {
        final calls = RegExp(
          r'(?<![A-Za-z])(staying|failure)SnackBar\(',
        ).allMatches(source);
        for (final call in calls) {
          var i = call.end;
          for (var depth = 1; depth > 0; i++) {
            if (source[i] == '(') depth++;
            if (source[i] == ')') depth--;
          }
          final text = source.substring(call.start, i);
          expect(text, contains('matter:'), reason: '${file.path}: $text');
          used.addAll(
            RegExp(r'Matter\.(\w+)').allMatches(text).map((m) => m[1]!),
          );
        }
      }
      settled.addAll(
        RegExp(
          r'\.settle\(\(?\s*Matter\.(\w+)',
        ).allMatches(source).map((m) => m[1]!),
      );
    }
    expect(used, {for (final m in Matter.values) m.name});
    expect(settled, {
      for (final m in Matter.values)
        if (!noSuccess.contains(m)) m.name,
    });
  });
}
