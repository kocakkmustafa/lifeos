import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// UNRESOLVED / INTEGRATION_REQUIRED. There is no production implementation.
/// Only the composition root may bind this to its trusted owner-map resolver
/// and independently completed SQL/Hive migration receipts. This synchronous
/// view must use a new readinessRevision whenever readiness changes. Its data
/// is not authentication, historic ownership proof or an archive unlock.
abstract interface class FinanceOwnerResolutionSource {
  Object? currentResolution();
}

final class FinanceOwnerNotReady implements Exception {
  const FinanceOwnerNotReady();
  @override
  String toString() => 'Finance is not ready';
}

final class FinanceOwnerMutationDenied implements Exception {
  const FinanceOwnerMutationDenied();
  @override
  String toString() => 'Finance record is unavailable';
}

/// A normalized projection made ONLY by a trusted storage adapter. Metadata
/// must come from separate storage/migration/writer fields, never by discovering
/// ownerRef, receipts or _manualFinanceV1.scope inside an old business payload.
/// id is the normalized business identity (an adapter may project a profile's
/// userId or a snapshot's date into id without rewriting its stored payload).
final class FinanceStorageProjection {
  FinanceStorageProjection.fromTrustedAdapter({
    required this.storageKey,
    required this.recordId,
    required Map<String, Object?> payload,
    this.ownershipMetadata,
  }) : payload = Map<String, Object?>.unmodifiable(payload);

  final String storageKey;
  final String recordId;
  final Map<String, Object?> payload;
  final Object? ownershipMetadata;
}

/// Pure synchronous equality/denial logic. No IO, claim, create, mutation,
/// global lock or extra BackupOperation lease is acquired here. Contexts are
/// immutable and must be checked again after each integration-layer await.
final class FinanceOwnerGuard {
  FinanceOwnerGuard._(this._source, this._scope, this._revision, this._ready);

  final FinanceOwnerResolutionSource _source;
  final String _scope;
  final int _revision;
  final _ReadyOwner _ready;

  /// For owner-bound SQL/Hive predicates only; not a UI authorization flag.
  String get ownerRef {
    checkCurrent();
    return _ready.ownerRef;
  }

  static FinanceOwnerGuard capture(FinanceOwnerResolutionSource source) {
    final revision = BackupLifecycle.revision;
    final scope = ScopeService.currentScope();
    if (BackupLifecycle.isWiping) throw const BackupOperationCancelled();
    late final _ReadyOwner ready;
    try {
      ready = _ReadyOwner.read(source, scope);
    } finally {
      _checkCapturedLifetime(scope, revision);
    }
    final guard = FinanceOwnerGuard._(source, scope, revision, ready);
    // The synchronous resolver itself may have observed a scope transition.
    guard.checkCurrent();
    return guard;
  }

  void checkCurrent() {
    _checkLifetime();
    late final _ReadyOwner current;
    try {
      current = _ReadyOwner.read(_source, _scope);
    } finally {
      _checkLifetime();
    }
    if (!_ready.sameAs(current)) throw const FinanceOwnerNotReady();
  }

  void _checkLifetime() => _checkCapturedLifetime(_scope, _revision);

  /// Legacy, unknown, unclaimed, foreign and staged records all return null.
  /// No denial reason or foreign identity is exposed by this normal read API.
  Map<String, Object?>? visiblePayload(FinanceStorageProjection projection) {
    checkCurrent();
    final visible = _matches(projection);
    checkCurrent();
    return visible ? projection.payload : null;
  }

  /// Existing records only. Missing/foreign IDs are never reclassified as a
  /// new write. The integration must still use owner+ID CAS/affected-row checks
  /// inside its real mutation boundary; this guard cannot make IO atomic.
  void requireMutableExisting(
    String targetId,
    FinanceStorageProjection? projection,
  ) {
    checkCurrent();
    final allowed =
        projection != null &&
        targetId == projection.recordId &&
        _matches(projection);
    checkCurrent();
    if (!allowed) throw const FinanceOwnerMutationDenied();
  }

