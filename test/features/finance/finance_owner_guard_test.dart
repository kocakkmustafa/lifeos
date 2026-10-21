// PREPARED / UNRUN. Synthetic maps + actual ScopeService/BackupLifecycle only.
// No SQL/Hive/files/auth/provider/key/migration or real ownership evidence.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';

const _a = 'synthetic-guard-A';
const _b = 'synthetic-guard-B';
const _owner = 'opaque-synthetic-owner-A';

final class _SyntheticSource implements FinanceOwnerResolutionSource {
  _SyntheticSource(this.value);
  Object? value;
  Object? Function()? onRead;
  @override
  Object? currentResolution() {
    final callback = onRead;
    return callback == null ? value : callback();
  }
}

Map<String, Object?> _resolution({
  String scope = _a,
  String kind = 'account',
  String owner = _owner,
  int readiness = 1,
}) => {
  'version': 1,
  'scope': scope,
  'kind': kind,
  'ownerRef': owner,
  'readinessRevision': readiness,
  'sqlReceipt': _receipt('sql'),
  'hiveReceipt': _receipt('hive'),
};

Map<String, Object?> _receipt(String store) => {
  'version': 1,
  'store': store,
  'phase': 'complete',
  'migrationId': 'synthetic-migration-1',
  'mapRevision': 4,
};

FinanceStorageProjection _owned({
  String owner = _owner,
  String state = 'committed',
  String storageKey = 'synthetic-physical-key',
  String recordId = 'synthetic-item',
  Map<String, Object?> metadataPatch = const {},
  Map<String, Object?> payloadPatch = const {},
}) => FinanceStorageProjection.fromTrustedAdapter(
  storageKey: storageKey,
  recordId: recordId,
  payload: {'id': recordId, 'amount': 12.5, ...payloadPatch},
  ownershipMetadata: {
    'version': 1,
    'ownerRef': owner,
    'recordState': state,
    'migrationId': 'synthetic-migration-1',
    'mapRevision': 4,
    'storageKey': storageKey,
    'recordId': recordId,
    ...metadataPatch,
  },
);

