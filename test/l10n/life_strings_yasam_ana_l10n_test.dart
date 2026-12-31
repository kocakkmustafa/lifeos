// LIFE-019 life_strings dilim 2b (Yaşam ana): `life_strings_yasam_ana.dart`
// metinleri ARB'de (`yasamStrings*`). Yalnız anahtar taşınır: TR/EN değerleri
// eski sabitlerle birebir, öbür 15 ARB'de değer İngilizce kalır (çeviri ayrı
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
import 'package:lifeos/shared/design/life_strings_yasam_ana.dart';

import 'translated_texts_helper.dart';

/// 17 ARB dosyası (14 ürün dili + es/pt/zh türetilmiş takma adlar).
const _allTags = [
  'en', 'tr', 'es', 'es_419', 'pt', 'pt_BR', 'zh', 'zh_Hans', //
  'de', 'fr', 'ja', 'ar', 'it', 'ko', 'id', 'pl', 'hi',
];

/// Eski `LifeStringsYasamAna` sabitleri (TR, EN), ARB biçiminde
/// (yer tutucular `{ad}`): ARB değerleri bunlarla birebir.
const _old = <String, (String, String)>{
  'yasamStringsSections': ('Bölümler', 'Sections'),
  'yasamStringsAlignmentBarLabel': ('Bugünkü hizalama', "Today's alignment"),
  'yasamStringsGoalIntroTitle': (
    'Hedef kurma ekrandan kalktı',
    'Goal setting has left the screen',
  ),
  'yasamStringsGoalIntroBody': (
    'Hedefleri sohbetle kurma yakında. Şimdilik bu ekran kayıtlı '
        'hedeflerini gösterir.',
    'Setting goals by chat is coming soon. For now this screen shows '
        'your saved goals.',
  ),
  'yasamStringsGoalSafetyNote': (
    'Hedef kurmak tıbbi ya da psikolojik bir değerlendirme değildir. '
        'Kendine zarar vermeyi düşünüyorsan sohbette yardım hattı '
        'yönlendirmesi çıkar; acil durumda bulunduğun yerin acil '
        "numarasını ara (Türkiye'de 112).",
    'Setting a goal is not a medical or psychological assessment. If you '
        'are thinking of harming yourself, chat points you to a helpline; in '
        'an emergency call your local emergency number.',
  ),
  'yasamStringsGoalsSaved': ('Kayıtlı hedefler', 'Saved goals'),
  'yasamStringsGoalsNoneSaved': (
    'Henüz kayıtlı hedef yok.',
    'No saved goals yet.',
  ),
  'yasamStringsHabitsTitle': ('Alışkanlıkların', 'Your habits'),
  'yasamStringsHabitsEmpty': ('Henüz alışkanlık yok.', 'No habits yet.'),
  'yasamStringsStreakDays': ('{n} gün', '{n} d'),
  'yasamStringsHabitDoneToday': ('Bugün yapıldı', 'Done today'),
  'yasamStringsHabitNotYet': ('Bugün henüz yok', 'Not yet today'),
  'yasamStringsWeekOf': ('Hafta {w} / 12', 'Week {w} / 12'),
  'yasamStringsQpGoals': ('Hedefler', 'Goals'),
  'yasamStringsQpEmptyBody': (
    'Bu çeyrek için plan yok.',
    'There is no plan for this quarter.',
  ),
  'yasamStringsQpTimeline': ('Kilometre taşları', 'Milestones'),
  'yasamStringsQpNoMilestones': (
    'Henüz kilometre taşı yok.',
    'No milestones yet.',
  ),
};

/// Yer tutuculu anahtarlar (ARB şablonundaki `placeholders`, tip int).
const _placeholders = <String, List<String>>{
  'yasamStringsStreakDays': ['n'],
  'yasamStringsWeekOf': ['w'],
};

