/// L2-132 — an undo is a new edit, not a journey back in time. Records that
/// other devices get too carry the time of their last edit; the later one
/// counts. An undo that also brought the old time back would lose against the
/// very version it undoes as soon as that one had been sent.
///
/// The layer that knows those records binds [restamp] and [stampFields]; a
/// record they do not name is put back as it was.
library;

import 'package:lifeos/domain/write_gate/write_types.dart';

abstract final class UndoVersions {
  /// The steps of an undo with a new version instead of the old one, and with
  /// the deletion mark that has to come or go with them. Null: something was
  /// written since that hangs on the record, so nothing is undone.
  static Future<List<WriteStep>?> Function(List<WriteStep> steps, int nowMs)?
  restamp;

  /// The fields of a target that say which version it is and what was sent of
  /// it, not what the person wrote. An undo looks past them: the record may
  /// have been sent, or undone once already, since it was written.
  static Set<String> Function(StoreKind store, String target)? stampFields;

  static void reset() {
    restamp = null;
    stampFields = null;
  }
}