void _denied(FinanceOwnerGuard guard, FinanceStorageProjection row) {
  expect(guard.visiblePayload(row), isNull);
  Object? failure;
  try {
    guard.requireMutableExisting(row.recordId, row);
  } catch (error) {
    failure = error;
  }
  expect(failure, isA<FinanceOwnerMutationDenied>());
  expect(failure.toString(), 'Finance record is unavailable');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => ScopeService.setCurrentUserId(_a));
  tearDown(() => ScopeService.setCurrentUserId(null));

  test('login, declaration and missing resolver never establish readiness', () {
    final source = _SyntheticSource(null);
    expect(
      () => FinanceOwnerGuard.capture(source),
      throwsA(isA<FinanceOwnerNotReady>()),
    );
    source.value = {'signedIn': true, 'declaration': true, 'ownerRef': _owner};
    expect(
      () => FinanceOwnerGuard.capture(source),
      throwsA(isA<FinanceOwnerNotReady>()),
    );
    source.onRead = () => throw StateError('synthetic private resolver cause');
    Object? failure;
    try {
      FinanceOwnerGuard.capture(source);
    } catch (error) {
      failure = error;
    }
    expect(failure, isA<FinanceOwnerNotReady>());
    expect(failure.toString(), 'Finance is not ready');
  });

  test(
    'matching completed receipts allow only the captured normalized owner',
    () {
      final source = _SyntheticSource(_resolution());
      final guard = FinanceOwnerGuard.capture(source);
      final row = _owned();
      expect(guard.ownerRef, _owner);
      expect(guard.visiblePayload(row), {
        'id': 'synthetic-item',
        'amount': 12.5,
      });
      expect(
        () => guard.requireMutableExisting('synthetic-item', row),
        returnsNormally,
      );
      expect(
        () => guard.visiblePayload(row)!['amount'] = 99,
        throwsUnsupportedError,
      );
      expect(guard.visiblePayload(row)!['amount'], 12.5);
    },
  );

  test('guest needs its own explicit resolved namespace and both receipts', () {
    ScopeService.setCurrentUserId(null);
    final source = _SyntheticSource(null);
    expect(
      () => FinanceOwnerGuard.capture(source),
      throwsA(isA<FinanceOwnerNotReady>()),
    );
    source.value = _resolution(scope: 'guest', kind: 'account');
    expect(
      () => FinanceOwnerGuard.capture(source),
      throwsA(isA<FinanceOwnerNotReady>()),
    );
    source.value = _resolution(
      scope: 'guest',
      kind: 'guest',
      owner: 'opaque-synthetic-guest',
    );
    final guest = FinanceOwnerGuard.capture(source);
    expect(
      guest.visiblePayload(_owned(owner: 'opaque-synthetic-guest')),
      isNotNull,
    );
    _denied(guest, _owned());
  });

  test('missing, malformed, incomplete and future receipts fail closed', () {
    final source = _SyntheticSource(null);
    final variants = <Map<String, Object?>>[
      _resolution()..remove('sqlReceipt'),
      _resolution()..['hiveReceipt'] = null,
      _resolution()..['sqlReceipt'] = true,
      _resolution()..['sqlReceipt'] = (_receipt('sql')..['phase'] = 'prepared'),
      _resolution()..['version'] = 2,
      _resolution()..['hiveReceipt'] = (_receipt('hive')..['version'] = 2),
      _resolution()..['allowLegacy'] = true,
      _resolution(kind: 'unclaimed'),
      _resolution(owner: 'unknown'),
    ];
    for (final value in variants) {
      source.value = value;
      expect(
        () => FinanceOwnerGuard.capture(source),
        throwsA(isA<FinanceOwnerNotReady>()),
      );
    }
  });

  test('SQL and Hive store, operation and owner-map revisions must agree', () {
    final source = _SyntheticSource(null);
    for (final patch in <Map<String, Object?>>[
      {'store': 'sql'},
      {'migrationId': 'another-operation'},
      {'mapRevision': 5},
      {'mapRevision': true},
    ]) {
      source.value = _resolution()
        ..['hiveReceipt'] = {..._receipt('hive'), ...patch};
      expect(
        () => FinanceOwnerGuard.capture(source),
        throwsA(isA<FinanceOwnerNotReady>()),
      );
    }
  });

  test(
    'raw legacy payload and manual scope are never promoted to ownership',
    () {
      final guard = FinanceOwnerGuard.capture(_SyntheticSource(_resolution()));
      for (final raw in <Map<String, Object?>>[
        {'id': 'synthetic-item', 'amount': 12.5},
        {
          'id': 'synthetic-item',
          'ownerRef': _owner,
          'sqlReceipt': _receipt('sql'),
          'hiveReceipt': _receipt('hive'),
        },
        {
          'id': 'synthetic-item',
          '_manualFinanceV1': {'version': 1, 'scope': _a, 'state': 'complete'},
        },
      ]) {
        _denied(
          guard,
          FinanceStorageProjection.fromTrustedAdapter(
            storageKey: 'synthetic-physical-key',
            recordId: 'synthetic-item',
            payload: raw,
            // No separate storage ownership metadata: never infer it from raw.
          ),
        );
      }
    },
  );

  test('foreign, unclaimed, staged and corrupt rows have identical denial', () {
    final guard = FinanceOwnerGuard.capture(_SyntheticSource(_resolution()));
    for (final row in <FinanceStorageProjection>[
      _owned(owner: 'opaque-foreign-owner'),
      _owned(owner: 'unclaimed'),
      _owned(owner: 'unknown'),
      _owned(state: 'staged'),
      _owned(state: 'uncommitted'),
      _owned(metadataPatch: {'version': 2}),
      _owned(metadataPatch: {'allowRead': true}),
      _owned(metadataPatch: {'migrationId': 'uncommitted-operation'}),
    ]) {
      _denied(guard, row);
    }
  });

  test(
    'physical key, payload identity, record ID and mutation target bind',
    () {
      final guard = FinanceOwnerGuard.capture(_SyntheticSource(_resolution()));
      _denied(guard, _owned(metadataPatch: {'storageKey': 'different-key'}));
      _denied(guard, _owned(metadataPatch: {'recordId': 'different-record'}));
      _denied(guard, _owned(payloadPatch: {'id': 'different-payload-id'}));
      expect(
        () => guard.requireMutableExisting('different-target', _owned()),
        throwsA(isA<FinanceOwnerMutationDenied>()),
      );
      expect(
        () => guard.requireMutableExisting('missing-id', null),
        throwsA(isA<FinanceOwnerMutationDenied>()),
      );
    },
  );

  test(
    'readiness revocation and a new generation never retarget old context',
    () {
      final source = _SyntheticSource(_resolution());
      final old = FinanceOwnerGuard.capture(source);
      source.value = null;
      expect(old.checkCurrent, throwsA(isA<FinanceOwnerNotReady>()));
      source.value = _resolution(readiness: 2);
      expect(() => old.ownerRef, throwsA(isA<FinanceOwnerNotReady>()));
      expect(
        () => old.visiblePayload(_owned()),
        throwsA(isA<FinanceOwnerNotReady>()),
      );
      final fresh = FinanceOwnerGuard.capture(source);
      expect(fresh.visiblePayload(_owned()), isNotNull);
      source.value = _resolution(readiness: 3, owner: 'opaque-new-owner');
      expect(
        () => fresh.requireMutableExisting('synthetic-item', _owned()),
        throwsA(isA<FinanceOwnerNotReady>()),
      );
    },
  );

  test('account change, signout and A-B-A revoke captured operations', () {
    for (final transition in <void Function()>[
      () => ScopeService.setCurrentUserId(_b),
      () => ScopeService.setCurrentUserId(null),
      () {
        ScopeService.setCurrentUserId(_b);
        ScopeService.setCurrentUserId(_a);
      },
    ]) {
      ScopeService.setCurrentUserId(_a);
      final guard = FinanceOwnerGuard.capture(_SyntheticSource(_resolution()));
      transition();
      expect(guard.checkCurrent, throwsA(isA<BackupOperationCancelled>()));
      expect(() => guard.ownerRef, throwsA(isA<BackupOperationCancelled>()));
      expect(
        () => guard.visiblePayload(_owned()),
        throwsA(isA<BackupOperationCancelled>()),
      );
    }
  });

  test(
    'scope is rechecked after resolver even when readiness parsing fails',
    () {
      final source = _SyntheticSource(_resolution());
      source.onRead = () {
        ScopeService.setCurrentUserId(_b);
        return null;
      };
      expect(
        () => FinanceOwnerGuard.capture(source),
        throwsA(isA<BackupOperationCancelled>()),
      );
      ScopeService.setCurrentUserId(_a);
      source.onRead = null;
      final guard = FinanceOwnerGuard.capture(source);
      source.onRead = () {
        ScopeService.setCurrentUserId(_b);
        ScopeService.setCurrentUserId(_a);
        return _resolution();
      };
      expect(guard.checkCurrent, throwsA(isA<BackupOperationCancelled>()));
      source.onRead = null;
      final fresh = FinanceOwnerGuard.capture(source);
      source.onRead = () {
        ScopeService.setCurrentUserId(_b);
        return null;
      };
      expect(fresh.checkCurrent, throwsA(isA<BackupOperationCancelled>()));
    },
  );

  test(
    'wipe blocks capture and revokes old context without a second lease',
    () async {
      final source = _SyntheticSource(_resolution());
      final guard = FinanceOwnerGuard.capture(source);
      final entered = Completer<void>();
      final release = Completer<void>();
      final wiping = BackupLifecycle.wipe(() async {
        entered.complete();
        await release.future;
        source.value = null; // Synthetic post-wipe source has no receipts.
      });
      try {
        expect(guard.checkCurrent, throwsA(isA<BackupOperationCancelled>()));
        expect(
          () => FinanceOwnerGuard.capture(source),
          throwsA(isA<BackupOperationCancelled>()),
        );
        await entered.future;
      } finally {
        release.complete();
        await wiping;
      }
      expect(guard.checkCurrent, throwsA(isA<BackupOperationCancelled>()));
      expect(
        () => FinanceOwnerGuard.capture(source),
        throwsA(isA<FinanceOwnerNotReady>()),
      );
    },
  );
}
