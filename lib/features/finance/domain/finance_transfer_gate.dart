import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';

/// INTEGRATION_REQUIRED: no production resolver exists in this candidate.
/// The composition root must bind a trusted adapter which verifies source
/// provenance, source access for the current authenticated subject, immutable
/// source integrity and the current owner-map/SQL/Hive receipts BEFORE returning
/// this projection. Shape/equality checks below do not establish that authority.
/// Never build it from a login, declaration, device unlock or legacy payload.
abstract interface class FinanceTransferAuthoritySource {
  Object? currentAuthorization();
}

/// Safe DI default until a real, independently verified source adapter exists.
final class UnresolvedFinanceTransferAuthoritySource
    implements FinanceTransferAuthoritySource {
  const UnresolvedFinanceTransferAuthoritySource();

  @override
  Object? currentAuthorization() => null;
}

/// Missing/unknown/foreign/authority-error outcomes share this public result.
/// Scope/wipe cancellation retains BackupOperationCancelled for lifecycle code;
/// the UI must map both to the same non-disclosing unavailable state.
final class FinanceTransferUnavailable implements Exception {
  const FinanceTransferUnavailable();

  @override
  String toString() => 'Finance transfer is unavailable';
}

/// Explicit UI selection of an already-authorized source and current target.
/// It grants no authority, cannot be constructed/deserialized by the caller and
/// is not a durable claim receipt. Integration must never auto-select on login.
final class FinanceTransferSelection {
  FinanceTransferSelection._(this._gate);

  final FinanceTransferGate _gate;

  // Adapter inputs only. Do not display/log these opaque references in the UI.
  String get sourceRef => _gate._authorization.sourceRef;
  String get targetOwnerRef => _gate._authorization.targetOwnerRef;
  String get operationId => _gate._authorization.operationId;
  int get operationEpoch => _gate._authorization.operationEpoch;
}

/// Returned only by the trusted archive reader AFTER verifying the selected
/// immutable source. Echoed IDs bind the result to its selection; they are not
/// cryptographic evidence. The real adapter must check actual source integrity.
final class FinanceTransferPreviewBatch {
  FinanceTransferPreviewBatch.fromTrustedAdapter({
    required this.sourceRef,
    required this.proofId,
    required this.proofRevision,
    required this.operationId,
    required this.operationEpoch,
    required List<FinanceStorageProjection> records,
  }) : records = List<FinanceStorageProjection>.unmodifiable(records);

  final String sourceRef;
  final String proofId;
  final int proofRevision;
  final String operationId;
  final int operationEpoch;
  final List<FinanceStorageProjection> records;
}

/// Source eligibility and preview only. No DB/Hive/file access, create, claim,
/// transfer mutation, key action or extra lifetime lease is implemented here.
/// Cross-account transfer is unsupported: source owner MUST equal target owner.
final class FinanceTransferGate {
  FinanceTransferGate._(this._owner, this._source, this._authorization);

  final FinanceOwnerGuard _owner;
  final FinanceTransferAuthoritySource _source;
  final _TransferAuthorization _authorization;

  static FinanceTransferGate capture({
    required FinanceOwnerResolutionSource ownerSource,
    FinanceTransferAuthoritySource authoritySource =
        const UnresolvedFinanceTransferAuthoritySource(),
  }) {
    final owner = _ownerOrUnavailable(ownerSource);
    final authorization = _readAuthority(owner, authoritySource);
    final gate = FinanceTransferGate._(owner, authoritySource, authorization);
    gate._checkCurrent();
    return gate;
  }

  FinanceTransferSelection selectForCurrentAccount() {
    _checkCurrent();
    return FinanceTransferSelection._(this);
  }

  /// Reader cannot run without this gate's explicit selection and current
  /// source authority. After its await, stale or mixed-owner results are wholly
  /// discarded: no partial list/count/payload is returned to the UI.
  /// A reader failure can occur AFTER reads; it is not a zero-read guarantee.
  Future<List<Map<String, Object?>>> readPreview(
    FinanceTransferSelection selection,
    Future<FinanceTransferPreviewBatch> Function(
      FinanceTransferSelection selection,
    )
    reader,
  ) async {
    _checkSelection(selection);
    final FinanceTransferPreviewBatch batch;
    try {
      batch = await reader(selection);
    } catch (_) {
      _checkCurrent();
      throw const FinanceTransferUnavailable();
    }
    _checkSelection(selection);
    if (!_authorization.matchesBatch(batch)) {
      throw const FinanceTransferUnavailable();
    }
    final visible = <Map<String, Object?>>[];
    for (final record in batch.records) {
      final payload = _visibleOrUnavailable(_owner, record);
      if (payload == null) throw const FinanceTransferUnavailable();
      visible.add(payload);
    }
    _checkSelection(selection);
    return List<Map<String, Object?>>.unmodifiable(visible);
  }

