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
    this.currency,
  });
  final String recordId;
  final String kindId;

  /// Short words for the strip ("250,00 TRY · market"); no other person's data.
  final String summary;

  /// The source record it was written from, when it came from a source.
  final SourceRecordRef? sourceRef;

  /// The currency a saved money record is kept in, when its kind keeps one
  /// (the strip names it when a change in another currency is refused).
  final String? currency;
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

/// A [KindDuplicates] kind whose saved twin does not depend on a day (one
/// budget per category, one goal, subscription or holding per name, one
/// thing per name, one reminder per thing and kind): its [existingOn] is
/// read without one.
abstract interface class KindDaylessTwins {}

/// A [KindDuplicates] kind that knows its twins by name: of several records
/// that are the same thing, the one spelled nearest to the proposal is meant.
abstract interface class KindSpelledTwins implements KindDuplicates {
  /// 0 when the name of [e] is spelled as the one of [p], more the further it
  /// is from it.
  int spelling(Proposal p, ExistingRecord e);
}

/// The saved record of [ownerRef] that [p] is the same as, by [dup]'s own
/// rule; null when there is none or when [p] has no day and its kind needs
/// one.
Future<ExistingRecord?> savedTwin(
  KindDuplicates dup,
  Proposal p,
  String ownerRef,
) async {
  final day = p.field('day')?.value;
  final on = day is String ? day : (dup is KindDaylessTwins ? '' : null);
  if (on == null) return null;
  ExistingRecord? nearest;
  int? least;
  for (final e in await dup.existingOn(ownerRef, on)) {
    if (!dup.same(p, e)) continue;
    final far = dup is KindSpelledTwins ? dup.spelling(p, e) : 0;
    if (far == 0) return e;
    if (least == null || far < least) (nearest, least) = (e, far);
  }
  return nearest;
}

/// What the person chose for an item that meets a saved record.
enum ConflictChoice { keepExisting, keepBoth, replace }
