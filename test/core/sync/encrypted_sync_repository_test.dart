import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';

void main() {
  final algorithm = AesGcm.with256bits();
  Future<SecretKey> newKey() => algorithm.newSecretKey();

  SyncRecordContext ctx({
    String userId = 'user-1',
    String recordType = 'entry',
    String id = 'entry-1',
    int schemaVersion = 1,
    int keyVersion = 1,
    DateTime? updatedAt,
  }) {
    return SyncRecordContext(
      userId: userId,
      recordType: recordType,
      id: id,
      schemaVersion: schemaVersion,
      keyVersion: keyVersion,
      updatedAt: updatedAt ?? DateTime.utc(2026, 8, 19, 12, 0, 0),
    );
  }

  const payload = <String, dynamic>{'valueNum': 42.5, 'note': 'kahve'};

  group('encrypted sync replacement update row', () {
    EncryptedSyncCandidate candidate(Map<String, dynamic> row) {
      return EncryptedSyncCandidate(
        row: row,
        version: EncryptedSyncVersion(
          updatedAt: DateTime.utc(2026, 8, 28),
          deviceId: 'device-a',
          payload: const <String, dynamic>{'id': 'plan-1'},
        ),
      );
    }

    test('newer live replacement explicitly clears a prior deleted_at', () {
      final update = encryptedSyncReplacementUpdateRow(
        candidate(<String, dynamic>{
          'id': 'plan-1',
          'user_id': 'user-1',
          'record_type': 'plan',
        }),
      );

      expect(update.containsKey('deleted_at'), isTrue);
      expect(update['deleted_at'], isNull);
    });

    test('tombstone replacement preserves its authored deletion instant', () {
      const deletedAt = '2026-08-28T00:00:00.000Z';
      final update = encryptedSyncReplacementUpdateRow(
        candidate(<String, dynamic>{
          'id': 'plan-1',
          'user_id': 'user-1',
          'record_type': 'tombstone',
          'deleted_at': deletedAt,
        }),
      );

      expect(update['deleted_at'], deletedAt);
    });
  });

  group('EncryptedSyncRowCodec.toRow', () {
    test('produces the exact encrypted_sync_records column shape', () async {
      final key = await newKey();
      final row = await EncryptedSyncRowCodec.toRow(
        payload: payload,
        key: key,
        context: ctx(),
        deviceId: 'device-a',
      );
      expect(row.keys.toSet(), {
        'id', 'user_id', 'record_type', 'schema_version', 'key_version',
        'nonce_b64', 'ciphertext_b64', 'content_hash', 'device_id',
        'updated_at',
      });
      expect(row['id'], 'entry-1');
      expect(row['user_id'], 'user-1');
      expect(row['record_type'], 'entry');
      expect(row['schema_version'], 1);
      expect(row['key_version'], 1);
      expect(row['device_id'], 'device-a');
      expect(row['updated_at'], '2026-08-19T12:00:00.000Z');
      expect(row['nonce_b64'], isA<String>());
      expect(row['ciphertext_b64'], isA<String>());
      expect(row['content_hash'], SyncEnvelope.hashPayload(payload));
    });

    test('two calls for the same payload produce different ciphertext (fresh nonce)', () async {
      final key = await newKey();
      final a = await EncryptedSyncRowCodec.toRow(payload: payload, key: key, context: ctx(), deviceId: 'd');
      final b = await EncryptedSyncRowCodec.toRow(payload: payload, key: key, context: ctx(), deviceId: 'd');
      expect(a['ciphertext_b64'], isNot(equals(b['ciphertext_b64'])));
    });
  });

  group('EncryptedSyncRowCodec.fromRow round-trip', () {
    test('decrypts a row back to the original payload + metadata', () async {
      final key = await newKey();
      final context = ctx();
      final row = await EncryptedSyncRowCodec.toRow(
        payload: payload,
        key: key,
        context: context,
        deviceId: 'device-a',
      );

      final decrypted = await EncryptedSyncRowCodec.fromRow(
        row: row,
        keyResolver: (userId, version) async => key,
      );

      expect(decrypted.payload, equals(payload));
      expect(decrypted.meta.id, 'entry-1');
      expect(decrypted.meta.recordType, 'entry');
      expect(decrypted.meta.schemaVersion, 1);
      expect(decrypted.meta.deviceId, 'device-a');
      expect(decrypted.meta.updatedAt, DateTime.utc(2026, 8, 19, 12, 0, 0));
      expect(decrypted.meta.deletedAt, isNull);
    });

    test('carries deleted_at through when present', () async {
      final key = await newKey();
      final row = await EncryptedSyncRowCodec.toRow(
        payload: payload,
        key: key,
        context: ctx(),
        deviceId: 'device-a',
      );
      row['deleted_at'] = '2026-08-19T13:00:00.000Z';

      final decrypted = await EncryptedSyncRowCodec.fromRow(
        row: row,
        keyResolver: (userId, version) async => key,
      );
      expect(decrypted.meta.deletedAt, DateTime.utc(2026, 8, 19, 13, 0, 0));
    });

    test('asks the key resolver for the ROW\'s own key_version, not a fixed one', () async {
      final keyV1 = await newKey();
      final keyV2 = await newKey();
      final row = await EncryptedSyncRowCodec.toRow(
        payload: payload,
        key: keyV2,
        context: ctx(keyVersion: 2),
        deviceId: 'device-a',
      );

      int? requestedVersion;
      final decrypted = await EncryptedSyncRowCodec.fromRow(
        row: row,
        keyResolver: (userId, version) async {
          requestedVersion = version;
          return version == 2 ? keyV2 : keyV1;
        },
      );

      expect(requestedVersion, 2);
      expect(decrypted.payload, equals(payload));
    });
  });

  group('EncryptedSyncRowCodec.fromRow failure handling', () {
    test('throws EncryptedSyncRowException for a corrupted row instead of crashing', () async {
      final key = await newKey();
      final row = await EncryptedSyncRowCodec.toRow(
        payload: payload,
        key: key,
        context: ctx(),
        deviceId: 'device-a',
      );
      row['ciphertext_b64'] = 'corrupted-not-matching-tag==';

      expect(
        () => EncryptedSyncRowCodec.fromRow(
          row: row,
          keyResolver: (userId, version) async => key,
        ),
        throwsA(isA<EncryptedSyncRowException>()),
      );
    });

    test('throws when the key resolver cannot supply a key for this row\'s version', () async {
      final key = await newKey();
      final row = await EncryptedSyncRowCodec.toRow(
        payload: payload,
        key: key,
        context: ctx(),
        deviceId: 'device-a',
      );

      expect(
        () => EncryptedSyncRowCodec.fromRow(
          row: row,
          keyResolver: (userId, version) async {
            throw StateError('no key for version $version');
          },
        ),
        throwsA(isA<EncryptedSyncRowException>()),
      );
    });

    test('throws a clear error when a required column is missing from the row', () async {
      final key = await newKey();
      final row = await EncryptedSyncRowCodec.toRow(
        payload: payload,
        key: key,
        context: ctx(),
        deviceId: 'device-a',
      );
      row.remove('nonce_b64');

      expect(
        () => EncryptedSyncRowCodec.fromRow(
          row: row,
          keyResolver: (userId, version) async => key,
        ),
        throwsA(isA<EncryptedSyncRowException>()),
      );
    });
  });
}
