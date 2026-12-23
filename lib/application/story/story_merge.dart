/// L2-062 — items of a new input against the open strip and the saved
/// records (requests/L2-062.md section 14 point 9). Called by the strip state
/// of L2-054.
library;

import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';

/// [incoming] merged into [open]: an item whose kind's `sameProposal` holds
/// for a still-open item of the same owner becomes an alternative of it;
/// one whose kind's `same` holds for a saved record of [ownerRef] becomes a
/// conflict item (keep the existing by default). The rest are added.
Future<List<StripItem>> mergeIncoming(
  List<StripItem> open,
  List<StripItem> incoming, {
  required StoryKinds kinds,
  required String ownerRef,
  required DateTime now,
}) => throw UnimplementedError('L2-062: body in the next commit');
