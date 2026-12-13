import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/core/error/app_failure_message.dart';
import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/diagnostics/presentation/diagnostics_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_ben_d.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/features/diagnostics/support_summary_card.dart';

class DiagnosticsScreen extends ConsumerWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(diagnosticsProvider);
    final s = LifeStrings.of(context);
    return LifeScreenScaffold(
      title: l10n.diagnosticsTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
            child: Text(l10n.diagnosticsIntro, style: LifeType.body(context)),
          ),
          BenDSectionLabel(s.dSupportSection),
          const SupportSummaryCard(),
          // The existing detailed file export remains a macOS-only action.
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) ...[
            const SizedBox(height: 16),
            BenDSectionLabel(s.dExportSection),
            FilledButton(
              style: benDPrimaryStyle(context),
              onPressed: state.isBusy
                  ? null
                  : () async {
                      final path = await ref
                          .read(diagnosticsProvider.notifier)
                          .exportBundle();
                      if (!context.mounted) return;
                      if (path == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.diagnosticsExportFailed)),
                        );
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.diagnosticsExportSuccess)),
                      );
                    },
              child: Text(
                state.isBusy
                    ? l10n.diagnosticsGenerating
                    : l10n.diagnosticsGenerateExport,
              ),
            ),
            if (state.lastPath != null) ...[
              const SizedBox(height: 12),
              LifeCard(
                title: l10n.diagnosticsLastGenerated,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(state.lastPath!, style: LifeType.numCaption(context)),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      style: benDQuietStyle(context),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: state.lastPath!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.diagnosticsPathCopied)),
                        );
                      },
                      icon: const Icon(Icons.copy, size: 16),
                      label: Text(l10n.diagnosticsCopyPath),
                    ),
                  ],
                ),
              ),
            ],
            if (state.error != null) ...[
              const SizedBox(height: 8),
              StateView.error(
                title: l10n.diagnosticsExportFailed,
                message: appFailureMessage(l10n, state.error!).toString(),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
