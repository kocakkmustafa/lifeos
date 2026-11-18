// LIFE-UI-07 / D — Yedek, Dışa/İçe aktar, Arşiv, Tanılama ve Uygulama
// günlükleri ekranlarının yeni metinleri (tuval Ben5 / Ben6).
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek. Mevcut ARB metinleri (yedek,
// dışa aktarma, arşiv, tanılama) olduğu gibi kullanılmaya devam eder; burada
// yalnız tuvalle gelen yeni bölüm etiketleri ve kısa etiketler vardır.
//
// DÜRÜSTLÜK: bu ekranlar sohbetin yazabildiği bir veri türünü okumaz; bu
// yüzden "Sohbette ..." bağlantısı ya da vaadi yoktur.
import 'package:flutter/material.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/tokens.dart';

extension LifeStringsBenD on LifeStrings {
  String _bd(String t, String e) => tr ? t : e;

  // Yedek
  String get dLastBackup => _bd('Son yedek', 'Last backup');
  String get dNoBackupYet => _bd('Henüz yedek yok', 'No backup yet');
  String get dOnThisDevice => _bd('Bu cihazda', 'On this device');

  // Dışa aktar
  String get dDays7 => _bd('7 gün', '7 days');
  String get dDays30 => _bd('30 gün', '30 days');

  // Arşiv
  String get dArchivedSection => _bd('Arşivlenenler', 'Archived');

  // Tanılama
  String get dSupportSection => _bd('Destek', 'Support');
  String get dExportSection => _bd('Dışa aktarma', 'Export');

  // Uygulama günlükleri
  String get dLogsLevelSection => _bd('Düzey', 'Level');
  String get dLogsActionsSection => _bd('İşlemler', 'Actions');
  String get dLogsEntriesSection => _bd('Kayıtlar', 'Entries');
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
