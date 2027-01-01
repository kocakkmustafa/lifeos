import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_read_place.dart';

/// Key of [ErasureReadPlace] in the meta of the open account.
const String kErasureReadPlaceMetaKey = 'trackerErasureReadPlace';

/// Up to which change of the server (`change_seq`) the encrypted records were
/// looked through for what belongs to the permanently erased ones.
///
/// It is kept only when an erasure was verified: every row up to that change
/// was opened and none belongs to an erased record. A row that is written or
/// changed later gets a higher number, so the next sync run looks only at
/// those. What was looked for is kept as a digest: as soon as one more record
/// is erased, the rows below were not looked through for it, and there is no
/// place. Nor is there one after [kReadAllEvery], for the same reason as in
/// [EncryptedReadPlace].
final class ErasureReadPlace {
  const ErasureReadPlace._(this.after, this.allReadAt);

  final int after;

  /// When all rows were last looked through.
  final int allReadAt;

  static const String _after = 'readUpTo';
  static const String _allAt = 'allReadAt';
  static const String _erased = 'erased';

  static String _digest(Map<String, String> erased) =>
      SyncEnvelope.hashPayload({'erased': erased});

  /// The place that holds for the records of [erased] (id → kind); null: all
  /// rows have to be looked through.
  static ErasureReadPlace? open(
    Map<String, String> erased, {
    required int nowEpochMs,
  }) {
    final saved = HiveService.readScopedMeta()[kErasureReadPlaceMetaKey];
    if (saved is! Map) return null;
    final after = saved[_after], allAt = saved[_allAt];
    if (after is! int ||
        allAt is! int ||
        nowEpochMs < allAt ||
        nowEpochMs - allAt >= kReadAllEvery.inMilliseconds ||
        saved[_erased] != _digest(erased)) {
      return null;
    }
    return ErasureReadPlace._(after, allAt);
  }

  static Map<String, Object> toMeta(
    Map<String, String> erased, {
    required int readUpTo,
    required int allReadAt,
  }) => {_after: readUpTo, _allAt: allReadAt, _erased: _digest(erased)};
}
