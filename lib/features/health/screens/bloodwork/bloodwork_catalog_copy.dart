import 'package:flutter/widgets.dart' show Locale;

import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';

part 'bloodwork_locales.g.dart';

typedef CatalogText = ({String en, String tr});
typedef BloodMarkerCopy = ({CatalogText name, CatalogText description});
typedef BloodPanelCopy = ({
  CatalogText name,
  CatalogText topic,
  CatalogText description,
});

String _text(CatalogText copy, AppLocalizations l10n, {required String key}) {
  // The explicit caller key identifies the marker/panel and field. Equal
  // display strings or equal en/tr tuples must never select another entry.
  final locale =
      AppLocale.fromStoredTag(l10n.localeName) ??
      Locale(l10n.localeName.split(RegExp('[-_]')).first.toLowerCase());
  final tag = AppLocale.tagOf(locale);
  if (tag == 'tr') return copy.tr;
  return _bloodworkLocales[tag]?[key] ?? copy.en;
}

/// Search only: Turkish dotted/dotless I must also match upper-case queries.
/// Never use this normalized text as a display label or persistence key.
String catalogSearchKey(String value) =>
    value.replaceAll('İ', 'i').replaceAll('ı', 'i').toLowerCase().trim();

/// Presentation only: IDs, units, ranges and persisted values live in the
/// original catalog. Descriptions identify tests; they do not diagnose causes
/// or endorse the catalog's clinical thresholds.
const bloodMarkerCopy = <String, BloodMarkerCopy>{
  "hgb": (
    name: (en: "Hemoglobin", tr: "Hemoglobin"),
    description: (
      en: "Oxygen-carrying protein in red blood cells.",
      tr: "Kırmızı kan hücrelerinde oksijen taşıyan protein.",
    ),
  ),
  "hct": (
    name: (en: "Hematocrit", tr: "Hematokrit"),
    description: (
      en: "The proportion of blood volume occupied by red blood cells.",
      tr: "Kandaki kırmızı hücrelerin hacim oranı.",
    ),
  ),
  "rbc": (
    name: (en: "Red blood cells", tr: "Eritrosit"),
    description: (
      en: "Red blood cell count.",
      tr: "Kırmızı kan hücresi sayısı.",
    ),
  ),
  "wbc": (
    name: (en: "White blood cells", tr: "Lökosit"),
    description: (
      en: "White blood cell count.",
      tr: "Beyaz kan hücresi sayısı.",
    ),
  ),
  "plt": (
    name: (en: "Platelets", tr: "Trombosit"),
    description: (en: "Platelet count.", tr: "Trombosit sayısı."),
  ),
  "mcv": (
    name: (en: "MCV (mean cell volume)", tr: "MCV (Ortalama Hücre Hacmi)"),
    description: (
      en: "Average red blood cell volume.",
      tr: "Ortalama kırmızı kan hücresi hacmi.",
    ),
  ),
  "glucose": (
    name: (en: "Fasting glucose", tr: "Açlık Glikozu"),
    description: (
      en: "Blood glucose measured after fasting.",
      tr: "Açlık sonrası ölçülen kan glikozu.",
    ),
  ),
  "hba1c": (
    name: (en: "HbA1c", tr: "HbA1c"),
    description: (
      en: "Glycated hemoglobin (HbA1c).",
      tr: "Glikozillenmiş hemoglobin (HbA1c).",
    ),
  ),
  "insulin": (
    name: (en: "Fasting insulin", tr: "Açlık İnsülini"),
    description: (
      en: "Insulin measured after fasting.",
      tr: "Açlık sonrası ölçülen insülin.",
    ),
  ),
  "homa_ir": (
    name: (en: "HOMA-IR", tr: "HOMA-IR"),
    description: (
      en: "An index calculated from fasting glucose and insulin.",
      tr: "Açlık glikozu ve insülininden hesaplanan bir indeks.",
    ),
  ),
  "total_chol": (
    name: (en: "Total cholesterol", tr: "Toplam Kolesterol"),
    description: (
      en: "Total cholesterol concentration in blood.",
      tr: "Kandaki toplam kolesterol düzeyi.",
    ),
  ),
  "ldl": (
    name: (en: "LDL cholesterol", tr: "LDL Kolesterol"),
    description: (
      en: "Cholesterol carried by low-density lipoproteins.",
      tr: "Düşük yoğunluklu lipoproteinlerin taşıdığı kolesterol.",
    ),
  ),
  "hdl": (
    name: (en: "HDL cholesterol", tr: "HDL Kolesterol"),
    description: (
      en: "Cholesterol carried by high-density lipoproteins.",
      tr: "Yüksek yoğunluklu lipoproteinlerin taşıdığı kolesterol.",
    ),
  ),
  "trig": (
    name: (en: "Triglycerides", tr: "Trigliserid"),
    description: (
      en: "Triglyceride concentration in blood.",
      tr: "Kandaki trigliserid düzeyi.",
    ),
  ),
  "apob": (
    name: (en: "Apolipoprotein B", tr: "Apolipoprotein B"),
    description: (
      en: "Apolipoprotein B concentration.",
      tr: "Apolipoprotein B düzeyi.",
    ),
  ),
  "alt": (
    name: (en: "ALT", tr: "ALT"),
    description: (
      en: "Alanine aminotransferase enzyme measurement.",
      tr: "Alanin aminotransferaz enzimi ölçümü.",
    ),
  ),
  "ast": (
    name: (en: "AST", tr: "AST"),
    description: (
      en: "Aspartate aminotransferase enzyme measurement.",
      tr: "Aspartat aminotransferaz enzimi ölçümü.",
    ),
  ),
  "alp": (
    name: (en: "Alkaline phosphatase", tr: "Alkalen Fosfataz"),
    description: (
      en: "Alkaline phosphatase enzyme measurement.",
      tr: "Alkalen fosfataz enzimi ölçümü.",
    ),
  ),
  "ggt": (
    name: (en: "GGT", tr: "GGT"),
    description: (
      en: "Gamma-glutamyl transferase enzyme measurement.",
      tr: "Gama-glutamil transferaz enzimi ölçümü.",
    ),
  ),
  "bilirubin": (
    name: (en: "Total bilirubin", tr: "Total Bilirubin"),
    description: (
      en: "Total bilirubin concentration in blood.",
      tr: "Kandaki toplam bilirubin düzeyi.",
    ),
  ),
  "creatinine": (
    name: (en: "Creatinine", tr: "Kreatinin"),
    description: (
      en: "Creatinine concentration in blood.",
      tr: "Kandaki kreatinin düzeyi.",
    ),
  ),
  "bun": (
    name: (en: "BUN (blood urea nitrogen)", tr: "BUN (Üre Azotu)"),
    description: (
      en: "Blood urea nitrogen concentration.",
      tr: "Kandaki üre azotu düzeyi.",
    ),
  ),
  "egfr": (
    name: (en: "eGFR", tr: "eGFR"),
    description: (
      en: "Estimated glomerular filtration rate.",
      tr: "Tahmini glomerüler filtrasyon hızı.",
    ),
  ),
  "uric": (
    name: (en: "Uric acid", tr: "Ürik Asit"),
    description: (
      en: "Uric acid concentration in blood.",
      tr: "Kandaki ürik asit düzeyi.",
    ),
  ),
  "tsh": (
    name: (en: "TSH", tr: "TSH"),
    description: (
      en: "Thyroid-stimulating hormone concentration.",
      tr: "Tiroid uyarıcı hormon düzeyi.",
    ),
  ),
  "ft4": (
    name: (en: "Free T4", tr: "Serbest T4"),
    description: (
      en: "Free thyroxine concentration.",
      tr: "Serbest tiroksin düzeyi.",
    ),
  ),
  "ft3": (
    name: (en: "Free T3", tr: "Serbest T3"),
    description: (
      en: "Free triiodothyronine concentration.",
      tr: "Serbest triiyodotironin düzeyi.",
    ),
  ),
  "tpo_ab": (
    name: (en: "Anti-TPO", tr: "Anti-TPO"),
    description: (
      en: "Thyroid peroxidase antibody measurement.",
      tr: "Tiroid peroksidaz antikoru ölçümü.",
    ),
  ),
  "testosterone": (
    name: (en: "Testosterone (total)", tr: "Testosteron (Total)"),
    description: (
      en: "Total testosterone concentration.",
      tr: "Toplam testosteron düzeyi.",
    ),
  ),
  "estradiol": (
    name: (en: "Estradiol", tr: "Östradiol"),
    description: (en: "Estradiol concentration.", tr: "Östradiol düzeyi."),
  ),
  "cortisol": (
    name: (en: "Cortisol (morning)", tr: "Kortizol (Sabah)"),
    description: (
      en: "Cortisol measured in a morning sample.",
      tr: "Sabah örneğinde ölçülen kortizol.",
    ),
  ),
  "dhea_s": (
    name: (en: "DHEA-S", tr: "DHEA-S"),
    description: (
      en: "Dehydroepiandrosterone sulfate concentration.",
      tr: "Dehidroepiandrosteron sülfat düzeyi.",
    ),
  ),
  "vitamin_d": (
    name: (en: "Vitamin D (25-OH)", tr: "Vitamin D (25-OH)"),
    description: (
      en: "25-hydroxyvitamin D concentration.",
      tr: "25-hidroksivitamin D düzeyi.",
    ),
  ),
  "vitamin_b12": (
    name: (en: "Vitamin B12", tr: "Vitamin B12"),
    description: (
      en: "Vitamin B12 concentration in blood.",
      tr: "Kandaki B12 vitamini düzeyi.",
    ),
  ),
  "folate": (
    name: (en: "Folate (B9)", tr: "Folat (B9)"),
    description: (
      en: "Folate concentration in blood.",
      tr: "Kandaki folat düzeyi.",
    ),
  ),
  "vitamin_b6": (
    name: (en: "Vitamin B6", tr: "Vitamin B6"),
    description: (en: "Vitamin B6 measurement.", tr: "B6 vitamini ölçümü."),
  ),
  "ferritin": (
    name: (en: "Ferritin", tr: "Ferritin"),
    description: (
      en: "Ferritin concentration in blood.",
      tr: "Kandaki ferritin düzeyi.",
    ),
  ),
  "iron": (
    name: (en: "Iron (serum)", tr: "Demir (Serum)"),
    description: (en: "Serum iron concentration.", tr: "Serum demir düzeyi."),
  ),
  "magnesium": (
    name: (en: "Magnesium", tr: "Magnezyum"),
    description: (
      en: "Magnesium concentration in blood.",
      tr: "Kandaki magnezyum düzeyi.",
    ),
  ),
  "zinc": (
    name: (en: "Zinc", tr: "Çinko"),
    description: (
      en: "Zinc concentration in blood.",
      tr: "Kandaki çinko düzeyi.",
    ),
  ),
  "sodium": (
    name: (en: "Sodium", tr: "Sodyum"),
    description: (
      en: "Sodium concentration in blood.",
      tr: "Kandaki sodyum düzeyi.",
    ),
  ),
  "potassium": (
    name: (en: "Potassium", tr: "Potasyum"),
    description: (
      en: "Potassium concentration in blood.",
      tr: "Kandaki potasyum düzeyi.",
    ),
  ),
  "calcium": (
    name: (en: "Calcium", tr: "Kalsiyum"),
    description: (
      en: "Calcium concentration in blood.",
      tr: "Kandaki kalsiyum düzeyi.",
    ),
  ),
  "crp": (
    name: (en: "hs-CRP", tr: "hs-CRP"),
    description: (
      en: "High-sensitivity C-reactive protein measurement.",
      tr: "Yüksek hassasiyetli C-reaktif protein ölçümü.",
    ),
  ),
  "esr": (
    name: (en: "ESR", tr: "ESR"),
    description: (
      en: "Erythrocyte sedimentation rate.",
      tr: "Eritrosit sedimantasyon hızı.",
    ),
  ),
  "homocysteine": (
    name: (en: "Homocysteine", tr: "Homosistein"),
    description: (
      en: "Homocysteine concentration in blood.",
      tr: "Kandaki homosistein düzeyi.",
    ),
  ),
  "nt_probnp": (
    name: (en: "NT-proBNP", tr: "NT-proBNP"),
    description: (
      en: "N-terminal pro-B-type natriuretic peptide measurement.",
      tr: "N-terminal pro-B tipi natriüretik peptit ölçümü.",
    ),
  ),
  "lpa": (
    name: (en: "Lp(a)", tr: "Lp(a)"),
    description: (
      en: "Lipoprotein(a) concentration.",
      tr: "Lipoprotein(a) düzeyi.",
    ),
  ),
  "troponin": (
    name: (en: "Troponin I", tr: "Troponin I"),
    description: (
      en: "Troponin I concentration in blood.",
      tr: "Kandaki troponin I düzeyi.",
    ),
  ),
};

