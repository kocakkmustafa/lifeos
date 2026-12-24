/// L2-151 — the sources given to the strip. While [kSourceStrip] or
/// [kStorySlice] is false, or an adapter's release is off, nothing is given,
/// so no adapter runs in the app. Each row (152 to 160) lists its adapters in
/// its own file under `adapters/`; this file only joins them.
library;

import 'package:lifeos/application/sources/adapters/adapters_152.dart';
import 'package:lifeos/application/sources/adapters/adapters_153.dart';
import 'package:lifeos/application/sources/adapters/adapters_155.dart';
import 'package:lifeos/application/sources/adapters/adapters_156.dart';
import 'package:lifeos/application/sources/adapters/adapters_157.dart';
import 'package:lifeos/application/sources/adapters/adapters_158.dart';
import 'package:lifeos/application/sources/adapters/adapters_159.dart';
import 'package:lifeos/application/sources/adapters/adapters_160.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_switch.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// [all] when the strip is on, else nothing.
List<T> liveSources<T>(List<T> all, {bool on = kSourceStrip}) =>
    on ? List.unmodifiable(all) : List<T>.unmodifiable(const []);

class Sources {
  Sources._(this.all);

  /// The adapters the app may run now.
  static Sources live() => liveFrom(
    stripOn: kSourceStrip,
    sliceOn: kStorySlice,
    listed: const [
      ...adapters152,
      ...adapters153,
      ...adapters155,
      ...adapters156,
      ...adapters157,
      ...adapters158,
      ...adapters159,
      ...adapters160,
    ],
  );

  /// The testable form of [live].
  static Sources liveFrom({
    required bool stripOn,
    required bool sliceOn,
    required List<SourceAdapter> listed,
  }) => Sources._(
    stripOn && sliceOn
        ? List.unmodifiable([
            for (final a in listed)
              if (a.release == KindRelease.on) a,
          ])
        : const [],
  );

  factory Sources.forTest(List<SourceAdapter> adapters) =>
      Sources._(List.unmodifiable(adapters));

  final List<SourceAdapter> all;

  SourceAdapter? byId(SourceId id) {
    for (final a in all) {
      if (a.sourceId == id) return a;
    }
    return null;
  }
}
