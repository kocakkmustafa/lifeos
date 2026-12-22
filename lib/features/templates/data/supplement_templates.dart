import 'package:flutter/material.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// Takviye takip şablonları (L2-197-R1, kural Y6).
///
/// Şablonlar kullanıcının zaten kullandığı takviyeyi not etmesi içindir. Miktar,
/// sıklık, süre ve "şuna iyi gelir" iddiası yazılmaz; kimlerin doktoruna sormadan
/// kullanmaması gerektiği yazılır. Koruma:
/// `test/features/templates/template_dose_guard_test.dart`.
class SupplementTemplates {
  static List<PresetTemplate> get all => [
    _foundationalStack,
    _morningStack,
    _eveningStack,
    _preWorkoutStack,
    _veganStack,
    _prebioticFiber,
    _vitaminD3,
    _magnesium,
    _omega3,
  ];

  static const _duration = 'Kendi planına göre';
  static const _subtitle = 'Zaten kullandıkların için';
  static const _listDescription =
      'Bu liste, zaten kullandığın takviyeleri takip etmen için. Bir '
      'öneri değildir; kullanmadıklarını atla.';
  static const _singleDescription =
      'Bu şablon, zaten kullandığın takviyeyi takip etmen için. '
      'Kullanmaya başlaman için bir öneri değildir.';
  static const _rationale =
      'Ne kullandığını yazılı tutarsan doktoruna ve eczacına doğru bilgi '
      'verirsin.';
  static const _ownAmount = 'Yalnızca zaten kullanıyorsan';

  static const _askFirst = TemplateItem(
    name: 'Doktoruna ya da eczacına danış',
    detail: 'Başlamadan, değiştirmeden ya da bırakmadan önce',
    note:
        'Hamileysen, emziriyorsan, bir hastalığın varsa ya da ilaç '
        'kullanıyorsan bu daha da önemli.',
  );

  static final _foundationalStack = const PresetTemplate(
    id: 'foundational',
    title: 'Takviye Listem',
    subtitle: _subtitle,
    description: _listDescription,
    rationale: _rationale,
    icon: Icons.medical_services_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: _duration,
    items: [
      TemplateItem(name: 'D3 Vitamini', detail: _ownAmount),
      TemplateItem(name: 'Magnezyum Glisinat', detail: _ownAmount),
      TemplateItem(name: 'Omega-3 (EPA+DHA)', detail: _ownAmount),
      _askFirst,
      TemplateItem(
        name: 'Dikkat',
        detail:
            'Böbrek hastalığın, yüksek kalsiyumun, paratiroit hastalığın, '
            'sarkoidozun veya atriyal fibrilasyon öykün varsa ya da kan '
            'sulandırıcı kullanıyorsan doktoruna sormadan kullanma.',
      ),
    ],
  );

  static final _morningStack = const PresetTemplate(
    id: 'morning_stack',
    title: 'Sabah Takviyelerim',
    subtitle: _subtitle,
    description: _listDescription,
    rationale: _rationale,
    icon: Icons.wb_sunny_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: _duration,
    items: [
      TemplateItem(name: 'D3 Vitamini', detail: _ownAmount),
      TemplateItem(name: 'B-Kompleks', detail: _ownAmount),
      TemplateItem(name: 'Kreatin Monohidrat', detail: _ownAmount),
      TemplateItem(name: 'Rhodiola', detail: _ownAmount),
      _askFirst,
      TemplateItem(
        name: 'Dikkat',
        detail: 'Böbrek hastalığın varsa kreatini doktoruna sormadan kullanma.',
      ),
    ],
  );

  static final _eveningStack = const PresetTemplate(
    id: 'evening_stack',
    title: 'Akşam Takviyelerim',
    subtitle: _subtitle,
    description: _listDescription,
    rationale: _rationale,
    icon: Icons.nights_stay_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: _duration,
    items: [
      TemplateItem(name: 'Magnezyum Glisinat', detail: _ownAmount),
      TemplateItem(name: 'Glisin', detail: _ownAmount),
      TemplateItem(name: 'Ashwagandha', detail: _ownAmount),
      TemplateItem(name: 'L-Teanin', detail: _ownAmount),
      _askFirst,
      TemplateItem(
        name: 'Dikkat',
        detail:
            'Böbrek veya otoimmün hastalığın varsa, gebeysen ya da tiroit '
            'ilacı, sakinleştirici veya bağışıklık baskılayıcı '
            'kullanıyorsan doktoruna sormadan kullanma. Sarılık olursa '
            'hemen bırak ve doktora git.',
      ),
    ],
  );

