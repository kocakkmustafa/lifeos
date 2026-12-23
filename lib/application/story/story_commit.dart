/// L2-062 — choose, undo, drop and fix of strip items. Choose is exactly ONE
/// journaled write through the gate of L2-038; undo is the gate's undo with
/// the owner key.
library;

import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

/// Write key of a story item: 'story:<inputId>:<itemId>:<attempt>'.
String storyWriteKey(StripItem item) =>
    'story:${item.input.inputId}:${item.itemId}:${item.attempt}';

/// Write key of a source item (requests/L2-151.md section 10 point 1):
/// 'src:<ownerRef>:<sourceId>:<externalId>:<attempt>'.
String sourceWriteKey(StripItem item, String ownerRef) {
  final s = item.source!;
  return 'src:$ownerRef:${s.sourceId}:${s.externalId}:${item.attempt}';
}

class StoryCommit {
  StoryCommit({required this.kinds, JournaledWriter? Function()? gate})
    : _gate = gate ?? (() => JournaledWriters.current);

  final StoryKinds kinds;
  final JournaledWriter? Function() _gate;

  /// The gate now; null = no gate (the surface keeps the old path).
  JournaledWriter? currentGate() => _gate();

  /// Exactly one KindWriter.write. [ownerRefNow] (read when the person taps)
  /// differing from the item's owner gives foreignOwner; nothing is written.
  Future<StripItem> choose(
    StripItem item, {
    required String ownerRefNow,
    DateTime? now,
  }) => throw UnimplementedError('L2-062: body in the next commit');

  /// A source item (requests/L2-151.md section 10 point 5): [ownerRef] is the
  /// owner taken at the read.
  Future<StripItem> chooseSource(
    StripItem item, {
    required String ownerRef,
    required String ownerRefNow,
    DateTime? now,
  }) => throw UnimplementedError('L2-062: body in the next commit');

  /// After a restart: saved and undone items found by their keys.
  Future<List<StripItem>> restore(List<StripItem> items) =>
      throw UnimplementedError('L2-062: body in the next commit');

  /// gate.undo(journalId, ownerRef: ownerRefNow).
  Future<StripItem> undo(StripItem item, {required String ownerRefNow}) =>
      throw UnimplementedError('L2-062: body in the next commit');

  /// No write, no journal row.
  StripItem drop(StripItem item) =>
      throw UnimplementedError('L2-062: body in the next commit');

  /// Changes one field of the shown proposal; checked and validated again.
  StripItem fix(StripItem item, String key, Object? value, DateTime now) =>
      throw UnimplementedError('L2-062: body in the next commit');

  /// Shows another alternative of the item (the item id stays).
  StripItem switchAlternative(StripItem item, int shown, DateTime now) =>
      throw UnimplementedError('L2-062: body in the next commit');
}
