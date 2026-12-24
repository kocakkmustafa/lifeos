import 'package:flutter_riverpod/misc.dart';

import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/features/settings/data/supabase_mcp_remote.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';

/// L2-167: the server side of external access, bound at the start
/// (`lib/main.dart`). With the release switch off (the default) nothing is
/// sent anywhere; [enabled] only for tests.
Override mcpRemoteOverride({bool enabled = McpConfig.enabled}) =>
    mcpRemoteProvider.overrideWith(
      (ref) => enabled
          ? SupabaseMcpRemote(
              () => SupabaseService.clientOrNull,
              () => ref.read(consentAccountIdProvider),
            )
          : const DisabledMcpRemote(),
    );
