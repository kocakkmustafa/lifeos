import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Categorization for grouping markers in the UI.
enum BloodMarkerCategory {
  hematology,
  metabolic,
  lipid,
  liver,
  kidney,
  thyroid,
  hormone,
  vitamin,
  mineral,
  inflammation,
  cardiac,
}

extension BloodMarkerCategoryX on BloodMarkerCategory {
  /// Localized category label. Pass the active [AppLocalizations] so the
  /// label follows the device language instead of being hardcoded Turkish.
  String labelOf(AppLocalizations l10n) {
    switch (this) {
      case BloodMarkerCategory.hematology:
        return l10n.bloodCategoryHematology;
      case BloodMarkerCategory.metabolic:
        return l10n.bloodCategoryMetabolic;
      case BloodMarkerCategory.lipid:
        return l10n.bloodCategoryLipid;
      case BloodMarkerCategory.liver:
        return l10n.bloodCategoryLiver;
      case BloodMarkerCategory.kidney:
        return l10n.bloodCategoryKidney;
      case BloodMarkerCategory.thyroid:
        return l10n.bloodCategoryThyroid;
      case BloodMarkerCategory.hormone:
        return l10n.bloodCategoryHormone;
      case BloodMarkerCategory.vitamin:
        return l10n.bloodCategoryVitamin;
      case BloodMarkerCategory.mineral:
        return l10n.bloodCategoryMineral;
      case BloodMarkerCategory.inflammation:
        return l10n.bloodCategoryInflammation;
      case BloodMarkerCategory.cardiac:
        return l10n.bloodCategoryCardiac;
    }
  }

  IconData get icon {
    switch (this) {
      case BloodMarkerCategory.hematology:
        return Icons.water_drop_rounded;
      case BloodMarkerCategory.metabolic:
        return Icons.local_fire_department_rounded;
      case BloodMarkerCategory.lipid:
        return Icons.opacity_rounded;
      case BloodMarkerCategory.liver:
        return Icons.shield_rounded;
      case BloodMarkerCategory.kidney:
        return Icons.filter_alt_rounded;
      case BloodMarkerCategory.thyroid:
        return Icons.radio_button_checked_rounded;
      case BloodMarkerCategory.hormone:
        return Icons.science_rounded;
      case BloodMarkerCategory.vitamin:
        return Icons.wb_sunny_rounded;
      case BloodMarkerCategory.mineral:
        return Icons.grain_rounded;
      case BloodMarkerCategory.inflammation:
        return Icons.bolt_rounded;
      case BloodMarkerCategory.cardiac:
        return Icons.favorite_rounded;
    }
  }
}

/// A tracked blood marker. Only the number, its unit and the laboratory's
/// reference range are shown; the app never labels a value (no clinical
/// verdict, no "optimal" band, no cause text).
class BloodMarker {
  final String id;
  final String name;
  final String shortName;
  final String unit;
  final double refLow;
  final double refHigh;
  final BloodMarkerCategory category;
  final String description;

  const BloodMarker({
    required this.id,
    required this.name,
    required this.shortName,
    required this.unit,
    required this.refLow,
    required this.refHigh,
    required this.category,
    required this.description,
  });

  /// 0..1 position in the reference range for visualization.
  double normalize(double value) {
    final span = refHigh - refLow;
    if (span <= 0) return 0.5;
    return ((value - refLow) / span).clamp(0.0, 1.0);
  }
}

class BloodPanel {
  final String id;
  final String name;
  final String tagline;
  final String description;
  final List<String> markerIds;
  final IconData icon;
  final Color accent;

  const BloodPanel({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.markerIds,
    required this.icon,
    required this.accent,
  });
}

// ══════════════════════════════════════════════════════════════════════════
// Marker catalog — ~60 commonly tracked blood markers
// ══════════════════════════════════════════════════════════════════════════

