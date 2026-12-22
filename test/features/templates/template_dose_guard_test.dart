import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/templates/data/template_l10n.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

import 'template_dose_guard.dart';

const _locales = <String, Locale>{
  'tr': Locale('tr'),
  'en': Locale('en'),
  'es_419': Locale('es', '419'),
  'pt_BR': Locale('pt', 'BR'),
  'de': Locale('de'),
  'fr': Locale('fr'),
  'ja': Locale('ja'),
  'ar': Locale('ar'),
  'it': Locale('it'),
  'ko': Locale('ko'),
  'id': Locale('id'),
  'pl': Locale('pl'),
  'hi': Locale('hi'),
  'zh_Hans': Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
};

/// Every localizable field of a template with its authored Turkish text.
Map<String, String> _fields(PresetTemplate t) => {
  'title': t.title,
  'subtitle': t.subtitle,
  'description': t.description,
  'rationale': t.rationale,
  if (t.duration != null) 'duration': t.duration!,
  for (var i = 0; i < t.items.length; i++) ...{
    'item.$i.name': t.items[i].name,
    if (t.items[i].detail != null) 'item.$i.detail': t.items[i].detail!,
    if (t.items[i].note != null) 'item.$i.note': t.items[i].note!,
  },
  if (t.evidence != null) ...{
    for (var i = 0; i < t.evidence!.citations.length; i++)
      if (t.evidence!.citations[i].finding != null)
        'citation.$i.finding': t.evidence!.citations[i].finding!,
    if (t.evidence!.caveat != null) 'evidence.caveat': t.evidence!.caveat!,
    if (t.evidence!.safety != null) 'evidence.safety': t.evidence!.safety!,
  },
};

