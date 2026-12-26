import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/features/settings/data/supabase_mcp_remote.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';

/// L2-167: the server side of external access, bound at the start through
/// `consentOverrides` (`lib/main.dart`). With the release switch off (the
/// default) nothing is sent anywhere. [enabled] and [client] only for tests.
Override mcpRemoteOverride({
  bool enabled = McpConfig.enabled,
  SupabaseClient? Function() client = _appClient,
}) => mcpRemoteProvider.overrideWith(
  (ref) => enabled
      ? SupabaseMcpRemote(client, () => ref.read(consentAccountIdProvider))
      : const DisabledMcpRemote(),
);

SupabaseClient? _appClient() => SupabaseService.clientOrNull;

/// L2-168: at start, the keys of external connections that ended leave the
/// device (`lib/main.dart`). Not awaited: the start does not wait for the key
/// store, and a failure is tried again before the next list.
Future<void> dropEndedMcpKeysAtStart(ProviderContainer container) => container
    .read(mcpConnectServiceProvider)
    .dropEndedKeys()
    .then<void>((_) {}, onError: (Object _) {});

/// L2-169: revocations that could not reach the server are sent again for the
/// account that made them: when an account is signed in (at start too) and
/// each time the app comes back. Another account's wait for it
/// ([McpConnectService.sendPendingRevokes]).
void bindPendingMcpRevokes(ProviderContainer container) {
  void send() => unawaited(
    container
        .read(mcpConnectServiceProvider)
        .sendPendingRevokes()
        .then<void>(
          (_) => container.invalidate(mcpTokensProvider),
          onError: (Object _) {},
        ),
  );
  container.listen<String?>(consentAccountIdProvider, (_, id) {
    if (id != null) send();
  }, fireImmediately: true);
  unbindPendingMcpRevokes();
  _pendingRevokesOnResume = AppLifecycleListener(onResume: send);
}

/// Ends the resume half of [bindPendingMcpRevokes]; for tests.
void unbindPendingMcpRevokes() {
  _pendingRevokesOnResume?.dispose();
  _pendingRevokesOnResume = null;
}

AppLifecycleListener? _pendingRevokesOnResume;
