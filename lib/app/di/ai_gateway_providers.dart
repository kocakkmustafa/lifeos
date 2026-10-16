import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/config/ai_config.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/brain/brain_providers.dart';

final aiGatewayClientProvider = Provider<AiGatewayClient>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  final url = Uri.tryParse(SupabaseConfig.supabaseUrl);
  return AiGatewayClient(
    enabled: AiConfig.gatewayEnabled && SupabaseConfig.isConfigured,
    endpoint: (url != null && url.scheme == 'https')
        ? url.replace(
            path: '/functions/v1/ai-gateway',
            query: null,
            fragment: null,
          )
        : Uri.https('gateway-disabled.invalid', '/'),
    publishableKey: SupabaseConfig.supabaseAnonKey,
    client: client,
    session: () {
      final current = SupabaseService.clientOrNull?.auth.currentSession;
      if (current == null ||
          current.expiresAt == null ||
          current.expiresAt! <= DateTime.now().millisecondsSinceEpoch ~/ 1000) {
        return null;
      }
      try {
        // Used to bind local consent; the server independently verifies the JWT.
        final claims = jsonDecode(
          utf8.decode(
            base64Url.decode(
              base64Url.normalize(current.accessToken.split('.')[1]),
            ),
          ),
        );
        final id = claims['session_id'];
        if (id is! String || id.isEmpty) return null;
        return AiGatewaySession(current.user.id, id, current.accessToken);
      } catch (_) {
        return null;
      }
    },
    epoch: () => ref.read(brainSessionProvider),
    isWiping: () =>
        BackupLifecycle.isWiping || !ref.read(brainSessionProvider).isCurrent,
  );
});
