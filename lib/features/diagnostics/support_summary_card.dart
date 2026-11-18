import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/support_summary_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings_ben_d.dart';
import 'package:lifeos/shared/design/tokens.dart';

class SupportSummaryCard extends ConsumerWidget {
  const SupportSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(supportSummaryProvider);
    final preview = state.preview;
    final p = LifePalette.of(context);
    return LifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.supportSummaryTitle, style: LifeType.cardTitle(context)),
          const SizedBox(height: 8),
          Text(l10n.supportSummaryDescription, style: LifeType.body(context)),
          const SizedBox(height: 12),
          OutlinedButton(
            style: benDQuietStyle(context),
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
              child: Text(
                l10n.supportSummaryGenerateFailed,
                style: LifeType.caption(context).copyWith(color: p.danger),
              ),
            ),
          ],
          if (preview != null) ...[
            const SizedBox(height: 12),
            SelectableText(
              preview.toJson(),
              style: LifeType.numCaption(context),
              key: const ValueKey('support-summary-preview'),
              textDirection: TextDirection.ltr,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: benDQuietStyle(context),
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
    );
  }
}
