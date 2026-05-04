/// Lab reference ranges library — globally accepted clinical reference
/// intervals for common blood biomarkers, drawn from peer-reviewed clinical
/// guidelines and authoritative health bodies.
///
/// Sources:
/// - ADA. Standards of Care in Diabetes 2024. Diabetes Care 2024;47(Suppl 1)
/// - ACC/AHA. 2018 Guideline on the Management of Blood Cholesterol. Circulation 2019;139:e1082
/// - Endocrine Society. Vitamin D Deficiency Clinical Practice Guideline (Holick MF et al. JCEM 2011;96:1911)
/// - Endocrine Society. Testosterone Therapy in Men with Hypogonadism (Bhasin S et al. JCEM 2018;103:1715)
/// - American Thyroid Association. Thyroid Function Testing Guidelines (Garber JR et al. Endocr Pract 2012;18:988)
/// - KDIGO. 2024 Clinical Practice Guideline for CKD Evaluation and Management. Kidney Int 2024;105(Suppl 4S)
/// - WHO. Hemoglobin Concentrations for the Diagnosis of Anaemia (2011)
/// - AHA/CDC. Markers of Inflammation and Cardiovascular Disease (Pearson TA et al. Circulation 2003;107:499)
/// - AASLD. ALT Upper Reference Limits (Kwo PY et al. Am J Gastroenterol 2017;112:18)
/// - BSH. Guideline for the Laboratory Diagnosis of Iron Deficiency (Snook J et al. Gut 2021;70:2030)
/// - NIH Office of Dietary Supplements — Vitamin/Mineral Fact Sheets (2024)
/// - Matthews DR et al. Diabetologia 1985;28:412 — HOMA-IR
library;

/// Status of a single value relative to reference range.
/// Order matters — used for severity-aware UI sorting and color coding.
enum LabStatus {
  criticalLow,
  low,
  borderlineLow,
  normal,
  optimal,
  borderlineHigh,
  high,
  criticalHigh,
}

/// A single band within a reference range. Sex/age may narrow applicability.
class RangeBand {
  final LabStatus status;
  final String labelTr;
  final double? min; // null = -infinity
  final double? max; // null = +infinity
  final String? sex; // 'M', 'F', null = all
  final int? minAge;
  final int? maxAge;

  const RangeBand({
    required this.status,
    required this.labelTr,
    this.min,
    this.max,
    this.sex,
    this.minAge,
    this.maxAge,
  });

  bool appliesTo({required String? userSex, required int? userAge}) {
    if (sex != null && userSex != null && sex != userSex) return false;
    if (minAge != null && userAge != null && userAge < minAge!) return false;
    if (maxAge != null && userAge != null && userAge > maxAge!) return false;
    return true;
  }

  bool contains(double value) {
    if (min != null && value < min!) return false;
    if (max != null && value >= max!) return false;
    return true;
  }
}

class LabReferenceRange {
  final String id;
  final String nameTr;
  final String nameEn;
  final String panel; // lipid | metabolic | cbc | thyroid | vitamins | inflammation | hormones | insulin
  final String unit;
  final String? siUnit;
  final String? unitConversion; // e.g., "× 0.0259 → mmol/L"
  final String descriptionTr;
  final List<RangeBand> bands;
  final String interpretationTr;
  final String followUpTr;
  final String source;
  final String evidenceNote;
  final String? cautionTr;

  const LabReferenceRange({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    required this.panel,
    required this.unit,
    this.siUnit,
    this.unitConversion,
    required this.descriptionTr,
    required this.bands,
    required this.interpretationTr,
    required this.followUpTr,
    required this.source,
    required this.evidenceNote,
    this.cautionTr,
  });

  /// Resolve the status of [value] for the given user demographics.
  /// Returns null if no band applies (caller must handle).
  LabStatus? statusFor({
    required double value,
    String? userSex,
    int? userAge,
  }) {
    for (final band in bands) {
      if (!band.appliesTo(userSex: userSex, userAge: userAge)) continue;
      if (band.contains(value)) return band.status;
    }
    return null;
  }
}