void main() {
  final retired = TemplateRegistry.retired;
  final templates = [...TemplateRegistry.all, ...retired];
  final strictIds = {
    for (final t in templates)
      if (t.domain == TemplateDomain.supplement) t.id,
    for (final t in retired) t.id,
  };

  test('no template text in any language gives a dose or treatment advice', () {
    final findings = <String>[];
    for (final t in templates) {
      final strict = strictIds.contains(t.id);
      for (final field in _fields(t).entries) {
        for (final locale in _locales.entries) {
          final text = TemplateL10n.resolveForLocale(
            locale.value,
            t.id,
            field.key,
            field.value,
          );
          if (strict) {
            expect(text.trim(), isNotEmpty, reason: '${t.id}.${field.key}');
          }
          final rules = guardFindings(text, strict: strict);
          if (rules.isNotEmpty) {
            findings.add(
              '${locale.key} ${t.id}.${field.key} '
              '${rules.map((r) => r.name).join('+')}: $text',
            );
          }
        }
      }
      for (final citation in t.evidence?.citations ?? const <Citation>[]) {
        final rules = guardFindings(citation.source, strict: false);
        if (rules.isNotEmpty) {
          findings.add('source ${t.id} $rules: ${citation.source}');
        }
      }
      // Metadata is copied into the routine that the user creates.
      final metadata = guardFindings(
        t.metadata.values.join(' ; '),
        strict: strict,
      );
      if (metadata.isNotEmpty) findings.add('metadata ${t.id}: ${t.metadata}');
    }
    for (final locale in _locales.entries) {
      final labels = [
        for (final v in TemplateDomain.values)
          TemplateL10n.domainLabelForLocale(locale.value, v),
        for (final v in TemplateDifficulty.values)
          TemplateL10n.difficultyLabelForLocale(locale.value, v),
        for (final v in EvidenceLevel.values) ...[
          TemplateL10n.evidenceLevelLabelForLocale(locale.value, v),
          TemplateL10n.evidenceLevelDescriptionForLocale(locale.value, v),
        ],
      ];
      for (final label in labels) {
        final rules = guardFindings(label, strict: false);
        if (rules.isNotEmpty) {
          findings.add('${locale.key} label $rules: $label');
        }
      }
    }
    expect(
      findings,
      isEmpty,
      reason: '${findings.length} texts:\n${findings.join('\n')}',
    );
  });

  test('supplement and retired texts leave no old translation behind', () {
    final expected = {
      for (final t in templates)
        if (strictIds.contains(t.id))
          for (final field in _fields(t).keys) '${t.id}.$field',
    };
    for (final suffix in _locales.keys) {
      if (suffix == 'tr' || suffix == 'en') continue;
      final file = File(
        'lib/features/templates/data/l10n/template_$suffix.json',
      );
      final keys = (jsonDecode(file.readAsStringSync()) as Map).keys
          .cast<String>()
          .where((key) => strictIds.contains(key.split('.').first))
          .toSet();
      expect(keys, expected, reason: suffix);
    }
    for (final t in templates.where((t) => strictIds.contains(t.id))) {
      for (final field in _fields(t).keys) {
        expect(
          TemplateL10n.resolveForLocale(
            const Locale('en'),
            t.id,
            field,
            'MISSING',
          ),
          isNot('MISSING'),
          reason: 'en ${t.id}.$field',
        );
      }
    }
  });

  group('the guard itself', () {
    // Texts that stood in the templates before L2-197-R1.
    const oldTexts = <String, GuardRule>{
      '2000-4000 IU/gün': GuardRule.dose,
      'Bölünmüş doz daha iyi. Hastayken 500mg her 4 saatte.': GuardRule.dose,
      '1000 mcg/gün': GuardRule.dose,
      'D3 2000 IE': GuardRule.dose,
      'B12 1 000 µg, D3 2 000 UI': GuardRule.dose,
      '1日あたりNa 5g、K 3g、Mg 400mg': GuardRule.dose,
      'Günde 5-10 g prebiyotik lif al.': GuardRule.number,
      '≥10⁹ CFU/gün': GuardRule.number,
      '1 kapsül': GuardRule.number,
      'Take it daily with breakfast': GuardRule.frequency,
      'Ginger for Dysmenorrhea': GuardRule.treatment,
      'Luteal faz · semptom azaltma': GuardRule.treatment,
    };
    for (final entry in oldTexts.entries) {
      test('flags "${entry.key}"', () {
        expect(guardFindings(entry.key, strict: true), contains(entry.value));
      });
    }

    test('flags local spellings of a dose in every template', () {
      for (final text in [
        '٤٠٠ ملغ',
        '400 मि.ग्रा.',
        '400 밀리그램',
        '400毫克',
        '2000 国際単位',
        '1000 j.m.',
        'Na 5g, K 3g',
        'creatine 3-5 g',
        '4 g/day EPA',
        'as effective as ibuprofen 400 mg',
        'Take one tablet with breakfast',
        'İki kapsül al',
        'Take 2 capsules of magnesium daily',
        'Magnesium 400 milligrams',
        '400 miligram magnezyum',
        '1 tablet every 4 hours',
        '４００mg',
        'Take a tablet with water',
        'Eine Kapsel zum Frühstück',
        'Deux gélules le soir',
        '1錠を朝食後に',
        '每次两粒',
        '한 알씩 드세요',
        'قرص واحد مع الفطور',
        'एक गोली लें',
      ]) {
        expect(
          guardFindings(text, strict: false),
          contains(GuardRule.dose),
          reason: text,
        );
      }
      for (final text in [
        'Take the supplement twice a week',
        'Magnesium once a day',
        'Creatine every morning',
        'Magnesium jeden Tag',
        'Magnésium chaque jour',
        'Her sabah magnezyum',
        'Magnesio todos los días',
        'Magnésio todos os dias',
        'Magnesio ogni giorno',
        'Magnesium setiap hari',
        'Magnez każdego dnia',
        'マグネシウムを毎日',
        '마그네슘 매일',
        '每天服用补充剂',
        'المغنيسيوم كل يوم',
        'मैग्नीशियम हर दिन',
      ]) {
        expect(
          guardFindings(text, strict: false),
          contains(GuardRule.frequency),
          reason: text,
        );
      }
      expect(
        guardFindings('Bu takviye ağrıyı azaltır', strict: false),
        contains(GuardRule.treatment),
      );
    });

    test('does not flag water, food, exercise, lab values or money', () {
      for (final text in [
        'Günde 2 litre su iç',
        'Drink 250 ml of water every day',
        'Protein 1.6 g/kg (örn. 155 g)',
        '200 g carbs, 60 g fat',
        'Lif <1 g/gün, C/D-vitamini eksikliği',
        'Standart içki birimi 10 g saf alkol',
        'LDL 157→256 mg/dL',
        '4 set × 12 tekrar, haftada 3 gün',
        '30 min of walking every day reduces stress',
        'Save 500 USD per month',
        'Ayda 1.500 TL biriktir',
        '在 30 天内每天走 7000 步',
        'Avokado, zeytinyağı, 2 avuç kuruyemiş',
        'Use a tablet or phone timer',
        '시험 주간처럼 한정된 기간에 활용하세요',
        'Fiber <1 g/day and a risk of calcium/magnesium deficiency',
        'Blue light reduces melatonin',
        '10 مجموعات أسبوعيًا',
        'Supplement daily steps with swimming',
      ]) {
        expect(guardFindings(text, strict: false), isEmpty, reason: text);
      }
    });

    test('allows supplement names, an own amount and a doctor hint', () {
      for (final text in [
        'Vitamin D3',
        'B12 (Methylcobalamin)',
        'Omega-3 (EPA+DHA)',
        'オメガ3',
        'Yalnızca zaten kullanıyorsan',
        'Ask your doctor or pharmacist',
      ]) {
        expect(guardFindings(text, strict: true), isEmpty, reason: text);
      }
    });
  });
}
