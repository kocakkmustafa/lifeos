import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/app/routes/consent_route_path.dart';

import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/localization/country_names.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/features/settings/mcp_snapshot_source.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart' hide LifeDomain;

/// L2-167: hands the answer to the client (its return address). A provider so
/// tests see the address instead of opening it.
final mcpAnswerLauncherProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// L2-167: this app's own target, from the server address of the build.
final mcpResourceProvider = Provider<String?>(
  (ref) => mcpResource(SupabaseConfig.url),
);

/// L2-167: the request that came in through the link; taken once.
final mcpPendingRequestProvider = Provider<Uri? Function()>(
  (ref) => mcpAuthorizeInbox.take,
);

enum _Stage { loading, refused, consent, unavailable, ask, busy, done }

/// L2-167: the approval of a client's request. Before anything is shown the
/// request's form is checked and the server names the client for this return
/// address; a request that fails either is never answered. The person sees
/// who asks, where the answer goes, the areas, the period of data, how long
/// the access lasts, and a sample of the output; then allows or denies.
class McpAuthorizeScreen extends ConsumerStatefulWidget {
  const McpAuthorizeScreen({super.key});

  @override
  ConsumerState<McpAuthorizeScreen> createState() => _McpAuthorizeScreenState();
}

class _McpAuthorizeScreenState extends ConsumerState<McpAuthorizeScreen> {
  _Stage _stage = _Stage.loading;
  McpAuthorizeRequest? _request;
  McpClientFacts? _facts;
  String get _client => _facts?.name ?? '';

  /// The account the request was shown to; another one never approves it.
  String? _shownTo;
  final Set<McpCategory> _chosen = {};
  int _period = kMcpPeriodDays.first;
  Future<Map<String, Object?>>? _sample;

