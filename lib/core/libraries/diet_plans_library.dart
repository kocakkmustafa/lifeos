/// Diet plans library — globally recognized, evidence-based dietary patterns.
///
/// Each plan references peer-reviewed RCTs or major institutional guidelines.
/// Patterns included: Mediterranean (PREDIMED), DASH, USDA MyPlate, Volumetric,
/// Intermittent Fasting (TRE), High Protein, Vegan/Plant-Based, Turkish
/// Traditional (Mediterranean-aligned).
///
/// Sources:
/// - Estruch R et al. NEJM 2018;378:e34 — PREDIMED Mediterranean RCT
/// - Sacks FM et al. NEJM 2001;344:3–10 — DASH-Sodium RCT
/// - U.S. Department of Agriculture & HHS. Dietary Guidelines for Americans 2020-2025
/// - Rolls B. The Volumetrics Eating Plan (2005)
/// - Varady KA et al. Cell Metab 2022;35:56–70 — TRE meta-analysis
/// - Helms ER et al. JISSN 2014;11:20 — protein for resistance trainees
/// - Melina V, Craig W, Levin S. JAND 2016;116:1970–1980 — Vegetarian Diets
/// - Trichopoulou A et al. NEJM 2003;348:2599–2608 — Mediterranean diet & mortality
library;

class DietPlan {
  final String id;
  final String nameTr;
  final String nameEn;
  final String origin; // Mediterranean | American | Global | Turkish
  final String goal; // weight_loss | longevity | performance | maintenance | metabolic_health
  final int? targetCalories;
  final MacroSplit macros;
  final String descriptionTr;
  final List<String> principlesTr;
  final List<String> emphasizeTr;
  final List<String> limitTr;
  final List<MealExample> sampleMeals;
  final String source;
  final String evidenceNote;
  final String? cautionTr;

  const DietPlan({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    required this.origin,
    required this.goal,
    this.targetCalories,
    required this.macros,
    required this.descriptionTr,
    required this.principlesTr,
    required this.emphasizeTr,
    required this.limitTr,
    required this.sampleMeals,
    required this.source,
    required this.evidenceNote,
    this.cautionTr,
  });
}

class MacroSplit {
  final int proteinPct;
  final int carbsPct;
  final int fatPct;
  const MacroSplit({
    required this.proteinPct,
    required this.carbsPct,
    required this.fatPct,
  });
}

class MealExample {
  final String mealType; // breakfast | lunch | dinner | snack
  final String nameTr;
  final String approxKcal;
  final String descriptionTr;
  const MealExample({
    required this.mealType,
    required this.nameTr,
    required this.approxKcal,
    required this.descriptionTr,
  });
}

