// L2-054 — the confirm strip as a picture: one open item (save, fix, drop),
// one saved item (visible undo), normal and very large text on a small
// screen. Runs on macOS only, like the other goldens (LIFEOS_GOLDEN=1 forces).
// Update: `flutter test --update-goldens test/goldens/confirm_strip_golden_test.dart`.
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart';

import '../features/story/confirm_strip_test.dart' show Gate, Port, now, story;
import '../features/story/confirm_strip_view_test.dart' show app;
import '../helpers/degisim_harness.dart';

String? _skip() {
  final env = Platform.environment['LIFEOS_GOLDEN'];
  final run = env == '1' ? true : (env == '0' ? false : Platform.isMacOS);
  return run ? null : 'goldens are made on macOS';
}

void main() {
  setUpAll(() {
    final before = goldenFileComparator as LocalFileComparator;
    goldenFileComparator = ToleransliKarsilastirici(
      before.basedir.resolve('confirm_strip_golden_test.dart'),
    );
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('strip open and saved, text x$scale', skip: _skip() != null, (
      t,
    ) async {
      telefonYuzeyi(t);
      final gate = Gate();
      final kinds = StoryKinds.forTest([
        ExpenseKind(),
        MeasureKind(port: Port(gate)),
      ]);
      final strip = ConfirmStrip(
        commit: StoryCommit(
          kinds: kinds,
          activeOwner: () => 'acct:a',
          isUndone: (j) async => gate.undone.contains(j),
          gate: () => gate,
        ),
        kinds: kinds,
        clock: () => now,
      );
      await strip.add(
        proposeStory(story('dün 2 litre su içtim'), kinds.all, now: now),
        ownerRef: 'acct:a',
      );
      await strip.add(
        proposeStory(
          story('dün kahveye 250 lira verdim', id: 'in2'),
          kinds.all,
          now: now,
        ),
        ownerRef: 'acct:a',
      );
      await strip.choose(strip.items.first.itemId, ownerRefNow: 'acct:a');
      await t.pumpWidget(
        app(
          RepaintBoundary(
            key: const ValueKey('strip-golden'),
            child: ConfirmStripView(strip: strip, ownerRefNow: () => 'acct:a'),
          ),
          scale: scale,
        ),
      );
      await cozumle(t);
      await expectLater(
        find.byKey(const ValueKey('strip-golden')),
        matchesGoldenFile('files/confirm_strip_x${scale.toInt()}.png'),
      );
    });
  }
}