const List<LabReferenceRange> kLabReferenceRanges = [
  // ╔══════════════════════════════════════════════════════════════════════╗
  // ║  LIPID PANEL                                                         ║
  // ╚══════════════════════════════════════════════════════════════════════╝

  // ── 1. Total Cholesterol ────────────────────────────────────────────────
  LabReferenceRange(
    id: 'total_cholesterol',
    nameTr: 'Total Kolesterol',
    nameEn: 'Total Cholesterol',
    panel: 'lipid',
    unit: 'mg/dL',
    siUnit: 'mmol/L',
    unitConversion: '× 0.0259 → mmol/L',
    descriptionTr:
        'Tüm lipoprotein partiküllerinin (LDL + HDL + VLDL) toplam kolesterol içeriği. '
        'Tek başına sınırlı bilgi verir; LDL ve HDL ile birlikte yorumlanmalı.',
    bands: [
      RangeBand(status: LabStatus.optimal, labelTr: 'İstenen', max: 200),
      RangeBand(status: LabStatus.borderlineHigh, labelTr: 'Sınırda yüksek', min: 200, max: 240),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', min: 240),
    ],
    interpretationTr:
        '<200 mg/dL istenen düzey. 200-239 sınırda — LDL/HDL ile birlikte risk değerlendir. '
        '≥240 yüksek, kardiyovasküler risk artar.',
    followUpTr:
        'LDL, HDL, trigliserit dahil tam lipid paneli iste. Kişisel CV risk skorunu (PCE/SCORE2) '
        'değerlendir. Hekim ile statin endikasyonu konuş.',
    source: 'NCEP ATP III; ACC/AHA 2018 Cholesterol Guideline',
    evidenceNote:
        'Total kolesterol/HDL oranı (>5 yüksek risk) klinik karar verme için tek başına total\'dan '
        'daha güvenilir bir gösterge.',
  ),

  // ── 2. LDL Cholesterol ──────────────────────────────────────────────────
  LabReferenceRange(
    id: 'ldl_cholesterol',
    nameTr: 'LDL Kolesterol',
    nameEn: 'LDL Cholesterol',
    panel: 'lipid',
    unit: 'mg/dL',
    siUnit: 'mmol/L',
    unitConversion: '× 0.0259 → mmol/L',
    descriptionTr:
        '"Kötü" kolesterol — arter duvarına biriken aterojen lipoprotein. '
        'CV hastalık için en güçlü modifiye edilebilir lipid risk faktörü.',
    bands: [
      RangeBand(status: LabStatus.optimal, labelTr: 'Optimal', max: 100),
      RangeBand(status: LabStatus.normal, labelTr: 'Optimale yakın', min: 100, max: 130),
      RangeBand(status: LabStatus.borderlineHigh, labelTr: 'Sınırda yüksek', min: 130, max: 160),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', min: 160, max: 190),
      RangeBand(status: LabStatus.criticalHigh, labelTr: 'Çok yüksek', min: 190),
    ],
    interpretationTr:
        '<100 optimal (CV risk olanlar için <70). 130-159 sınırda. ≥190 ailesel hiperkolesterolemi '
        'şüphesi — hekim değerlendirmesi şart.',
    followUpTr:
        'Diyet (Akdeniz), egzersiz, kilo. ASCVD risk skoru >%7.5 ise statin gündeme gelir. '
        'LDL ≥190 → ilaç + uzman.',
    source: 'ACC/AHA 2018 Cholesterol Guideline (Grundy SM et al. Circulation 2019;139:e1082)',
    evidenceNote:
        'Cholesterol Treatment Trialists Collaboration (Lancet 2010): LDL\'de her 39 mg/dL düşüş, '
        'major vasküler olay riskini -%22 azaltır.',
  ),

  // ── 3. HDL Cholesterol ──────────────────────────────────────────────────
  LabReferenceRange(
    id: 'hdl_cholesterol',
    nameTr: 'HDL Kolesterol',
    nameEn: 'HDL Cholesterol',
    panel: 'lipid',
    unit: 'mg/dL',
    siUnit: 'mmol/L',
    unitConversion: '× 0.0259 → mmol/L',
    descriptionTr:
        '"İyi" kolesterol — periferden karaciğere kolesterol taşır (revers transport). '
        'Yüksek HDL CV koruyucudur ama "yüksek HDL = sağlıklı" basit denklemi son veriler '
        'tarafından sorgulanmıştır (J-curve).',
    bands: [
      // Male
      RangeBand(status: LabStatus.low, labelTr: 'Düşük (risk)', sex: 'M', max: 40),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'M', min: 40, max: 60),
      RangeBand(status: LabStatus.optimal, labelTr: 'Yüksek (koruyucu)', sex: 'M', min: 60),
      // Female
      RangeBand(status: LabStatus.low, labelTr: 'Düşük (risk)', sex: 'F', max: 50),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'F', min: 50, max: 60),
      RangeBand(status: LabStatus.optimal, labelTr: 'Yüksek (koruyucu)', sex: 'F', min: 60),
    ],
    interpretationTr:
        'Erkek <40, kadın <50 mg/dL düşük HDL — CV risk faktörü. ≥60 koruyucu kabul edilir. '
        'Çok yüksek HDL (>100) bazı genetik polimorfizmlerde mortalite ile pozitif korelasyon (J-curve).',
    followUpTr:
        'Aerobik egzersiz, kilo verme, sigara bırakma HDL\'yi artırır. İlaçla HDL artırma denemeleri '
        '(niasin, CETP inhibitör) klinik fayda göstermedi — odak LDL\'de kalsın.',
    source: 'AHA Cholesterol Recommendations; NIH MedlinePlus',
    evidenceNote:
        'Madsen CM et al. Eur Heart J 2017;38:2478 (Copenhagen General Population Study): aşırı yüksek '
        'HDL (>97 erkek, >135 kadın) all-cause mortalite ile pozitif ilişkili (U-shape).',
  ),

  // ── 4. Triglycerides ────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'triglycerides',
    nameTr: 'Trigliserit',
    nameEn: 'Triglycerides',
    panel: 'lipid',
    unit: 'mg/dL',
    siUnit: 'mmol/L',
    unitConversion: '× 0.0113 → mmol/L',
    descriptionTr:
        'Dolaşımdaki ana yağ depolama formu. 9-12 saat açlıkta ölçülür. Yüksek değerler '
        'metabolik sendrom, insülin direnci ve pankreatit riski ile bağlantılıdır.',
    bands: [
      RangeBand(status: LabStatus.optimal, labelTr: 'Normal', max: 150),
      RangeBand(status: LabStatus.borderlineHigh, labelTr: 'Sınırda yüksek', min: 150, max: 200),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', min: 200, max: 500),
      RangeBand(status: LabStatus.criticalHigh, labelTr: 'Çok yüksek (pankreatit riski)', min: 500),
    ],
    interpretationTr:
        '<150 normal. ≥500 mg/dL akut pankreatit riski — acil müdahale gerekir. Karbonhidrat/şeker '
        'tüketimi, alkol, obezite ana modifiye edilebilir nedenlerdir.',
    followUpTr:
        'Şeker/rafine karbonhidrat azalt, alkol kes, omega-3 (EPA/DHA 2-4 g/gün), egzersiz. '
        'İnatçı yüksek değerler için fenofibrate veya icosapent ethyl (REDUCE-IT 2018).',
    source: 'ACC/AHA 2018; Endocrine Society Hypertriglyceridemia Guideline 2012',
    evidenceNote:
        'Bhatt DL et al. NEJM 2019 (REDUCE-IT): icosapent ethyl 4 g/gün CV olaylar -%25 azaltır '
        '(yüksek trigliserit + statin altındaki hastalarda).',
  ),

  // ╔══════════════════════════════════════════════════════════════════════╗
  // ║  METABOLIC PANEL                                                     ║
  // ╚══════════════════════════════════════════════════════════════════════╝

  // ── 5. Fasting Glucose ──────────────────────────────────────────────────
  LabReferenceRange(
    id: 'fasting_glucose',
    nameTr: 'Açlık Glukozu',
    nameEn: 'Fasting Plasma Glucose',
    panel: 'metabolic',
    unit: 'mg/dL',
    siUnit: 'mmol/L',
    unitConversion: '× 0.0555 → mmol/L',
    descriptionTr:
        '8+ saat açlık sonrası plazma glukozu. Diyabet ve prediyabet tarama testlerinden biri. '
        'Tek değer ile diyabet tanısı için iki ayrı günde tekrar gerekir.',
    bands: [
      RangeBand(status: LabStatus.criticalLow, labelTr: 'Hipoglisemi', max: 70),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', min: 70, max: 100),
      RangeBand(status: LabStatus.borderlineHigh, labelTr: 'Prediyabet', min: 100, max: 126),
      RangeBand(status: LabStatus.high, labelTr: 'Diyabet aralığı', min: 126),
    ],
    interpretationTr:
        '<70 hipoglisemi. 70-99 normal. 100-125 prediyabet (bozulmuş açlık glukozu). '
        '≥126 mg/dL iki ayrı günde diyabet tanısı koyar (ADA 2024).',
    followUpTr:
        'Prediyabet: HbA1c + OGTT iste. Yaşam tarzı (kilo -%5-7, MET >150 dk/hf) progresyonu '
        '%58 azaltır (DPP). Diyabet aralığı → endokrin/aile hekimi.',
    source: 'ADA Standards of Care in Diabetes 2024 (Diabetes Care 2024;47[Suppl 1]:S20)',
    evidenceNote:
        'Diabetes Prevention Program (NEJM 2002;346:393): yaşam tarzı müdahalesi prediyabetten '
        'diyabete progresyonu %58, metformin %31 azalttı.',
  ),

  // ── 6. HbA1c ────────────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'hba1c',
    nameTr: 'HbA1c (Glikohemoglobin)',
    nameEn: 'Hemoglobin A1c',
    panel: 'metabolic',
    unit: '%',
    siUnit: 'mmol/mol (IFCC)',
    unitConversion: '(% - 2.15) × 10.929 → mmol/mol',
    descriptionTr:
        'Son 2-3 ayın ortalama kan şekerini yansıtır (eritrosit yarı ömrü ~120 gün). '
        'Açlık şart değil. Diyabet tanısı, takibi ve risk değerlendirmesi için altın standart.',
    bands: [
      RangeBand(status: LabStatus.optimal, labelTr: 'Normal', max: 5.7),
      RangeBand(status: LabStatus.borderlineHigh, labelTr: 'Prediyabet', min: 5.7, max: 6.5),
      RangeBand(status: LabStatus.high, labelTr: 'Diyabet aralığı', min: 6.5),
    ],
    interpretationTr:
        '<%5.7 normal. %5.7-6.4 prediyabet. ≥%6.5 diyabet (iki ayrı günde teyit). Diyabetiklerde '
        'hedef genelde <%7 (gevşek) — ≤%6.5 (sıkı, hipoglisemi riskine göre).',
    followUpTr:
        'Prediyabet: yaşam tarzı + 6 ay sonra tekrar. Diyabet: endokrin, oral antidiyabetikler '
        '(metformin first-line), GLP-1 agonisti veya SGLT2 inhibitörü kardiyo-renal koruma için.',
    source: 'ADA 2024; IFCC standardization',
    evidenceNote:
        'UKPDS (Lancet 1998;352:837): HbA1c\'de %1 mutlak düşüş, mikrovasküler komplikasyon riskini '
        '%37 azaltır.',
    cautionTr:
        'Hemoglobinopati (talasemi, orak hücre), demir eksikliği, yakın kan transfüzyonu HbA1c\'yi '
        'yanıltır — fruktozamin alternatif.',
  ),

  // ── 7. Creatinine ───────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'creatinine',
    nameTr: 'Kreatinin',
    nameEn: 'Serum Creatinine',
    panel: 'metabolic',
    unit: 'mg/dL',
    siUnit: 'µmol/L',
    unitConversion: '× 88.4 → µmol/L',
    descriptionTr:
        'Kas metabolizmasının ürünü; böbrek tarafından filtre edilir. Yüksek değerler böbrek '
        'fonksiyonunda azalmayı gösterir. Tek başına yetmez — eGFR ile yorumlanmalı.',
    bands: [
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'M', min: 0.74, max: 1.35),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'M', min: 1.35),
      RangeBand(status: LabStatus.low, labelTr: 'Düşük', sex: 'M', max: 0.74),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'F', min: 0.59, max: 1.04),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'F', min: 1.04),
      RangeBand(status: LabStatus.low, labelTr: 'Düşük', sex: 'F', max: 0.59),
    ],
    interpretationTr:
        'Kas kütlesi yüksek bireylerde fizyolojik olarak yüksek. Sarkopeni/yaşlılarda düşük — eGFR '
        'gerçek fonksiyonu daha iyi gösterir.',
    followUpTr:
        'Yükselme → eGFR + idrar albümin/kreatinin oranı (UACR). Persistent ≥2 ölçüm 3 ay aralık '
        'ile ↑ → KDIGO\'ya göre KBH değerlendirmesi.',
    source: 'NIH Clinical Center Reference Ranges; KDIGO 2024',
    evidenceNote:
        'Tek kreatinin ölçümü hidrasyon, ilaç (trimetoprim, simetidin) ve kas kütlesinden etkilenir — '
        'eGFR ve persisten ölçüm gerekli.',
  ),

  // ── 8. eGFR ─────────────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'egfr',
    nameTr: 'eGFR (Tahmini Glomerüler Filtrasyon Hızı)',
    nameEn: 'Estimated GFR (CKD-EPI 2021)',
    panel: 'metabolic',
    unit: 'mL/dk/1.73m²',
    descriptionTr:
        'Böbreklerin dakikada filtre ettiği plazma hacminin tahmini. CKD-EPI 2021 (race-free) '
        'denklemi standarttır. KBH (kronik böbrek hastalığı) evreleme temeli.',
    bands: [
      RangeBand(status: LabStatus.optimal, labelTr: 'G1 — Normal', min: 90),
      RangeBand(status: LabStatus.normal, labelTr: 'G2 — Hafif azalmış', min: 60, max: 90),
      RangeBand(status: LabStatus.borderlineLow, labelTr: 'G3a — Orta-hafif', min: 45, max: 60),
      RangeBand(status: LabStatus.low, labelTr: 'G3b — Orta-ağır', min: 30, max: 45),
      RangeBand(status: LabStatus.criticalLow, labelTr: 'G4 — Ağır', min: 15, max: 30),
      RangeBand(status: LabStatus.criticalLow, labelTr: 'G5 — Böbrek yetmezliği', max: 15),
    ],
    interpretationTr:
        'KBH tanısı için <60 mL/dk/1.73m² + 3 ay süreklilik ya da yapısal hasar/albuminüri kanıtı '
        'gerekir. G3a ve sonrası nefroloji konsültasyonu gerektirir.',
    followUpTr:
        'KBH evrelendi → UACR + nefroloji. ACE-I/ARB (proteinüri varsa), SGLT2 inhibitörü '
        '(KDIGO 2024 — diyabet olmasa da renal koruma).',
    source: 'KDIGO 2024 CKD Guideline; Inker LA et al. NEJM 2021;385:1737 (CKD-EPI 2021)',
    evidenceNote:
        'EMPA-KIDNEY (NEJM 2023;388:117): empagliflozin KBH ilerlemesini -%28 azalttı '
        '(diyabetli + diyabetsiz hastalar).',
  ),

  // ── 9. BUN (Urea) ───────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'bun_urea',
    nameTr: 'BUN (Üre Azotu)',
    nameEn: 'Blood Urea Nitrogen',
    panel: 'metabolic',
    unit: 'mg/dL',
    siUnit: 'mmol/L',
    unitConversion: '× 0.357 → mmol/L (üre)',
    descriptionTr:
        'Protein metabolizmasının son ürünü. Karaciğerde üretilir, böbrekten atılır. Hidrasyon, '
        'protein alımı ve böbrek fonksiyonundan etkilenir.',
    bands: [
      RangeBand(status: LabStatus.low, labelTr: 'Düşük', max: 6),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', min: 6, max: 20),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', min: 20),
    ],
    interpretationTr:
        'Yüksek: dehidratasyon, yüksek protein diyeti, böbrek yetmezliği, GIS kanama. Düşük: '
        'düşük protein, ileri karaciğer hastalığı, aşırı sıvı.',
    followUpTr:
        'BUN/kreatinin oranı önemli: >20:1 prerenal (dehidratasyon, kalp yetmezliği), <10:1 '
        'intrinsik renal veya düşük protein.',
    source: 'NIH MedlinePlus Lab Tests; Mayo Clinic Lab Reference',
    evidenceNote:
        'Tek başına klinik karar için zayıf — kreatinin, eGFR, klinik tablo ile birlikte yorumlanır.',
  ),

  // ── 10. ALT (SGPT) ──────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'alt',
    nameTr: 'ALT (SGPT)',
    nameEn: 'Alanine Aminotransferase',
    panel: 'metabolic',
    unit: 'U/L',
    descriptionTr:
        'Karaciğer hücre hasarının en spesifik enzimi. Hepatosit içinde bol; hücre hasarı '
        'olduğunda dolaşıma salınır. NAFLD (alkolsüz yağlı karaciğer) en yaygın yükselme nedeni.',
    bands: [
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'M', min: 7, max: 33),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'M', min: 33),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'F', min: 7, max: 25),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'F', min: 25),
    ],
    interpretationTr:
        'AASLD 2017 yeni "healthy" üst limit: erkek 33, kadın 25 U/L (eski 40-50 limitler obezite '
        'salgını öncesi standartlardan). Persistent yükseklik araştırılmalı.',
    followUpTr:
        'AST/ALT, GGT, total bilirubin, albümin ile karaciğer paneli. Hepatit B/C tarama, '
        'karaciğer USG. NAFLD\'de kilo verme ve egzersiz first-line.',
    source: 'AASLD (Kwo PY et al. Am J Gastroenterol 2017;112:18 — ALT Upper Limits)',
    evidenceNote:
        'Prati D et al. Ann Intern Med 2002: önceki 40 U/L üst limit obez/diyabetik popülasyonu '
        'içerdiğinden geçersiz — sağlıklı popülasyonda 30-33 (E), 19-25 (K).',
  ),

  // ── 11. AST (SGOT) ──────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'ast',
    nameTr: 'AST (SGOT)',
    nameEn: 'Aspartate Aminotransferase',
    panel: 'metabolic',
    unit: 'U/L',
    descriptionTr:
        'Karaciğer + kalp + iskelet kası enzimi. ALT\'den daha az spesifik. AST/ALT oranı '
        'tanısaldır (alkolik hepatit >2, NAFLD <1, viral hepatit ~1).',
    bands: [
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', min: 8, max: 48),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', min: 48),
    ],
    interpretationTr:
        'Tek başına yorumlama yetersiz — ALT ile birlikte değerlendir. AST yüksek + ALT normal: '
        'kas kaynaklı (CK iste) veya hemoliz olabilir.',
    followUpTr:
        'Karaciğer paneli + AST/ALT oranı hesaplama. Kas hasarı şüphesi → CK, miyoglobin.',
    source: 'AASLD; NIH MedlinePlus',
    evidenceNote:
        'Sorbi D et al. Am J Gastroenterol 1999: AST/ALT oranı >2 alkolik karaciğer hastalığı '
        'için sensitif (>%70), spesifik (>%80).',
  ),

  // ── 12. GGT ─────────────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'ggt',
    nameTr: 'GGT (Gama-Glutamil Transferaz)',
    nameEn: 'Gamma-Glutamyl Transferase',
    panel: 'metabolic',
    unit: 'U/L',
    descriptionTr:
        'Safra yolları, karaciğer ve böbrek enzimi. Alkol tüketimine ve karaciğer hasarına çok '
        'duyarlı. ALP yüksekliğinin karaciğer kaynaklı olduğunu doğrulamak için kullanılır.',
    bands: [
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'M', min: 8, max: 61),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'M', min: 61),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'F', min: 5, max: 36),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'F', min: 36),
    ],
    interpretationTr:
        'İzole yüksek GGT en sık alkol veya ilaç (statin, fenobarbital, fenitoin) kaynaklı. '
        'GGT + ALP yüksek → safra yolu obstrüksiyonu (kolestatik hasar).',
    followUpTr:
        'Alkol tüketimini sorgula. ALP, bilirubin ile birlikte değerlendir. Persisten yükseklik '
        '→ karaciğer USG, gastroenteroloji.',
    source: 'NIH MedlinePlus; Mayo Clinic Lab Reference',
    evidenceNote:
        'Ruhl CE, Everhart JE. Gastroenterology 2009: GGT yüksekliği all-cause ve CV mortaliteyle '
        'lineer ilişkili — sadece karaciğer değil, sistemik oksidatif stres göstergesi.',
  ),

  // ╔══════════════════════════════════════════════════════════════════════╗
  // ║  CBC (COMPLETE BLOOD COUNT)                                          ║
  // ╚══════════════════════════════════════════════════════════════════════╝

  // ── 13. Hemoglobin ──────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'hemoglobin',
    nameTr: 'Hemoglobin',
    nameEn: 'Hemoglobin',
    panel: 'cbc',
    unit: 'g/dL',
    siUnit: 'g/L',
    unitConversion: '× 10 → g/L',
    descriptionTr:
        'Eritrositlerdeki oksijen taşıyıcı protein. Anemi tanısının temel göstergesi. WHO '
        'eşikleri yaş, cinsiyet ve gebelik durumuna göre değişir.',
    bands: [
      RangeBand(status: LabStatus.criticalLow, labelTr: 'Ağır anemi', sex: 'M', max: 8),
      RangeBand(status: LabStatus.low, labelTr: 'Anemi', sex: 'M', min: 8, max: 13),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'M', min: 13, max: 17.5),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'M', min: 17.5),
      RangeBand(status: LabStatus.criticalLow, labelTr: 'Ağır anemi', sex: 'F', max: 8),
      RangeBand(status: LabStatus.low, labelTr: 'Anemi', sex: 'F', min: 8, max: 12),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'F', min: 12, max: 15.5),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'F', min: 15.5),
    ],
    interpretationTr:
        'WHO anemi eşikleri (gebe olmayan): erkek <13, kadın <12 g/dL. <8 ağır anemi — '
        'transfüzyon değerlendirmesi. Yüksek değer dehidratasyon veya polisitemi.',
    followUpTr:
        'Anemi: MCV ile sınıflandır (mikro/normo/makrositik), ferritin, B12, folat, retikülosit. '
        'Polisitemi: JAK2 mutasyonu, EPO seviyesi, hematoloji.',
    source: 'WHO. Haemoglobin concentrations for the diagnosis of anaemia (2011)',
    evidenceNote:
        'Dünya genelinde demir eksikliği anemisi en yaygın anemi tipi (~%50). WHO 2008 verisi: '
        'global anemi prevalansı kadınlarda %30, çocuklarda %47.',
  ),

  // ── 14. Hematocrit ──────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'hematocrit',
    nameTr: 'Hematokrit',
    nameEn: 'Hematocrit',
    panel: 'cbc',
    unit: '%',
    descriptionTr:
        'Kandaki hücresel kısmın (esas eritrositler) hacim oranı. Hemoglobin ile paralel hareket '
        'eder; ~3 × Hb formülü yaklaşık doğrudur.',
    bands: [
      RangeBand(status: LabStatus.low, labelTr: 'Düşük', sex: 'M', max: 38.8),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'M', min: 38.8, max: 50),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'M', min: 50),
      RangeBand(status: LabStatus.low, labelTr: 'Düşük', sex: 'F', max: 34.9),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'F', min: 34.9, max: 44.5),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'F', min: 44.5),
    ],
    interpretationTr:
        'Hemoglobin ile birlikte yorumla. Yüksek değer: dehidratasyon, polisitemi, sigara, yüksek '
        'rakım. Düşük: anemi, gebelik, aşırı sıvı.',
    followUpTr:
        'Hemoglobin paralel olarak yorumla; tek başına klinik karar verme aracı değil.',
    source: 'NIH MedlinePlus; Mayo Clinic',
    evidenceNote:
        'Hematokrit yüksekliği viskoziteyi artırır ve tromboz riskini yükseltir — özellikle >55 '
        '(erkek) / >50 (kadın) için klinik dikkat.',
  ),

  // ── 15. WBC ─────────────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'wbc',
    nameTr: 'Beyaz Küre (WBC)',
    nameEn: 'White Blood Cell Count',
    panel: 'cbc',
    unit: '×10³/µL',
    siUnit: '×10⁹/L',
    unitConversion: 'aynı sayı (10³/µL = 10⁹/L)',
    descriptionTr:
        'Toplam lökosit sayısı. Enfeksiyon, inflamasyon, malignite tarama göstergesi. '
        'Diferansiyel (nötrofil/lenfosit/monosit/eozinofil/bazofil) yüzdeleri kritik.',
    bands: [
      RangeBand(status: LabStatus.criticalLow, labelTr: 'Ağır lökopeni', max: 2.0),
      RangeBand(status: LabStatus.low, labelTr: 'Lökopeni', min: 2.0, max: 4.5),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', min: 4.5, max: 11),
      RangeBand(status: LabStatus.high, labelTr: 'Lökositoz', min: 11, max: 30),
      RangeBand(status: LabStatus.criticalHigh, labelTr: 'Ağır lökositoz', min: 30),
    ],
    interpretationTr:
        '<2.0 ağır lökopeni — enfeksiyon riski yüksek. >30 reaktif veya lösemi şüphesi. '
        'Diferansiyel olmadan tek WBC sınırlı bilgi verir.',
    followUpTr:
        'Diferansiyel + periferik yayma. Persistent yüksek/düşük → hematoloji konsültasyonu.',
    source: 'NIH MedlinePlus; ASH (American Society of Hematology)',
    evidenceNote:
        'Etnik varyasyon: benign etnik nötropeni (Afrika, Orta Doğu, Akdeniz) toplamda 3.0-4.5 '
        'WBC normal kabul edilebilir.',
  ),

  // ── 16. Platelets ───────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'platelets',
    nameTr: 'Trombosit',
    nameEn: 'Platelet Count',
    panel: 'cbc',
    unit: '×10³/µL',
    siUnit: '×10⁹/L',
    descriptionTr:
        'Pıhtılaşma için temel hücreler. Düşüklük kanama riskini artırır; yükseklik tromboz '
        'riskini artırabilir.',
    bands: [
      RangeBand(status: LabStatus.criticalLow, labelTr: 'Ağır trombositopeni', max: 50),
      RangeBand(status: LabStatus.low, labelTr: 'Trombositopeni', min: 50, max: 150),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', min: 150, max: 450),
      RangeBand(status: LabStatus.high, labelTr: 'Trombositoz', min: 450, max: 1000),
      RangeBand(status: LabStatus.criticalHigh, labelTr: 'Ağır trombositoz', min: 1000),
    ],
    interpretationTr:
        '<50 spontan kanama riski. <20 acil değerlendirme. >450 reaktif (enfeksiyon, demir '
        'eksikliği) veya esansiyel trombositemi.',
    followUpTr:
        'Düşük → ITP, MDS, hipersplenizm, ilaç değerlendir. Yüksek → reaktif nedenler ekarte, '
        'JAK2 mutasyonu, hematoloji.',
    source: 'NIH MedlinePlus; ASH ITP Guideline 2019',
    evidenceNote:
        'Trombosit fonksiyonu sayıdan bağımsız olarak ilaç (aspirin, klopidogrel) ve hastalıklarda '
        '(üremi, vWD) bozulabilir.',
  ),

  // ── 17. MCV ─────────────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'mcv',
    nameTr: 'MCV (Ortalama Eritrosit Hacmi)',
    nameEn: 'Mean Corpuscular Volume',
    panel: 'cbc',
    unit: 'fL',
    descriptionTr:
        'Eritrositlerin ortalama büyüklüğü. Anemi etyolojisini sınıflar: mikrositik (demir, '
        'talasemi), normositik (kronik hastalık, akut kanama), makrositik (B12, folat, alkol).',
    bands: [
      RangeBand(status: LabStatus.low, labelTr: 'Mikrositik', max: 80),
      RangeBand(status: LabStatus.normal, labelTr: 'Normositik', min: 80, max: 100),
      RangeBand(status: LabStatus.high, labelTr: 'Makrositik', min: 100),
    ],
    interpretationTr:
        'Mikrositik (<80): demir eksikliği (en yaygın), talasemi, kurşun zehirlenmesi. Makrositik '
        '(>100): B12/folat eksikliği, alkol, hipotiroidi, MDS.',
    followUpTr:
        'Mikrositik → ferritin, demir paneli, Hb elektroforezi. Makrositik → B12, folat, TSH, '
        'periferik yayma.',
    source: 'NIH; ASH Anemia Guidelines',
    evidenceNote:
        'RDW (kırmızı küre dağılım genişliği) MCV ile birlikte yorumlandığında daha duyarlıdır — '
        'MCV normal ama RDW yüksek erken demir eksikliğinde görülür.',
  ),

  // ╔══════════════════════════════════════════════════════════════════════╗
  // ║  THYROID PANEL                                                       ║
  // ╚══════════════════════════════════════════════════════════════════════╝

  // ── 18. TSH ─────────────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'tsh',
    nameTr: 'TSH (Tiroid Stimülan Hormon)',
    nameEn: 'Thyroid-Stimulating Hormone',
    panel: 'thyroid',
    unit: 'mIU/L',
    descriptionTr:
        'Hipofizden salgılanır, tiroidi stimüle eder. Tiroid fonksiyonunun en duyarlı tek testi. '
        'Negatif feedback: tiroid hormonu yüksekse TSH düşer, düşükse TSH yükselir.',
    bands: [
      RangeBand(status: LabStatus.criticalLow, labelTr: 'Aşırı baskılı (hipertiroidi)', max: 0.1),
      RangeBand(status: LabStatus.low, labelTr: 'Düşük (hipertiroidi şüphesi)', min: 0.1, max: 0.4),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', min: 0.4, max: 4.0),
      RangeBand(status: LabStatus.borderlineHigh, labelTr: 'Subklinik hipotiroidi', min: 4.0, max: 10),
      RangeBand(status: LabStatus.high, labelTr: 'Aşikar hipotiroidi', min: 10),
    ],
    interpretationTr:
        '0.4-4.0 mIU/L genel referans. Hamilelikte trimestre-spesifik (1. <2.5). >65 yaş üst limit '
        '6-7 mIU/L olabilir. Subklinik hipotiroidi (TSH 4-10, fT4 normal) tartışmalı tedavi.',
    followUpTr:
        'Anormal TSH → fT4 (+ fT3 hipertiroidi şüphesinde). Anti-TPO (Hashimoto), anti-TRAb '
        '(Graves) etyoloji için. Subklinik: 6-12 ay sonra tekrarla.',
    source: 'American Thyroid Association (Garber JR et al. Endocr Pract 2012); ATA 2014 Hypothyroidism Guideline',
    evidenceNote:
        'Surks MI et al. JAMA 2004;291:228 (NHANES III): yaşa göre TSH üst limiti artar, "tek '
        'normal" yerine yaşa-göre referans önerilir.',
  ),

  // ── 19. Free T4 ─────────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'free_t4',
    nameTr: 'Serbest T4 (fT4)',
    nameEn: 'Free Thyroxine',
    panel: 'thyroid',
    unit: 'ng/dL',
    siUnit: 'pmol/L',
    unitConversion: '× 12.87 → pmol/L',
    descriptionTr:
        'Tiroidin ana hormonu — proteinlere bağlı olmayan biyoaktif fraksiyon. TSH ile birlikte '
        'tiroid disfonksiyonunu doğrulamak için kullanılır.',
    bands: [
      RangeBand(status: LabStatus.low, labelTr: 'Düşük (hipotiroidi)', max: 0.8),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', min: 0.8, max: 1.8),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek (hipertiroidi)', min: 1.8),
    ],
    interpretationTr:
        'TSH ile yorumla. TSH yüksek + fT4 düşük: aşikar hipotiroidi. TSH düşük + fT4 yüksek: '
        'aşikar hipertiroidi. TSH yüksek + fT4 normal: subklinik hipotiroidi.',
    followUpTr:
        'Hipotiroidi → levotiroksin, anti-TPO. Hipertiroidi → fT3, anti-TRAb, tiroid USG/sintigrafi, '
        'endokrin.',
    source: 'American Thyroid Association',
    evidenceNote:
        'Total T4 (TBG\'ye bağlı) gebelik, östrojen, kronik hastalıkta yanıltıcı — fT4 standarttır.',
  ),

  // ── 20. Free T3 ─────────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'free_t3',
    nameTr: 'Serbest T3 (fT3)',
    nameEn: 'Free Triiodothyronine',
    panel: 'thyroid',
    unit: 'pg/mL',
    siUnit: 'pmol/L',
    unitConversion: '× 1.536 → pmol/L',
    descriptionTr:
        'En aktif tiroid hormonu — T4\'ten dönüşür. Hipertiroidi şüphesinde fT4 normal kalsa bile '
        'yükselebilir (T3-toksikozis).',
    bands: [
      RangeBand(status: LabStatus.low, labelTr: 'Düşük', max: 2.3),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', min: 2.3, max: 4.2),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek (hipertiroidi)', min: 4.2),
    ],
    interpretationTr:
        'Hipertiroidi tanısı için TSH ve fT4 ile birlikte. Hipotiroidi takibinde rutin değil. '
        'Sick euthyroid sendromunda izole düşebilir.',
    followUpTr:
        'fT3 yüksek → tiroid USG, anti-TRAb, sintigrafi. Endokrin konsültasyonu.',
    source: 'American Thyroid Association',
    evidenceNote:
        'Hipertiroidi vakalarının ~%5\'inde "T3 toksikozis" — fT4 normal, fT3 yüksek görülür.',
  ),

  // ╔══════════════════════════════════════════════════════════════════════╗
  // ║  VITAMINS / MINERALS                                                 ║
  // ╚══════════════════════════════════════════════════════════════════════╝

  // ── 21. Vitamin D (25-OH) ───────────────────────────────────────────────
  LabReferenceRange(
    id: 'vitamin_d_25oh',
    nameTr: 'Vitamin D (25-OH)',
    nameEn: '25-Hydroxyvitamin D',
    panel: 'vitamins',
    unit: 'ng/mL',
    siUnit: 'nmol/L',
    unitConversion: '× 2.5 → nmol/L',
    descriptionTr:
        'Vücudun ana vitamin D depo formu. Yarı ömrü ~3 hafta; total D durumunu gösteren standart '
        'biyobelirteç. 1,25(OH)2D ölçülmez (yarı ömür 4 saat, regüle).',
    bands: [
      RangeBand(status: LabStatus.criticalLow, labelTr: 'Şiddetli yetersizlik', max: 12),
      RangeBand(status: LabStatus.low, labelTr: 'Yetersizlik', min: 12, max: 20),
      RangeBand(status: LabStatus.borderlineLow, labelTr: 'Suboptimal', min: 20, max: 30),
      RangeBand(status: LabStatus.optimal, labelTr: 'Yeterli', min: 30, max: 100),
      RangeBand(status: LabStatus.criticalHigh, labelTr: 'Toksik', min: 100),
    ],
    interpretationTr:
        'Endocrine Society: <20 yetersizlik, 20-29 suboptimal, 30-100 yeterli. IOM daha düşük '
        'eşik (≥20 yeterli) önerir. >100 ng/mL toksisite riski (hiperkalsemi).',
    followUpTr:
        '<20: D3 50,000 IU/hafta × 8 hf, sonra 1,500-2,000 IU/gün idame. 20-30: 1,000-2,000 '
        'IU/gün. Güneş + diyet (yağlı balık, yumurta sarısı, fortifiye süt).',
    source: 'Endocrine Society 2011 (Holick MF et al. JCEM 2011;96:1911); IOM 2011',
    evidenceNote:
        'VITAL trial (NEJM 2019;380:33): D3 2,000 IU/gün CV olay veya kanseri primer prevansiyonda '
        'azaltmadı — eksiklik tedavisi vs. supplementasyon arasında fark var.',
  ),

  // ── 22. Vitamin B12 ─────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'vitamin_b12',
    nameTr: 'Vitamin B12 (Kobalamin)',
    nameEn: 'Vitamin B12 (Cobalamin)',
    panel: 'vitamins',
    unit: 'pg/mL',
    siUnit: 'pmol/L',
    unitConversion: '× 0.738 → pmol/L',
    descriptionTr:
        'DNA sentezi, nörolojik fonksiyon, eritropoez için esansiyel. Vegan diyet, ileri yaş, '
        'metformin/PPI, malabsorpsiyon (atrofik gastrit, ileal hastalık) eksikliğin sık nedenleri.',
    bands: [
      RangeBand(status: LabStatus.low, labelTr: 'Eksiklik', max: 200),
      RangeBand(status: LabStatus.borderlineLow, labelTr: 'Sınırda', min: 200, max: 300),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', min: 300, max: 900),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', min: 900),
    ],
    interpretationTr:
        '<200 eksiklik. 200-300 sınırda — semptom varsa metilmalonik asit (MMA) veya homosistein iste. '
        'Yüksek değer (kronik hastalık, miyeloproliferatif hastalıklar) genellikle klinik anlamsız.',
    followUpTr:
        'Eksiklik: oral B12 1,000-2,000 µg/gün veya IM 1,000 µg/hafta × 4-8, sonra aylık. '
        'Vegan/yaşlı/metformin alanlarda profilaktik 250-500 µg/gün.',
    source: 'NIH ODS Vitamin B12 Fact Sheet (2024); BCSH B12 Guideline (Devalia V et al. Br J Haematol 2014)',
    evidenceNote:
        'Allen LH. Am J Clin Nutr 2009: ileri yaş, vegan diyet ve malabsorpsiyon B12 eksikliğinin '
        'en yaygın nedenleridir; subklinik eksiklik genel popülasyonda %15-20.',
  ),

  // ── 23. Ferritin ────────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'ferritin',
    nameTr: 'Ferritin',
    nameEn: 'Serum Ferritin',
    panel: 'vitamins',
    unit: 'ng/mL',
    siUnit: 'µg/L',
    unitConversion: 'aynı sayı (ng/mL = µg/L)',
    descriptionTr:
        'Vücut demir depolarının en güvenilir göstergesi. Aynı zamanda akut faz reaktanı — '
        'inflamasyonda yapay yükselir, gerçek depo eksikliğini maskeleyebilir.',
    bands: [
      // Adult — sex agnostic for low cutoff (BSH 2020: <30 functional iron deficiency)
      RangeBand(status: LabStatus.criticalLow, labelTr: 'Ağır demir eksikliği', max: 12),
      RangeBand(status: LabStatus.low, labelTr: 'Demir eksikliği', min: 12, max: 30),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'M', min: 30, max: 400),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'M', min: 400),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'F', min: 30, max: 200),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'F', min: 200),
    ],
    interpretationTr:
        'BSH 2020: <30 ng/mL fonksiyonel demir eksikliği. <15 ağır eksiklik. İnflamasyon '
        'varlığında <100 hala eksiklik düşündürür. Yüksek değer hemokromatoz, alkol, '
        'metabolik sendrom, malignite.',
    followUpTr:
        'Eksiklik: oral demir (ferröz sülfat 100-200 mg elemental Fe/gün, gün aşırı emilim daha iyi). '
        'Yüksek + transferin satürasyonu >%45 → HFE genetik testi (hemokromatoz).',
    source: 'BSH (Snook J et al. Gut 2021;70:2030); WHO Anemia Indicators',
    evidenceNote:
        'Stoffel NU et al. Lancet Haematol 2017: gün aşırı oral demir günlük doza göre daha iyi '
        'emilir (hepsidin geri-feedback nedeniyle); yan etkiler azalır.',
  ),

  // ── 24. Serum Iron ──────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'iron_serum',
    nameTr: 'Serum Demir',
    nameEn: 'Serum Iron',
    panel: 'vitamins',
    unit: 'µg/dL',
    siUnit: 'µmol/L',
    unitConversion: '× 0.179 → µmol/L',
    descriptionTr:
        'Dolaşımdaki transferin-bağlı demir miktarı. Diürnal varyasyon büyük (sabah yüksek, akşam '
        'düşük). Tek başına yetmez — TIBC, transferin satürasyonu ve ferritin ile birlikte yorumlanır.',
    bands: [
      RangeBand(status: LabStatus.low, labelTr: 'Düşük', max: 60),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', min: 60, max: 170),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', min: 170),
    ],
    interpretationTr:
        'Demir paneli (Fe + TIBC + transferin sat. + ferritin) birlikte yorumlanmalı. Düşük '
        'Fe + yüksek TIBC + düşük ferritin: demir eksikliği. Düşük Fe + düşük TIBC + normal/yüksek '
        'ferritin: kronik hastalık anemisi.',
    followUpTr:
        'Tam demir paneli ile birlikte değerlendir. Tek "Fe" sonucu klinik karar için yetersiz.',
    source: 'NIH MedlinePlus; Mayo Clinic Lab Reference',
    evidenceNote:
        'Sabah açlıkta ölçüm standart — gün içi varyasyon %30\'a ulaşabilir.',
  ),

  // ╔══════════════════════════════════════════════════════════════════════╗
  // ║  INFLAMMATION                                                        ║
  // ╚══════════════════════════════════════════════════════════════════════╝

  // ── 25. hs-CRP ──────────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'crp_hs',
    nameTr: 'hs-CRP (Yüksek Hassasiyetli CRP)',
    nameEn: 'High-Sensitivity C-Reactive Protein',
    panel: 'inflammation',
    unit: 'mg/L',
    descriptionTr:
        'Karaciğerden salgılanan akut faz reaktanı. Düşük dereceli kronik inflamasyonun en kullanılan '
        'belirteci. Kardiyovasküler risk stratifikasyonu için validate edilmiş.',
    bands: [
      RangeBand(status: LabStatus.optimal, labelTr: 'Düşük CV risk', max: 1.0),
      RangeBand(status: LabStatus.borderlineHigh, labelTr: 'Orta CV risk', min: 1.0, max: 3.0),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek CV risk', min: 3.0, max: 10),
      RangeBand(status: LabStatus.criticalHigh, labelTr: 'Akut inflamasyon/enfeksiyon', min: 10),
    ],
    interpretationTr:
        'AHA/CDC 2003 CV risk: <1 düşük, 1-3 orta, >3 yüksek. >10 mg/L sistemik inflamasyon/'
        'enfeksiyon — 2-3 hafta sonra tekrar (kronik baseline ölçümü için).',
    followUpTr:
        'Yüksek hs-CRP → CV risk yönetimi (LDL, BP, sigara). Persisten >10 mg/L → otoimmün/'
        'inflamasyon hastalık taraması, romatoloji.',
    source: 'AHA/CDC Scientific Statement (Pearson TA et al. Circulation 2003;107:499)',
    evidenceNote:
        'JUPITER trial (NEJM 2008;359:2195): rosuvastatin 20 mg, hs-CRP ≥2 ve LDL <130 olan '
        'hastalarda major CV olay -%44 azalttı.',
  ),

  // ── 26. ESR ─────────────────────────────────────────────────────────────
  LabReferenceRange(
    id: 'esr',
    nameTr: 'ESR (Sedimentasyon)',
    nameEn: 'Erythrocyte Sedimentation Rate (Westergren)',
    panel: 'inflammation',
    unit: 'mm/saat',
    descriptionTr:
        'Eritrositlerin 1 saatte düştüğü mesafe. İnflamasyon, anemi, gebelik, ileri yaşta yükselir. '
        'CRP\'den daha yavaş yanıt verir. Geleneksel inflamasyon belirteci.',
    bands: [
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'M', maxAge: 50, max: 15),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'M', maxAge: 50, min: 15),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'M', minAge: 50, max: 20),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'M', minAge: 50, min: 20),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'F', maxAge: 50, max: 20),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'F', maxAge: 50, min: 20),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'F', minAge: 50, max: 30),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'F', minAge: 50, min: 30),
    ],
    interpretationTr:
        'Yaşa göre üst limit "yaş ÷ 2" (E) veya "(yaş+10) ÷ 2" (K). >100 mm/h → temporal arterit, '
        'malignite, kronik enfeksiyon. CRP ile tutarsızsa CRP daha güvenilir.',
    followUpTr:
        'İzole yüksek ESR + asemptomatik: tekrarla. Klinik bulgu varsa ek inflamasyon belirteçleri, '
        'tarama. >100 acil onkoloji/romatoloji.',
    source: 'Westergren method standard; Mayo Clinic',
    evidenceNote:
        'CRP ESR\'den 6-12 saat daha hızlı yükselir/düşer — akut süreçlerde CRP, kronik takipte '
        'her ikisi birlikte daha bilgilendirici.',
  ),

  // ╔══════════════════════════════════════════════════════════════════════╗
  // ║  HORMONES                                                            ║
  // ╚══════════════════════════════════════════════════════════════════════╝

  // ── 27. Total Testosterone ──────────────────────────────────────────────
  LabReferenceRange(
    id: 'testosterone_total',
    nameTr: 'Total Testosteron',
    nameEn: 'Total Testosterone',
    panel: 'hormones',
    unit: 'ng/dL',
    siUnit: 'nmol/L',
    unitConversion: '× 0.0347 → nmol/L',
    descriptionTr:
        'Erkekte ana androjen — libido, kas kütlesi, kemik dansitesi, eritropoez için kritik. '
        'Sabah 7-10 arası ölçülmeli (diürnal pik). En az 2 ayrı sabah ölçümü tanı için gerekli.',
    bands: [
      RangeBand(status: LabStatus.low, labelTr: 'Hipogonadizm', sex: 'M', max: 264),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', sex: 'M', min: 264, max: 916),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek', sex: 'M', min: 916),
    ],
    interpretationTr:
        'Endocrine Society 2018 (HORMONA-J normaller): <264 ng/dL hipogonadizm, sabah 2 ölçüm + '
        'klinik semptom (düşük libido, ED, yorgunluk, depresif duygulanım) gerekli. SHBG yüksek '
        'durumlarda free T daha güvenilir.',
    followUpTr:
        'Düşük + semptomatik → LH, FSH, prolaktin, ferritin (hemokromatoz), uyku apnesi taraması. '
        'TRT öncesi PSA, hematokrit, kardiyovasküler risk.',
    source: 'Endocrine Society 2018 (Bhasin S et al. JCEM 2018;103:1715)',
    evidenceNote:
        'Travison TG et al. JCEM 2017;102:1161: "harmonized" normal aralık (264-916) HORMONA-J '
        'kohort verisinden — yaş düştükçe normal sınır artmaz.',
    cautionTr:
        'Akut hastalık, opioid kullanımı, obezite testosteronu yapay düşürür — düzeltilebilir '
        'nedenleri ekarte etmeden TRT başlatma.',
  ),

  // ── 28. Estradiol (E2) ──────────────────────────────────────────────────
  LabReferenceRange(
    id: 'estradiol_e2',
    nameTr: 'Estradiol (E2)',
    nameEn: 'Estradiol',
    panel: 'hormones',
    unit: 'pg/mL',
    siUnit: 'pmol/L',
    unitConversion: '× 3.671 → pmol/L',
    descriptionTr:
        'Kadınlarda ana östrojen. Premenopozal seviyeler menstrüel siklusa göre değişir. '
        'Postmenopozal düşüş klinik karar (HRT, osteoporoz) için referans.',
    bands: [
      // Female
      RangeBand(status: LabStatus.low, labelTr: 'Postmenopozal aralık', sex: 'F', max: 30),
      RangeBand(status: LabStatus.normal, labelTr: 'Foliküler faz', sex: 'F', min: 30, max: 100),
      RangeBand(status: LabStatus.high, labelTr: 'Mid-siklus / luteal', sex: 'F', min: 100, max: 400),
      RangeBand(status: LabStatus.criticalHigh, labelTr: 'Aşırı yüksek (gebelik/OHSS şüphesi)', sex: 'F', min: 400),
      // Male reference (low normal)
      RangeBand(status: LabStatus.normal, labelTr: 'Erkek normal', sex: 'M', min: 10, max: 40),
      RangeBand(status: LabStatus.high, labelTr: 'Erkek yüksek', sex: 'M', min: 40),
    ],
    interpretationTr:
        'Kadın: siklusa göre yorumla — gün 3 baseline, mid-siklus 100-400, luteal 50-200. '
        'Postmenopozal <30 normal. Erkek: aromatizasyon (testosteron → E2); >40 jinekomasti riski.',
    followUpTr:
        'Anormal değerler → siklus günü ile birlikte yorumla; FSH, LH, AMH ile fertilite '
        'değerlendirmesi. Erkek yüksek E2 → vücut kompozisyonu, alkol, aromataz inhibitör.',
    source: 'Mayo Clinic Lab Reference; Endocrine Society Menopause Guidelines',
    evidenceNote:
        'Mansfield PK et al. Menopause 2008: E2 perimenopozal dönemde aşırı dalgalanır — tek '
        'ölçüm tanısal değil; semptom + FSH ile birlikte değerlendir.',
  ),

  // ── 29. Morning Cortisol ────────────────────────────────────────────────
  LabReferenceRange(
    id: 'cortisol_morning',
    nameTr: 'Sabah Kortizol (8 AM)',
    nameEn: 'Morning Serum Cortisol',
    panel: 'hormones',
    unit: 'µg/dL',
    siUnit: 'nmol/L',
    unitConversion: '× 27.59 → nmol/L',
    descriptionTr:
        'Adrenal bezden salgılanan ana glukokortikoid. Diürnal ritim — sabah 8\'de pik, gece yarısı '
        'nadir. Adrenal yetmezlik veya Cushing tanısının tarama testi.',
    bands: [
      RangeBand(status: LabStatus.criticalLow, labelTr: 'Adrenal yetmezlik şüphesi', max: 3),
      RangeBand(status: LabStatus.low, labelTr: 'Düşük (sınırda)', min: 3, max: 6),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal AM', min: 6, max: 23),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek (Cushing şüphesi)', min: 23),
    ],
    interpretationTr:
        'Sabah 8 AM <3 µg/dL adrenal yetmezlik için yüksek olasılık. >18 sağlıklı. Cushing '
        'taraması için sabah kortizolu yetmez — gece yarısı tükürük kortizolü, 24-saat idrar '
        'free kortizol veya dexamethasone supresyon testi gerekli.',
    followUpTr:
        'Düşük → ACTH stimülasyon testi (cosyntropin), ACTH seviyesi. Yüksek → Cushing tarama '
        'testleri (1 mg dexamethasone, 24-h UFC, midnight saliva). Endokrin.',
    source: 'Endocrine Society — Adrenal Insufficiency 2016 (Bornstein SR et al.); Cushing 2008 (Nieman LK et al.)',
    evidenceNote:
        'Stres, akut hastalık, gebelik, östrojen tedavisi (CBG\'yi artırır) total kortizolu '
        'yapay yükseltir — şüphede serbest kortizol veya tükürük örneği.',
  ),

  // ╔══════════════════════════════════════════════════════════════════════╗
  // ║  INSULIN / DIABETES                                                  ║
  // ╚══════════════════════════════════════════════════════════════════════╝

  // ── 30. Fasting Insulin ─────────────────────────────────────────────────
  LabReferenceRange(
    id: 'fasting_insulin',
    nameTr: 'Açlık İnsülin',
    nameEn: 'Fasting Insulin',
    panel: 'insulin',
    unit: 'µIU/mL',
    siUnit: 'pmol/L',
    unitConversion: '× 6.945 → pmol/L',
    descriptionTr:
        '8+ saat açlıkta plazma insülin. Tek başına standart referansı yok; HOMA-IR '
        'hesaplamasında glukoz ile birleştirilir: HOMA-IR = (glukoz × insülin) / 405. '
        '>2.5 insülin direnci.',
    bands: [
      RangeBand(status: LabStatus.optimal, labelTr: 'Optimal (insülin duyarlı)', max: 6),
      RangeBand(status: LabStatus.normal, labelTr: 'Normal', min: 6, max: 12),
      RangeBand(status: LabStatus.borderlineHigh, labelTr: 'Sınırda (IR şüphesi)', min: 12, max: 25),
      RangeBand(status: LabStatus.high, labelTr: 'Yüksek (insülin direnci)', min: 25),
    ],
    interpretationTr:
        '<6 µIU/mL optimal. >12 muhtemel insülin direnci — HOMA-IR ile teyit. >25 belirgin IR. '
        'Tek başına insülin tanısal değil; HOMA-IR + klinik (santral obezite, akantozis nigrikans, '
        'PCOS) ile birlikte yorumlanır.',
    followUpTr:
        'HOMA-IR hesapla. Yüksek IR → kilo (-%5-10), düşük karbonhidrat, MET >150 dk/hf, '
        'metformin (PCOS veya prediyabet ile birlikte). Endokrin/dahiliye.',
    source: 'Matthews DR et al. Diabetologia 1985;28:412 (HOMA-IR); Endocrine Society',
    evidenceNote:
        'HOMA-IR ≥2.5 ABD popülasyonunda %25, Türkiye METSAR çalışmasında %32-37 (Türkiye '
        'Endokrinoloji ve Metabolizma Derneği). En yaygın subklinik metabolik bozukluk.',
  ),
];
