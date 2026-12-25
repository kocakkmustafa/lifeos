// L2-066 — the strip host reads StorySurface.suggestions while the strip has
// no open item; the start of the write gate sets it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/features/story/story_surface.dart';

import '../../app/di/story_binding_harness.dart';
import 'confirm_strip_view_test.dart' show app;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => StorySurface.suggestions = null);

  Widget host({void Function(String)? onFill}) {
    final kinds = StoryKinds.forTest([MeasureKind()]);
    return app(
      ConfirmStripHost(
        strip: buildStoryStrip(activeOwner: () => 'guest', kinds: kinds),
        ownerRefNow: () => 'guest',
        inputOf: (t, o) => typedStoryInput(t, o, appLanguage: 'en'),
        onFill: onFill,
      ),
    );
  }

  void fake() => StorySurface.suggestions =
      (context, {required ownerRef, required onExample, required onFill}) =>
          Column(
            children: [
              TextButton(
                key: const ValueKey('fake-fill'),
                onPressed: () => onFill('hello'),
                child: Text('bubble $ownerRef'),
              ),
              TextButton(
                key: const ValueKey('fake-example'),
                onPressed: () => onExample(
                  StoryInput(
                    inputId: 'x',
                    text: 'example words',
                    ownerRef: ownerRef,
                    writtenAt: DateTime(2026, 12, 24),
                  ),
                ),
                child: const Text('ex'),
              ),
            ],
          );

  testWidgets('a builder set shows its bubbles; fill fills the composer, an '
      'example never does (it is shown in the strip, L2-066)', (t) async {
    fake();
    final filled = <String>[];
    await t.pumpWidget(host(onFill: filled.add));
    expect(find.text('bubble guest'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('fake-fill')));
    await t.tap(find.byKey(const ValueKey('fake-example')));
    expect(filled, ['hello']);
  });

  testWidgets('no builder: no bubbles', (t) async {
    await t.pumpWidget(host(onFill: (_) {}));
    expect(find.text('bubble guest'), findsNothing);
  });

  testWidgets('no onFill: no bubbles', (t) async {
    fake();
    await t.pumpWidget(host());
    expect(find.text('bubble guest'), findsNothing);
  });

  group('start', () {
    final h = StoryBindingHarness();
    setUp(() async {
      StorySurface.suggestions = null;
      await h.setUp();
    });
    tearDown(h.tearDown);

    test('the write gate start sets the builder; a reset clears it', () {
      expect(StorySurface.suggestions, isNotNull);
      WriteGateRuntime.resetForTest();
      expect(StorySurface.suggestions, isNull);
    });
  });
}