const List<DietPlan> kDietPlans = [
  // ── 1. Mediterranean (PREDIMED) ─────────────────────────────────────────
  DietPlan(
    id: 'mediterranean',
    nameTr: 'Akdeniz Diyeti',
    nameEn: 'Mediterranean Diet',
    origin: 'Mediterranean',
    goal: 'longevity',
    macros: MacroSplit(proteinPct: 18, carbsPct: 47, fatPct: 35),
    descriptionTr:
        'Sebze, meyve, baklagil, balık, sızma zeytinyağı temelli. Az kırmızı et, '
        'az işlenmiş şeker. Dünyanın en güçlü kanıt-tabanı olan diyet — kardiyovasküler '
        'olayları %30 düşürdüğü gösterilmiş (PREDIMED, NEJM 2018).',
    principlesTr: [
      'Her ana öğünde sebze veya meyve',
      'Sızma zeytinyağı temel yağ kaynağı (>3 yemek kaşığı/gün)',
      'Haftada 2+ porsiyon yağlı balık (somon, sardalya, hamsi)',
      'Baklagil, fındık-ceviz, tam tahıl bol',
      'Şarap (ölçülü, kişiye göre opsiyonel)',
    ],
    emphasizeTr: [
      'Sızma zeytinyağı', 'Yağlı balık', 'Baklagil',
      'Yeşil yapraklı sebze', 'Domates', 'Ceviz/badem',
      'Tam tahıl', 'Yoğurt/kefir',
    ],
    limitTr: [
      'Kırmızı et (haftada 1-2 porsiyon)',
      'İşlenmiş et (sosis, sucuk)',
      'Rafine şeker',
      'Beyaz un ürünleri',
    ],
    sampleMeals: [
      MealExample(
          mealType: 'breakfast',
          nameTr: 'Tam buğday tost + zeytinyağı + domates + zeytin',
          approxKcal: '400-450 kcal',
          descriptionTr: '2 dilim tam buğday, zeytinyağı, domates, peynir, zeytin'),
      MealExample(
          mealType: 'lunch',
          nameTr: 'Mercimek çorbası + sebze salata + zeytinyağı',
          approxKcal: '500-600 kcal',
          descriptionTr: 'Mercimek + bulgurlu salata + sızma zeytinyağı'),
      MealExample(
          mealType: 'dinner',
          nameTr: 'Izgara somon + bulgur + roka',
          approxKcal: '600-700 kcal',
          descriptionTr: 'Somon (150g), bulgur, sebze garnitür, zeytinyağı'),
    ],
    source: 'Estruch R et al. NEJM 2018;378:e34 (PREDIMED RCT, n=7,447)',
    evidenceNote:
        'Major CV events ↓30% over 5 years (HR 0.70, 95% CI 0.54-0.92). '
        'Trichopoulou A et al. (NEJM 2003) all-cause mortality ↓25%.',
  ),

  // ── 2. DASH ──────────────────────────────────────────────────────────────
  DietPlan(
    id: 'dash',
    nameTr: 'DASH Diyeti',
    nameEn: 'DASH Diet',
    origin: 'American',
    goal: 'metabolic_health',
    macros: MacroSplit(proteinPct: 18, carbsPct: 55, fatPct: 27),
    descriptionTr:
        'Dietary Approaches to Stop Hypertension. NHLBI tarafından tasarlanmış, '
        'kan basıncını düşürmek için en etkili diyet pattern\'i. Düşük sodyum, '
        'yüksek potasyum/magnezyum/kalsiyum.',
    principlesTr: [
      'Günlük sodyum ≤2,300 mg (ideali ≤1,500 mg)',
      '8-10 porsiyon meyve+sebze/gün',
      'Düşük yağlı süt 2-3 porsiyon',
      'Tam tahıl temel karbonhidrat',
      'Az kırmızı et, az tatlı',
    ],
    emphasizeTr: [
      'Yeşil yapraklı sebze', 'Muz/portakal', 'Yağsız süt/yoğurt',
      'Tam tahıl', 'Tavuk/balık', 'Fasulye/mercimek',
    ],
    limitTr: [
      'Tuz (sosis, salam, hazır çorba)',
      'Şeker (gazlı içecekler, tatlılar)',
      'Doymuş yağ (tereyağı, kırmızı et yağı)',
    ],
    sampleMeals: [
      MealExample(
          mealType: 'breakfast',
          nameTr: 'Yulaf + muz + ceviz',
          approxKcal: '350-400 kcal',
          descriptionTr: 'Yulaf ezmesi, süt, muz dilimleri, 1 avuç ceviz'),
      MealExample(
          mealType: 'lunch',
          nameTr: 'Tavuk salata sandviç + meyve',
          approxKcal: '500 kcal',
          descriptionTr: 'Tam buğday ekmeği, ızgara tavuk, marul, domates'),
      MealExample(
          mealType: 'dinner',
          nameTr: 'Fırın somon + esmer pirinç + brokoli',
          approxKcal: '600 kcal',
          descriptionTr: 'Az tuzla pişirilmiş somon, brokoli buharlama'),
    ],
    source: 'Sacks FM et al. NEJM 2001;344:3–10 (DASH-Sodium RCT)',
    evidenceNote:
        'Sistolik kan basıncını -11.4 mmHg, diastolik -5.5 mmHg düşürür. '
        'AHA/ACC 2017 hipertansiyon kılavuzu birinci basamak öneri.',
  ),

  // ── 3. Volumetric (Rolls) ───────────────────────────────────────────────
  DietPlan(
    id: 'volumetric',
    nameTr: 'Volumetrics',
    nameEn: 'Volumetric Eating',
    origin: 'American',
    goal: 'weight_loss',
    macros: MacroSplit(proteinPct: 22, carbsPct: 50, fatPct: 28),
    descriptionTr:
        'Barbara Rolls\'un düşük enerji yoğunluğu (kalori/gram) yaklaşımı. '
        'Bol su ve lif içeren sebze/meyve/çorba ile tokluğu artırır. Kilo verme '
        'için en sürdürülebilir yöntemlerden.',
    principlesTr: [
      'Yiyeceği 4 enerji yoğunluğu kategorisine ayır',
      'Kategori 1 (≤0.6 kcal/g): bolca tüket — sebze, meyve, kepek',
      'Kategori 4 (≥4 kcal/g): kıs — yağ, kuruyemiş, çikolata',
      'Her öğüne büyük salata veya sebze çorbasıyla başla',
    ],
    emphasizeTr: [
      'Sebze çorbaları', 'Salata', 'Tam tahıl',
      'Meyve', 'Yağsız süt', 'Yağsız protein',
    ],
    limitTr: [
      'Cips, kraker, fast food',
      'Yüksek yağlı atıştırmalıklar',
      'Tatlılar',
    ],
    sampleMeals: [
      MealExample(
          mealType: 'breakfast',
          nameTr: 'Sebzeli omlet + meyve',
          approxKcal: '350 kcal',
          descriptionTr: '2 yumurta, ıspanak, mantar + 1 portakal'),
      MealExample(
          mealType: 'lunch',
          nameTr: 'Mercimek çorbası + büyük salata',
          approxKcal: '450 kcal',
          descriptionTr: 'Sebze çorbası ile başla, ardından izgara tavuk salata'),
      MealExample(
          mealType: 'dinner',
          nameTr: 'Sebzeli buharlamada balık',
          approxKcal: '500 kcal',
          descriptionTr: 'Buğulanmış balık + bolca sebze'),
    ],
    source: 'Rolls B. The Volumetrics Eating Plan (2005)',
    evidenceNote:
        'Rolls B et al. Am J Clin Nutr 2005;82(suppl):236S — volumetric '
        'approach RCT: -1.5 kg fazladan kilo kaybı 6 ayda.',
  ),

  // ── 4. Intermittent Fasting 16:8 (TRE) ──────────────────────────────────
  DietPlan(
    id: 'if_16_8',
    nameTr: 'Aralıklı Oruç 16:8',
    nameEn: 'Intermittent Fasting 16:8 (TRE)',
    origin: 'Global',
    goal: 'weight_loss',
    macros: MacroSplit(proteinPct: 25, carbsPct: 40, fatPct: 35),
    descriptionTr:
        'Time-Restricted Eating: 16 saat oruç, 8 saatlik beslenme penceresi. '
        'Genellikle 12:00-20:00 yemek penceresi. Kahvaltıyı atlatır, öğle ile '
        'başlar. İnsulin duyarlılığı ve kalori azaltımı için kullanışlı.',
    principlesTr: [
      '16 saat oruç (su, çay, kahve şeker katmadan serbest)',
      '8 saatte 2-3 öğün',
      'Oruç penceresinde kalori 0',
      'Hafif egzersiz oruç sonunda',
    ],
    emphasizeTr: [
      'Akdeniz/DASH temelli yiyecek seçimi',
      'Yüksek protein (kas korunması)',
      'Bol sebze/meyve',
    ],
    limitTr: [
      'Oruç saatlerinde tatlandırıcı içecek',
      'Pencere açılır açılmaz aşırı şeker',
    ],
    sampleMeals: [
      MealExample(
          mealType: 'lunch',
          nameTr: 'İlk öğün — Bol salata + tavuk',
          approxKcal: '600-700 kcal',
          descriptionTr: 'Yağsız tavuk, tam tahıl, sebze, zeytinyağı'),
      MealExample(
          mealType: 'snack',
          nameTr: 'Yoğurt + ceviz',
          approxKcal: '250 kcal',
          descriptionTr: 'Yağsız yoğurt + ceviz + tarçın'),
      MealExample(
          mealType: 'dinner',
          nameTr: 'Son öğün — Balık + bulgur',
          approxKcal: '600 kcal',
          descriptionTr: 'Izgara balık + bulgur + sebze'),
    ],
    source: 'Varady KA et al. Cell Metab 2022;35:56–70 (TRE meta-analysis)',
    evidenceNote:
        '34 RCT meta-analysis: TRE -1.5 kg kilo kaybı, fasting glucose -3.9 mg/dL, '
        'insülin direnci HOMA-IR -0.5 (vs ad libitum).',
    cautionTr:
        'Hamile, emziren, T1DM, yeme bozukluğu öyküsü olanlara önerilmez. '
        'Hekim onayı al.',
  ),

  // ── 5. High Protein (Helms) ─────────────────────────────────────────────
  DietPlan(
    id: 'high_protein',
    nameTr: 'Yüksek Protein',
    nameEn: 'High Protein for Athletes',
    origin: 'Global',
    goal: 'performance',
    macros: MacroSplit(proteinPct: 30, carbsPct: 45, fatPct: 25),
    descriptionTr:
        '1.6-2.2 g/kg protein hedefli, kas kütlesi koruma/inşa için. Kuvvet '
        'antrenmanı yapanlar, vücut kompozisyonu hedefleyenler için. Helms ve '
        'Aragon\'un evidence-based önerisi.',
    principlesTr: [
      'Vücut ağırlığı kg × 1.6-2.2 = günlük protein gramı',
      '4-5 öğüne yay (her öğün 30-40 g protein)',
      'Kalori dengeli/açık (hedefe göre)',
      'Kuvvet antrenmanı kombinasyonu',
    ],
    emphasizeTr: [
      'Tavuk göğsü', 'Yumurta', 'Yağsız sığır',
      'Balık', 'Yoğurt', 'Süzme peynir', 'Whey protein',
      'Mercimek/bezelye (vegan)',
    ],
    limitTr: [
      'Düşük kaliteli protein (sucuk, salam, sosis)',
      'Şekerli içecek',
    ],
    sampleMeals: [
      MealExample(
          mealType: 'breakfast',
          nameTr: '4 yumurta omlet + yulaf + meyve',
          approxKcal: '550 kcal · 35g protein',
          descriptionTr: '3 tam yumurta + 2 beyaz, yulaf, muz'),
      MealExample(
          mealType: 'lunch',
          nameTr: 'Tavuk göğsü + esmer pirinç + sebze',
          approxKcal: '700 kcal · 50g protein',
          descriptionTr: 'Izgara tavuk 200g + 100g pirinç + sebze'),
      MealExample(
          mealType: 'dinner',
          nameTr: 'Balık + tatlı patates + brokoli',
          approxKcal: '600 kcal · 45g protein',
          descriptionTr: 'Somon 180g, fırın tatlı patates, brokoli'),
    ],
    source: 'Helms ER et al. JISSN 2014;11:20 — protein recs for natural athletes',
    evidenceNote:
        'Morton RW et al. Br J Sports Med 2018 meta: ≥1.6 g/kg protein artırımı '
        'lean mass +0.4 kg ve kuvvet kazanımı sağlar.',
  ),

  // ── 6. Plant-Based / Vegan ──────────────────────────────────────────────
  DietPlan(
    id: 'plant_based',
    nameTr: 'Bitki Temelli (Vegan)',
    nameEn: 'Plant-Based Diet',
    origin: 'Global',
    goal: 'longevity',
    macros: MacroSplit(proteinPct: 18, carbsPct: 60, fatPct: 22),
    descriptionTr:
        'Tüm hayvansal ürünler hariç. Doğru planlanırsa tam besin sağlar; '
        'kardiyovasküler ve kanser riskini düşürür. Academy of Nutrition and '
        'Dietetics: tüm yaşam evrelerinde uygun.',
    principlesTr: [
      'Baklagil her gün',
      'Tam tahıl temel karb',
      'Sebze/meyve bol',
      'Ceviz/tohum esansiyel yağlar için',
      'B12 takviyesi şart',
    ],
    emphasizeTr: [
      'Mercimek, fasulye, nohut', 'Tofu, tempeh',
      'Quinoa, bulgur', 'Yeşil yapraklı sebze',
      'Ceviz, badem, chia', 'Maya (B12)',
    ],
    limitTr: [
      'İşlenmiş "vegan" gıdalar (vegan sosis, yüksek şekerli)',
    ],
    sampleMeals: [
      MealExample(
          mealType: 'breakfast',
          nameTr: 'Yulaf + chia + meyve + soya sütü',
          approxKcal: '450 kcal',
          descriptionTr: 'Yulaf, soya sütü, chia, frenk üzümü, ceviz'),
      MealExample(
          mealType: 'lunch',
          nameTr: 'Mercimek köftesi + bulgur + salata',
          approxKcal: '550 kcal',
          descriptionTr: 'Yeşil mercimek köftesi, bulgur pilavı, çoban salata'),
      MealExample(
          mealType: 'dinner',
          nameTr: 'Tofu + sebze sote + esmer pirinç',
          approxKcal: '550 kcal',
          descriptionTr: 'Marine tofu, brokoli/biber/havuç sote, pirinç'),
    ],
    source: 'Melina V, Craig W, Levin S. JAND 2016;116:1970–1980',
    evidenceNote:
        'AND Position Paper: well-planned vegetarian diets uygun ve sağlıklı; '
        'Tonstad S et al. (Diabetes Care 2009): T2DM riski %32 düşük.',
    cautionTr:
        'B12 takviyesi (her gün 25 mcg) zorunlu. D vitamini, omega-3 (algae), '
        'demir, kalsiyum takip et.',
  ),

  // ── 7. Turkish Traditional (Mediterranean-aligned) ──────────────────────
  DietPlan(
    id: 'turkish_traditional',
    nameTr: 'Türk Geleneksel (Anadolu)',
    nameEn: 'Turkish Traditional (Anatolian)',
    origin: 'Turkish',
    goal: 'maintenance',
    macros: MacroSplit(proteinPct: 17, carbsPct: 50, fatPct: 33),
    descriptionTr:
        'Akdeniz pattern\'inin Anadolu yorumu. Bulgur, mercimek, zeytinyağlı '
        'sebze yemekleri, yoğurt, taze peynir, az kırmızı et. Geleneksel '
        'Türk mutfağı modern bilime tutarlı — Akdeniz diyeti puanı yüksek.',
    principlesTr: [
      'Her gün baklagil veya kuru baklagil yemeği',
      'Bulgur/tam tahıl ekmek temel',
      'Zeytinyağı ana yağ kaynağı',
      'Yoğurt/ayran her ana öğünde',
      'Az kırmızı et (haftada 1-2)',
    ],
    emphasizeTr: [
      'Bulgur', 'Mercimek', 'Nohut', 'Kuru fasulye',
      'Zeytinyağı', 'Yoğurt/ayran', 'Beyaz peynir',
      'Domates/biber/patlıcan', 'Roka/tere',
    ],
    limitTr: [
      'İşlenmiş et (sucuk, salam, sosis)',
      'Tatlı (özellikle şerbetli)',
      'Beyaz ekmek (bütün öğünlerde)',
    ],
    sampleMeals: [
      MealExample(
          mealType: 'breakfast',
          nameTr: 'Türk kahvaltısı (klasik)',
          approxKcal: '450-550 kcal',
          descriptionTr: '2 yumurta, beyaz peynir, zeytin, domates, tam buğday ekmek'),
      MealExample(
          mealType: 'lunch',
          nameTr: 'Mercimek çorbası + bulgur pilavı + cacık',
          approxKcal: '550-650 kcal',
          descriptionTr: 'Kırmızı mercimek + bulgur + yoğurtlu cacık'),
      MealExample(
          mealType: 'dinner',
          nameTr: 'Zeytinyağlı taze fasulye + bulgur + yoğurt',
          approxKcal: '500 kcal',
          descriptionTr: 'Zeytinyağlı fasulye, ayran, salata'),
    ],
    source: 'Ezzati M et al. The Lancet 2015 — Mediterranean-style traditional',
    evidenceNote:
        'Mediterranean Diet Score uyumlu (Trichopoulou et al. NEJM 2003). '
        'TURDEP-II (Türkiye Diabetes 2010) — geleneksel mutfak T2DM ↓.',
  ),

  // ── 8. USDA MyPlate (Balanced) ──────────────────────────────────────────
  DietPlan(
    id: 'usda_balanced',
    nameTr: 'Dengeli Beslenme (USDA MyPlate)',
    nameEn: 'USDA MyPlate Balanced',
    origin: 'American',
    goal: 'maintenance',
    macros: MacroSplit(proteinPct: 18, carbsPct: 50, fatPct: 32),
    descriptionTr:
        'ABD Tarım Bakanlığı\'nın resmî beslenme kılavuzu. Tabağın yarısı '
        'sebze+meyve, çeyreği tahıl, çeyreği protein, yanına süt ürünü. Genel '
        'sağlık bakımı için referans nokta.',
    principlesTr: [
      'Tabağın yarısı sebze + meyve',
      'Çeyrek tahıl (yarısı tam tahıl)',
      'Çeyrek protein (yağsız çeşit)',
      'Yağsız süt veya alternatifi',
      'Şeker, doymuş yağ, sodyum sınırlı',
    ],
    emphasizeTr: [
      'Renkli sebze', 'Tam tahıl', 'Yağsız protein',
      'Yağsız süt', 'Sağlıklı yağ',
    ],
    limitTr: [
      'Eklenen şeker (<%10 kalori)',
      'Doymuş yağ (<%10 kalori)',
      'Sodyum (<2,300 mg)',
    ],
    sampleMeals: [
      MealExample(
          mealType: 'breakfast',
          nameTr: 'Yulaf + meyve + ceviz + süt',
          approxKcal: '400 kcal',
          descriptionTr: 'Tam yulaf, taze meyve, 1 avuç ceviz'),
      MealExample(
          mealType: 'lunch',
          nameTr: 'Tavuk salata + tam tahıl ekmek',
          approxKcal: '500 kcal',
          descriptionTr: 'Izgara tavuk, marul, domates, tam buğday ekmek'),
      MealExample(
          mealType: 'dinner',
          nameTr: 'Fırın balık + esmer pirinç + sebze',
          approxKcal: '550 kcal',
          descriptionTr: 'Somon, esmer pirinç, brokoli'),
    ],
    source: 'USDA & HHS. Dietary Guidelines for Americans 2020-2025',
    evidenceNote:
        'Federal kılavuz. 2020 DGA Scientific Report kanıt sentezi. ChooseMyPlate.gov.',
  ),
];
