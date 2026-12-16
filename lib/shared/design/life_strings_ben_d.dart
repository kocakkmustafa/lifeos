// LIFE-UI-07 / D — Yedek, Dışa/İçe aktar, Arşiv, Tanılama ve Uygulama
// günlükleri ekranlarının yeni metinleri (tuval Ben5 / Ben6).
//
// Metinler ARB'dedir (`benStrings*`, LIFE-019 life_strings dilim 1). Mevcut
// ARB metinleri (yedek, dışa aktarma, arşiv, tanılama) olduğu gibi kullanılmaya
// devam eder; burada yalnız tuvalle gelen yeni bölüm etiketleri ve kısa
// etiketler vardır.
//
// DÜRÜSTLÜK: bu ekranlar sohbetin yazabildiği bir veri türünü okumaz; bu
// yüzden "Sohbette ..." bağlantısı ya da vaadi yoktur.
import 'package:flutter/material.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/tokens.dart';

extension LifeStringsBenD on LifeStrings {
  // Yedek
  String get dLastBackup => l10n.benStringsLastBackup;
  String get dNoBackupYet => l10n.benStringsNoBackupYet;
  String get dOnThisDevice => l10n.benStringsOnThisDevice;

  // Dışa aktar
  String get dDays7 => l10n.benStringsDays7;
  String get dDays30 => l10n.benStringsDays30;

  // Arşiv
  String get dArchivedSection => l10n.benStringsArchivedSection;

  // Tanılama
  String get dSupportSection => l10n.benStringsSupportSection;
  String get dExportSection => l10n.benStringsExportSection;

  // Uygulama günlükleri
  String get dLogsLevelSection => l10n.benStringsLogsLevelSection;
  String get dLogsActionsSection => l10n.benStringsLogsActionsSection;
  String get dLogsEntriesSection => l10n.benStringsLogsEntriesSection;
}

/// Dolu (birincil) düğme: erik zemin, >=48 dp.
ButtonStyle benDPrimaryStyle(BuildContext context) {
  final p = LifePalette.of(context);
  return FilledButton.styleFrom(
    backgroundColor: p.accent,
    foregroundColor: p.onAccent,
    minimumSize: const Size(48, 48),
    shape: const StadiumBorder(),
  );
}

/// Sessiz (çerçeveli) düğme: >=48 dp, tehlikeli eylem için [danger].
ButtonStyle benDQuietStyle(BuildContext context, {bool danger = false}) {
  final p = LifePalette.of(context);
  final tone = danger ? p.danger : p.accentText;
  return OutlinedButton.styleFrom(
    foregroundColor: tone,
    side: BorderSide(color: danger ? p.danger : p.line),
    minimumSize: const Size(48, 48),
    shape: const StadiumBorder(),
  );
}

/// Bölüm etiketi (büyük harf, başlık anlamlı).
class BenDSectionLabel extends StatelessWidget {
  final String text;
  const BenDSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
    child: Semantics(
      header: true,
      child: Text(
        LifeType.upperOf(context, text),
        style: LifeType.label(context),
      ),
    ),
  );
}