const List<BloodMarker> kBloodMarkers = [
  // ── Hematology ──────────────────────────────────────────────────────
  BloodMarker(
    id: 'hgb',
    name: 'Hemoglobin',
    shortName: 'HGB',
    unit: 'g/dL',
    refLow: 12.0,
    refHigh: 17.5,
    category: BloodMarkerCategory.hematology,
    description: 'Kırmızı kan hücrelerinde oksijen taşıyan protein.',
  ),
  BloodMarker(
    id: 'hct',
    name: 'Hematokrit',
    shortName: 'HCT',
    unit: '%',
    refLow: 36,
    refHigh: 52,
    category: BloodMarkerCategory.hematology,
    description: 'Kandaki kırmızı hücre hacim oranı.',
  ),
  BloodMarker(
    id: 'rbc',
    name: 'Eritrosit',
    shortName: 'RBC',
    unit: 'M/µL',
    refLow: 4.2,
    refHigh: 5.9,
    category: BloodMarkerCategory.hematology,
    description: 'Toplam kırmızı kan hücresi sayısı.',
  ),
  BloodMarker(
    id: 'wbc',
    name: 'Lökosit',
    shortName: 'WBC',
    unit: 'K/µL',
    refLow: 4.0,
    refHigh: 11.0,
    category: BloodMarkerCategory.hematology,
    description: 'Beyaz kan hücresi — bağışıklık sistemi göstergesi.',
  ),
  BloodMarker(
    id: 'plt',
    name: 'Trombosit',
    shortName: 'PLT',
    unit: 'K/µL',
    refLow: 150,
    refHigh: 400,
    category: BloodMarkerCategory.hematology,
    description: 'Kanın pıhtılaşmasında rol alan hücreler.',
  ),
  BloodMarker(
    id: 'mcv',
    name: 'MCV (Ortalama Hücre Hacmi)',
    shortName: 'MCV',
    unit: 'fL',
    refLow: 80,
    refHigh: 100,
    category: BloodMarkerCategory.hematology,
    description: 'Ortalama kırmızı hücre boyutu.',
  ),

  // ── Metabolic ───────────────────────────────────────────────────────
  BloodMarker(
    id: 'glucose',
    name: 'Açlık Glikozu',
    shortName: 'GLU',
    unit: 'mg/dL',
    refLow: 70,
    refHigh: 99,
    category: BloodMarkerCategory.metabolic,
    description: 'Açlık kan şekeri; insülin duyarlılığının göstergesi.',
  ),
  BloodMarker(
    id: 'hba1c',
    name: 'HbA1c',
    shortName: 'A1C',
    unit: '%',
    refLow: 4.0,
    refHigh: 5.6,
    category: BloodMarkerCategory.metabolic,
    description: '3 aylık ortalama kan şekeri.',
  ),
  BloodMarker(
    id: 'insulin',
    name: 'Açlık İnsülini',
    shortName: 'INS',
    unit: 'µIU/mL',
    refLow: 2.0,
    refHigh: 25.0,
    category: BloodMarkerCategory.metabolic,
    description: 'İnsülin direnci için kritik.',
  ),
  BloodMarker(
    id: 'homa_ir',
    name: 'HOMA-IR',
    shortName: 'HOMA',
    unit: '',
    refLow: 0.5,
    refHigh: 2.0,
    category: BloodMarkerCategory.metabolic,
    description: 'İnsülin direnci indeksi (glikoz × insülin / 405).',
  ),

  // ── Lipid ───────────────────────────────────────────────────────────
  BloodMarker(
    id: 'total_chol',
    name: 'Toplam Kolesterol',
    shortName: 'CHOL',
    unit: 'mg/dL',
    refLow: 100,
    refHigh: 200,
    category: BloodMarkerCategory.lipid,
    description: 'Kandaki tüm kolesterol türlerinin toplamı.',
  ),
  BloodMarker(
    id: 'ldl',
    name: 'LDL Kolesterol',
    shortName: 'LDL',
    unit: 'mg/dL',
    refLow: 40,
    refHigh: 100,
    category: BloodMarkerCategory.lipid,
    description: 'Düşük yoğunluklu lipoprotein — "kötü" kolesterol.',
  ),
  BloodMarker(
    id: 'hdl',
    name: 'HDL Kolesterol',
    shortName: 'HDL',
    unit: 'mg/dL',
    refLow: 40,
    refHigh: 100,
    category: BloodMarkerCategory.lipid,
    description: 'Yüksek yoğunluklu lipoprotein — "iyi" kolesterol.',
  ),
  BloodMarker(
    id: 'trig',
    name: 'Trigliserid',
    shortName: 'TG',
    unit: 'mg/dL',
    refLow: 30,
    refHigh: 150,
    category: BloodMarkerCategory.lipid,
    description: 'Kandaki yağ depoları.',
  ),
  BloodMarker(
    id: 'apob',
    name: 'Apolipoprotein B',
    shortName: 'ApoB',
    unit: 'mg/dL',
    refLow: 40,
    refHigh: 125,
    category: BloodMarkerCategory.lipid,
    description: 'Ateroskleroz riski için LDL\'den daha hassas ölçü.',
  ),

  // ── Liver ───────────────────────────────────────────────────────────
  BloodMarker(
    id: 'alt',
    name: 'ALT',
    shortName: 'ALT',
    unit: 'U/L',
    refLow: 7,
    refHigh: 40,
    category: BloodMarkerCategory.liver,
    description: 'Karaciğer hasarının en duyarlı göstergesi.',
  ),
  BloodMarker(
    id: 'ast',
    name: 'AST',
    shortName: 'AST',
    unit: 'U/L',
    refLow: 10,
    refHigh: 40,
    category: BloodMarkerCategory.liver,
    description: 'Karaciğer ve kas hasar göstergesi.',
  ),
  BloodMarker(
    id: 'alp',
    name: 'Alkalen Fosfataz',
    shortName: 'ALP',
    unit: 'U/L',
    refLow: 44,
    refHigh: 147,
    category: BloodMarkerCategory.liver,
    description: 'Karaciğer ve kemik hastalıklarında yükselir.',
  ),
  BloodMarker(
    id: 'ggt',
    name: 'GGT',
    shortName: 'GGT',
    unit: 'U/L',
    refLow: 9,
    refHigh: 48,
    category: BloodMarkerCategory.liver,
    description: 'Alkol ve oksidatif strese duyarlı.',
  ),
  BloodMarker(
    id: 'bilirubin',
    name: 'Total Bilirubin',
    shortName: 'TBIL',
    unit: 'mg/dL',
    refLow: 0.1,
    refHigh: 1.2,
    category: BloodMarkerCategory.liver,
    description: 'Kırmızı hücre yıkım ürünü.',
  ),

  // ── Kidney ──────────────────────────────────────────────────────────
  BloodMarker(
    id: 'creatinine',
    name: 'Kreatinin',
    shortName: 'CREA',
    unit: 'mg/dL',
    refLow: 0.6,
    refHigh: 1.3,
    category: BloodMarkerCategory.kidney,
    description: 'Böbrek fonksiyonunun en yaygın göstergesi.',
  ),
  BloodMarker(
    id: 'bun',
    name: 'BUN (Üre Azotu)',
    shortName: 'BUN',
    unit: 'mg/dL',
    refLow: 7,
    refHigh: 20,
    category: BloodMarkerCategory.kidney,
    description: 'Protein metabolizmasının son ürünü.',
  ),
  BloodMarker(
    id: 'egfr',
    name: 'eGFR',
    shortName: 'eGFR',
    unit: 'mL/min',
    refLow: 60,
    refHigh: 120,
    category: BloodMarkerCategory.kidney,
    description: 'Tahmini glomerüler filtrasyon hızı.',
  ),
  BloodMarker(
    id: 'uric',
    name: 'Ürik Asit',
    shortName: 'UA',
    unit: 'mg/dL',
    refLow: 3.5,
    refHigh: 7.2,
    category: BloodMarkerCategory.kidney,
    description: 'Pürin metabolizması ürünü.',
  ),

  // ── Thyroid ─────────────────────────────────────────────────────────
  BloodMarker(
    id: 'tsh',
    name: 'TSH',
    shortName: 'TSH',
    unit: 'mIU/L',
    refLow: 0.4,
    refHigh: 4.5,
    category: BloodMarkerCategory.thyroid,
    description: 'Tiroid-stimülan hormon; tiroidin birincil göstergesi.',
  ),
  BloodMarker(
    id: 'ft4',
    name: 'Free T4',
    shortName: 'FT4',
    unit: 'ng/dL',
    refLow: 0.8,
    refHigh: 1.8,
    category: BloodMarkerCategory.thyroid,
    description: 'Serbest tiroksin.',
  ),
  BloodMarker(
    id: 'ft3',
    name: 'Free T3',
    shortName: 'FT3',
    unit: 'pg/mL',
    refLow: 2.3,
    refHigh: 4.2,
    category: BloodMarkerCategory.thyroid,
    description: 'Aktif tiroid hormonu.',
  ),
  BloodMarker(
    id: 'tpo_ab',
    name: 'Anti-TPO',
    shortName: 'TPO',
    unit: 'IU/mL',
    refLow: 0,
    refHigh: 35,
    category: BloodMarkerCategory.thyroid,
    description: 'Tiroid peroksidaz antikoru.',
  ),

  // ── Hormone ─────────────────────────────────────────────────────────
  BloodMarker(
    id: 'testosterone',
    name: 'Testosteron (Total)',
    shortName: 'T',
    unit: 'ng/dL',
    refLow: 240,
    refHigh: 950,
    category: BloodMarkerCategory.hormone,
    description: 'Erkeklerde birincil androjen.',
  ),
  BloodMarker(
    id: 'estradiol',
    name: 'Östradiol',
    shortName: 'E2',
    unit: 'pg/mL',
    refLow: 10,
    refHigh: 400,
    category: BloodMarkerCategory.hormone,
    description: 'Birincil östrojen.',
  ),
  BloodMarker(
    id: 'cortisol',
    name: 'Kortizol (Sabah)',
    shortName: 'COR',
    unit: 'µg/dL',
    refLow: 6,
    refHigh: 23,
    category: BloodMarkerCategory.hormone,
    description: 'Stres hormonu; sabah ölçülür.',
  ),
  BloodMarker(
    id: 'dhea_s',
    name: 'DHEA-S',
    shortName: 'DHEA',
    unit: 'µg/dL',
    refLow: 35,
    refHigh: 430,
    category: BloodMarkerCategory.hormone,
    description: 'Adrenal androjen öncülü.',
  ),

  // ── Vitamin ─────────────────────────────────────────────────────────
  BloodMarker(
    id: 'vitamin_d',
    name: 'Vitamin D (25-OH)',
    shortName: 'D',
    unit: 'ng/mL',
    refLow: 30,
    refHigh: 100,
    category: BloodMarkerCategory.vitamin,
    description: 'Güneş vitamini; kemik, bağışıklık, hormon.',
  ),
  BloodMarker(
    id: 'vitamin_b12',
    name: 'Vitamin B12',
    shortName: 'B12',
    unit: 'pg/mL',
    refLow: 200,
    refHigh: 900,
    category: BloodMarkerCategory.vitamin,
    description: 'Sinir sistemi ve kırmızı hücre üretimi.',
  ),
  BloodMarker(
    id: 'folate',
    name: 'Folat (B9)',
    shortName: 'FOL',
    unit: 'ng/mL',
    refLow: 3,
    refHigh: 20,
    category: BloodMarkerCategory.vitamin,
    description: 'DNA sentezi, hücre bölünmesi.',
  ),
  BloodMarker(
    id: 'vitamin_b6',
    name: 'Vitamin B6',
    shortName: 'B6',
    unit: 'ng/mL',
    refLow: 5,
    refHigh: 50,
    category: BloodMarkerCategory.vitamin,
    description: 'Nörotransmitter ve enerji metabolizması.',
  ),

  // ── Mineral ─────────────────────────────────────────────────────────
  BloodMarker(
    id: 'ferritin',
    name: 'Ferritin',
    shortName: 'FER',
    unit: 'ng/mL',
    refLow: 30,
    refHigh: 400,
    category: BloodMarkerCategory.mineral,
    description: 'Depolanmış demir; en iyi demir durumu göstergesi.',
  ),
  BloodMarker(
    id: 'iron',
    name: 'Demir (Serum)',
    shortName: 'FE',
    unit: 'µg/dL',
    refLow: 60,
    refHigh: 170,
    category: BloodMarkerCategory.mineral,
    description: 'Kan serum demir seviyesi.',
  ),
  BloodMarker(
    id: 'magnesium',
    name: 'Magnezyum',
    shortName: 'MG',
    unit: 'mg/dL',
    refLow: 1.7,
    refHigh: 2.4,
    category: BloodMarkerCategory.mineral,
    description: '>300 biyokimyasal tepkime kofaktörü.',
  ),
  BloodMarker(
    id: 'zinc',
    name: 'Çinko',
    shortName: 'ZN',
    unit: 'µg/dL',
    refLow: 70,
    refHigh: 120,
    category: BloodMarkerCategory.mineral,
    description: 'Bağışıklık, yara iyileşmesi, hormon.',
  ),
  BloodMarker(
    id: 'sodium',
    name: 'Sodyum',
    shortName: 'NA',
    unit: 'mmol/L',
    refLow: 135,
    refHigh: 145,
    category: BloodMarkerCategory.mineral,
    description: 'Sıvı-elektrolit dengesi.',
  ),
  BloodMarker(
    id: 'potassium',
    name: 'Potasyum',
    shortName: 'K',
    unit: 'mmol/L',
    refLow: 3.5,
    refHigh: 5.2,
    category: BloodMarkerCategory.mineral,
    description: 'Kalp ritmi ve kas fonksiyonu.',
  ),
  BloodMarker(
    id: 'calcium',
    name: 'Kalsiyum',
    shortName: 'CA',
    unit: 'mg/dL',
    refLow: 8.5,
    refHigh: 10.5,
    category: BloodMarkerCategory.mineral,
    description: 'Kemik, kas, sinir.',
  ),

  // ── Inflammation ────────────────────────────────────────────────────
  BloodMarker(
    id: 'crp',
    name: 'hs-CRP',
    shortName: 'CRP',
    unit: 'mg/L',
    refLow: 0,
    refHigh: 3.0,
    category: BloodMarkerCategory.inflammation,
    description: 'Yüksek hassasiyetli iltihap göstergesi.',
  ),
  BloodMarker(
    id: 'esr',
    name: 'ESR',
    shortName: 'ESR',
    unit: 'mm/h',
    refLow: 0,
    refHigh: 20,
    category: BloodMarkerCategory.inflammation,
    description: 'Eritrosit sedimantasyon hızı.',
  ),
  BloodMarker(
    id: 'homocysteine',
    name: 'Homosistein',
    shortName: 'HCY',
    unit: 'µmol/L',
    refLow: 0,
    refHigh: 15,
    category: BloodMarkerCategory.inflammation,
    description: 'B vitamin durumu ve damar sağlığı.',
  ),

  // ── Cardiac ─────────────────────────────────────────────────────────
  BloodMarker(
    id: 'nt_probnp',
    name: 'NT-proBNP',
    shortName: 'BNP',
    unit: 'pg/mL',
    refLow: 0,
    refHigh: 125,
    category: BloodMarkerCategory.cardiac,
    description: 'Kalp yetmezliği göstergesi.',
  ),
  BloodMarker(
    id: 'lpa',
    name: 'Lp(a)',
    shortName: 'Lp(a)',
    unit: 'nmol/L',
    refLow: 0,
    refHigh: 75,
    category: BloodMarkerCategory.cardiac,
    description: 'Genetik kalp risk faktörü.',
  ),
  BloodMarker(
    id: 'troponin',
    name: 'Troponin I',
    shortName: 'TRO',
    unit: 'ng/mL',
    refLow: 0,
    refHigh: 0.04,
    category: BloodMarkerCategory.cardiac,
    description: 'Kalp kası hasarı göstergesi.',
  ),
];

