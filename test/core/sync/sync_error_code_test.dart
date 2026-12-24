// YENİ-10 dilim 5 (b): eşitleme hatası → sabit kod; tür/yapısal alan üzerinden,
// metinden değer kopyalanmaz.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';

void main() {
  const probe = 'KISISEL_PROBE_ILETI';

  final table = <String, Object>{
    'timeout': TimeoutException(probe),
    'network socket': const SocketException(probe),
    'network tls': const HandshakeException(probe),
    'network auth fetch': AuthRetryableFetchException(message: probe),
    'auth 401': const AuthException(probe, statusCode: '401'),
    'auth no status': const AuthException(probe),
    'forbidden auth 403': const AuthException(probe, statusCode: '403'),
    'auth pgrst301': const PostgrestException(message: probe, code: 'PGRST301'),
    'auth ended sign-in': const PostgrestException(
      message: probe,
      code: 'LS401',
    ),
    'root outdated': const PostgrestException(message: probe, code: 'LR004'),
    'forbidden 42501': const PostgrestException(message: probe, code: '42501'),
    'forbidden 403': const PostgrestException(message: probe, code: '403'),
    'conflict 23505': const PostgrestException(message: probe, code: '23505'),
    'conflict 409': const PostgrestException(message: probe, code: '409'),
    'conflict 40001': const PostgrestException(message: probe, code: '40001'),
    'timeout 57014': const PostgrestException(message: probe, code: '57014'),
    'server 500': const PostgrestException(message: probe, code: '500'),
    'server no code': const PostgrestException(message: probe),
    'contention': const EncryptedSyncContentionException(probe),
    'crypto row': const EncryptedSyncRowException(probe),
    'crypto page': const EncryptedSyncPageException(probe),
    'crypto envelope': const SyncEnvelopeException(probe),
    'crypto key': const SyncKeyUnavailableException(),
    'storage fs': const FileSystemException(probe),
    'storage hive': HiveError(probe),
    'unknown state': StateError(probe),
    'unknown string': probe,
  };
  final expected = <String, String>{
    'timeout': kSyncErrTimeout,
    'network socket': kSyncErrNetwork,
    'network tls': kSyncErrNetwork,
    'network auth fetch': kSyncErrNetwork,
    'auth 401': kSyncErrAuth,
    'auth no status': kSyncErrAuth,
    'forbidden auth 403': kSyncErrForbidden,
    'auth pgrst301': kSyncErrAuth,
    'auth ended sign-in': kSyncErrAuth,
    'root outdated': kSyncErrRootOutdated,
    'forbidden 42501': kSyncErrForbidden,
    'forbidden 403': kSyncErrForbidden,
    'conflict 23505': kSyncErrConflict,
    'conflict 409': kSyncErrConflict,
    'conflict 40001': kSyncErrConflict,
    'timeout 57014': kSyncErrTimeout,
    'server 500': kSyncErrServer,
    'server no code': kSyncErrServer,
    'contention': kSyncErrContention,
    'crypto row': kSyncErrCrypto,
    'crypto page': kSyncErrCrypto,
    'crypto envelope': kSyncErrCrypto,
    'crypto key': kSyncErrCrypto,
    'storage fs': kSyncErrStorage,
    'storage hive': kSyncErrStorage,
    'unknown state': kSyncErrUnknown,
    'unknown string': kSyncErrUnknown,
  };

  test('her tür beklenen kodu verir; bilinmeyen unknown', () {
    expect(table.keys.toSet(), expected.keys.toSet());
    for (final e in table.entries) {
      expect(classifySyncError(e.value), expected[e.key], reason: e.key);
    }
  });

  test('kod sabit kümeden gelir ve iletiden hiçbir şey taşımaz', () {
    for (final e in table.entries) {
      final code = classifySyncError(e.value);
      expect(kSyncErrorCodes, contains(code), reason: e.key);
      expect(code, isNot(contains('PROBE')), reason: e.key);
      expect(code.length, lessThan(24));
    }
  });
}