/// Getter → ARB anahtarı; getter adları taşımadan önceki adlardır. Yer
/// tutuculu getter'lar sabit örnek değerle çağrılır; beklenen metin
/// [_fill] ile aynı değerleri koyar.
Map<String, String> _getters(LifeStrings s) => {
  'yasamStringsSections': s.yasamSections,
  'yasamStringsAlignmentBarLabel': s.yasamAlignmentBarLabel,
  'yasamStringsGoalIntroTitle': s.goalIntroTitle,
  'yasamStringsGoalIntroBody': s.goalIntroBody,
  'yasamStringsGoalSafetyNote': s.goalSafetyNote,
  'yasamStringsGoalsSaved': s.goalsSaved,
  'yasamStringsGoalsNoneSaved': s.goalsNoneSaved,
  'yasamStringsHabitsTitle': s.habitsTitle,
  'yasamStringsHabitsEmpty': s.habitsEmpty,
  'yasamStringsStreakDays': s.streakDays(5),
  'yasamStringsHabitDoneToday': s.habitDoneToday,
  'yasamStringsHabitNotYet': s.habitNotYet,
  'yasamStringsWeekOf': s.weekOf(3),
  'yasamStringsQpGoals': s.qpGoals,
  'yasamStringsQpEmptyBody': s.qpEmptyBody,
  'yasamStringsQpTimeline': s.qpTimeline,
  'yasamStringsQpNoMilestones': s.qpNoMilestones,
};

/// [_getters]'taki örnek değerler: 5 günlük seri, 3. hafta.
String _fill(String key, String text) => switch (key) {
  'yasamStringsStreakDays' => text.replaceAll('{n}', '5'),
  'yasamStringsWeekOf' => text.replaceAll('{w}', '3'),
  _ => text,
};

Map<String, dynamic> _arb(String tag) =>
    jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final arbs = {for (final t in _allTags) t: _arb(t)};
  final en = arbs['en']!;

  test('every yasamStrings key of slice 2b is in the template with a '
      'description', () {
    final keys = en.keys.where(_old.containsKey).toSet();
    expect(keys, _old.keys.toSet());
    for (final k in keys) {
      expect((en['@$k'] as Map?)?['description'], isNotNull, reason: k);
    }
  });

  test('placeholder keys declare int placeholders in the template', () {
    for (final e in _placeholders.entries) {
      final meta = en['@${e.key}'] as Map<String, dynamic>;
      final ph = meta['placeholders'] as Map<String, dynamic>;
      expect(ph.keys.toSet(), e.value.toSet(), reason: e.key);
      for (final p in e.value) {
        expect((ph[p] as Map)['type'], 'int', reason: '${e.key}/$p');
      }
    }
  });

  test('every key is non-empty in all 17 ARB files', () {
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
      expect(tr[e.key], _fill(e.key, e.value.$1), reason: e.key);
      expect(enS[e.key], _fill(e.key, e.value.$2), reason: e.key);
    }
  });

  test('wrapper reads the given localization (generated l10n)', () {
    final de = _getters(LifeStrings(false, AppLocalizationsDe()));
    // Bayrak EN derken verilen TR yerelleştirmesi kazanır: `loc` yolu gerçek.
    final trLoc = _getters(LifeStrings(false, AppLocalizationsTr()));
    for (final k in _old.keys) {
      expect(de[k], _fill(k, otherForm(arbs['de']![k] as String)), reason: k);
      expect(trLoc[k], _fill(k, _old[k]!.$1), reason: k);
    }
  });

  test('Yaşam main string file no longer carries a TR/EN selector', () {
    final src = File(
      'lib/shared/design/life_strings_yasam_ana.dart',
    ).readAsStringSync();
    expect(src.contains(RegExp(r'\btr\s*\?')), isFalse);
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
                    Text(s.habitsTitle),
                    Text(s.streakDays(5)),
                    Text(s.weekOf(3)),
                  ],
                ),
              );
            },
          ),
        ),
      );
      await t.pumpAndSettle();
      String o(String k) => _fill(k, col == 0 ? _old[k]!.$1 : _old[k]!.$2);
      expect(find.text(o('yasamStringsHabitsTitle')), findsOneWidget);
      expect(find.text(o('yasamStringsStreakDays')), findsOneWidget);
      expect(find.text(o('yasamStringsWeekOf')), findsOneWidget);
    });
  }
}