  bool _matches(FinanceStorageProjection projection) {
    final meta = _exactMap(projection.ownershipMetadata, const {
      'version',
      'ownerRef',
      'migrationId',
      'mapRevision',
      'recordState',
      'storageKey',
      'recordId',
    });
    if (meta == null) return false;
    return meta['version'] is int &&
        meta['version'] == 1 &&
        meta['ownerRef'] == _ready.ownerRef &&
        meta['migrationId'] == _ready.migrationId &&
        meta['mapRevision'] is int &&
        meta['mapRevision'] == _ready.mapRevision &&
        meta['recordState'] == 'committed' &&
        projection.storageKey.isNotEmpty &&
        projection.recordId.isNotEmpty &&
        meta['storageKey'] == projection.storageKey &&
        meta['recordId'] == projection.recordId &&
        projection.payload['id'] == projection.recordId;
  }
}

final class _ReadyOwner {
  const _ReadyOwner(
    this.ownerRef,
    this.migrationId,
    this.mapRevision,
    this.readinessRevision,
  );

  final String ownerRef;
  final String migrationId;
  final int mapRevision;
  final int readinessRevision;

  bool sameAs(_ReadyOwner other) =>
      ownerRef == other.ownerRef &&
      migrationId == other.migrationId &&
      mapRevision == other.mapRevision &&
      readinessRevision == other.readinessRevision;

  static _ReadyOwner read(FinanceOwnerResolutionSource source, String scope) {
    Object? value;
    try {
      value = source.currentResolution();
    } catch (_) {
      // Do not include resolver exceptions or identities in a public denial.
      throw const FinanceOwnerNotReady();
    }
    final map = _exactMap(value, const {
      'version',
      'scope',
      'kind',
      'ownerRef',
      'readinessRevision',
      'sqlReceipt',
      'hiveReceipt',
    });
    if (map == null ||
        map['version'] is! int ||
        map['version'] != 1 ||
        map['scope'] != scope ||
        !_nonempty(map['ownerRef']) ||
        map['readinessRevision'] is! int ||
        (map['readinessRevision'] as int) < 1) {
      throw const FinanceOwnerNotReady();
    }
    final kind = map['kind'];
    if ((kind != 'account' && kind != 'guest') ||
        (kind == 'guest') != (scope == ScopeService.guestScope)) {
      throw const FinanceOwnerNotReady();
    }
    final owner = map['ownerRef'] as String;
    if (const {'legacy', 'unknown', 'unclaimed'}.contains(owner)) {
      throw const FinanceOwnerNotReady();
    }
    final sql = _receipt(map['sqlReceipt'], 'sql');
    final hive = _receipt(map['hiveReceipt'], 'hive');
    if (sql == null ||
        hive == null ||
        sql['migrationId'] != hive['migrationId'] ||
        sql['mapRevision'] != hive['mapRevision']) {
      throw const FinanceOwnerNotReady();
    }
    return _ReadyOwner(
      owner,
      sql['migrationId'] as String,
      sql['mapRevision'] as int,
      map['readinessRevision'] as int,
    );
  }
}

Map<String, Object?>? _receipt(Object? raw, String store) {
  final map = _exactMap(raw, const {
    'version',
    'store',
    'phase',
    'migrationId',
    'mapRevision',
  });
  if (map == null ||
      map['version'] is! int ||
      map['version'] != 1 ||
      map['store'] != store ||
      map['phase'] != 'complete' ||
      !_nonempty(map['migrationId']) ||
      map['mapRevision'] is! int ||
      (map['mapRevision'] as int) < 1) {
    return null;
  }
  return map;
}

bool _nonempty(Object? value) =>
    value is String && value.isNotEmpty && value.trim() == value;

void _checkCapturedLifetime(String scope, int revision) {
  if (BackupLifecycle.isWiping ||
      revision != BackupLifecycle.revision ||
      scope != ScopeService.currentScope()) {
    throw const BackupOperationCancelled();
  }
}

Map<String, Object?>? _exactMap(Object? raw, Set<String> keys) {
  if (raw is! Map ||
      raw.length != keys.length ||
      !raw.keys.every((key) => key is String && keys.contains(key))) {
    return null;
  }
  return Map<String, Object?>.from(raw);
}
