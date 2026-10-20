// PREPARED / UNRUN. Ordinary catalog lookup tests, not native/RTL/clinical acceptance.
// Copy to test/core/localization/catalog_locale_contract_test.dart only after
// AppLocale, both generated parts and twenty-four canonical locale JSONs integrate.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/widget_summary.dart';
import 'package:lifeos/features/templates/data/template_l10n.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog_copy.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';

const _variants = <String, Locale>{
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

Map<String, String> _read(String path) =>
    Map<String, String>.from(jsonDecode(File(path).readAsStringSync()) as Map);

// Frozen English enum copy, independent of the resolver implementation.
const _englishEnums = <String, String>{
  '@enum.domain.workout': 'Workout',
  '@enum.domain.cardio': 'Cardio & Running',
  '@enum.domain.nutrition': 'Nutrition',
  '@enum.domain.supplement': 'Medication & Supplements',
  '@enum.domain.habit': 'Habit',
  '@enum.domain.meditation': 'Meditation',
  '@enum.domain.breathing': 'Breathing',
  '@enum.domain.study': 'Study Technique',
  '@enum.domain.pomodoro': 'Pomodoro Variant',
  '@enum.domain.goal': 'Goal Framework',
  '@enum.domain.budget': 'Budgeting System',
  '@enum.domain.investment': 'Investment Strategy',
  '@enum.domain.debt': 'Debt Payoff',
  '@enum.domain.vehicle': 'Vehicle Maintenance',
  '@enum.domain.gratitude': 'Gratitude & Journal',
  '@enum.difficulty.beginner': 'Beginner',
  '@enum.difficulty.intermediate': 'Intermediate',
  '@enum.difficulty.advanced': 'Advanced',
  '@enum.difficulty.expert': 'Expert',
  '@enum.evidence.metaAnalysis': 'Meta-Analysis',
  '@enum.evidence.systematicReview': 'Systematic Review',
  '@enum.evidence.rct': 'RCT',
  '@enum.evidence.cohort': 'Observational',
  '@enum.evidence.expertConsensus': 'Expert Consensus',
  '@enum.evidence.preliminary': 'Preliminary / Mechanistic',
  '@enum.evidenceDescription.metaAnalysis':
      'Strongest evidence — statistical synthesis of many studies',
  '@enum.evidenceDescription.systematicReview':
      'Strong evidence — methodical review of the literature',
  '@enum.evidenceDescription.rct':
      'Randomized controlled trial — strong for causation',
  '@enum.evidenceDescription.cohort':
      'Cohort / correlational — association exists, causation limited',
  '@enum.evidenceDescription.expertConsensus': 'Guideline or authority opinion',
  '@enum.evidenceDescription.preliminary':
      'Limited, indirect or mechanistic evidence — approach with caution',
};

// Golden copy from authored supplements; does not prove native rendering.
const _widgetExpected = <String, ({String summary, String empty})>{
  'tr': (
    summary: 'Bugün {done}/{planned} rutin',
    empty: 'Bugün planlı rutin yok',
  ),
  'en': (
    summary: 'Today {done}/{planned} routines',
    empty: 'No routines planned today',
  ),
  'es-419': (
    summary: 'Hoy {done}/{planned} rutinas',
    empty: 'No hay rutinas planeadas para hoy',
  ),
  'pt-BR': (
    summary: 'Hoje {done}/{planned} rotinas',
    empty: 'Nenhuma rotina planejada hoje',
  ),
  'de': (
    summary: 'Heute {done}/{planned} Routinen',
    empty: 'Heute keine Routinen geplant',
  ),
  'fr': (
    summary: 'Aujourd’hui {done}/{planned} routines',
    empty: 'Aucune routine prévue aujourd’hui',
  ),
  'ja': (summary: '今日のルーティン {done}/{planned}', empty: '今日のルーティンの予定はありません'),
  'ar': (
    summary: 'روتينات اليوم {done}/{planned}',
    empty: 'لا توجد روتينات مخططة اليوم',
  ),
  'it': (
    summary: 'Oggi {done}/{planned} routine',
    empty: 'Nessuna routine prevista oggi',
  ),
  'ko': (
    summary: '오늘 루틴 {done}/{planned}개',
    empty: '오늘 계획된 루틴이 없습니다',
  ),
  'id': (
    summary: 'Hari ini {done}/{planned} rutinitas',
    empty: 'Tidak ada rutinitas direncanakan hari ini',
  ),
  'pl': (
    summary: 'Dzisiaj {done}/{planned} rutyn',
    empty: 'Na dziś nie zaplanowano rutyn',
  ),
  'hi': (
    summary: 'आज {done}/{planned} दिनचर्याएँ',
    empty: 'आज कोई दिनचर्या तय नहीं है',
  ),
  'zh-Hans': (
    summary: '今日例行事项 {done}/{planned}',
    empty: '今天没有计划中的例行事项',
  ),
};

void _checkEnums(Locale locale, Map<String, String> expected) {
  for (final domain in TemplateDomain.values) {
    expect(
      TemplateL10n.domainLabelForLocale(locale, domain),
      expected['@enum.domain.${domain.name}'],
    );
  }
  for (final difficulty in TemplateDifficulty.values) {
    expect(
      TemplateL10n.difficultyLabelForLocale(locale, difficulty),
      expected['@enum.difficulty.${difficulty.name}'],
    );
  }
  for (final evidence in EvidenceLevel.values) {
    expect(
      TemplateL10n.evidenceLevelLabelForLocale(locale, evidence),
      expected['@enum.evidence.${evidence.name}'],
    );
    expect(
      TemplateL10n.evidenceLevelDescriptionForLocale(locale, evidence),
      expected['@enum.evidenceDescription.${evidence.name}'],
    );
  }
}

void main() {
  for (final variant in _variants.entries) {
    test('template2063 lookup and enum contract ${variant.key}', () {
      final expected = _read(
        'lib/features/templates/data/l10n/template_${variant.key}.json',
      );
      expect(expected, hasLength(2063));
      expect(
        expected.keys.where((key) => key.startsWith('@enum.')),
        hasLength(31),
      );
      for (final entry in expected.entries) {
        if (entry.key.startsWith('@enum.')) continue;
        final dot = entry.key.indexOf('.');
        expect(dot, greaterThan(0));
        expect(
          TemplateL10n.resolveForLocale(
            variant.value,
            entry.key.substring(0, dot),
            entry.key.substring(dot + 1),
            'RAW',
          ),
          entry.value,
          reason: '${variant.key}:${entry.key}',
        );
      }
      _checkEnums(variant.value, expected);
    });

    test('bloodwork119 explicit ID/field contract ${variant.key}', () {
      final expected = _read(
        'lib/features/health/screens/bloodwork/l10n/bloodwork_${variant.key}.json',
      );
      expect(expected, hasLength(119));
      // The EN class is deliberately a localeName carrier for this isolated
      // data-copy test. This does NOT test the generated ARB subclasses.
      final l10n = AppLocalizationsEn(variant.key);
      final visited = <String>{};
      for (final marker in kBloodMarkers) {
        final prefix = 'marker.${marker.id}';
        expect(marker.nameOf(l10n), expected['$prefix.name']);
        expect(marker.descriptionOf(l10n), expected['$prefix.description']);
        visited.addAll(['$prefix.name', '$prefix.description']);
      }
      for (final panel in kBloodPanels) {
        final prefix = 'panel.${panel.id}';
        expect(panel.nameOf(l10n), expected['$prefix.name']);
        expect(panel.descriptionOf(l10n), expected['$prefix.description']);
        expect(
          panel.taglineOf(l10n),
          '${l10n.templatesMetaMarkerCount(panel.markerIds.length)} · ${expected['$prefix.topic']}',
        );
        visited.addAll([
          '$prefix.name',
          '$prefix.description',
          '$prefix.topic',
        ]);
      }
      expect(visited, expected.keys.toSet());
    });
  }

  test('TR raw catalog and all enum values remain authored copy', () {
    const locale = Locale('tr');
    expect(
      TemplateL10n.resolveForLocale(locale, 'budget_50_30_20', 'title', 'RAW'),
      'RAW',
    );
    for (final domain in TemplateDomain.values) {
      expect(TemplateL10n.domainLabelForLocale(locale, domain), domain.label);
    }
    for (final difficulty in TemplateDifficulty.values) {
      expect(
        TemplateL10n.difficultyLabelForLocale(locale, difficulty),
        difficulty.label,
      );
    }
    for (final evidence in EvidenceLevel.values) {
      expect(
        TemplateL10n.evidenceLevelLabelForLocale(locale, evidence),
        evidence.label,
      );
      expect(
        TemplateL10n.evidenceLevelDescriptionForLocale(locale, evidence),
        evidence.description,
      );
    }
  });

  test('EN title/content/enum and unknown-key fallback remain available', () {
    const locale = Locale('en');
    expect(
      TemplateL10n.resolveForLocale(locale, 'budget_50_30_20', 'title', 'RAW'),
      '50/30/20 Rule',
    );
    expect(
      TemplateL10n.resolveForLocale(locale, 'zero_based', 'description', 'RAW'),
      'Every cent of monthly income is assigned to a category. Income − expenses = 0. No money is left "idle".',
    );
    expect(
      TemplateL10n.resolveForLocale(locale, '__unknown', 'title', 'RAW'),
      'RAW',
    );
    _checkEnums(locale, _englishEnums);
  });

  test('bloodwork EN/TR tuple values and marker-count prefix stay intact', () {
    final english = AppLocalizationsEn();
    final turkish = AppLocalizationsTr();
    for (final marker in kBloodMarkers) {
      final copy = bloodMarkerCopy[marker.id]!;
      expect(marker.nameOf(english), copy.name.en);
      expect(marker.nameOf(turkish), copy.name.tr);
      expect(marker.descriptionOf(english), copy.description.en);
      expect(marker.descriptionOf(turkish), copy.description.tr);
    }
    for (final panel in kBloodPanels) {
      final copy = bloodPanelCopy[panel.id]!;
      expect(panel.nameOf(english), copy.name.en);
      expect(panel.nameOf(turkish), copy.name.tr);
      expect(panel.descriptionOf(english), copy.description.en);
      expect(panel.descriptionOf(turkish), copy.description.tr);
      expect(
        panel.taglineOf(english),
        '${english.templatesMetaMarkerCount(panel.markerIds.length)} · ${copy.topic.en}',
      );
      expect(
        panel.taglineOf(turkish),
        '${turkish.templatesMetaMarkerCount(panel.markerIds.length)} · ${copy.topic.tr}',
      );
    }
  });

  test('home-widget summary/empty golden copy across fourteen locales', () {
    for (final expected in _widgetExpected.entries) {
      for (final done in [0, 3, 5]) {
        expect(
          widgetSummaryLine(done: done, planned: 5, localeCode: expected.key),
          expected.value.summary
              .replaceAll('{done}', '$done')
              .replaceAll('{planned}', '5'),
        );
      }
      expect(widgetEmptyLine(expected.key), expected.value.empty);
    }
    expect(widgetEmptyLine('zh-Hant-TW'), _widgetExpected['en']!.empty);
  });

  test('Spanish and Portuguese dialects use the shipped regional variants', () {
    for (final pair in [
      (locale: const Locale('es', 'MX'), suffix: 'es_419', tag: 'es-419'),
      (locale: const Locale('es', 'ES'), suffix: 'es_419', tag: 'es-419'),
      (locale: const Locale('pt', 'PT'), suffix: 'pt_BR', tag: 'pt-BR'),
      (locale: const Locale('pt', 'BR'), suffix: 'pt_BR', tag: 'pt-BR'),
    ]) {
      final templates = _read(
        'lib/features/templates/data/l10n/template_${pair.suffix}.json',
      );
      final blood = _read(
        'lib/features/health/screens/bloodwork/l10n/bloodwork_${pair.suffix}.json',
      );
      expect(
        TemplateL10n.resolveForLocale(
          pair.locale,
          'zero_based',
          'title',
          'RAW',
        ),
        templates['zero_based.title'],
      );
      final marker = kBloodMarkers.firstWhere((marker) => marker.id == 'hgb');
      expect(
        marker.nameOf(AppLocalizationsEn(pair.locale.toLanguageTag())),
        blood['marker.hgb.name'],
      );
      for (final tag in [
        pair.locale.toLanguageTag(),
        pair.locale.toString(),
        pair.locale.languageCode,
      ]) {
        expect(
          widgetSummaryLine(done: 2, planned: 4, localeCode: tag),
          _widgetExpected[pair.tag]!.summary
              .replaceAll('{done}', '2')
              .replaceAll('{planned}', '4'),
        );
      }
    }
  });
}
