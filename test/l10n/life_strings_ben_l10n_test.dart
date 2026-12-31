// LIFE-019 life_strings dilim 1 (Ben): `life_strings_ben_a..d.dart` metinleri
// ARB'de (`benStrings*`). Yalnız anahtar taşınır: TR/EN değerleri eski
// sabitlerle birebir, öbür 15 ARB'de değer İngilizce kalır (çeviri ayrı
// geçiştir; o geçiş bu dosyadaki "English until translated" beklentisini
// bilinçli olarak değiştirir). Getter adları korunur, ekranlar aynı metni
// gösterir.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_de.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_ben_a.dart';
import 'package:lifeos/shared/design/life_strings_ben_b.dart';
import 'package:lifeos/shared/design/life_strings_ben_c.dart';
import 'package:lifeos/shared/design/life_strings_ben_d.dart';

import 'translated_texts_helper.dart';

/// 17 ARB dosyası (14 ürün dili + es/pt/zh türetilmiş takma adlar).
const _allTags = [
  'en', 'tr', 'es', 'es_419', 'pt', 'pt_BR', 'zh', 'zh_Hans', //
  'de', 'fr', 'ja', 'ar', 'it', 'ko', 'id', 'pl', 'hi',
];

/// Eski `LifeStringsBen*` sabitleri (TR, EN): ARB değerleri bunlarla birebir.
const _old = <String, (String, String)>{
  'benStringsSettingsTitle': ('Ben', 'Me'),
  'benStringsForget': ('Unut', 'Forget'),
  'benStringsAddFact': ('Ekle', 'Add'),
  'benStringsSelected': ('Seçili', 'Selected'),
  'benStringsProfileSummaryLabel': ('Profil özeti', 'Profile summary'),
  'benStringsSaving': ('Kaydediliyor', 'Saving'),
  'benStringsPlanSelected': ('seçili', 'selected'),
  'benStringsPlanNotSelected': ('seçili değil', 'not selected'),
  'benStringsLastBackup': ('Son yedek', 'Last backup'),
  'benStringsNoBackupYet': ('Henüz yedek yok', 'No backup yet'),
  'benStringsOnThisDevice': ('Bu cihazda', 'On this device'),
  'benStringsDays7': ('7 gün', '7 days'),
  'benStringsDays30': ('30 gün', '30 days'),
  'benStringsArchivedSection': ('Arşivlenenler', 'Archived'),
  'benStringsSupportSection': ('Destek', 'Support'),
  'benStringsExportSection': ('Dışa aktarma', 'Export'),
  'benStringsLogsLevelSection': ('Düzey', 'Level'),
  'benStringsLogsActionsSection': ('İşlemler', 'Actions'),
  'benStringsLogsEntriesSection': ('Kayıtlar', 'Entries'),
};

/// Getter → ARB anahtarı; getter adları taşımadan önceki adlardır.
Map<String, String> _getters(LifeStrings s) => {
  'benStringsSettingsTitle': s.aSettingsTitle,
  'benStringsForget': s.aForget,
  'benStringsAddFact': s.aAddFact,
  'benStringsSelected': s.aSelected,
  'benStringsProfileSummaryLabel': s.bProfileSummaryLabel,
  'benStringsSaving': s.bSaving,
  'benStringsPlanSelected': s.cPlanSelected,
  'benStringsPlanNotSelected': s.cPlanNotSelected,
  'benStringsLastBackup': s.dLastBackup,
  'benStringsNoBackupYet': s.dNoBackupYet,
  'benStringsOnThisDevice': s.dOnThisDevice,
  'benStringsDays7': s.dDays7,
  'benStringsDays30': s.dDays30,
  'benStringsArchivedSection': s.dArchivedSection,
  'benStringsSupportSection': s.dSupportSection,
  'benStringsExportSection': s.dExportSection,
  'benStringsLogsLevelSection': s.dLogsLevelSection,
  'benStringsLogsActionsSection': s.dLogsActionsSection,
  'benStringsLogsEntriesSection': s.dLogsEntriesSection,
};

Map<String, dynamic> _arb(String tag) =>
    jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final arbs = {for (final t in _allTags) t: _arb(t)};
  final en = arbs['en']!;

  test('every benStrings key is in the template with a description', () {
    final keys = en.keys.where((k) => k.startsWith('benStrings')).toSet();
    expect(keys, _old.keys.toSet());
    for (final k in keys) {
      expect((en['@$k'] as Map?)?['description'], isNotNull, reason: k);
    }
  });

  test('every benStrings key is non-empty in all 17 ARB files', () {
    for (final tag in _allTags) {
      for (final k in _old.keys) {
        final v = arbs[tag]![k];
        expect(v, isA<String>(), reason: '$tag/$k missing');
        expect((v as String).trim(), isNotEmpty, reason: '$tag/$k empty');
      }
    }
  });

  test('tr/en ARB values equal the old constants', () {
    for (final e in _old.entries) {
      expect(
        otherForm(arbs['tr']![e.key] as String),
        e.value.$1,
        reason: e.key,
      );
      expect(
        otherForm(arbs['en']![e.key] as String),
        e.value.$2,
        reason: e.key,
      );
    }
  });

  test('other languages carry their own translation', () {
    expectOtherLanguagesTranslated(arbs, _old.keys);
  });

  test('wrapper getters return the old TR/EN text', () {
    final tr = _getters(const LifeStrings(true));
    final enS = _getters(const LifeStrings(false));
    for (final e in _old.entries) {
      expect(tr[e.key], e.value.$1, reason: e.key);
      expect(enS[e.key], e.value.$2, reason: e.key);
    }
  });

  test('wrapper reads the given localization (generated l10n)', () {
    final de = _getters(LifeStrings(false, AppLocalizationsDe()));
    // Bayrak EN derken verilen TR yerelleştirmesi kazanır: `loc` yolu gerçek.
    final trLoc = _getters(LifeStrings(false, AppLocalizationsTr()));
    for (final k in _old.keys) {
      expect(de[k], otherForm(arbs['de']![k] as String), reason: k);
      expect(trLoc[k], _old[k]!.$1, reason: k);
    }
  });

  test('Ben string files no longer carry a TR/EN selector', () {
    for (final f in ['a', 'b', 'c', 'd']) {
      final src = File(
        'lib/shared/design/life_strings_ben_$f.dart',
      ).readAsStringSync();
      expect(src.contains(RegExp(r'\btr\s*\?')), isFalse, reason: 'ben_$f');
    }
  });

  for (final (code, col) in [('tr', 0), ('en', 1)]) {
    testWidgets('a screen shows the same text in $code', (t) async {
      await t.pumpWidget(
        MaterialApp(
          locale: Locale(code),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              final s = LifeStrings.of(context);
              return Scaffold(
                body: ListView(
                  children: [
                    Text(s.aSettingsTitle),
                    BenDSectionLabel(s.dSupportSection),
                    Text(s.dDays30),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      String o(String k) => col == 0 ? _old[k]!.$1 : _old[k]!.$2;
      expect(find.text(o('benStringsSettingsTitle')), findsOneWidget);
      expect(find.text(o('benStringsDays30')), findsOneWidget);
      // Bölüm etiketi büyük harfle (dil kuralıyla) gösterilir.
      expect(find.byType(BenDSectionLabel), findsOneWidget);
      final label = t.widget<Text>(
        find.descendant(
          of: find.byType(BenDSectionLabel),
          matching: find.byType(Text),
        ),
      );
      expect(label.data, code == 'tr' ? 'DESTEK' : 'SUPPORT');
    });
  }
}
