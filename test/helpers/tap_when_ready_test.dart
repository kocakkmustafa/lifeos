import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tap_when_ready.dart';

void main() {
  for (final absent in [false, true]) {
    testWidgets(
      'waits beyond old IO budget for ${absent ? 'absent' : 'disabled'} target and taps once',
      (tester) async {
        var ready = false;
        var calls = 0;
        late StateSetter refresh;
        await tester.pumpWidget(
          MaterialApp(
            home: StatefulBuilder(
              builder: (_, setState) {
                refresh = setState;
                if (absent && !ready) return const SizedBox.shrink();
                return Center(
                  child: FilledButton(
                    onPressed: ready ? () => calls++ : null,
                    child: const Text('target'),
                  ),
                );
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
          await tapWhenReady(
            tester,
            find.widgetWithText(FilledButton, 'target'),
          );
          expect(calls, 1);
        } finally {
          timer?.cancel();
        }
      },
    );
  }

  testWidgets(
    'missing target fails with a bounded diagnostic, not silent success',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
      await expectLater(
        tapWhenReady(
          tester,
          find.text('never-created'),
          timeout: const Duration(milliseconds: 50),
        ),
        throwsA(
          isA<TestFailure>().having(
            (e) => e.message,
            'diagnostic',
            contains('Timed out'),
          ),
        ),
      );
    },
  );
}
