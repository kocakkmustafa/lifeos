import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/core/services/diagnostics_settings_provider.dart';
import 'package:lifeos/core/health/logging_policy.dart';
import 'package:lifeos/domain/consent/data_destinations.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/data_destination_text.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Gizlilik ve veri ekranı. Gümüş Erik giyimi (LIFE-UI-07): yalnız görsel;
/// metinler mevcut ARB'den, servis çağrıları aynen.
class PrivacyDataScreen extends ConsumerWidget {
  const PrivacyDataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verbosity = ref.watch(diagnosticsVerbosityProvider);
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    return LifeScreenScaffold(
      title: l10n.privacyTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _section(
            context,
            title: l10n.privacyYourDataTitle,
            body: [
              l10n.privacyYourDataBody1,
              l10n.privacyYourDataBody2,
              l10n.privacyYourDataBody3,
            ],
          ),
          _section(
            context,
            title: l10n.privacySyncTitle,
            body: [
              l10n.privacySyncBody1,
              // L2-177: where it goes, from the one table of places.
              dataFlowLine(l10n, DataFlow.cloudSync),
              l10n.privacySyncBody2,
              l10n.privacySyncBody3,
            ],
          ),
          _section(
            context,
            title: l10n.privacyBackupTitle,
            body: [
              l10n.privacyBackupBody1,
              l10n.privacyBackupBody2,
              l10n.privacyBackupBody3,
            ],
          ),
          _gap(
            LifeCard(
              title: l10n.privacyConsentCardTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.privacyConsentCardBody,
                    style: LifeType.body(context),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    key: const ValueKey('privacy-consent-open'),
                    onPressed: () => context.push(consentCenterPath),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      backgroundColor: p.accent,
                      foregroundColor: p.onAccent,
                    ),
                    child: Text(l10n.privacyConsentCardButton),
                  ),
                ],
              ),
            ),
          ),
          _gap(
            LifeCard(
              title: l10n.privacyLogsTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.privacyLogsBody1, style: LifeType.body(context)),
                  const SizedBox(height: 4),
                  Text(l10n.privacyLogsBody2, style: LifeType.body(context)),
                  const SizedBox(height: 12),
                  Text(
                    l10n.privacyDiagnosticsLogsLabel,
                    style: LifeType.cardTitle(context),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<LogVerbosity>(
                    style: SegmentedButton.styleFrom(
                      minimumSize: const Size(0, kLifeTouchTarget),
                      foregroundColor: p.inkSecondary,
                      selectedForegroundColor: p.accentText,
                      selectedBackgroundColor: p.accentSoft,
                      textStyle: LifeType.caption(context),
                    ),
                    segments: [
                      ButtonSegment(
                        value: LogVerbosity.quiet,
                        label: Text(l10n.privacyVerbosityQuiet),
                      ),
                      ButtonSegment(
                        value: LogVerbosity.normal,
                        label: Text(l10n.privacyVerbosityNormal),
                      ),
                      ButtonSegment(
                        value: LogVerbosity.verbose,
                        label: Text(l10n.privacyVerbosityVerbose),
                      ),
                    ],
                    selected: {verbosity},
                    onSelectionChanged: (value) {
                      ref
                          .read(diagnosticsVerbosityProvider.notifier)
                          .setVerbosity(value.first);
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.privacyVerbosityHelp,
                    style: LifeType.caption(context),
                  ),
                ],
              ),
            ),
          ),
          _gap(
            LifeCard(
              title: l10n.privacyCrashReportsTitle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.privacyCrashReportsBody,
                    style: LifeType.body(context),
                  ),
                  Text(
                    dataFlowLine(l10n, DataFlow.crashReport),
                    key: const ValueKey('privacy-crash-destination'),
                    style: LifeType.caption(context),
                  ),
                  const SizedBox(height: 4),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.privacyCrashReportsToggle,
                      style: LifeType.body(context),
                    ),
                    activeThumbColor: p.onAccent,
                    activeTrackColor: p.accent,
                    value: ref.watch(crashReportingEnabledProvider),
                    onChanged: (v) => ref
                        .read(crashReportingEnabledProvider.notifier)
                        .setEnabled(v),
                  ),
                ],
              ),
            ),
          ),
          _section(
            context,
            title: l10n.privacyControlTitle,
            body: [
              l10n.privacyControlBody1,
              l10n.privacyControlBody2,
              l10n.privacyControlBody3,
              l10n.privacyControlBody4,
            ],
            bullets: true,
          ),
          LifeCard(
            title: l10n.privacyPolicyTitle,
            child: FilledButton(
              onPressed: () => context.push('/legal/privacy'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: p.accent,
                foregroundColor: p.onAccent,
                textStyle: LifeType.body(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
              child: Text(l10n.privacyPolicyButton),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gap(Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: LifeTokens.space4),
    child: child,
  );

  Widget _section(
    BuildContext context, {
    required String title,
    required List<String> body,
    bool bullets = false,
  }) {
    return _gap(
      LifeCard(
        title: title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final line in body)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  bullets ? '• $line' : line,
                  style: LifeType.body(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
