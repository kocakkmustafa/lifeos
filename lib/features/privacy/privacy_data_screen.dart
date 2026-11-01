import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/diagnostics_settings_provider.dart';
import 'package:lifeos/core/health/logging_policy.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class PrivacyDataScreen extends ConsumerWidget {
  const PrivacyDataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verbosity = ref.watch(diagnosticsVerbosityProvider);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.privacyTitle),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section(
            title: l10n.privacyYourDataTitle,
            body: [
              l10n.privacyYourDataBody1,
              l10n.privacyYourDataBody2,
              l10n.privacyYourDataBody3,
            ],
          ),
          _section(
            title: l10n.privacySyncTitle,
            body: [
              l10n.privacySyncBody1,
              l10n.privacySyncBody2,
              l10n.privacySyncBody3,
            ],
          ),
          _section(
            title: l10n.privacyBackupTitle,
            body: [
              l10n.privacyBackupBody1,
              l10n.privacyBackupBody2,
              l10n.privacyBackupBody3,
            ],
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.privacyLogsTitle,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.privacyLogsBody1,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.privacyLogsBody2,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.privacyDiagnosticsLogsLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<LogVerbosity>(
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
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.privacyCrashReportsTitle,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.privacyCrashReportsBody),
                  const SizedBox(height: 4),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.privacyCrashReportsToggle),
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
            title: l10n.privacyControlTitle,
            body: [
              l10n.privacyControlBody1,
              l10n.privacyControlBody2,
              l10n.privacyControlBody3,
              l10n.privacyControlBody4,
            ],
            bullets: true,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.privacyPolicyTitle,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => context.push('/legal/privacy'),
                    child: Text(l10n.privacyPolicyButton),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({
    required String title,
    required List<String> body,
    bool bullets = false,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            ...body.map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(bullets ? '• $line' : line),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