  void _checkSelection(FinanceTransferSelection selection) {
    if (!identical(selection._gate, this)) {
      throw const FinanceTransferUnavailable();
    }
    _checkCurrent();
  }

  void _checkCurrent() {
    final current = _readAuthority(_owner, _source);
    if (!_authorization.sameAs(current)) {
      throw const FinanceTransferUnavailable();
    }
  }
}

Map<String, Object?>? _visibleOrUnavailable(
  FinanceOwnerGuard owner,
  FinanceStorageProjection projection,
) {
  try {
    return owner.visiblePayload(projection);
  } on BackupOperationCancelled {
    rethrow;
  } catch (_) {
    throw const FinanceTransferUnavailable();
  }
}

FinanceOwnerGuard _ownerOrUnavailable(FinanceOwnerResolutionSource source) {
  try {
    return FinanceOwnerGuard.capture(source);
  } on BackupOperationCancelled {
    rethrow;
  } catch (_) {
    throw const FinanceTransferUnavailable();
  }
}

String _checkOwner(FinanceOwnerGuard owner) {
  try {
    // The core getter revalidates its captured context. Keep that check inside
    // this error boundary, and compare only the immutable returned owner below.
    final ownerRef = owner.ownerRef;
    if (ScopeService.currentScope() == ScopeService.guestScope) {
      throw const FinanceTransferUnavailable();
    }
    return ownerRef;
  } on BackupOperationCancelled {
    rethrow;
  } catch (_) {
    throw const FinanceTransferUnavailable();
  }
}

_TransferAuthorization _readAuthority(
  FinanceOwnerGuard owner,
  FinanceTransferAuthoritySource source,
) {
  final ownerRef = _checkOwner(owner);
  Object? raw;
  try {
    raw = source.currentAuthorization();
  } catch (_) {
    throw const FinanceTransferUnavailable();
  } finally {
    _checkOwner(owner);
  }
  final map = _exactTransferMap(raw, const {
    'version',
    'scope',
    'sourceOwnerRef',
    'targetOwnerRef',
    'sourceRef',
    'proofKind',
    'proofId',
    'proofRevision',
    'authorityRevision',
    'operationId',
    'operationEpoch',
  });
  if (map == null ||
      map['version'] is! int ||
      map['version'] != 1 ||
      map['scope'] != ScopeService.currentScope() ||
      map['sourceOwnerRef'] != ownerRef ||
      map['targetOwnerRef'] != ownerRef ||
      map['proofKind'] != 'stored_owner_binding' ||
      !_opaque(map['sourceRef']) ||
      !_opaque(map['proofId']) ||
      !_opaque(map['operationId']) ||
      !_positiveInt(map['proofRevision']) ||
      !_positiveInt(map['authorityRevision']) ||
      !_positiveInt(map['operationEpoch'])) {
    throw const FinanceTransferUnavailable();
  }
  return _TransferAuthorization(Map<String, Object?>.unmodifiable(map));
}

final class _TransferAuthorization {
  const _TransferAuthorization(this.values);
  final Map<String, Object?> values;

  String get sourceRef => values['sourceRef'] as String;
  String get targetOwnerRef => values['targetOwnerRef'] as String;
  String get operationId => values['operationId'] as String;
  int get operationEpoch => values['operationEpoch'] as int;

  bool sameAs(_TransferAuthorization other) =>
      values.keys.every((key) => values[key] == other.values[key]);

  bool matchesBatch(FinanceTransferPreviewBatch batch) =>
      batch.sourceRef == sourceRef &&
      batch.proofId == values['proofId'] &&
      batch.proofRevision == values['proofRevision'] &&
      batch.operationId == operationId &&
      batch.operationEpoch == operationEpoch;
}

bool _positiveInt(Object? value) => value is int && value > 0;

bool _opaque(Object? value) =>
    value is String &&
    value.isNotEmpty &&
    value.trim() == value &&
    !const {'legacy', 'unknown', 'unclaimed'}.contains(value);

Map<String, Object?>? _exactTransferMap(Object? raw, Set<String> keys) {
  if (raw is! Map ||
      raw.length != keys.length ||
      !raw.keys.every((key) => key is String && keys.contains(key))) {
    return null;
  }
  return Map<String, Object?>.from(raw);
}
