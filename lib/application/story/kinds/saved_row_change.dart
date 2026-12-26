/// L2-080 — what the kinds of the day (task, routine, habit check, study,
/// journal entry, person) share when the history corrects or deletes ONE
/// saved record.
library;

import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// The change names the standing record it is made on.
bool namesStandingRow(KindWriteContext c) =>
    c.op != WriteOp.create && c.replaces != null && c.replaces == c.recordId;

/// The kind's answer for a change of a saved record: [foreignOwner] is the
/// store's word for another active owner.
KindWriteResult savedRowResult(
  WriteResult r,
  KindWriteContext c, {
  required String foreignOwner,
}) => r.status == WriteStatus.rejected && r.error == foreignOwner
    ? KindWriteResult(StoryWriteStatus.foreignOwner, recordId: c.recordId)
    : storyResultOf(r, c.recordId, failedLeavesNoRow: true);

/// Words of a store that refused a change: nothing was written.
const _refusals = {'exists', 'gone', 'kept'};

/// A change the store refused reads as rejected, not as a failure.
WriteResult savedRowRefusal(WriteResult r) =>
    r.status == WriteStatus.failed && _refusals.contains(r.error)
    ? WriteResult(status: WriteStatus.rejected, error: r.error)
    : r;
