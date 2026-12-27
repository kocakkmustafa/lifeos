import 'dart:async';
import 'dart:io';

import 'package:hive_ce/hive.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

/// YENİ-10 dilim 5: eşitleme hatası düz `app_meta`ya (`syncLogs`,
/// `lastSyncError`) ham `error.toString()` olarak yazılıyordu; istisna/sunucu
/// metni kişisel veri taşıyabilir. Artık yalnız bu SABİT, kısa kodlar yazılır.
///
/// Sınıflandırma TÜR (ve SQLSTATE/durum kodu gibi yapısal alan) üzerindendir;
/// hata metninden hiçbir değer kopyalanmaz.
const String kSyncErrNetwork = 'network';
const String kSyncErrTimeout = 'timeout';
const String kSyncErrAuth = 'auth';
const String kSyncErrForbidden = 'forbidden';
const String kSyncErrServer = 'server';
const String kSyncErrConflict = 'conflict';
const String kSyncErrStorage = 'storage';
const String kSyncErrContention = 'contention';
const String kSyncErrCrypto = 'crypto';
const String kSyncErrPlainPathClosed = 'plain_path_closed';
const String kSyncErrLegacy = 'legacy';

/// L2-123: the server knows a root key or encrypted data of the account that
/// this device does not hold; pairing or the recovery code is needed.
const String kSyncErrNeedsPairing = 'needs_pairing';

/// L2-123: this device holds another root key than the one the server knows.
const String kSyncErrRootConflict = 'root_conflict';

/// L2-124: the server refused a record under a root key that is no longer the
/// account's current one; this device needs the current root key first.
const String kSyncErrRootOutdated = 'root_outdated';

/// L2-130: only records too large for the server are left. Each stays on this
/// device and waits; the records behind it are sent.
const String kSyncErrRecordTooLarge = 'record_too_large';
const String kSyncErrUnknown = 'unknown';

/// Diskte kabul edilen kod kümesi (göç: bunun dışındaki ham metin `unknown`).
const Set<String> kSyncErrorCodes = {
  kSyncErrNetwork,
  kSyncErrTimeout,
  kSyncErrAuth,
  kSyncErrForbidden,
  kSyncErrServer,
  kSyncErrConflict,
  kSyncErrStorage,
  kSyncErrContention,
  kSyncErrCrypto,
  kSyncErrPlainPathClosed,
  kSyncErrLegacy,
  kSyncErrNeedsPairing,
  kSyncErrRootConflict,
  kSyncErrRootOutdated,
  kSyncErrRecordTooLarge,
  kSyncErrUnknown,
  // Kota yolu zaten sabit sözleşme kodu yazar (sync_quota.dart).
  'sync_quota_exceeded',
};

/// [error] → sabit kod. Metne bakmaz; bilinmeyen tür → `unknown`.
String classifySyncError(Object error) {
  if (error is TimeoutException) return kSyncErrTimeout;
  if (error is SocketException ||
      error is HandshakeException ||
      error is AuthRetryableFetchException) {
    return kSyncErrNetwork;
  }
  if (error is AuthException) {
    return error.statusCode == '403' ? kSyncErrForbidden : kSyncErrAuth;
  }
  if (error is PostgrestException) return _postgrest(error.code);
  if (error is SyncServerRefused) return _postgrest(error.code);
  if (error is EncryptedSyncContentionException) return kSyncErrContention;
  if (error is SyncRootNeedsPairing) return kSyncErrNeedsPairing;
  if (error is SyncRootConflict) return kSyncErrRootConflict;
  if (error is SyncRootAnswerUnclear) return kSyncErrServer;
  if (error is EncryptedSyncRowException ||
      error is EncryptedSyncPageException ||
      error is SyncEnvelopeException ||
      error is SyncKeyUnavailableException) {
    return kSyncErrCrypto;
  }
  if (error is FileSystemException || error is HiveError) {
    return kSyncErrStorage;
  }
  return kSyncErrUnknown;
}

String _postgrest(String? code) {
  if (code == null || code.isEmpty) return kSyncErrServer;
  // LS401: the sign-in was ended or is not one the encrypted sync accepts.
  if (code == '401' ||
      code == 'PGRST301' ||
      code == 'PGRST302' ||
      code == 'LS401') {
    return kSyncErrAuth;
  }
  if (code == 'LR004') return kSyncErrRootOutdated;
  if (code == '403' || code == '42501') return kSyncErrForbidden;
  if (code == '408' || code == '57014') return kSyncErrTimeout;
  if (code == '409' ||
      code == '40001' ||
      code == '40P01' ||
      code.startsWith('23')) {
    return kSyncErrConflict;
  }
  return kSyncErrServer;
}