// ══════════════════════════════════════════════════════════════════════════
// Panel catalog — 7 curated panels mapping to commonly ordered lab packages
// ══════════════════════════════════════════════════════════════════════════

const List<BloodPanel> kBloodPanels = [
  BloodPanel(
    id: 'cbc',
    name: 'Tam Kan Sayımı (CBC)',
    tagline: '6 marker · hematoloji',
    description:
        'Temel kan hücresi sayımı. Anemi, enfeksiyon ve pıhtılaşma sorunlarını tespit eder.',
    markerIds: ['hgb', 'hct', 'rbc', 'wbc', 'plt', 'mcv'],
    icon: Icons.water_drop_rounded,
    accent: LifeTokens.accent,
  ),
  BloodPanel(
    id: 'metabolic',
    name: 'Metabolik Panel',
    tagline: '4 marker · şeker & insülin',
    description: 'Kan şekeri, insülin direnci ve uzun vadeli glikoz kontrolü.',
    markerIds: ['glucose', 'hba1c', 'insulin', 'homa_ir'],
    icon: Icons.local_fire_department_rounded,
    accent: LifeTokens.accent,
  ),
  BloodPanel(
    id: 'lipid_full',
    name: 'Genişletilmiş Lipid Paneli',
    tagline: '5 marker · kalp riski',
    description:
        'Klasik lipid panelin ötesinde ApoB ile daha hassas risk değerlendirmesi.',
    markerIds: ['total_chol', 'ldl', 'hdl', 'trig', 'apob'],
    icon: Icons.opacity_rounded,
    accent: LifeTokens.success,
  ),
  BloodPanel(
    id: 'liver_kidney',
    name: 'Karaciğer & Böbrek',
    tagline: '9 marker · organ fonksiyonu',
    description:
        'ALT, AST, GGT ile karaciğer; kreatinin, BUN, eGFR ile böbrek.',
    markerIds: [
      'alt',
      'ast',
      'alp',
      'ggt',
      'bilirubin',
      'creatinine',
      'bun',
      'egfr',
      'uric',
    ],
    icon: Icons.shield_rounded,
    accent: LifeTokens.success,
  ),
  BloodPanel(
    id: 'thyroid',
    name: 'Tam Tiroid',
    tagline: '4 marker · hormon',
    description:
        'Sadece TSH yetmez. FT3, FT4 ve anti-TPO ile tam tiroid değerlendirmesi.',
    markerIds: ['tsh', 'ft4', 'ft3', 'tpo_ab'],
    icon: Icons.radio_button_checked_rounded,
    accent: LifeTokens.domainEducation,
  ),
  BloodPanel(
    id: 'vit_min',
    name: 'Vitamin & Mineral',
    tagline: '8 marker · mikro besin',
    description:
        'D, B12, folat, demir depoları, magnezyum ve çinko. Performans optimizasyonu için temel.',
    markerIds: [
      'vitamin_d',
      'vitamin_b12',
      'folate',
      'vitamin_b6',
      'ferritin',
      'iron',
      'magnesium',
      'zinc',
    ],
    icon: Icons.wb_sunny_rounded,
    accent: LifeTokens.accent,
  ),
  BloodPanel(
    id: 'longevity',
    name: 'Uzun Ömür Paneli',
    tagline: '6 marker · iltihap & kalp',
    description:
        'hs-CRP, homosistein, Lp(a), kortizol, testosteron, vitamin D. Peter Attia\'nın önerdiği temel markerlar.',
    markerIds: [
      'crp',
      'homocysteine',
      'lpa',
      'cortisol',
      'testosterone',
      'vitamin_d',
    ],
    icon: Icons.auto_awesome_rounded,
    accent: LifeTokens.accent,
  ),
];

/// Lookup a marker by its id. Returns null if not found.
BloodMarker? findMarker(String id) {
  for (final m in kBloodMarkers) {
    if (m.id == id) return m;
  }
  return null;
}
