import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/widgets/health_ui04.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/pss10` — PSS-10 (Gümüş Erik, UI-04). Anket ekrandan kalktı: rota
/// eski bağlantılar için durur; ekran kısa bilgi, varsa önceki sonuç ve
/// "Sohbette yanıtla" satırı gösterir. Maddelerin sözü uygulamada yer almaz.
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
    final previous = ref.watch(latestPSS10Provider);
    return LifeScreenScaffold(
      title: l10n.healthPss10ScreenTitle,
      showBack: true,
      child: ListView(
        padding: kHealthPadding,
        children: [
          LifeCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.pssBody, style: LifeType.body(context)),
                const SizedBox(height: 8),
                Text(
                  l10n.healthPss10CollectionPaused,
                  style: LifeType.caption(context),
                ),
              ],
            ),
          ),
          if (previous != null) ...[
            const SizedBox(height: 12),
            HealthRows(
              rows: [
                LifeRow(
                  title: l10n.healthStressPss10LatestScore(previous.totalScore),
                  subtitle: l10n.healthStressPss10Completed(
                    '${previous.date.day}/${previous.date.month}/${previous.date.year}',
                  ),
                  divider: false,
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
          LifeChatLink(label: s.chatReply),
        ],
      ),
    );
  }
}