  static final _preWorkoutStack = const PresetTemplate(
    id: 'pre_workout',
    title: 'Antrenman Günü Takviyelerim',
    subtitle: _subtitle,
    description: _listDescription,
    rationale: _rationale,
    icon: Icons.bolt_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: _duration,
    items: [
      TemplateItem(name: 'Kafein', detail: _ownAmount),
      TemplateItem(name: 'Beta-Alanin', detail: _ownAmount),
      TemplateItem(name: 'Sitrülin Malat', detail: _ownAmount),
      TemplateItem(name: 'Kreatin', detail: _ownAmount),
      _askFirst,
      TemplateItem(
        name: 'Dikkat',
        detail: 'Böbrek hastalığın varsa kreatini doktoruna sormadan kullanma.',
      ),
    ],
  );

  static final _veganStack = const PresetTemplate(
    id: 'vegan',
    title: 'Vegan/Vejetaryen Takviye Listem',
    subtitle: _subtitle,
    description: _listDescription,
    rationale: _rationale,
    icon: Icons.eco_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: _duration,
    items: [
      TemplateItem(name: 'B12 (Metilkobalamin)', detail: _ownAmount),
      TemplateItem(name: 'D3 (liken kaynaklı)', detail: _ownAmount),
      TemplateItem(name: 'Yosun Kaynaklı Omega-3', detail: _ownAmount),
      TemplateItem(name: 'Demir', detail: _ownAmount),
      TemplateItem(name: 'Çinko', detail: _ownAmount),
      TemplateItem(name: 'İyot', detail: _ownAmount),
      _askFirst,
      TemplateItem(
        name: 'Dikkat',
        detail:
            'Leber kalıtsal optik nöropatisi varsa siyanokobalamin '
            'kullanma; doktoruna danış.',
      ),
    ],
  );

  static final _prebioticFiber = const PresetTemplate(
    id: 'prebiotic_fiber',
    title: 'Prebiyotik Lif Takibi',
    subtitle: _subtitle,
    description: _singleDescription,
    rationale: _rationale,
    icon: Icons.grass_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: _duration,
    items: [
      TemplateItem(name: 'Prebiyotik lif', detail: _ownAmount),
      _askFirst,
      TemplateItem(
        name: 'Dikkat',
        detail:
            'İnce bağırsakta aşırı bakteri çoğalması (SIBO) varsa kullanma. '
            'İrritabl bağırsak sendromunda önce doktoruna sor.',
      ),
    ],
  );

  static final _vitaminD3 = const PresetTemplate(
    id: 'vitamin_d3',
    title: 'D Vitamini (D3) Takibi',
    subtitle: _subtitle,
    description: _singleDescription,
    rationale: _rationale,
    icon: Icons.wb_sunny_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: _duration,
    items: [
      TemplateItem(name: 'D3 Vitamini', detail: _ownAmount),
      _askFirst,
      TemplateItem(
        name: 'Dikkat',
        detail:
            'Böbrek taşı öykün, yüksek kalsiyum, paratiroit hastalığı, '
            'sarkoidoz veya lenfoma varsa ya da tiyazid veya digoksin '
            'kullanıyorsan doktoruna sormadan kullanma. Aşırı susama, '
            'bulantı, kabızlık, halsizlik veya kafa karışıklığı olursa '
            'bırak ve doktora git.',
      ),
    ],
  );

  static final _magnesium = const PresetTemplate(
    id: 'magnesium',
    title: 'Magnezyum Takibi',
    subtitle: _subtitle,
    description: _singleDescription,
    rationale: _rationale,
    icon: Icons.medication_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: _duration,
    items: [
      TemplateItem(name: 'Magnezyum', detail: _ownAmount),
      _askFirst,
      TemplateItem(
        name: 'Dikkat',
        detail:
            'Böbrek hastalığın varsa ya da antibiyotik, bifosfonat veya '
            'tiroit ilacı kullanıyorsan doktoruna sormadan kullanma.',
      ),
    ],
  );

  static final _omega3 = const PresetTemplate(
    id: 'omega3',
    title: 'Omega-3 Takibi',
    subtitle: _subtitle,
    description: _singleDescription,
    rationale: _rationale,
    icon: Icons.set_meal_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: _duration,
    items: [
      TemplateItem(name: 'Omega-3 (EPA+DHA)', detail: _ownAmount),
      _askFirst,
      TemplateItem(
        name: 'Dikkat',
        detail:
            'Yüksek LDL\'n varsa doktoruna sormadan kullanma. Atriyal '
            'fibrilasyon öykün varsa, kan sulandırıcı kullanıyorsan veya '
            'ameliyat olacaksan doktoruna sormadan kullanma. Balık alerjin '
            'varsa balık yağından kaçın.',
      ),
    ],
  );
}
