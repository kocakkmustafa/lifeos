import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_until.dart';

void main() {
  testWidgets('waits for an outcome that appears after real IO time', (
    tester,
  ) async {
    var ready = false;
    late StateSetter refresh;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (_, setState) {
            refresh = setState;
            return Text(ready ? 'done' : 'pending');
          },
        ),
      ),
    );
    Timer? timer;
    await tester.runAsync(() async {
      timer = Timer(
        const Duration(milliseconds: 300),
        () => refresh(() => ready = true),
      );
    });
    try {
      await pumpUntil(
        tester,
        () => find.text('done').evaluate().isNotEmpty,
        description: 'text done',
      );
      expect(find.text('done'), findsOneWidget);
    } finally {
      timer?.cancel();
    }
  });

  testWidgets('returns immediately when the outcome already exists', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: Text('done')));
    final sw = Stopwatch()..start();
    await pumpUntil(
      tester,
      () => find.text('done').evaluate().isNotEmpty,
      description: 'text done',
    );
    expect(sw.elapsedMilliseconds, lessThan(1000));
  });

  testWidgets('an outcome that never comes fails with a bounded diagnostic', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await expectLater(
      pumpUntil(
        tester,
        () => false,
        description: 'never-created',
        timeout: const Duration(milliseconds: 50),
      ),
      throwsA(
        isA<TestFailure>().having(
          (e) => e.message,
          'diagnostic',
          allOf(contains('Timed out'), contains('never-created')),
        ),
      ),
    );
  });
}
