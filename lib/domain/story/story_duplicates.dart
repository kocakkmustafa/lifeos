/// L2-062 — the same thing from another path (requests/L2-151.md 3.3). A kind
/// that can recognise it implements [KindDuplicates] in its own file, beside
/// its StoryKind.
library;

import 'package:lifeos/domain/story/story_types.dart';

/// A record already saved, as the screens read it.
class ExistingRecord {
  const ExistingRecord({
    required this.recordId,
    required this.kindId,
    required this.summary,
    this.sourceRef,
  });
  final String recordId;
  final String kindId;

  /// Short words for the strip ("250,00 TRY · market"); no other person's data.
  final String summary;

  /// The source record it was written from, when it came from a source.
  final SourceRecordRef? sourceRef;
}

abstract interface class KindDuplicates {
  /// Records of this kind already saved for [ownerRef] on [day], read from
  /// the store the screens read.
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day);

  /// Same thing? Exact rule per kind (expense: same day, same amount and
  /// currency, same direction).
  bool same(Proposal p, ExistingRecord e);

  /// Two open proposals of two inputs are the same thing (photo and text of
  /// one meal): one item with both as alternatives.
  bool sameProposal(Proposal a, Proposal b);
}

/// What the person chose for an item that meets a saved record.
enum ConflictChoice { keepExisting, keepBoth, replace }
