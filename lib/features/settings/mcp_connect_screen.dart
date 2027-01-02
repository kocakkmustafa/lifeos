import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/domain/consent/data_destinations.dart';

import 'package:lifeos/features/settings/mcp_authorize_screen.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart' hide LifeDomain;
import 'package:lifeos/shared/widgets/data_destination_text.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// K6-A — "AI istemcine bağla": the address to give an AI app, the
/// connections of this account, revoke, and the access log. L2-167: access is
/// given only by approving a client's request (`McpAuthorizeScreen`); the old
/// key of 7 to 90 days made here is gone.
class McpConnectScreen extends ConsumerStatefulWidget {
  const McpConnectScreen({super.key});

  @override
  ConsumerState<McpConnectScreen> createState() => _McpConnectScreenState();
}

class _McpConnectScreenState extends ConsumerState<McpConnectScreen> {
  String _categoryName(AppLocalizations l10n, McpCategory c) => switch (c) {
    McpCategory.health => l10n.settingsDomainHealth,
    McpCategory.finance => l10n.settingsDomainFinance,
    McpCategory.relationships => l10n.settingsMemoryCategoryRelationships,
    McpCategory.education => l10n.settingsDomainEducation,
    McpCategory.life => l10n.settingsDomainLife,
  };

  Future<void> _showLog(McpTokenRecord record) async {
    final l10n = AppLocalizations.of(context)!;
    final entries = await ref
        .read(mcpConnectServiceProvider)
        .remote
        .accessLog(record.tokenId);
    if (!mounted) return;
    final time = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).add_Hm();
    await showModalBottomSheet<void>(
      context: context,
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            Text(l10n.mcpAccessLog, style: LifeType.h2(context)),
            const SizedBox(height: 12),
            if (entries.isEmpty) Text(l10n.mcpAccessLogEmpty),
            for (final e in entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.mcpAccessEntry(e.tool, e.category ?? '—', e.itemCount),
                ),
                subtitle: Text(time.format(e.at.toLocal())),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final resource = ref.watch(mcpResourceProvider);
    final tokens = ref.watch(mcpTokensProvider).value ?? const [];
    final now = DateTime.now();
    final date = DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    );

    final p = LifePalette.of(context);
    Widget label(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Semantics(
        header: true,
        child: Text(
          LifeType.upperOf(context, text),
          style: LifeType.label(context),
        ),
      ),
    );

    return LifeScreenScaffold(
      title: l10n.mcpSettingsTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(l10n.mcpIntro, style: LifeType.body(context)),
          const SizedBox(height: 20),
          if (tokens.isNotEmpty) ...[
            label(l10n.mcpConnections),
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  for (final (i, t) in tokens.reversed.indexed)
                    LifeRow(
                      key: ValueKey('mcp-token-${t.tokenId}'),
                      title: t.label,
                      subtitle: [
                        t.categories
                            .map((c) => _categoryName(l10n, c))
                            .join(', '),
                        // L2-169: ended here, not yet heard by the server.
                        if (t.revokePending)
                          l10n.mcpRevokeWaiting
                        else if (t.isActive(now))
                          l10n.mcpExpires(date.format(t.expiresAt))
                        else
                          l10n.mcpRevoked,
                      ].join(' · '),
                      divider: i < tokens.length - 1,
                      onTap: () => _showLog(t),
                      trailingBelowWhenNarrow: true,
                      trailing: t.revokedAt == null
                          ? TextButton(
                              style: TextButton.styleFrom(
                                minimumSize: const Size(
                                  kLifeTouchTarget,
                                  kLifeTouchTarget,
                                ),
                                foregroundColor: p.danger,
                              ),
                              onPressed: () async {
                                final messenger = ScaffoldMessenger.of(context);
                                final sent = await ref
                                    .read(mcpConnectServiceProvider)
                                    .revoke(t.tokenId);
                                ref.invalidate(mcpTokensProvider);
                                // Said as it is: ended here, the server
                                // hears it once the phone is online.
                                if (sent) {
                                  messenger.settle((
                                    Matter.connection,
                                    t.tokenId,
                                  ));
                                } else {
                                  messenger.showSnackBar(
                                    stayingSnackBar(
                                      l10n.mcpRevokeWaiting,
                                      matter: (Matter.connection, t.tokenId),
                                    ),
                                  );
                                }
                              },
                              child: Text(
                                l10n.mcpRevoke,
                                style: LifeType.body(context),
                              ),
                            )
                          : null,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
          // L2-167: no key is made here any more. The person gives this
          // address to the AI app; the app asks here for each approval.
          if (resource != null) ...[
            label(l10n.mcpServerAddress),
            Text(
              resource,
              key: const ValueKey('mcp-server-address'),
              style: LifeType.caption(context),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const ValueKey('mcp-server-address-copy'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(kLifeTouchTarget, kLifeTouchTarget),
                ),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await Clipboard.setData(ClipboardData(text: resource));
                  messenger.showSnackBar(
                    SnackBar(content: Text(l10n.mcpCopied)),
                  );
                },
                child: Text(l10n.mcpCopy, style: LifeType.body(context)),
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.mcpServerAddressHint, style: LifeType.caption(context)),
          ],
          const SizedBox(height: 8),
          // L2-177: where the summary goes, from the one table of places.
          Text(
            dataFlowLine(l10n, DataFlow.externalAccess),
            key: const ValueKey('mcp-destination'),
            style: LifeType.caption(context),
          ),
        ],
      ),
    );
  }
}
