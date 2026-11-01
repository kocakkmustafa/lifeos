// PREPARED / UNRUN. In-memory authority/read projections only. No real auth,
// SQL, Hive, file, migration, archive read, device wipe or transfer acceptance.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/finance/domain/finance_owner_guard.dart';
import 'package:lifeos/features/finance/domain/finance_transfer_gate.dart';

final class _OwnerSource implements FinanceOwnerResolutionSource {
  Object? value = _ready();
  int resolutionReads = 0;
  int? changeOnRead;
  @override
  Object? currentResolution() {
    resolutionReads++;
    if (resolutionReads == changeOnRead) {
      value = {..._ready(), 'readinessRevision': 2};
    }
    return value;
  }
}

final class _AuthoritySource implements FinanceTransferAuthoritySource {
  Object? value = _authorization();
  bool fail = false;
  void Function()? onRead;
  @override
  Object? currentAuthorization() {
    onRead?.call();
    if (fail) throw StateError('synthetic-private-authority-detail');
    return value;
  }
}

Map<String, Object?> _ready() => {
  'version': 1,
  'scope': 'synthetic-A',
  'kind': 'account',
  'ownerRef': 'opaque-owner-A',
  'readinessRevision': 1,
  'sqlReceipt': {
    'version': 1,
    'store': 'sql',
    'phase': 'complete',
    'migrationId': 'migration-1',
    'mapRevision': 1,
  },
  'hiveReceipt': {
    'version': 1,
    'store': 'hive',
    'phase': 'complete',
    'migrationId': 'migration-1',
    'mapRevision': 1,
  },
};

Map<String, Object?> _authorization() => {
  'version': 1,
  'scope': 'synthetic-A',
  'sourceOwnerRef': 'opaque-owner-A',
  'targetOwnerRef': 'opaque-owner-A',
  'sourceRef': 'opaque-source-1',
  'proofKind': 'stored_owner_binding',
  'proofId': 'synthetic-proof-1',
  'proofRevision': 1,
  'authorityRevision': 1,
  'operationId': 'synthetic-op-1',
  'operationEpoch': 1,
};

FinanceStorageProjection _record({
  String owner = 'opaque-owner-A',
  String state = 'committed',
  bool managed = true,
}) => FinanceStorageProjection.fromTrustedAdapter(
  storageKey: 'synthetic-row-key',
  recordId: 'synthetic-entry-1',
  payload: const {'id': 'synthetic-entry-1', 'amount': 12.5},
  ownershipMetadata: managed
      ? {
          'version': 1,
          'ownerRef': owner,
          'migrationId': 'migration-1',
          'mapRevision': 1,
          'recordState': state,
          'storageKey': 'synthetic-row-key',
          'recordId': 'synthetic-entry-1',
        }
      : null,
);

FinanceTransferPreviewBatch _batch({
  String sourceRef = 'opaque-source-1',
  String proofId = 'synthetic-proof-1',
  int proofRevision = 1,
  String operationId = 'synthetic-op-1',
  int operationEpoch = 1,
  List<FinanceStorageProjection>? records,
}) => FinanceTransferPreviewBatch.fromTrustedAdapter(
  sourceRef: sourceRef,
  proofId: proofId,
  proofRevision: proofRevision,
  operationId: operationId,
  operationEpoch: operationEpoch,
  records: records ?? [_record()],
);

FinanceTransferGate _gate(_OwnerSource owner, _AuthoritySource authority) =>
    FinanceTransferGate.capture(ownerSource: owner, authoritySource: authority);

Future<Object?> _error(Future<Object?> future) => future.then<Object?>(
  (_) => null,
  onError: (Object error, StackTrace _) => error,
);

