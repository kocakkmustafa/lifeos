// L2-124: a pairing server in memory with the rules of sync_pairing_sessions,
// version 2 (20261224100000): commitment first, then answer, reveal that fits
// the commitment, approve, consume; every step once and only while the row is
// live; one account sees only its own rows. The same rules with parallel
// sessions on a real database: tool/tests/test_sync_root_and_pairing.py.
import 'dart:convert';

import 'package:crypto/crypto.dart' as hashes;
import 'package:lifeos/core/sync/sync_pairing.dart';

class FakePairingServer implements SyncPairingServer {
  FakePairingServer(this.clock, {this.caller = 'user-a'});

  final DateTime Function() clock;
  final Map<String, Map<String, Object?>> rows = {};

  /// The account the requests come from (row level security).
  String caller;
  int _next = 0;

  /// Lets a test change what the server answers.
  Map<String, Object?> Function(Map<String, Object?> row)? onRead;

  /// Runs when a step reaches the server, before its rules.
  void Function(String step)? onWrite;

  /// Writes a row the way the server would store it (no rules), for rows a
  /// test needs directly, such as one of version 1.
  Map<String, Object?> put(Map<String, Object?> values) {
    final now = clock().toUtc();
    final id = values['id'] as String? ?? 'session-${++_next}';
    return rows[id] = {
      'id': id,
      'user_id': caller,
      'pairing_version': 2,
      'requester_device_id': 'new-phone',
      'requester_commitment_b64': null,
      'requester_public_key_b64': null,
      'requester_key_digest_b64': null,
      'created_at': now.toIso8601String(),
      'expires_at': now.add(const Duration(minutes: 10)).toIso8601String(),
      'approver_device_id': null,
      'approver_public_key_b64': null,
      'answered_at': null,
      'approved_wrapper_b64': null,
      'approved_at': null,
      'consumed_at': null,
      ...values,
    };
  }

  @override
  Future<PairingSessionRow> create({
    required String userId,
    required String requesterDeviceId,
    required String commitmentB64,
  }) async {
    onWrite?.call('create');
    if (userId != caller) throw StateError('row level security');
    return PairingSessionRow.fromRow(
      put({
        'requester_device_id': requesterDeviceId,
        'requester_commitment_b64': commitmentB64,
      }),
    );
  }

  @override
  Future<PairingSessionRow?> read(String id) async {
    final row = rows[id];
    if (row == null || row['user_id'] != caller) return null;
    return PairingSessionRow.fromRow(
      onRead == null ? row : onRead!(Map.of(row)),
    );
  }

  @override
  Future<List<PairingSessionRow>> openRequests(String userId) async => [
    for (final row in rows.values)
      if (row['user_id'] == caller &&
          row['user_id'] == userId &&
          row['answered_at'] == null &&
          row['consumed_at'] == null)
        PairingSessionRow.fromRow(onRead == null ? row : onRead!(Map.of(row))),
  ];

  Map<String, Object?>? _live(String id) {
    final row = rows[id];
    if (row == null || row['user_id'] != caller) return null;
    if (row['pairing_version'] != 2) return null;
    if (row['consumed_at'] != null) return null;
    if (!clock().isBefore(DateTime.parse(row['expires_at']! as String))) {
      return null;
    }
    return row;
  }

  String get _now => clock().toUtc().toIso8601String();

  @override
  Future<bool> answer({
    required String id,
    required String approverDeviceId,
    required String approverPublicKeyB64,
  }) async {
    onWrite?.call('answer');
    final row = _live(id);
    if (row == null || row['answered_at'] != null) return false;
    if (approverDeviceId == row['requester_device_id']) return false;
    row
      ..['approver_device_id'] = approverDeviceId
      ..['approver_public_key_b64'] = approverPublicKeyB64
      ..['answered_at'] = _now;
    return true;
  }

  @override
  Future<bool> reveal({
    required String id,
    required String approverPublicKeyB64,
    required String publicKeyB64,
    required String digestB64,
  }) async {
    onWrite?.call('reveal');
    final row = _live(id);
    if (row == null || row['answered_at'] == null) return false;
    if (row['approver_public_key_b64'] != approverPublicKeyB64) return false;
    if (row['requester_public_key_b64'] != null) return false;
    final commitment = pairingCommitment(
      userId: row['user_id']! as String,
      requesterPublicKeyB64: publicKeyB64,
    );
    final digest = base64Url
        .encode(
          hashes.sha256
              .convert(base64Url.decode(base64Url.normalize(publicKeyB64)))
              .bytes,
        )
        .replaceAll('=', '');
    if (commitment != row['requester_commitment_b64'] || digest != digestB64) {
      throw StateError('LR003');
    }
    row
      ..['requester_public_key_b64'] = publicKeyB64
      ..['requester_key_digest_b64'] = digestB64;
    return true;
  }

  @override
  Future<bool> approve({required String id, required String sealedB64}) async {
    onWrite?.call('approve');
    final row = _live(id);
    if (row == null || row['requester_public_key_b64'] == null) return false;
    if (row['approved_at'] != null) return false;
    row
      ..['approved_wrapper_b64'] = sealedB64
      ..['approved_at'] = _now;
    return true;
  }

  @override
  Future<bool> consume(String id) async {
    onWrite?.call('consume');
    final row = _live(id);
    if (row == null || row['approved_at'] == null) return false;
    row
      ..['consumed_at'] = _now
      ..['approved_wrapper_b64'] = null;
    return true;
  }
}
