import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/saved_value_change.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/widgets/health_ui04.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// `/health/pss10` — PSS-10 (Gümüş Erik, UI-04; UI-08d). Anket ekranda değil
/// sohbette sorulur: ekran kısa bilgi, depodaki son sonuç ve sohbet bağlantısı
/// gösterir. Sonuç tek kaynaktan (Hive deposu) okunur.
///
/// Güvenlik: serbest metin/risk akışı sohbettedir; `ChatPage._handle` başında
/// `looksLikeCrisis` çalışır. Ekran ayrıca destek notunu açıkça yazar.
///
/// Reference: Cohen, S., Kamarck, T., & Mermelstein, R. (1983).
class PSS10Screen extends ConsumerWidget {
  const PSS10Screen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final all = ref.watch(pss10ResultsProvider).asData?.value ?? const [];
    final previous = all.lastOrNull;
    String day(PSS10Result r) => l10n.healthStressPss10Completed(
      '${r.date.day}/${r.date.month}/${r.date.year}',
    );
    return LifeScreenScaffold(
      title: l10n.healthPss10ScreenTitle,
      showBack: true,
      child: ListView(
        padding: kHealthPadding,
        children: [
          LifeCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(s.pssBody, style: LifeType.body(context))],
            ),
          ),
          if (previous != null) ...[
            const SizedBox(height: 12),
            HealthRows(
              rows: [
                LifeRow(
                  title: l10n.healthStressPss10LatestScore(previous.totalScore),
                  subtitle: day(previous),
                  divider: all.length > 1,
                  onTap: () => openSavedRecord(
                    context,
                    record(context, previous, day(previous)),
                  ),
                ),
                for (final r in all.reversed.skip(1))
                  LifeRow(
                    title: day(r),
                    value: '${r.totalScore}',
                    divider: r != all.first,
                    onTap: () =>
                        openSavedRecord(context, record(context, r, day(r))),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Text(
            l10n.healthPss10ResultDisclaimer,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.healthPss10Reference,
            style: LifeType.caption(
              context,
            ).copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 12),
          LifeCard(child: Text(s.pssSafety, style: LifeType.body(context))),
          const SizedBox(height: 16),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }

  /// A result as this page opens it. It is the sum of ten answers, so there
  /// is no number to correct: it is deleted, and the questions asked again.
  static SavedRecordActions record(
    BuildContext context,
    PSS10Result r,
    String day,
  ) {
    final slot = SavedValueSlot.pss10(r.id);
    final container = ProviderScope.containerOf(context, listen: false);
    return SavedRecordActions(
      title: '$day · ${r.totalScore}',
      delete: () => slot.delete(
        changed: () => container.invalidate(pss10ResultsProvider),
      ),
    );
  }
}