void main() {
  setUp(() => ScopeService.setCurrentUserId('synthetic-A'));
  tearDown(() => ScopeService.setCurrentUserId(null));

  test(
    'unresolved and failing authority deny before any preview callback',
    () async {
      var reads = 0;
      final owner = _OwnerSource();
      Future<Object?> attempt({bool fail = false}) async {
        final gate = fail
            ? _gate(owner, _AuthoritySource()..fail = true)
            : FinanceTransferGate.capture(ownerSource: owner);
        return gate.readPreview(gate.selectForCurrentAccount(), (_) async {
          reads++;
          return _batch();
        });
      }

      for (final fail in [false, true]) {
        final error = await _error(attempt(fail: fail));
        expect(error, isA<FinanceTransferUnavailable>());
        expect(error.toString(), 'Finance transfer is unavailable');
      }
      expect(reads, 0);
    },
  );

  test(
    'login declaration unlock raw scope or malformed metadata is no proof',
    () async {
      var reads = 0;
      final inputs = <Object?>[
        {},
        {'loggedIn': true, 'declaredOwner': true, 'deviceUnlocked': true},
        for (final kind in [
          'login',
          'declaration',
          'device_unlock',
          'raw_scope',
        ])
          {..._authorization(), 'proofKind': kind},
        {..._authorization(), 'sourceRef': 'unclaimed'},
        {..._authorization(), 'proofRevision': 0},
        {..._authorization(), 'extraCallerFlag': true},
      ];
      for (final input in inputs) {
        final authority = _AuthoritySource()..value = input;
        final error = await _error(() async {
          final gate = _gate(_OwnerSource(), authority);
          return gate.readPreview(gate.selectForCurrentAccount(), (_) async {
            reads++;
            return _batch();
          });
        }());
        expect(error, isA<FinanceTransferUnavailable>());
      }
      expect(reads, 0);
    },
  );

  test(
    'foreign source or target and guest cannot borrow current account access',
    () async {
      var reads = 0;
      for (final key in ['sourceOwnerRef', 'targetOwnerRef']) {
        final authority = _AuthoritySource()
          ..value = {..._authorization(), key: 'opaque-owner-B'};
        final error = await _error(() async {
          final gate = _gate(_OwnerSource(), authority);
          return gate.readPreview(gate.selectForCurrentAccount(), (_) async {
            reads++;
            return _batch();
          });
        }());
        expect(error, isA<FinanceTransferUnavailable>());
      }
      ScopeService.setCurrentUserId(null);
      final owner = _OwnerSource()
        ..value = {
          ..._ready(),
          'scope': ScopeService.guestScope,
          'kind': 'guest',
        };
      expect(
        () => _gate(owner, _AuthoritySource()),
        throwsA(isA<FinanceTransferUnavailable>()),
      );
      expect(reads, 0);
    },
  );

  test(
    'explicit selection preserves fixed inputs and returns only authorized rows',
    () async {
      final gate = _gate(_OwnerSource(), _AuthoritySource());
      final selection = gate.selectForCurrentAccount();
      var reads = 0;
      final preview = await gate.readPreview(selection, (actual) async {
        reads++;
        expect(identical(actual, selection), isTrue);
        expect(actual.sourceRef, 'opaque-source-1');
        expect(actual.targetOwnerRef, 'opaque-owner-A');
        expect(actual.operationId, 'synthetic-op-1');
        expect(actual.operationEpoch, 1);
        return _batch();
      });
      expect(reads, 1);
      expect(preview, [
        {'id': 'synthetic-entry-1', 'amount': 12.5},
      ]);
      expect(() => preview.add({}), throwsUnsupportedError);
      expect(() => preview.single['amount'] = 999, throwsUnsupportedError);
    },
  );

  test(
    'another gate selection is denied even with equal source metadata',
    () async {
      final owner = _OwnerSource();
      final authority = _AuthoritySource();
      final first = _gate(owner, authority);
      final next = _gate(owner, authority);
      var reads = 0;
      final error = await _error(
        next.readPreview(first.selectForCurrentAccount(), (_) async {
          reads++;
          return _batch();
        }),
      );
      expect(error, isA<FinanceTransferUnavailable>());
      expect(reads, 0);
    },
  );

  test(
    'source proof operation or authority changes revoke selection before read',
    () async {
      final changes = <String, Object?>{
        'sourceRef': 'opaque-source-2',
        'proofId': 'synthetic-proof-2',
        'proofRevision': 2,
        'authorityRevision': 2,
        'operationId': 'synthetic-op-2',
        'operationEpoch': 2,
      };
      var reads = 0;
      for (final change in changes.entries) {
        final authority = _AuthoritySource();
        final gate = _gate(_OwnerSource(), authority);
        final selected = gate.selectForCurrentAccount();
        authority.value = {..._authorization(), change.key: change.value};
        expect(
          await _error(
            gate.readPreview(selected, (_) async {
              reads++;
              return _batch();
            }),
          ),
          isA<FinanceTransferUnavailable>(),
        );
      }
      expect(reads, 0);
    },
  );

  test('revocation during a preview await discards the whole result', () async {
    final authority = _AuthoritySource();
    final gate = _gate(_OwnerSource(), authority);
    final selected = gate.selectForCurrentAccount();
    final entered = Completer<void>();
    final release = Completer<void>();
    var reads = 0;
    Object? exposed;
    final outcome = _error(
      gate
          .readPreview(selected, (_) async {
            reads++;
            entered.complete();
            await release.future;
            return _batch();
          })
          .then<Object?>((value) {
            exposed = value;
            return value;
          }),
    );
    await entered.future;
    authority.value = null;
    release.complete();
    expect(await outcome, isA<FinanceTransferUnavailable>());
    expect(reads, 1); // A read happened; no zero-read claim after dispatch.
    expect(exposed, isNull);
  });

  test(
    'scope switch ABA and resolver-time transition cancel before preview',
    () async {
      var reads = 0;
      for (final aba in [false, true]) {
        ScopeService.setCurrentUserId('synthetic-A');
        final gate = _gate(_OwnerSource(), _AuthoritySource());
        final selected = gate.selectForCurrentAccount();
        ScopeService.setCurrentUserId('synthetic-B');
        if (aba) ScopeService.setCurrentUserId('synthetic-A');
        expect(
          await _error(
            gate.readPreview(selected, (_) async {
              reads++;
              return _batch();
            }),
          ),
          isA<BackupOperationCancelled>(),
        );
      }
      ScopeService.setCurrentUserId('synthetic-A');
      final authority = _AuthoritySource()
        ..onRead = () => ScopeService.setCurrentUserId('synthetic-B');
      expect(
        () => _gate(_OwnerSource(), authority),
        throwsA(isA<BackupOperationCancelled>()),
      );
      expect(reads, 0);
    },
  );

  test(
    'owner readiness errors are generic and lifetime wipe invalidates selection',
    () async {
      var reads = 0;
      // Regression: the old gate's fifth resolver read escaped its generic error
      // boundary through owner.ownerRef; no reader may run in either version.
      final changingOwner = _OwnerSource()..changeOnRead = 5;
      final captureError = await _error(() async {
        final changingGate = _gate(changingOwner, _AuthoritySource());
        return changingGate.readPreview(
          changingGate.selectForCurrentAccount(),
          (_) async {
            reads++;
            return _batch();
          },
        );
      }());
      expect(captureError, isA<FinanceTransferUnavailable>());
      expect(captureError.toString(), 'Finance transfer is unavailable');
      final owner = _OwnerSource();
      final gate = _gate(owner, _AuthoritySource());
      final selected = gate.selectForCurrentAccount();
      owner.value = {..._ready(), 'readinessRevision': 2};
      expect(
        await _error(
          gate.readPreview(selected, (_) async {
            reads++;
            return _batch();
          }),
        ),
        isA<FinanceTransferUnavailable>(),
      );
      final next = _gate(_OwnerSource(), _AuthoritySource());
      final nextSelection = next.selectForCurrentAccount();
      // Only the real revision fence is exercised; this callback deletes nothing.
      await BackupLifecycle.wipe(() async {});
      expect(
        await _error(
          next.readPreview(nextSelection, (_) async {
            reads++;
            return _batch();
          }),
        ),
        isA<BackupOperationCancelled>(),
      );
      expect(reads, 0);
    },
  );

  test(
    'mixed raw unclaimed foreign staged or forged-payload rows expose nothing',
    () async {
      final forgedPayload = FinanceStorageProjection.fromTrustedAdapter(
        storageKey: 'synthetic-row-key',
        recordId: 'synthetic-entry-1',
        payload: const {
          'id': 'synthetic-entry-1',
          'amount': 12.5,
          'ownerRef': 'opaque-owner-A',
          '_manualFinanceV1': {'scope': 'synthetic-A'},
        },
      );
      final denied = [
        _record(managed: false),
        _record(owner: 'unclaimed'),
        _record(owner: 'opaque-owner-B'),
        _record(state: 'staged'),
        forgedPayload,
      ];
      for (final row in denied) {
        final gate = _gate(_OwnerSource(), _AuthoritySource());
        Object? exposed;
        var reads = 0;
        final error = await _error(
          gate
              .readPreview(gate.selectForCurrentAccount(), (_) async {
                reads++;
                return _batch(records: [_record(), row]);
              })
              .then<Object?>((value) {
                exposed = value;
                return value;
              }),
        );
        expect(error, isA<FinanceTransferUnavailable>());
        expect(error.toString(), 'Finance transfer is unavailable');
        expect(exposed, isNull);
        expect(reads, 1);
        expect(row.payload['amount'], 12.5);
      }
    },
  );

  test(
    'wrong source proof or operation batch never becomes the selected preview',
    () async {
      final batches = [
        _batch(sourceRef: 'opaque-source-2'),
        _batch(proofId: 'synthetic-proof-2'),
        _batch(proofRevision: 2),
        _batch(operationId: 'synthetic-op-2'),
        _batch(operationEpoch: 2),
      ];
      for (final batch in batches) {
        final gate = _gate(_OwnerSource(), _AuthoritySource());
        Object? exposed;
        final error = await _error(
          gate
              .readPreview(gate.selectForCurrentAccount(), (_) async => batch)
              .then<Object?>((value) {
                exposed = value;
                return value;
              }),
        );
        expect(error, isA<FinanceTransferUnavailable>());
        expect(exposed, isNull);
      }
    },
  );

  test(
    'reader exception has no private details or successful preview',
    () async {
      final gate = _gate(_OwnerSource(), _AuthoritySource());
      var reads = 0;
      Object? exposed;
      final error = await _error(
        gate
            .readPreview(gate.selectForCurrentAccount(), (_) async {
              reads++;
              throw StateError('synthetic-private-source-details');
            })
            .then<Object?>((value) {
              exposed = value;
              return value;
            }),
      );
      expect(error, isA<FinanceTransferUnavailable>());
      expect(error.toString(), 'Finance transfer is unavailable');
      expect(reads, 1);
      expect(exposed, isNull);
    },
  );
}
