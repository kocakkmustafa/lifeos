import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/settings/your-data` — "Verileriniz Hakkında" teknik güven sayfası
/// (v2 L1.8). Gümüş Erik giyimi (LIFE-UI-07): yalnız görsel değişti.
///
/// Şüpheci/teknik kullanıcının "kanıt göster" ihtiyacı için: verinin nerede
/// durduğu, yerel AI'ın cihaz/model koşulları, isteğe bağlı senkronun
/// desteklenen tracker kapsamı ve çevrimdışı kullanımın sınırları.
/// Buradaki her cümle kod gerçeğiyle birebir olmak ZORUNDA (beyan=kod);
/// kapsam değişirse önce bu sayfa güncellenir.
class YourDataScreen extends StatelessWidget {
  const YourDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifeScreenScaffold(
      title: l10n.yourDataTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // Hero cümle — onboarding'deki vaatle AYNI (tek ağız).
          LifeInsightCard(tag: l10n.yourDataTitle, text: l10n.yourDataHero),
          const SizedBox(height: LifeTokens.space4),

          _section(context, l10n.yourDataWhereTitle, l10n.yourDataWhereBody),
          _section(context, l10n.yourDataAiTitle, l10n.yourDataAiBody),
          _section(context, l10n.yourDataSyncTitle, l10n.yourDataSyncBody),
          _section(context, l10n.yourDataProofTitle, l10n.yourDataProofBody),

          // v2 L6 WP3 — "kilitlenme yok" anlatısı: içe/dışa aktarım kod
          // gerçeğiyle birebir (import_screen.dart + export_screen.dart).
          Padding(
            padding: const EdgeInsets.only(bottom: LifeTokens.space4),
            child: Text(l10n.yourDataNoLockIn, style: LifeType.body(context)),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              LifeType.upperOf(context, l10n.yourDataYoursTitle),
              style: LifeType.label(context),
            ),
          ),
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                LifeRow(
                  title: l10n.yourDataBackupCta,
                  onTap: () => context.push('/settings/backup'),
                ),
                LifeRow(
                  title: l10n.settingsRowExportTitle,
                  onTap: () => context.push('/settings/export'),
                ),
                LifeRow(
                  title: l10n.fullExportRowTitle,
                  onTap: () => context.push('/settings/export-all'),
                ),
                LifeRow(
                  title: l10n.settingsRowImportTitle,
                  onTap: () => context.push('/settings/import'),
                ),
                LifeRow(
                  title: l10n.yourDataPolicyCta,
                  divider: false,
                  onTap: () => context.push('/legal/privacy'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: LifeTokens.space4),
      child: LifeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              LifeType.upperOf(context, title),
              style: LifeType.label(context),
            ),
            const SizedBox(height: LifeTokens.space2),
            Text(body, style: LifeType.body(context)),
          ],
        ),
      ),
    );
  }
}
