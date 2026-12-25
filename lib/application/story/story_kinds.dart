/// L2-062 — the kinds of the story slice, joined from one list file per row
/// (requests/L2-062.md section 5). A kind reaches the pipeline only when the
/// slice is on AND its own release is on.
library;

import 'package:lifeos/application/story/kinds/kinds_062.dart';
import 'package:lifeos/application/story/kinds/kinds_066.dart';
import 'package:lifeos/application/story/kinds/kinds_067.dart';
import 'package:lifeos/application/story/kinds/kinds_068.dart';
import 'package:lifeos/application/story/kinds/kinds_069.dart';
import 'package:lifeos/application/story/kinds/kinds_070.dart';
import 'package:lifeos/application/story/kinds/kinds_071.dart';
import 'package:lifeos/application/story/kinds/kinds_072.dart';
import 'package:lifeos/application/story/kinds/kinds_073.dart';
import 'package:lifeos/application/story/kinds/kinds_074.dart';
import 'package:lifeos/application/story/kinds/kinds_075.dart';
import 'package:lifeos/application/story/kinds/kinds_076.dart';
import 'package:lifeos/application/story/kinds/kinds_077.dart';
import 'package:lifeos/application/story/kinds/kinds_078.dart';
import 'package:lifeos/application/story/kinds/kinds_079.dart';
import 'package:lifeos/application/story/kinds/kinds_081.dart';
import 'package:lifeos/application/story/kinds/kinds_082.dart';
import 'package:lifeos/application/story/kinds/kinds_083.dart';
import 'package:lifeos/application/story/kinds/kinds_084.dart';
import 'package:lifeos/application/story/kinds/kinds_156.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// Every list file, in the order of requests/L2-062.md section 5.
List<StoryKind> allListedKinds() => [
  ...kinds062(),
  ...kinds066(),
  ...kinds067(),
  ...kinds068(),
  ...kinds069(),
  ...kinds070(),
  ...kinds071(),
  ...kinds072(),
  ...kinds073(),
  ...kinds074(),
  ...kinds075(),
  ...kinds076(),
  ...kinds077(),
  ...kinds078(),
  ...kinds079(),
  ...kinds081(),
  ...kinds082(),
  ...kinds083(),
  ...kinds084(),
  ...kinds156(),
];

class StoryKinds {
  StoryKinds._(List<StoryKind> kinds) : all = List.unmodifiable(kinds) {
    final seen = <String>{};
    for (final k in all) {
      if (!seen.add(k.id)) {
        throw StateError('story kind registered twice: ${k.id}');
      }
    }
  }

  /// The kinds the app may use: none while [kStorySlice] is off; else every
  /// listed kind whose release is on. The list files are not even read while
  /// the slice is off.
  static StoryKinds live() => liveFrom(
    sliceOn: kStorySlice,
    listed: kStorySlice ? allListedKinds : () => const [],
  );

  /// [live] with the switch and the list given (for tests of the rule).
  static StoryKinds liveFrom({
    required bool sliceOn,
    required List<StoryKind> Function() listed,
  }) => StoryKinds._(
    sliceOn
        ? [
            for (final k in listed())
              if (k.release == KindRelease.on) k,
          ]
        : const [],
  );

  /// Tests: exactly [kinds], whatever the switch and their release.
  factory StoryKinds.forTest(List<StoryKind> kinds) => StoryKinds._(kinds);

  final List<StoryKind> all;

  StoryKind? byId(String id) {
    for (final k in all) {
      if (k.id == id) return k;
    }
    return null;
  }
}
