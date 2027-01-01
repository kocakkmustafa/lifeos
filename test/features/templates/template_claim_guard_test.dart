import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/onboarding_recommender.dart';
import 'package:lifeos/features/templates/data/template_l10n.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';

import 'template_claim_guard.dart';
import 'template_texts.dart';

void main() {
  test('no template text in any language claims to ease a condition', () {
    final findings = <String>[];
    for (final t in [...TemplateRegistry.all, ...TemplateRegistry.retired]) {
      for (final field in templateFields(t).entries) {
        for (final locale in templateLocales.entries) {
          final text = TemplateL10n.resolveForLocale(
            locale.value,
            t.id,
            field.key,
            field.value,
          );
          final rules = claimFindings(text);
          if (rules.isNotEmpty) {
            findings.add('${locale.key} ${t.id}.${field.key} $rules: $text');
          }
        }
      }
      // Metadata is copied into the routine that the user creates.
      final metadata = claimFindings(t.metadata.values.join(' ; '));
      if (metadata.isNotEmpty) findings.add('metadata ${t.id}: ${t.metadata}');
    }
    expect(
      findings,
      isEmpty,
      reason: '${findings.length} texts:\n${findings.join('\n')}',
    );
  });

  // The start screen after onboarding shows this text as it is.
  test('the starter recommendations pass the same check', () {
    for (final focus in OnboardingFocus.values) {
      for (final minutes in [5, 15, 60]) {
        for (final structured in [true, false]) {
          final text = const OnboardingRecommender()
              .recommend(
                focus: focus,
                minutesPerDay: minutes,
                prefersStructure: structured,
              )
              .rationale;
          expect(claimFindings(text), isEmpty, reason: text);
        }
      }
    }
  });

  group('the guard itself', () {
    test('flags a condition next to a benefit', () {
      // Texts that stood in the templates before L2-197-R1, and new spellings.
      for (final text in [
        'Navy SEAL · anksiyete kontrolü',
        'Navy SEAL · anxiety control',
        '7.000-10.000 adım · mortalite azaltma',
        'Reduce sitting time · pain and pain relief',
        'Evidenced for anxiety, depression, hypertension.',
        '47 RCTs: programs improve anxiety, depression and pain.',
        'A clinical add-on protocol for depression.',
        'Lancet 2021: %33 daha düşük Alzheimer riski.',
        'Walking lowers the risk of cancer',
        'Yürüyüş diyabeti önler',
        'Reduce la ansiedad y el insomnio',
        'Reduz a depressão',
        'Reduce la ansiedad en estudios clínicos',
        'Evidência clínica: reduz a ansiedade',
        'Günlük adımla kardiyometabolik fayda belirginleşir',
        'Verringert Angstzustände und Schlaflosigkeit',
        'Réduit l’anxiété et la douleur',
        'Riduce la depressione',
        'Mengurangi kecemasan',
        'Zmniejsza objawy depresji',
        '不安と抑うつを軽減します',
        '불안과 우울을 줄이는 효과',
        '可降低糖尿病风险',
        'يقلل القلق والاكتئاب',
        'अवसाद और मधुमेह में लाभ',
      ]) {
        expect(
          claimFindings(text),
          contains(ClaimRule.conditionBenefit),
          reason: text,
        );
      }
    });

    test('flags a comparison with a medicine and a named treatment', () {
      for (final text in [
        'RKÇ\'lerde etkisi ibuprofen kadar güçlü',
        'Its effect was as strong as ibuprofen',
        'As effective as a drug',
        'İç çekme en hızlı sakinleştiricidir',
        'Dr. Andrew Weil: "a natural tranquilizer for anxiety"',
        'Suitable for cardiac rehabilitation',
        'CBT-I for sleep',
        'イブプロフェンと同程度',
        '焦虑的天然镇静剂',
        'مهدّئ طبيعي',
      ]) {
        expect(
          claimFindings(text),
          contains(ClaimRule.medicineComparison),
          reason: text,
        );
      }
    });

    // The Hindi safety note asks "who should stay away" as "कौन बचे". The same
    // sentence without that question is an ordinary claim again.
    test('knows "कौन बचे" as a warning, and only that form', () {
      const list =
          'गुर्दा रोग, कमज़ोर प्रतिरक्षा (कच्चे मांस के रोगाणु), फ़ाइबर की कमी।';
      expect(claimFindings('इससे कौन बचे: $list'), isEmpty);
      for (final text in [
        list,
        'इससे: $list',
        'कौन बचेगा: $list',
        'बचे हुए मांस से $list',
      ]) {
        expect(
          claimFindings(text),
          contains(ClaimRule.conditionBenefit),
          reason: text,
        );
      }
    });

    test('allows safety warnings and neutral words', () {
      for (final text in [
        'Böbrek hastalığın varsa protein miktarını doktorunla belirle.',
        'If you have kidney disease, set your protein amount with your doctor.',
        'With uncontrolled hypertension, get medical clearance before starting.',
        'In active PTSD or severe depression, do it under clinician supervision.',
        'Gratitude is not enough on its own for depression.',
        'With anxiety or depression, clinician guidance is recommended.',
        'Con ansiedad o depresión, se recomienda orientación clínica.',
        'Contraindicated in type-1 diabetes; avoid it.',
        '管理されていない高血圧がある場合、医療上の許可を得てください。',
        '高血压未控制者禁用跑步。',
        'Breathe slowly to calm down before a presentation',
        'Improves endurance and lowers resting heart rate',
        'Weight fell by 1.28 kg; LDL rose by 0.12 mmol/L',
        'Low energy raises the risk of bone loss',
        'The "pain of paying" fades with cards',
        'Reduce your monthly spending',
        'Azalt: ekran süresi',
      ]) {
        expect(claimFindings(text), isEmpty, reason: text);
      }
    });
  });
}
