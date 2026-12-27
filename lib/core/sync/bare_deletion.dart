/// L2-130: the deletion of an entry without its content.
///
/// An entry is deleted by writing it again with `isDeleted`, whole, so that it
/// can be brought back. When the server does not take that version because of
/// its length, the deletion is sent bare: the same version (time and device)
/// with an empty value, note and meta. It has every field an entry always had,
/// so every version of the app and every rule of the server reads it as before.
///
/// The content stays where it is: a bare deletion never empties a device that
/// has the entry. The two forms are one version, so neither is written over the
/// other and nothing is asked again.
///
/// Trackers and plans do not need it: their deletion is a small mark already.
library;

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';

abstract final class BareDeletion {
  static const _content = {
    'valueNum',
    'value',
    'valueBool',
    'valueText',
    'note',
    'meta',
  };

  /// Whether [payload] is the deletion of an entry that has no content.
  static bool isBare(Map<String, dynamic> payload) =>
      payload['isDeleted'] == true &&
      _content.every((field) => payload[field] == null);

  /// What is sent for the deleted [entry] when it does not fit whole.
  static Map<String, dynamic> of(TrackerEntry entry) => {
    for (final MapEntry(:key, :value) in entry.toMap().entries)
      key: _content.contains(key) ? null : value,
  };

  /// Whether [stored] is the deletion [remote] itself, in either form.
  static bool isSame(TrackerEntry remote, Map<String, dynamic> stored) =>
      stored['isDeleted'] == true &&
      stored['updatedAtEpochMs'] == remote.updatedAtEpochMs &&
      stored['deviceId'] == remote.deviceId;

  /// The payload of the deletion [remote], which came bare, for a device that
  /// has the entry as [stored]: with the content of that device, so that it can
  /// still be brought back there.
  static Map<String, dynamic> filled(
    TrackerEntry remote,
    Map<String, dynamic> stored,
  ) => {
    ...SyncRecordFormat.wireOf('entry', stored),
    for (final MapEntry(:key, :value) in remote.toMap().entries)
      if (!_content.contains(key)) key: value,
  };
}
