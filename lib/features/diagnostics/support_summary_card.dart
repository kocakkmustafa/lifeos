import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/support_summary_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class SupportSummaryCard extends ConsumerWidget {
  const SupportSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(supportSummaryProvider);
    final preview = state.preview;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.supportSummaryTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(l10n.supportSummaryDescription),
            const SizedBox(height: 12),
            OutlinedButton(
              key: const ValueKey('support-summary-generate'),
              onPressed: state.isCopying
                  ? null
                  : () => ref
                        .read(supportSummaryProvider.notifier)
                        .generatePreview(),
              child: Text(
                preview == null
                    ? l10n.supportSummaryGenerate
                    : l10n.supportSummaryRefresh,
              ),
            ),
            if (state.generationFailed) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(l10n.supportSummaryGenerateFailed),
              ),
            ],
            if (preview != null) ...[
              const SizedBox(height: 12),
              SelectableText(
                preview.toJson(),
                key: const ValueKey('support-summary-preview'),
                textDirection: TextDirection.ltr,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const ValueKey('support-summary-copy'),
                onPressed: state.isCopying
                    ? null
                    : () async {
                        final copied = await ref
                            .read(supportSummaryProvider.notifier)
                            .copyPreview();
                        if (!context.mounted || copied == null) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              copied
                                  ? l10n.supportSummaryCopied
                                  : l10n.supportSummaryCopyFailed,
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.copy),
                label: Text(l10n.supportSummaryCopy),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
