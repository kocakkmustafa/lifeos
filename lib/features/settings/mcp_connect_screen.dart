import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/domain/consent/data_destinations.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart' hide LifeDomain;
import 'package:lifeos/shared/widgets/data_destination_text.dart';

/// K6-A — "AI istemcine bağla" (Gümüş Erik, tuval Ben7): kategori seç, süre
/// seç, rızayı oku, tokenı bir kez gör; bağlantıları iptal et ve erişim
/// günlüğünü gör. Bağlantı adı alanı token üretiminin parçasıdır, kalır.
class McpConnectScreen extends ConsumerStatefulWidget {
  const McpConnectScreen({super.key});

  @override
  ConsumerState<McpConnectScreen> createState() => _McpConnectScreenState();
}

class _McpConnectScreenState extends ConsumerState<McpConnectScreen> {
  final _label = TextEditingController();
  final Set<McpCategory> _chosen = {};
  int _days = 30;
  bool _busy = false;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  String _categoryName(AppLocalizations l10n, McpCategory c) => switch (c) {
    McpCategory.health => l10n.settingsDomainHealth,
    McpCategory.finance => l10n.settingsDomainFinance,
    McpCategory.relationships => l10n.settingsMemoryCategoryRelationships,
    McpCategory.education => l10n.settingsDomainEducation,
    McpCategory.life => l10n.settingsDomainLife,
  };

  Future<Map<String, Object?>> _snapshot(Set<McpCategory> scope) async {
    final view = await ref.read(brainCrossMetricInsightsProvider.future);
    return buildMcpSnapshot(
      categories: scope,
      byKindDay: view.byKindDay,
      domains: view.domains,
      labels: view.labels,
      insights: view.insights,
      now: DateTime.now(),
    );
  }

  Future<void> _connect(Set<String> enabledSensitive) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    if (_chosen.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.mcpNoCategory)));
      return;
    }
    setState(() => _busy = true);
    try {
      final token = await ref
          .read(mcpConnectServiceProvider)
          .connect(
            label: _label.text,
            categories: _chosen,
            days: _days,
            enabledSensitive: enabledSensitive,
            snapshot: _snapshot,
          );
      ref.invalidate(mcpTokensProvider);
      if (!mounted) return;
      await _showTokenOnce(token);
    } on McpConsentRequired {
      // L2-177: without the external access consent nothing went to the
      // server; the way leads to the consent center, not to "unavailable".
      if (!mounted) return;
      final router = GoRouter.of(context);
      messenger.showSnackBar(
        SnackBar(
          key: const ValueKey('mcp-consent-needed'),
          content: Text(l10n.mcpConsentNeeded),
          action: SnackBarAction(
            label: l10n.consentCardOpen,
            onPressed: () => router.push(consentCenterPath),
          ),
        ),
      );
    } on McpUnavailable {
      messenger.showSnackBar(SnackBar(content: Text(l10n.mcpUnavailable)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showTokenOnce(String token) => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final l10n = AppLocalizations.of(dialogContext)!;
      return AlertDialog(
        title: Text(l10n.mcpTokenOnceTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.mcpTokenOnceBody),
            const SizedBox(height: 12),
            SelectableText(
              token,
              key: const ValueKey('mcp-token-once'),
              // Platform yazı tipi + tablo rakamları (tipografi kuralı).
              style: LifeType.caption(
                dialogContext,
              ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: token));
              if (dialogContext.mounted) {
                ScaffoldMessenger.of(
                  dialogContext,
                ).showSnackBar(SnackBar(content: Text(l10n.mcpCopied)));
              }
            },
            child: Text(l10n.mcpCopy),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.mcpDone),
          ),
        ],
      );
    },
  );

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
    final enabledSensitive =
        ref.watch(memoryCategoryPreferencesProvider).value ?? const {};
    final allowed = allowedMcpCategories(enabledSensitive);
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
                        t.isActive(now)
                            ? l10n.mcpExpires(date.format(t.expiresAt))
                            : l10n.mcpRevoked,
                      ].join(' · '),
                      divider: i < tokens.length - 1,
                      onTap: () => _showLog(t),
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
                                await ref
                                    .read(mcpConnectServiceProvider)
                                    .revoke(t.tokenId);
                                ref.invalidate(mcpTokensProvider);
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
          TextField(
            controller: _label,
            style: LifeType.body(context),
            decoration: InputDecoration(labelText: l10n.mcpLabelField),
          ),
          const SizedBox(height: 16),
          label(l10n.mcpCategoriesLabel),
          Wrap(
            spacing: 8,
            children: [
              for (final c in McpCategory.values)
                Tooltip(
                  message: allowed.contains(c) ? '' : l10n.mcpCategoryOffHint,
                  child: LifeChip(
                    key: ValueKey('mcp-category-${c.name}'),
                    label: _categoryName(l10n, c),
                    selected: _chosen.contains(c) && allowed.contains(c),
                    onTap: allowed.contains(c)
                        ? () => setState(
                            () => _chosen.contains(c)
                                ? _chosen.remove(c)
                                : _chosen.add(c),
                          )
                        : null,
                  ),
                ),
            ],
          ),
          if (allowed.length < McpCategory.values.length)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.mcpCategoryOffHint,
                style: LifeType.caption(context),
              ),
            ),
          const SizedBox(height: 16),
          label(l10n.mcpDurationLabel),
          Wrap(
            spacing: 8,
            children: [
              for (final d in kMcpDurationDays)
                LifeChip(
                  label: l10n.mcpDurationDays(d),
                  selected: _days == d,
                  onTap: () => setState(() => _days = d),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(l10n.mcpConsent, style: LifeType.caption(context)),
          // L2-177: where the summary goes, from the one table of places.
          Text(
            dataFlowLine(l10n, DataFlow.externalAccess),
            key: const ValueKey('mcp-destination'),
            style: LifeType.caption(context),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: kLifeTouchTarget,
            child: FilledButton(
              key: const ValueKey('mcp-connect'),
              onPressed: _busy ? null : () => _connect(enabledSensitive),
              child: Text(l10n.mcpCreate),
            ),
          ),
        ],
      ),
    );
  }
}
