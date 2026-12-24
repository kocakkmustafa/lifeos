import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';

/// L2-167: [McpRemote] through the account's own session: the functions of
/// `supabase/migrations/20261223130000_mcp_code_grant.sql` and
/// `20261224700000_mcp_client_lookup.sql`. Every call needs the session of
/// [accountId]; another or no session sends nothing.
class SupabaseMcpRemote implements McpRemote {
  const SupabaseMcpRemote(this.client, this.accountId);

  final SupabaseClient? Function() client;
  final String? Function() accountId;

  static const _timeout = Duration(seconds: 15);

  SupabaseClient _session() {
    final c = client();
    final user = c?.auth.currentUser;
    final account = accountId();
    if (c == null ||
        user == null ||
        user.isAnonymous ||
        account == null ||
        user.id != account) {
      throw const McpUnavailable();
    }
    return c;
  }

  Future<T> _call<T>(String name, Map<String, Object?> params) async {
    final c = _session();
    try {
      return await c.rpc<T>(name, params: params).timeout(_timeout);
    } on PostgrestException catch (e) {
      // The server's words for a missing or withdrawn consent.
      if (e.message.contains('consent_required')) {
        throw const McpConsentRequired();
      }
      rethrow;
    }
  }

  @override
  bool get available => client() != null;

  @override
  Future<String?> clientName({
    required String clientId,
    required String redirectUri,
  }) async {
    final name = await _call<Object?>('mcp_client_lookup', {
      'p_client_id': clientId,
      'p_redirect_uri': redirectUri,
    });
    return name is String && name.isNotEmpty ? name : null;
  }

  @override
  Future<void> authorize({
    required McpAuthorizeRequest request,
    required McpTokenRecord record,
    required String codeSha256,
    required String keySha256,
    required String wrappedKey,
    required McpEnvelope envelope,
  }) => _call<void>('mcp_authorize', {
    'p_client_id': request.clientId,
    'p_redirect_uri': request.redirectUri.toString(),
    'p_resource': request.resource,
    'p_categories': [for (final c in record.categories) c.name]..sort(),
    'p_code_challenge': request.codeChallenge,
    'p_challenge_method': 'S256',
    'p_code_sha256': codeSha256,
    'p_token_id': record.tokenId,
    'p_key_sha256': keySha256,
    'p_wrapped_key': wrappedKey,
    'p_nonce': envelope.nonceB64,
    'p_ciphertext': envelope.ciphertextB64,
  });

  @override
  Future<void> refresh({
    required String tokenId,
    required Set<McpCategory> categories,
    required McpEnvelope envelope,
  }) => _call<void>('mcp_refresh', {
    'p_token_id': tokenId,
    'p_categories': [for (final c in categories) c.name]..sort(),
    'p_nonce': envelope.nonceB64,
    'p_ciphertext': envelope.ciphertextB64,
  });

  @override
  Future<void> revoke(String tokenId) =>
      _call<void>('mcp_revoke', {'p_token_id': tokenId});

  @override
  Future<List<McpAccessEntry>> accessLog(String tokenId) async {
    final rows = await _call<List<dynamic>>('mcp_access_log', {
      'p_token_id': tokenId,
    });
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        McpAccessEntry(
          at: DateTime.parse(r['at'] as String),
          tool: r['tool'] as String,
          category: r['category'] as String?,
          itemCount: (r['item_count'] as num).toInt(),
        ),
    ];
  }
}
