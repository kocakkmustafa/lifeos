import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/features/common/state_view.dart';
import 'package:lifeos/features/diagnostics/presentation/diagnostics_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/features/diagnostics/support_summary_card.dart';

class DiagnosticsScreen extends ConsumerWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(diagnosticsProvider);
    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: l10n.diagnosticsTopBarLabel),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            l10n.diagnosticsTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 12),
          Text(l10n.diagnosticsIntro, style: LifeType.body(context)),
          const SizedBox(height: 16),
          const SupportSummaryCard(),
          // The existing detailed file export remains a macOS-only action.
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS) ...[
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: LifePalette.of(context).accent,
                foregroundColor: LifePalette.of(context).bgPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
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
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: LifePalette.of(context).bgInset,
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  border: Border.all(color: LifePalette.of(context).line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.diagnosticsLastGenerated,
                      style: LifeType.sectionLabel(context),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      state.lastPath!,
                      style: LifeType.numCaption(context).copyWith(
                        fontSize: 12,
                        color: LifePalette.of(context).inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: LifePalette.of(context).inkSecondary,
                        side: BorderSide(color: LifePalette.of(context).line),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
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
                message: state.error!,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
