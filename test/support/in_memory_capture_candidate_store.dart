import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';

/// Test double for [CaptureCandidateStore] with the same contract as the Drift
/// store: owner-scoped, `checkDuplicate` at write time, only `canPersist`.
class InMemoryCaptureCandidateStore implements CaptureCandidateStore {
  final _rows = <_Row>[];
  var _seq = 0;

  int get length => _rows.length;
  List<CaptureCandidate> get all => [for (final r in _rows) r.candidate];

  @override
  Future<CandidateWriteResult> write(
    CaptureCandidate candidate, {
    required String ownerRef,
    bool checkTwin = true,
    bool allowTwin = false,
  }) async {
    if (ownerRef.trim().isEmpty) throw ArgumentError.value(ownerRef);
    if (!candidate.canPersist) {
      return const CandidateWriteResult(CandidateWriteOutcome.notPersistable);
    }
    final existing = [
      for (final r in _rows)
        if (r.owner == ownerRef) r.candidate,
    ];
    switch (checkDuplicate(candidate, existing)) {
      case DuplicateVerdict.identicalSource:
        return const CandidateWriteResult(
          CandidateWriteOutcome.duplicateSource,
        );
      case DuplicateVerdict.possibleTwin:
        if (checkTwin && !allowTwin) {
          return const CandidateWriteResult(CandidateWriteOutcome.possibleTwin);
        }
      case DuplicateVerdict.none:
        break;
    }
    final id = 'mem-${_seq++}';
    _rows.add(_Row(id, ownerRef, candidate));
    return CandidateWriteResult(CandidateWriteOutcome.written, id: id);
  }

  @override
  Future<void> remove(String id, {required String ownerRef}) async {
    _rows.removeWhere((r) => r.id == id && r.owner == ownerRef);
  }

  @override
  Future<List<CaptureCandidate>> confirmedFor(String ownerRef) async => [
    for (final r in _rows.reversed)
      if (r.owner == ownerRef) r.candidate,
  ];
}

class _Row {
  _Row(this.id, this.owner, this.candidate);
  final String id;
  final String owner;
  final CaptureCandidate candidate;
}
