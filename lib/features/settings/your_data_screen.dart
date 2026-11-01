import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/settings/your-data` — "Verileriniz Hakkında" teknik güven sayfası
/// (v2 L1.8).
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
    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: l10n.yourDataTitle),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          // Hero — onboarding'deki vaatle AYNI cümle (tek ağız).
          Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: LifePalette.of(context).accent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              l10n.yourDataHero,
              style: LifeType.h2(context).copyWith(
                fontSize: 17,
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w500,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: LifeTokens.space5),

          _section(context, l10n.yourDataWhereTitle, l10n.yourDataWhereBody),
          _section(context, l10n.yourDataAiTitle, l10n.yourDataAiBody),
          _section(context, l10n.yourDataSyncTitle, l10n.yourDataSyncBody),
          _section(context, l10n.yourDataProofTitle, l10n.yourDataProofBody),

          // v2 L6 WP3 — "kilitlenme yok" anlatısı: içe/dışa aktarım kod
          // gerçeğiyle birebir (import_screen.dart + export_screen.dart).
          Padding(
            padding: const EdgeInsets.only(bottom: LifeTokens.space3),
            child: Text(
              l10n.yourDataNoLockIn,
              style: LifeType.body(
                context,
              ).copyWith(fontSize: 14, height: 1.55),
            ),
          ),

          const SizedBox(height: LifeTokens.space3),
          Text(l10n.yourDataYoursTitle, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _linkRow(
            context,
            l10n.yourDataBackupCta,
            () => context.push('/settings/backup'),
          ),
          _linkRow(
            context,
            l10n.settingsRowExportTitle,
            () => context.push('/settings/export'),
          ),
          _linkRow(
            context,
            l10n.settingsRowImportTitle,
            () => context.push('/settings/import'),
          ),
          _linkRow(
            context,
            l10n.yourDataPolicyCta,
            () => context.push('/legal/privacy'),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: LifeTokens.space5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          Text(
            body,
            style: LifeType.body(context).copyWith(fontSize: 14, height: 1.55),
          ),
        ],
      ),
    );
  }

  Widget _linkRow(BuildContext context, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: LifePalette.of(context).line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: LifeType.h2(context).copyWith(fontSize: 15),
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: 20,
              color: LifePalette.of(context).inkTertiary,
            ),
          ],
        ),
      ),
    );
  }
}