  /// The summary the screen shows, with its areas and period: exactly this is
  /// sealed on approval, nothing made again after it was shown.
  /// What is shown and sealed on allow; [withheld] counts the kinds of the
  /// scope that have no word and so do not go (from the same read).
  /// [lifetime] began before that read: it ends when the data of this device
  /// is erased, and with it the summary.
  ({
    Map<String, Object?> summary,
    int withheld,
    Set<McpCategory> scope,
    int period,
    PrivateDataLifetime lifetime,
  })?
  _shown;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final uri = ref.read(mcpPendingRequestProvider)();
    final resource = ref.read(mcpResourceProvider);
    if (uri == null || resource == null) return _set(_Stage.refused);
    final (request, _) = parseMcpAuthorizeRequest(uri, resource: resource);
    if (request == null) return _set(_Stage.refused);
    try {
      final facts = await ref
          .read(mcpConnectServiceProvider)
          .clientFacts(request);
      if (facts == null) return _set(_Stage.refused);
      final enabled = await ref.read(memoryCategoryPreferencesProvider.future);
      final allowed = allowedMcpCategories(enabled);
      _request = request;
      _facts = facts;
      _shownTo = ref.read(consentAccountIdProvider);
      // Sensitive areas start off; a named area is chosen only if allowed.
      _chosen.addAll({
        for (final c
            in request.askedCategories.isEmpty
                ? McpCategory.values
                : request.askedCategories)
          if (allowed.contains(c) && !kMcpSensitiveKey.containsKey(c)) c,
      });
      _refreshSample();
      _set(_Stage.ask);
    } on McpConsentRequired {
      _set(_Stage.consent);
    } on McpUnavailable {
      _set(_Stage.unavailable);
    } catch (_) {
      _set(_Stage.unavailable);
    }
  }

  void _set(_Stage s) {
    if (mounted) setState(() => _stage = s);
  }

  void _refreshSample() {
    final scope = Set<McpCategory>.of(_chosen);
    final period = _period;
    _shown = null;
    if (scope.isEmpty) {
      _sample = null;
      return;
    }
    final lifetime = PrivateDataLifetime();
    final preview = ref.read(mcpPreviewProvider)(scope, period);
    final sample = preview.then((p) => p.summary);
    _sample = sample;
    // The screen shows a failure itself; it is not left unhandled meanwhile.
    unawaited(sample.then<void>((_) {}, onError: (Object _) {}));
    preview.then<void>((p) {
      if (!identical(_sample, sample) || !mounted) return;
      setState(
        () => _shown = (
          summary: p.summary,
          withheld: p.withheld,
          scope: scope,
          period: period,
          lifetime: lifetime,
        ),
      );
    }, onError: (Object _) {});
  }

  Future<void> _allow() async {
    final request = _request!;
    final shown = _shown!;
    if (_shownTo == null ||
        ref.read(consentAccountIdProvider) != _shownTo ||
        !shown.lifetime.isCurrent) {
      return _set(_Stage.refused);
    }
    setState(() => _stage = _Stage.busy);
    try {
      final enabled = await ref.read(memoryCategoryPreferencesProvider.future);
      final approval = await ref
          .read(mcpConnectServiceProvider)
          .approve(
            request: request,
            clientName: _client,
            categories: shown.scope,
            periodDays: shown.period,
            enabledSensitive: enabled,
            expectedOwner: _shownTo,
            // What was shown, or nothing: other areas or another period
            // than the shown ones are refused, and so is a summary whose
            // records were erased since.
            snapshot: (scope, days) async {
              shown.lifetime.checkCurrent();
              if (days != shown.period ||
                  scope.length != shown.scope.length ||
                  !scope.containsAll(shown.scope)) {
                throw StateError('not the shown summary');
              }
              return shown.summary;
            },
          );
      ref.invalidate(mcpTokensProvider);
      // Erased while the server took it: the client never gets the code.
      shown.lifetime.checkCurrent();
      _set(_Stage.done);
      await ref.read(mcpAnswerLauncherProvider)(approval.redirect);
    } on McpConsentRequired {
      _set(_Stage.consent);
    } on BackupOperationCancelled {
      _set(_Stage.refused);
    } catch (_) {
      _set(_Stage.unavailable);
    }
  }

  Future<void> _deny() async {
    final request = _request!;
    final answer = ref.read(mcpConnectServiceProvider).deny(request);
    _set(_Stage.refused);
    await ref.read(mcpAnswerLauncherProvider)(answer);
  }

  String _categoryName(AppLocalizations l10n, McpCategory c) => switch (c) {
    McpCategory.health => l10n.settingsDomainHealth,
    McpCategory.finance => l10n.settingsDomainFinance,
    McpCategory.relationships => l10n.settingsMemoryCategoryRelationships,
    McpCategory.education => l10n.settingsDomainEducation,
    McpCategory.life => l10n.settingsDomainLife,
  };

  /// L2-175: where the recipient is, that its own terms hold there, what it
  /// does with the data for training, and the way to those terms.
  List<Widget> _recipient(BuildContext context, AppLocalizations l10n) {
    final facts = _facts!;
    final country = countryName(l10n, facts.country) ?? facts.country;
    return [
      const SizedBox(height: 12),
      Text(
        l10n.mcpApproveCountry(facts.name, country),
        key: const ValueKey('mcp-approve-country'),
        style: LifeType.body(context),
      ),
      const SizedBox(height: 8),
      Text(
        l10n.mcpApproveOwnTerms(facts.name),
        key: const ValueKey('mcp-approve-own-terms'),
        style: LifeType.body(context),
      ),
      const SizedBox(height: 8),
      Text(
        switch (facts.training) {
          McpTraining.no => l10n.mcpApproveTrainingNo(facts.name),
          McpTraining.yes => l10n.mcpApproveTrainingYes(facts.name),
          McpTraining.choice => l10n.mcpApproveTrainingChoice(facts.name),
        },
        key: const ValueKey('mcp-approve-training'),
        style: LifeType.body(context),
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
          child: TextButton(
            key: const ValueKey('mcp-approve-terms'),
            onPressed: () =>
                unawaited(ref.read(mcpAnswerLauncherProvider)(facts.terms)),
            child: Text(l10n.mcpApproveTermsLink),
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifeScreenScaffold(
      title: l10n.mcpApproveTitle,
      showBack: true,
      child: switch (_stage) {
        _Stage.loading ||
        _Stage.busy => const Center(child: CircularProgressIndicator()),
        _Stage.refused => _message(context, l10n.mcpApproveRefused, 'refused'),
        _Stage.consent => _consent(context, l10n),
        _Stage.unavailable => _message(context, l10n.mcpUnavailable, 'down'),
        _Stage.done => _message(context, l10n.mcpApproveDone(_client), 'done'),
        _Stage.ask => _ask(context, l10n),
      },
    );
  }

  /// L2-177: without the consent the way leads to the consent center.
  Widget _consent(BuildContext context, AppLocalizations l10n) => Padding(
    key: const ValueKey('mcp-approve-consent'),
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.mcpApproveConsent, style: LifeType.body(context)),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
          child: OutlinedButton(
            key: const ValueKey('mcp-approve-consent-open'),
            onPressed: () => GoRouter.of(context).push(consentCenterPath),
            child: Text(l10n.consentCardOpen),
          ),
        ),
      ],
    ),
  );

  Widget _message(BuildContext context, String text, String key) => Padding(
    key: ValueKey('mcp-approve-$key'),
    padding: const EdgeInsets.all(24),
    child: Text(text, style: LifeType.body(context)),
  );

  Widget _ask(BuildContext context, AppLocalizations l10n) {
    final request = _request!;
    final enabled =
        ref.watch(memoryCategoryPreferencesProvider).value ?? const {};
    final allowed = allowedMcpCategories(enabled);
    // L2-175: a closed area is not shown, even when the client asks for it.
    final offered = request.askedCategories.isEmpty
        ? offeredMcpCategories()
        : offeredMcpCategories().intersection(request.askedCategories);
    Widget label(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Semantics(
        header: true,
        child: Text(
          LifeType.upperOf(context, text),
          style: LifeType.label(context),
        ),
      ),
    );
    return ListView(
      key: const ValueKey('mcp-approve-ask'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Text(
          l10n.mcpApproveWho(_client, request.returnHost),
          style: LifeType.body(context),
        ),
        ..._recipient(context, l10n),
        // L2-175: asked for a closed area: said plainly; nothing else to give
        // leaves only the refusal.
        if (request.askedCategories.any(
          (c) => !offeredMcpCategories().contains(c),
        ))
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(
              l10n.mcpApproveHealthClosed(_client),
              key: const ValueKey('mcp-approve-health-closed'),
              style: LifeType.body(context),
            ),
          ),
        if (offered.isNotEmpty) ...[
          label(l10n.mcpCategoriesLabel),
          Wrap(
            spacing: 8,
            children: [
              for (final c in McpCategory.values)
                if (offered.contains(c))
                  LifeChip(
                    key: ValueKey('mcp-approve-area-${c.name}'),
                    label: _categoryName(l10n, c),
                    selected: _chosen.contains(c),
                    onTap: allowed.contains(c)
                        ? () => setState(() {
                            _chosen.contains(c)
                                ? _chosen.remove(c)
                                : _chosen.add(c);
                            _refreshSample();
                          })
                        : null,
                  ),
            ],
          ),
          if (!offered.every(allowed.contains))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.mcpCategoryOffHint,
                style: LifeType.caption(context),
              ),
            ),
          label(l10n.mcpPeriodLabel),
          Wrap(
            spacing: 8,
            children: [
              for (final d in kMcpPeriodDays)
                LifeChip(
                  key: ValueKey('mcp-approve-period-$d'),
                  label: l10n.mcpDurationDays(d),
                  selected: _period == d,
                  onTap: () => setState(() {
                    _period = d;
                    _refreshSample();
                  }),
                ),
            ],
          ),
          label(l10n.mcpApproveSample),
          FutureBuilder<Map<String, Object?>>(
            future: _sample,
            builder: (context, snap) {
              final rows = snap.hasData ? mcpSampleRows(snap.data!) : const [];
              if (_sample != null && !snap.hasData && !snap.hasError) {
                return const LinearProgressIndicator();
              }
              if (snap.hasError) {
                return Text(
                  l10n.mcpApproveSampleFailed,
                  key: const ValueKey('mcp-approve-sample-failed'),
                  style: LifeType.caption(context),
                );
              }
              if (rows.isEmpty) {
                return Text(
                  l10n.mcpApproveSampleEmpty,
                  key: const ValueKey('mcp-approve-sample-empty'),
                  style: LifeType.caption(context),
                );
              }
              final shared = mcpSharedKinds(snap.data!);
              return Column(
                key: const ValueKey('mcp-approve-sample'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Every kind that goes, not only those of the sample rows.
                  Text(
                    l10n.mcpApproveKinds(shared.labels.join(', ')),
                    key: const ValueKey('mcp-approve-kinds'),
                    style: LifeType.body(context),
                  ),
                  if (shared.patterns)
                    Text(
                      l10n.mcpApprovePatterns,
                      key: const ValueKey('mcp-approve-patterns'),
                      style: LifeType.caption(context),
                    ),
                  const SizedBox(height: 8),
                  for (final r in rows)
                    Text(
                      '${r.label} · ${r.date} · ${r.value}',
                      style: LifeType.caption(context),
                    ),
                ],
              );
            },
          ),
          // L2-167: a kind without a word in the person's language does not go,
          // and the screen says so in a plain sentence.
          if ((_shown?.withheld ?? 0) > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.mcpApproveUnnamed,
                key: const ValueKey('mcp-approve-unnamed'),
                style: LifeType.caption(context),
              ),
            ),
        ],
        const SizedBox(height: 16),
        if (offered.isNotEmpty) ...[
          Text(l10n.mcpApproveEnds(_client), style: LifeType.body(context)),
          const SizedBox(height: 8),
          Text(l10n.mcpApproveHealthNote, style: LifeType.caption(context)),
          const SizedBox(height: 8),
          Text(l10n.mcpApproveIrreversible, style: LifeType.caption(context)),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
                child: OutlinedButton(
                  key: const ValueKey('mcp-approve-deny'),
                  onPressed: _deny,
                  child: Text(l10n.mcpApproveDeny),
                ),
              ),
            ),
            if (offered.isNotEmpty) ...[
              const SizedBox(width: 12),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: kLifeTouchTarget,
                  ),
                  child: FilledButton(
                    key: const ValueKey('mcp-approve-allow'),
                    // Only once the summary that goes has been shown.
                    onPressed: _shown == null ? null : _allow,
                    child: Text(l10n.mcpApproveAllow),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