/// These are app groupings, not a recommendation to order a laboratory panel.
const bloodPanelCopy = <String, BloodPanelCopy>{
  "cbc": (
    name: (en: "Complete blood count (CBC)", tr: "Tam Kan Sayımı (CBC)"),
    topic: (en: "hematology", tr: "hematoloji"),
    description: (
      en: "A grouping of HGB, HCT, RBC, WBC, PLT and MCV.",
      tr: "HGB, HCT, RBC, WBC, PLT ve MCV grubu.",
    ),
  ),
  "metabolic": (
    name: (en: "Metabolic panel", tr: "Metabolik Panel"),
    topic: (en: "glucose & insulin", tr: "glikoz & insülin"),
    description: (
      en: "A grouping of fasting glucose, HbA1c, fasting insulin and HOMA-IR.",
      tr: "Açlık glikozu, HbA1c, açlık insülini ve HOMA-IR grubu.",
    ),
  ),
  "lipid_full": (
    name: (en: "Extended lipid panel", tr: "Genişletilmiş Lipid Paneli"),
    topic: (en: "lipids", tr: "lipidler"),
    description: (
      en: "Total cholesterol, LDL, HDL, triglycerides and ApoB.",
      tr: "Toplam kolesterol, LDL, HDL, trigliserid ve ApoB.",
    ),
  ),
  "liver_kidney": (
    name: (en: "Liver & kidney", tr: "Karaciğer & Böbrek"),
    topic: (
      en: "liver & kidney markers",
      tr: "karaciğer & böbrek belirteçleri",
    ),
    description: (
      en: "ALT, AST, ALP, GGT, bilirubin, creatinine, BUN, eGFR and uric acid.",
      tr: "ALT, AST, ALP, GGT, bilirubin, kreatinin, BUN, eGFR ve ürik asit.",
    ),
  ),
  "thyroid": (
    name: (en: "Thyroid panel", tr: "Tiroid Paneli"),
    topic: (en: "thyroid markers", tr: "tiroid belirteçleri"),
    description: (
      en: "A grouping of TSH, free T4, free T3 and anti-TPO.",
      tr: "TSH, serbest T4, serbest T3 ve anti-TPO grubu.",
    ),
  ),
  "vit_min": (
    name: (en: "Vitamins & minerals", tr: "Vitamin & Mineral"),
    topic: (en: "micronutrients", tr: "mikro besinler"),
    description: (
      en: "Vitamin D, B12, folate, B6, ferritin, iron, magnesium and zinc.",
      tr: "D vitamini, B12, folat, B6, ferritin, demir, magnezyum ve çinko.",
    ),
  ),
  "longevity": (
    name: (en: "Longevity panel", tr: "Uzun Ömür Paneli"),
    topic: (en: "mixed markers", tr: "karma belirteçler"),
    description: (
      en: "A grouping of hs-CRP, homocysteine, Lp(a), cortisol, testosterone and vitamin D; not a prediction of lifespan.",
      tr: "hs-CRP, homosistein, Lp(a), kortizol, testosteron ve D vitamini grubu; yaşam süresi tahmini değildir.",
    ),
  ),
};

extension BloodMarkerLocalizedCopy on BloodMarker {
  String nameOf(AppLocalizations l10n) {
    final copy = bloodMarkerCopy[id];
    return copy == null ? name : _text(copy.name, l10n, key: 'marker.$id.name');
  }

  String descriptionOf(AppLocalizations l10n) {
    final copy = bloodMarkerCopy[id];
    return copy == null
        ? description
        : _text(copy.description, l10n, key: 'marker.$id.description');
  }
}

extension BloodPanelLocalizedCopy on BloodPanel {
  String nameOf(AppLocalizations l10n) {
    final copy = bloodPanelCopy[id];
    return copy == null ? name : _text(copy.name, l10n, key: 'panel.$id.name');
  }

  String taglineOf(AppLocalizations l10n) {
    final copy = bloodPanelCopy[id];
    if (copy == null) return tagline;
    final count = l10n.templatesMetaMarkerCount(markerIds.length);
    final topic = _text(copy.topic, l10n, key: 'panel.$id.topic');
    return '$count · $topic';
  }

  String descriptionOf(AppLocalizations l10n) {
    final copy = bloodPanelCopy[id];
    return copy == null
        ? description
        : _text(copy.description, l10n, key: 'panel.$id.description');
  }
}
