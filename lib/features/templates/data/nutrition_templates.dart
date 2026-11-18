import 'package:flutter/material.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// Beslenme şablonları — diyet planları, makro hedefleri, öğün şemaları.
///
/// Referanslar: ISSN Position Stands, Lyle McDonald (Bodyrecomposition.com),
/// Eric Helms (Muscle and Strength Pyramid), Aragon & Schoenfeld (meal timing).
class NutritionTemplates {
  static List<PresetTemplate> get all => [
    _cuttingDiet,
    _bulkingDiet,
    _maintainDiet,
    _mediterraneanDiet,
    _ketoDiet,
    _intermittentFasting,
    _plantBased,
    _carnivore,
    _carbCycling,
    _plantVariety,
    _fermentedFoods,
    _periodOmega3,
  ];

  static final _cuttingDiet = const PresetTemplate(
    id: 'cutting_diet',
    title: 'Cut — Yağ Yakımı Planı',
    subtitle: '-500 kcal/gün açık · 2g/kg protein',
    description:
        'TDEE\'nin %15-20 altında kalori. Protein vücut kg başına 2-2.4 g — '
        'kas korumak için kritik. Karbonhidrat antrenman öncesi/sonrasında. '
        'Yağ: temel sağlık için 0.8 g/kg.',
    rationale:
        'Helms ve Aragon: maksimum 0.5-1% vücut kilosu/hafta kayıp = kas '
        'kaybı minimum. Yüksek protein hem doygunluk hem TEF (term effect of '
        'food) hem kas koruması. Sürdürülebilir, klinik kanıtlı.',
    icon: Icons.trending_down,
    domain: TemplateDomain.nutrition,
    difficulty: TemplateDifficulty.intermediate,
    duration: '8-16 hafta',
    metadata: {'deficit': '-500 kcal', 'proteinPerKg': 2.2, 'goal': 'fat_loss'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source:
              'Morton RW et al. (2018) — British Journal of Sports Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '49 RKÇ (1.863 kişi): protein ~1.62 g/kg üzerinde ek kas/kuvvet kazanımı saptanmadı (95% CI 1.03-2.20).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC5867436/',
        ),
      ],
      caveat:
          'Şablondaki 2.0-2.4 g/kg hedefi güven aralığının üst sınırından gelir; ~1.6 g/kg çoğu kişi için yeterlidir (kesimde kas korumak için üst uç tercih edilebilir). 65 yaş üstü için 1.0-1.2 g/kg.',
      safety:
          'Kronik böbrek hastalığında (evre 3-5) yüksek protein GFR düşüşünü hızlandırabilir → 0.6-0.8 g/kg kısıtlama; doktor onayı zorunludur. Amino asit metabolizma bozukluklarında (ör. fenilketonüri) kontrendike.',
    ),
    items: [
      TemplateItem(name: 'Kalori', detail: 'TDEE − 500 (örn. 2000 kcal)'),
      TemplateItem(name: 'Protein', detail: '2.0-2.4 g/kg (örn. 155 g)'),
      TemplateItem(name: 'Yağ', detail: '0.8-1.0 g/kg (örn. 60 g)'),
      TemplateItem(name: 'Karbonhidrat', detail: 'Kalan kalori (örn. 200 g)'),
      TemplateItem(name: 'Refeed', detail: 'Haftada 1 gün TDEE\'ye çık'),
    ],
  );

  static final _bulkingDiet = const PresetTemplate(
    id: 'bulking_diet',
    title: 'Lean Bulk — Kas Yapımı',
    subtitle: '+250 kcal/gün fazla · 1.8g/kg protein',
    description:
        'TDEE üstü %5-10 kalori. Yavaş ama temiz kas yapımı. Karbonhidrat '
        'serbest. Protein hala yüksek. Yağ orta.',
    rationale:
        'Schoenfeld 2017 meta-analizi: kas yapımı için yüksek surplus '
        'gerekmiyor. Hafif fazla = kas/yağ oranı en iyi. Aylık 0.5-1 kg '
        'kilo artışı normal — hızlı artış genelde yağ.',
    icon: Icons.trending_up,
    domain: TemplateDomain.nutrition,
    difficulty: TemplateDifficulty.intermediate,
    duration: '12-20 hafta',
    metadata: {
      'surplus': '+250 kcal',
      'proteinPerKg': 1.8,
      'goal': 'muscle_gain',
    },
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source:
              'Morton RW et al. (2018) — British Journal of Sports Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '~1.62 g/kg protein üzerinde ek kazanım yok; günlük toplam, "anabolik pencere" zamanlamasından daha belirleyici.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC5867436/',
        ),
      ],
      caveat:
          'Hafif kalori fazlası (+%5-10) yağ kazanımını sınırlar; aşırı surplus çoğunlukla yağ olarak depolanır.',
      safety:
          'Kronik böbrek hastalığında yüksek protein alımı doktor onayı gerektirir.',
    ),
    items: [
      TemplateItem(name: 'Kalori', detail: 'TDEE + 250 (örn. 2750 kcal)'),
      TemplateItem(name: 'Protein', detail: '1.8-2.0 g/kg (örn. 140 g)'),
      TemplateItem(name: 'Yağ', detail: '1.0 g/kg (örn. 70 g)'),
      TemplateItem(name: 'Karbonhidrat', detail: 'Kalan (örn. 380 g)'),
      TemplateItem(name: 'Antrenman günü', detail: '+10% karb'),
    ],
  );

  static final _maintainDiet = const PresetTemplate(
    id: 'maintain_diet',
    title: 'Maintenance — Form Koruma',
    subtitle: 'TDEE eşit · Performans + sağlık',
    description:
        'Yeme kalitesi odaklı. Kalori dengeli, makrolar optimum. Body recomp '
        '(aynı anda kas + yağ kayb) için ideal.',
    rationale:
        'Sürekli cut/bulk yorucu. Body recomp özellikle yeni başlayan, eski '
        'sporcu veya bayan sporcular için işe yarar. Stabil performans + '
        'hormon dengesi.',
    icon: Icons.balance,
    domain: TemplateDomain.nutrition,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'deficit': '0', 'proteinPerKg': 2.0, 'goal': 'maintain'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source:
              'Morton RW et al. (2018) — British Journal of Sports Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '49 RKÇ: ~1.6 g/kg protein kas/kuvvet için yeterli; üzerinde ek fayda yok.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC5867436/',
        ),
      ],
      caveat:
          'Günlük toplam protein alımına öncelik verin; öğün dağılımının önemi (eşit vs. eşitsiz) literatürde hâlâ tartışmalı.',
      safety:
          'Kronik böbrek hastalığında protein 0.6-0.8 g/kg ile sınırlanmalı (doktor gözetimi).',
    ),
    items: [
      TemplateItem(name: 'Kalori', detail: 'TDEE (örn. 2500 kcal)'),
      TemplateItem(name: 'Protein', detail: '2.0 g/kg'),
      TemplateItem(name: 'Yağ', detail: '0.8-1.0 g/kg'),
      TemplateItem(name: 'Karbonhidrat', detail: 'Kalan'),
    ],
  );

  static final _mediterraneanDiet = const PresetTemplate(
    id: 'mediterranean',
    title: 'Akdeniz Diyeti',
    subtitle: 'Klinik onaylı · Kalp + uzun ömür',
    description:
        'Zeytin yağı, balık, sebze, tam tahıl, kuruyemiş, baklagiller. '
        'Kırmızı et haftada 1-2. Şarap orta (opsiyonel). Şeker minimum.',
    rationale:
        'PREDIMED çalışması (n=7447): %30 kalp krizi azalması. Lancet '
        '2021: Alzheimer riski %33 düşük. Uzun ömür diyetleri arasında '
        'en güçlü klinik kanıt.',
    icon: Icons.local_pizza,
    domain: TemplateDomain.nutrition,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Yaşam tarzı',
    metadata: {'evidenceLevel': 'A', 'focus': 'longevity_heart'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source:
              'Hareer FA et al. (2024) — Nutrition & Dietetics (umbrella derleme)',
          level: EvidenceLevel.systematicReview,
          finding:
              '238 RKÇ + 18 meta-analiz: Akdeniz diyeti kardiyovasküler mortaliteyi %10-67 azalttı.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC11795232/',
        ),
        Citation(
          source: 'Wang Y et al. (2023) — Nutrition Journal',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '76 çalışma (2.23M kişi): sağlıklı bitki-ağırlıklı örüntü T2D riskini %21, KVH\'yi %15, mortaliteyi %16 azalttı.',
          url:
              'https://consensus.app/papers/details/71b710504d4950e9bea5f97c924ad4d4/',
        ),
      ],
      caveat:
          'En güçlü kanıta sahip beslenme örüntüsü olsa da, meta-analizlerin %84\'ü düşük/çok-düşük kalite (Hareer 2024) ve veri büyük ölçüde gözlemsel — nedensellik temkinli yorumlanmalı.',
    ),
    items: [
      TemplateItem(name: 'Zeytin yağı', detail: 'Günlük ana yağ kaynağı'),
      TemplateItem(name: 'Balık', detail: 'Haftada 2-3 (somon, sardalya)'),
      TemplateItem(name: 'Sebze + meyve', detail: '5+ porsiyon/gün'),
      TemplateItem(name: 'Tam tahıl', detail: 'Bulgur, esmer pirinç, kepek'),
      TemplateItem(name: 'Baklagil', detail: 'Haftada 3+ (mercimek, nohut)'),
      TemplateItem(name: 'Kuruyemiş', detail: '1 avuç/gün'),
      TemplateItem(name: 'Kırmızı et', detail: 'Haftada 1-2 kez max'),
    ],
  );

  static final _ketoDiet = const PresetTemplate(
    id: 'keto',
    title: 'Ketojenik Diyet',
    subtitle: '<50g karb · Ketozis · Hızlı kayıp',
    description:
        'Karb <50 g/gün → glikoz tükenir → vücut ketonları kullanır. Yağ %70, '
        'Protein %25, Karb %5. İlk 2 hafta "keto flu" mümkün.',
    rationale:
        'Klinik kanıt: epilepsi, PCOS, Tip 2 diyabet yönetimi. Hızlı su '
        'kaybı + iştah baskılama. Uzun vadede sürdürülebilirlik düşük (%50 '
        'yıllık drop-off). Lifting performansı düşebilir.',
    icon: Icons.fastfood,
    domain: TemplateDomain.nutrition,
    difficulty: TemplateDifficulty.advanced,
    duration: '8-24 hafta',
    metadata: {'carbLimit': 50, 'fatPct': 70, 'goal': 'ketosis'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source:
              'Bueno NB et al. (2013) — British Journal of Nutrition 110(7)',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '12 ay+ VLCKD: düşük-yağlıya göre biraz daha fazla kilo kaybı (-0.91 kg) + TG düşüşü/HDL artışı; ANCAK LDL de yükseldi (+0.12 mmol/L).',
          url: 'https://doi.org/10.1017/S0007114513000548',
        ),
        Citation(
          source:
              'Ghasemi P et al. (2024) — Nutrition & Metabolism 21:50 (GRADE)',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Tip-2 diyabette HbA1c -0.29%, TG -18 mg/dL; LDL artışı anlamlı değil. Çoğu sonuç için kanıt kalitesi düşük/çok düşük.',
          url: 'https://doi.org/10.1186/s12986-024-00824-w',
        ),
        Citation(
          source: 'Gardner CD et al. — DIETFITS, JAMA (2018)',
          level: EvidenceLevel.rct,
          finding:
              '609 kişi: 12 ayda düşük-karb ile düşük-yağlı arasında kilo farkı YOK; katılımcıların <%10\'u keto kriterini sürdürebildi.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC10369076/',
        ),
        Citation(
          source: 'Burén J et al. (2021) — Nutrients 13(3):814 (RKÇ)',
          level: EvidenceLevel.rct,
          finding:
              'Sağlıklı genç kadınlarda ketojenik LCHF diyet LDL-kolesterolü anlamlı artırdı (zararlı lipid profili).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC8001988/',
        ),
      ],
      caveat:
          'Kanıt çoğunlukla kısa-orta vadeli (haftalar-24 ay); 5+ yıl sert sonlanım (kalp krizi/ölüm) verisi yetersiz ve çoğu sonuç için GRADE kalitesi düşük/çok düşük. LDL etkisi kişiden kişiye değişir — bireysel lipid takibi şart. Akdeniz/dengeli düşük-karb gibi diyetlere uzun-vadeli ÜSTÜNLÜĞÜ kanıtlanmış değil; fayda büyük ölçüde kilo kaybı + uyuma bağlı.',
      safety:
          'Doktora danışmadan başlamamalı: Tip-1 diyabet (ketoasidoz), SGLT2-inhibitörü/insülin/sülfonilüre kullananlar (öglisemik DKA — doz hekimce ayarlanmalı), gebe/emziren, akut pankreatit, ileri karaciğer/böbrek hastalığı, ailesel hiperkolesterolemi, yeme bozukluğu öyküsü. Başlangıçta ve 8-12 haftada lipid paneli kontrol ettir; böbrek taşı (~%5.9) için bol su; lif/potasyum/magnezyum/D-vitamini eksikliğine dikkat. Tip-2 diyabette ilaç dozları hızla değişebileceğinden kendi kendine uygulanmamalı.',
    ),
    items: [
      TemplateItem(name: 'Yağ %70', detail: 'Avokado, zeytin yağı, kuruyemiş'),
      TemplateItem(name: 'Protein %25', detail: 'Et, balık, yumurta'),
      TemplateItem(name: 'Karb %5', detail: 'Yeşil yapraklı sebze sadece'),
      TemplateItem(name: 'Elektrolit', detail: 'Na 5g, K 3g, Mg 400mg/gün'),
      TemplateItem(name: 'Yasak', detail: 'Şeker, ekmek, makarna, meyve'),
    ],
  );

  static final _intermittentFasting = const PresetTemplate(
    id: 'intermittent_fasting',
    title: 'Aralıklı Oruç (16/8)',
    subtitle: '16 saat oruç · 8 saat yeme penceresi',
    description:
        'En yaygın IF protokolü. Genellikle 13:00-21:00 yemek penceresi. '
        'Kahvaltıyı atla, öğleden sonra başla. Sabah sadece su/kahve/çay.',
    rationale:
        'Krista Varady araştırmaları: kalori kontrolünde ekstra fayda az ama '
        'iştah yönetimi ve insülin duyarlılığı iyileşir. Sosyal hayata '
        'kolay entegre. Antrenman penceresi içinde olmalı.',
    icon: Icons.access_time,
    domain: TemplateDomain.nutrition,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Yaşam tarzı',
    metadata: {'fastHours': 16, 'eatHours': 8, 'protocol': '16/8'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Chen YE et al. (2026) — BMJ Medicine',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '41 RKÇ (2.287 kişi): erken zaman-kısıtlı yeme, geç pencereye göre kilo ve açlık insülinini daha fazla azalttı (yüksek kesinlik).',
          url:
              'https://consensus.app/papers/details/a26bb0a5c746598983efd099e2855c25/',
        ),
        Citation(
          source: 'Chen W et al. (2023) — Frontiers in Nutrition',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '9 RKÇ: TRE kiloyu -1.28 kg, yağ kütlesini -0.72 kg azalttı; açlık glukozunda anlamlı etki yok.',
          url:
              'https://consensus.app/papers/details/383b673e31625292b1f3d02c67339f05/',
        ),
      ],
      caveat:
          'Faydanın büyük kısmı kalori kısıtlamasından gelebilir (Chang 2024); HbA1c üzerinde etki olmayabilir. >12 ay güvenlik verisi sınırlı. Erken pencere (ör. 08:00-18:00) geç pencereden üstün.',
      safety:
          'Gebelik/emzirmede kontrendike. İnsülin veya sülfonilüre kullanan diyabetlilerde ciddi hipoglisemi riski (ilaç zamanlaması tıbbi gözetimle). Yeme bozukluğu öyküsünde riski artırır; çocuk/ergenlerde önerilmez.',
    ),
    items: [
      TemplateItem(name: '21:00 - 13:00', detail: 'Oruç (su, kahve, çay OK)'),
      TemplateItem(
        name: '13:00',
        detail: 'İlk öğün — büyük + protein ağırlıklı',
      ),
      TemplateItem(name: '17:00', detail: 'Ara öğün veya antrenman'),
      TemplateItem(name: '20:30', detail: 'Son öğün — karbonhidrat ağırlıklı'),
    ],
  );

  static final _plantBased = const PresetTemplate(
    id: 'plant_based',
    title: 'Bitki Bazlı (Plant-Based)',
    subtitle: 'Vegan/Vegetariyan · Etik + sağlık',
    description:
        'Hayvansal protein yok/minimum. Baklagil, tofu, tempeh, seitan, '
        'kuruyemiş ana protein. B12, D3, Omega-3 supplement zorunlu.',
    rationale:
        'EPIC-Oxford çalışması: %30 daha düşük tip 2 diyabet, %20 daha düşük '
        'kalp hastalığı riski. Çevresel ayak izi en düşük diyet. Protein '
        'planlanırsa eksiklik yok.',
    icon: Icons.eco,
    domain: TemplateDomain.nutrition,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Yaşam tarzı',
    metadata: {
      'animalProducts': 'none',
      'requiredSupps': ['B12', 'D3', 'Omega-3'],
    },
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Wang Y et al. (2023) — Nutrition Journal',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '76 çalışma (2.23M kişi): SAĞLIKLI bitki bazlı diyet T2D riskini %21, KVH\'yi %15, mortaliteyi %16 azalttı.',
          url:
              'https://consensus.app/papers/details/71b710504d4950e9bea5f97c924ad4d4/',
        ),
      ],
      caveat:
          'Fayda "sağlıklı" bitki bazlı örüntüye özgüdür; işlenmiş vegan ürünler bu faydayı sağlamaz. Kanıt gözlemsel (konfonder riski).',
      safety:
          'B12, D vitamini, omega-3, demir ve çinko izlenmeli/takviye edilmeli. Kronik böbrek hastalığında yüksek potasyumlu gıdalar hiperkalemi riski taşır (planlı tüketim, hekim gözetimi).',
    ),
    items: [
      TemplateItem(
        name: 'Protein',
        detail: 'Mercimek, nohut, tofu, tempeh, seitan',
      ),
      TemplateItem(name: 'Karbonhidrat', detail: 'Tam tahıl, kinoa, batates'),
      TemplateItem(name: 'Yağ', detail: 'Avokado, zeytin yağı, ceviz'),
      TemplateItem(
        name: 'Zorunlu supp.',
        detail: 'B12 1000mcg, D3 2000 IU, Algae Omega-3',
      ),
      TemplateItem(name: 'Dikkat', detail: 'Demir, çinko, kalsiyum, iyot'),
    ],
  );

  static final _carnivore = const PresetTemplate(
    id: 'carnivore',
    title: 'Karnivor Diyeti',
    subtitle: 'Sadece hayvansal · Eliminasyon protokolü',
    description:
        'Sadece et, balık, yumurta, süt ürünleri. Sebze/meyve/tahıl yok. '
        'Genelde 30-90 günlük eliminasyon olarak kullanılır.',
    rationale:
        'Bilimsel kanıt sınırlı. Otoimmün durumlarda (Crohn, romatoid) bazı '
        'kişilerde işe yarayan eliminasyon yaklaşımı. Lif eksikliği, '
        'mikrobiyom değişimi uzun vadede tartışmalı.',
    icon: Icons.outdoor_grill,
    domain: TemplateDomain.nutrition,
    difficulty: TemplateDifficulty.expert,
    duration: '30-90 gün (protokol)',
    metadata: {'plants': 'none', 'experimental': true},
    evidence: EvidenceCard(
      level: EvidenceLevel.preliminary,
      citations: [
        Citation(
          source:
              'Lennerz BS et al. (2021) — Current Developments in Nutrition 5(12)',
          level: EvidenceLevel.cohort,
          finding:
              '2029 kişilik ANKET: BMI 27.2→24.3, yüksek memnuniyet — ama kendi-beyanı, kontrol grubu YOK, seçilim yanlılığı; LDL belirgin yüksek (~172 mg/dL).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC8684475/',
        ),
        Citation(
          source:
              'Lietz A et al. (2026) — Nutrients 18(2):348 (kapsam derlemesi)',
          level: EvidenceLevel.systematicReview,
          finding:
              'Kısa vadeli kilo/tokluk faydası mümkün ama LDL artışı (157→256 mg/dL\'ye kadar), lif <1 g/gün, C/D-vitamini/kalsiyum/magnezyum/iyot/folat eksiklik riski.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC12845189/',
        ),
      ],
      caveat:
          'Kanıtın TAMAMI düşük kalitelidir: randomize kontrollü çalışma YOK; eldeki veriler küçük örneklemli anket/kişisel beyan ve kısa süreli gözlemler — kontrol grubu ve uzun-vadeli takip yok. Bildirilen faydalar muhtemelen seçilim yanlılığından (sadece sürdürebilen memnun kişiler) iyi görünür. Bir "moda diyeti"dir; pozitif anekdotlar nedensellik kanıtı değildir.',
      safety:
          'Kimler kaçınmalı: böbrek hastalığı/taş öyküsü (yüksek protein+pürin), ailesel/yüksek kolesterol veya kalp-damar hastalığı (LDL ikiye-üçe katlanabilir), gebe/emziren ve çocuklar (folat/kalsiyum/C-vitamini/lif eksikliği — gelişimsel risk), bağışıklığı baskılanmışlar (çiğ/az pişmiş et patojeni), gut. Riskler: belirgin LDL artışı, lif yokluğu (kabızlık, mikrobiyota bozulması), mikrobesin eksikliği (C-vitamini eksikliğinde skorbüt). Başlamadan hekime danışın, lipid/böbrek/mikrobesin izletin. İlaçlarınızı hekim onayı olmadan bırakmayın.',
    ),
    items: [
      TemplateItem(
        name: 'İzin verilen',
        detail: 'Sığır, kuzu, balık, yumurta, tereyağı',
      ),
      TemplateItem(
        name: 'Süt ürünleri',
        detail: 'Toleranslıysa peynir, tereyağı, ekşi krema',
      ),
      TemplateItem(name: 'Tuz + su', detail: 'Yüksek sodyum + elektrolit'),
      TemplateItem(
        name: 'Yasak',
        detail: 'Tahıl, baklagil, sebze, meyve, şeker',
      ),
      TemplateItem(name: 'Süre', detail: '30 gün eliminasyon → değerlendir'),
    ],
  );

  static final _carbCycling = const PresetTemplate(
    id: 'carb_cycling',
    title: 'Karbonhidrat Döngüsü',
    subtitle: 'Antrenman günü yüksek, off günü düşük',
    description:
        'Antrenman günleri 4-6 g/kg karb, dinlenme günleri 2-3 g/kg. '
        'Protein sabit. Yağ ters orantılı.',
    rationale:
        'Insulin duyarlılığı ve glikojen yenilenmesi antrenman günlerinde '
        'maksimum. Off günleri yağ oksidasyonu için optimum. İleri seviye '
        'sporcular için kompozisyon optimizasyonu.',
    icon: Icons.sync_alt,
    domain: TemplateDomain.nutrition,
    difficulty: TemplateDifficulty.advanced,
    duration: '8-16 hafta',
    metadata: {'training_carb': '4-6g/kg', 'rest_carb': '2-3g/kg'},
    evidence: EvidenceCard(
      level: EvidenceLevel.preliminary,
      citations: [
        Citation(
          source: 'Gejl KD, Nybo L (2021) — JISSN 18:37',
          level: EvidenceLevel.systematicReview,
          finding:
              '~120 antrenmanlı sporcu: periyodik karb kısıtlaması (train-low) dayanıklılık performansını yüksek-karba göre artırmadı (anlamlı fark yok).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC8127206/',
        ),
        Citation(
          source: 'Soto-Mota A et al. (2024) — Am J Clin Nutr 119',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '41 çalışma, 1379 kişi: ZAYIF bireylerde düşük-karb LDL\'yi ~41 mg/dL ARTIRIR (obezlerde düşürür).',
          url:
              'https://www.sciencedirect.com/science/article/pii/S0002916524000091',
        ),
        Citation(
          source: 'Mountjoy M et al. (2023) — IOC RED-S konsensüsü',
          level: EvidenceLevel.expertConsensus,
          finding:
              'Düşük enerji + düşük karb alımı RED-S, adet düzensizliği ve kemik kaybı riskini artırır.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC10304901/',
        ),
      ],
      caveat:
          'Karb döngüsüne ÖZGÜ, dengi bir diyetle karşılaştıran uzun-süreli kaliteli RKÇ YOK; en yakın analog (dayanıklılıkta karb periyodizasyonu) null sonuçlu. Yağ kaybı görülürse nedeni karbın zamanlaması değil toplam kalori açığı + yeterli proteindir. İnternetteki "%19 insülin duyarlılığı" türü iddialar hakemli kaynakta doğrulanamadı.',
      safety:
          'Dikkat/kaçınma: insülin veya sülfonilüre kullanan diyabetliler (düşük-karb günlerinde ciddi hipoglisemi — doz için hekim şart), adet gören genç kadınlar ve dayanıklılık sporcuları (düşük enerji → RED-S, adet düzensizliği, kemik kaybı), gebe/emziren, yeme bozukluğu öyküsü, böbrek hastalığı, ailesel hiperkolesterolemi/yüksek-LDL zayıf bireyler. Düşük-karb günlerini sürekli 50 g altına çekmeyin; lif/kalsiyum/D-vitamini/demir/magnezyum/çinko için besin çeşitliliğini koruyun.',
    ),
    items: [
      TemplateItem(name: 'Antrenman günü', detail: '+50% karb, -25% yağ'),
      TemplateItem(name: 'Dinlenme günü', detail: '-25% karb, +25% yağ'),
      TemplateItem(name: 'Protein', detail: 'Her gün sabit (2 g/kg)'),
      TemplateItem(
        name: 'Yüksek karb timing',
        detail: 'Antrenman sonrası 2 saat',
      ),
    ],
  );

  // ── Yeni: bağırsak sağlığı / mikrobiyom (eksik-alan araştırmasından) ──

  static final _plantVariety = const PresetTemplate(
    id: 'plant_variety_30',
    title: 'Haftada 30 Farklı Bitki',
    subtitle: 'Mikrobiyom çeşitliliği',
    description:
        'Haftada 30+ farklı bitki türü tüketmeyi hedefle (sebze, meyve, '
        'baklagil, tam tahıl, kuruyemiş, tohum, ot ve baharatlar AYRI sayılır). '
        '10\'dan 20\'ye çıkmak bile mikrobiyom çeşitliliğiyle ilişkilidir.',
    rationale:
        'Bitki çeşitliliği yüksek olanlarda bağırsak mikrobiyom çeşitliliği '
        'daha yüksektir; tek bir gıdayı çok yemekten ziyade ÇEŞİTLİLİK önemli.',
    icon: Icons.local_florist_outlined,
    domain: TemplateDomain.nutrition,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Haftalık',
    metadata: {'target': '30_plants_week'},
    items: [
      TemplateItem(name: 'Türleri say', detail: 'Ot ve baharatlar da dahil'),
      TemplateItem(name: 'Kademeli artır', detail: '2-4 haftada (GI için)'),
      TemplateItem(name: 'Çeşitliliğe odaklan', detail: 'Miktardan çok tür'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'McDonald D et al. (2018) — mSystems (American Gut Project)',
          level: EvidenceLevel.cohort,
          finding:
              'n>10.000: haftada 30+ bitki türü tüketenler ≤10 türe kıyasla anlamlı yüksek alfa çeşitlilik sergiledi.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/29795809/',
        ),
      ],
      caveat:
          'GÖZLEMSEL (RKÇ değil) — nedensellik kurulmadı. Alfa çeşitlilik, klinik sonuçlar için doğrulanmış bir biyobelirteç değildir. Hızlı lif artışı gaz/şişkinlik yapar; 2-4 haftada kademeli artır.',
      safety:
          'Hızlı lif artışı GI rahatsızlığa neden olabilir. IBS-D\'de yüksek-FODMAP bitkiler semptomu kötüleştirebilir (diyetisyen). Kronik böbrek hastalığında yüksek-potasyumlu bitkiler tıbbi gözetim gerektirir.',
    ),
  );

  static final _fermentedFoods = const PresetTemplate(
    id: 'fermented_foods',
    title: 'Fermente Gıda Çeşitliliği',
    subtitle: 'Yoğurt/kefir/kimchi · canlı kültür',
    description:
        'Günde 1-6 porsiyon fermente gıda tüket (yoğurt, kefir, kimchi, lahana '
        'turşusu, kombucha). Çeşitlilik, tek üründen fazla tüketmekten daha '
        'önemlidir.',
    rationale:
        'Yüksek-fermente gıda diyeti küçük bir denemede mikrobiyom çeşitliliğini '
        'artırdı ve inflamatuvar belirteçleri düşürdü — ama bulgu henüz bağımsız '
        'doğrulanmadı.',
    icon: Icons.set_meal_outlined,
    domain: TemplateDomain.nutrition,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Günlük',
    metadata: {'servings': '1-6'},
    items: [
      TemplateItem(name: 'Çeşitli ürünler', detail: 'Tek tip değil, karışım'),
      TemplateItem(
        name: 'Canlı kültür ara',
        detail: 'Pastörize/ısıl işlemli değil',
      ),
      TemplateItem(name: 'Günde 1-6 porsiyon', detail: 'Kademeli başla'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.rct,
      citations: [
        Citation(
          source: 'Wastyk HC et al. (2021) — Cell',
          level: EvidenceLevel.rct,
          finding:
              '10 haftalık RKÇ (n=36): yüksek fermente-gıda diyeti mikrobiyota alfa çeşitliliğini artırdı ve 19 inflamatuvar sitokini düşürdü.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/34256014/',
        ),
      ],
      caveat:
          'Birincil RKÇ küçük (18 kişi/kol) ve daha büyük bir replikasyon bulguyu şimdiye dek doğrulayamadı. Raf "fermente" etiketli ürünler canlı kültür içermeyebilir (pastörize kombucha, ısıl işlemli turşu). Bireysel yanıtlar büyük farklılık gösterir.',
      safety:
          'Bağışıklığı baskılanmış bireyler (transplant, kemoterapi, ileri HIV) pastörize edilmemiş fermente ürünlerden kaçınmalı (bakteremi/fungemi). SIBO\'da kombucha/mayalı fermentler, histamin intoleransında yüksek-histaminli ürünler semptom yaratabilir.',
    ),
  );

  // ── Dismenore için anti-inflamatuar omega-3 ───────────────────────────
  static final _periodOmega3 = const PresetTemplate(
    id: 'period_omega3',
    title: 'Dismenore için Omega-3',
    subtitle: 'Anti-inflamatuar · 2-3 ay',
    description:
        'Daha uzun vadeli, anti-inflamatuar yaklaşım: 2-3 ay boyunca günlük '
        'omega-3 (EPA+DHA) açısından zengin beslen veya balık yağı al '
        '(çalışmalarda 300-1800 mg/gün uzun-zincirli omega-3). Bunu döngüye '
        'değil, sürekli haftalık beslenme alışkanlığına bağla; etkiyi aylık '
        'ağrı/ağrı-kesici günlüğüyle izle.',
    rationale:
        'Meta-analiz (12 çalışma, n=881): 2-3 aylık omega-3 kullanımı dismenore '
        'ağrısını azalttı (d=-1.02) ve çalışmaların %86\'sında ağrı kesici '
        'ihtiyacını düşürdü. Mekanizma anti-inflamatuar eikosanoid dengesi. '
        'DÜRÜST not: çalışmaların %83\'ü "nötr" kalitede, etki abartılı olabilir.',
    icon: Icons.set_meal_outlined,
    domain: TemplateDomain.nutrition,
    difficulty: TemplateDifficulty.beginner,
    duration: '2-3 ay (sürekli)',
    metadata: {'dose': '300-1800mg', 'onset': 'weeks'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Snipe RMJ et al. (2024) — Nutrition & Dietetics 81(1)',
          level: EvidenceLevel.systematicReview,
          finding:
              '12 çalışma (n=881) derlemesi: omega-3 ağrıyı azalttı (Cohen d -1.02); analjezik kullanımını ölçen çalışmaların %86\'sında azalma.',
          url:
              'https://onlinelibrary.wiley.com/doi/full/10.1111/1747-0080.12835',
        ),
      ],
      caveat:
          'Dahil edilen çalışmaların çoğu "nötr" kalitede ve bir kısmı plasebo-kontrolsüz pre-post tasarımdır; etki büyüklüğü abartılı olabilir. Etki günler değil haftalar-aylar içinde beklenir, akut ağrı için uygun değildir.',
      safety:
          'Yüksek doz balık yağı kanama süresini uzatabilir ve antikoagülanlarla etkileşebilir; kanama bozukluğu/ameliyat öncesi veya kan sulandırıcı kullanımında hekime danış. Şiddetli, ilerleyen veya yeni başlayan dismenorede sekonder nedenler için jinekolojik değerlendirme gereklidir.',
    ),
    items: [
      TemplateItem(
        name: '300-1800 mg/gün EPA+DHA',
        detail: 'Balık yağı veya yağlı balık',
      ),
      TemplateItem(
        name: '2-3 ay sürekli',
        detail: 'Döngüye değil, haftalık beslenmeye bağla',
        note: 'Etki haftalar-aylar içinde; akut ağrı için değil.',
      ),
      TemplateItem(name: 'Aylık günlük', detail: 'Ağrı/ağrı-kesici takibi'),
    ],
  );
}
