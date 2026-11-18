import 'package:flutter/material.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// İlaç ve supplement stack şablonları.
///
/// Referanslar: examine.com (evidence-based supplement reviews),
/// Andrew Huberman protocols, Rhonda Patrick recommendations, ISSN guidelines.
class SupplementTemplates {
  static List<PresetTemplate> get all => [
    _foundationalStack,
    _morningStack,
    _eveningStack,
    _preWorkoutStack,
    _longevityStack,
    _sleepStack,
    _immunityStack,
    _veganStack,
    _pmsCalcium,
    _menstrualIron,
    _periodGinger,
    _periodZinc,
    _prebioticFiber,
    _probioticGutBrain,
    _vitaminD3,
    _magnesium,
    _omega3,
  ];

  static final _foundationalStack = const PresetTemplate(
    id: 'foundational',
    title: 'Temel Stack — Çoğu için',
    subtitle: 'D3 · Magnezyum · Omega-3 — başlangıç',
    description:
        '3 temel supplement: %80 popülasyonda eksiklik gösterir. Yan etki '
        'düşük, kanıt seviyesi yüksek.',
    rationale:
        'D3: kuzey enlemleri + ofis hayatı = yetersiz güneş. Klinik norm '
        '40-80 ng/mL, çoğu insan 20\'altında. Magnezyum: tarım toprağı '
        'tüketilmiş, çoğu insan eksik. Omega-3: anti-inflamatuar, kalp '
        'koruyucu, kuvvetli kanıt.',
    icon: Icons.medical_services_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'evidenceLevel': 'A', 'safety': 'high'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Jolliffe DA et al. (2025) — Lancet Diabetes & Endocrinology',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Günlük D3 (400-1.200 IU) solunum yolu enfeksiyonu riskini azaltır (bolus dozdan üstün).',
          url: 'https://pubmed.ncbi.nlm.nih.gov/39993397/',
        ),
        Citation(
          source: 'Khan SU et al. (2021) — eClinicalMedicine (Lancet)',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '38 RKÇ (n=149.051): omega-3 kardiyovasküler ölümü (RR 0.93) ve non-fatal MI\'yi (0.87) azalttı; ancak atriyal fibrilasyon riskini artırdı (1.26).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC8413259/',
        ),
      ],
      caveat:
          'Fayda D vitamini eksikliği (<75 nmol/L) olanlarda belirgin; yeterli düzeydekilerde marjinal. Omega-3\'ün kardiyovasküler faydası yüksek-riskli bireylerde en güçlü, sağlıklı düşük-riskte belirsiz.',
      safety:
          'D3: hiperkalsemi/sarkoidoz/hiperparatiroidizmde dikkat; 4.000 IU/gün üzerini kendi kendinize kullanmayın. Omega-3: >3 g/gün AF + antikoagülanla kanama riski.',
    ),
    items: [
      TemplateItem(
        name: 'Vitamin D3',
        detail: '2000-4000 IU/gün',
        note: 'Yağ ile al (yağda çözünür). K2 ile kombine = daha iyi emilim.',
      ),
      TemplateItem(
        name: 'Magnezyum Glisinat',
        detail: '300-400 mg/akşam',
        note: 'Glisinat formu uyku için. Sitrat sindirim, Malat enerji için.',
      ),
      TemplateItem(
        name: 'Omega-3 (EPA+DHA)',
        detail: '2-3 g/gün',
        note: 'En az 1g EPA + 0.5g DHA. Triglyceride veya re-esterified form.',
      ),
    ],
  );

  static final _morningStack = const PresetTemplate(
    id: 'morning_stack',
    title: 'Sabah Stack — Enerji + Odak',
    subtitle: 'Uyanıştan 1 saat sonra',
    description:
        'Vitamin D, B-Complex, Creatine, opsiyonel Rhodiola. Kahveden önce '
        'veya kahveyle al.',
    rationale:
        'B vitaminleri enerji metabolizması için kofaktör. Sabah alımı en '
        'verimli (gece uyku için değil). Creatine sabah/akşam fark yok ama '
        'rutin gereği sabah kolay.',
    icon: Icons.wb_sunny_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'timeOfDay': 'morning'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Wang Z et al. (2024) — Nutrients',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '23 RKÇ (487 kişi): 3-5 g/gün kreatin + direnç antrenmanı üst vücut gücünü ~+4.4 kg, alt vücut gücünü ~+11.4 kg artırdı (yükleme fazı gerekmez).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC11547435/',
        ),
      ],
      caveat:
          'Bu stack\'in en güçlü kanıtlı bileşeni kreatindir; diğer bileşenler (B-kompleks, Rhodiola) için kanıt daha zayıftır. Kadın verisi sınırlı (2 çalışma, 40 kadın) — kadınlarda etki belirsiz. İlk haftalarda 0.5-1 kg su tutumu normaldir.',
      safety:
          'Kronik böbrek hastalığı/yetmezliğinde hekime danışmadan kullanmayın. Kreatin serum kreatinin değerini yükseltebilir — bu bir lab artefaktıdır, gerçek böbrek hasarı değildir.',
    ),
    items: [
      TemplateItem(
        name: 'Vitamin D3',
        detail: '4000 IU',
        note: 'Kahvaltıdaki yağ ile.',
      ),
      TemplateItem(
        name: 'B-Complex',
        detail: '1 kapsül',
        note: 'B12, B6, folat ağırlıklı. Methylated formlar tercih.',
      ),
      TemplateItem(
        name: 'Creatine Monohydrate',
        detail: '5 g',
        note: 'Süte/suya karıştır. Yükleme yapmaya gerek yok.',
      ),
      TemplateItem(
        name: 'Rhodiola (ops.)',
        detail: '200-400 mg',
        note: 'Adaptojen. Stres + odak. Boş midede daha etkili.',
      ),
    ],
  );

  static final _eveningStack = const PresetTemplate(
    id: 'evening_stack',
    title: 'Akşam Stack — Uyku + Toparlanma',
    subtitle: 'Yatmadan 30-60 dk önce',
    description:
        'Magnezyum, Glisin, opsiyonel Ashwagandha. Stres + uykuyu '
        'destekler, REM/derin uykuyu artırır.',
    rationale:
        'Magnezyum glisinat: GABA reseptörlerini destekler. Glisin: vücut '
        'sıcaklığını düşürür, uyku kalitesini iyileştirir. Ashwagandha: '
        'kortizol düşürür (Chandrasekhar et al. 2012).',
    icon: Icons.nights_stay_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'timeOfDay': 'evening'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Bachour S et al. (2025) — BJPsych Open',
          level: EvidenceLevel.systematicReview,
          finding:
              '15 RKÇ (n=873): ashwagandha anksiyete (HAM-A −3.52), algılanan stres (PSS −4.88) ve kortizolü anlamlı azalttı.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC12242034/',
        ),
        Citation(
          source:
              'Chandrasekhar K et al. (2012) — Indian J. of Psychological Medicine',
          level: EvidenceLevel.rct,
          finding:
              'RKÇ (n=64, 60 gün): 2×300 mg KSM-66 stresi ve kortizolü anlamlı azalttı.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/23439798/',
        ),
      ],
      caveat:
          'Çalışmalar 8-12 hafta + stresli-ama-sağlıklı yetişkinler; klinik anksiyeteye genellenemez. Sektör finansmanı yaygın, kanıt kalitesi orta.',
      safety:
          'Otoimmün hastalık (RA/lupus/MS), gebelik ve tiroid ilacı (TSH takibi) ile dikkat. Nadir idiyosenkratik hepatotoksisite: sarılık veya yüksek ALT/AST\'de hemen kesin. Sedatif/immünosupresanla doktor onayı.',
    ),
    items: [
      TemplateItem(
        name: 'Magnezyum Glisinat',
        detail: '300-400 mg',
        note: 'Yatmadan 30 dk önce.',
      ),
      TemplateItem(
        name: 'Glisin',
        detail: '3 g',
        note: 'Toz olarak suya. Derin uyku için.',
      ),
      TemplateItem(
        name: 'Ashwagandha (KSM-66)',
        detail: '600 mg',
        note: 'Stres + kortizol. 8 hafta sonra mola gerekli.',
      ),
      TemplateItem(
        name: 'L-Theanine (ops.)',
        detail: '200 mg',
        note: 'Anksiyete yatıştırıcı. Stresli günlerde.',
      ),
    ],
  );

  static final _preWorkoutStack = const PresetTemplate(
    id: 'pre_workout',
    title: 'Antrenman Öncesi — Performans',
    subtitle: '30-45 dk önce',
    description:
        'Kafein, Beta-alanin, Citrulline Malate. Güç + dayanıklılık + '
        'pump için ISSN onaylı kombo.',
    rationale:
        'Kafein: 3-6 mg/kg → güç +5-10%. Beta-alanin: anaerobik kapasiteyi '
        'artırır. Citrulline: NO sentezi → kan akışı + pump + endurance.',
    icon: Icons.bolt_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Antrenman günleri',
    metadata: {'timing': '30-45min pre-workout'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Wang Z et al. (2024) — Nutrients',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '23 RKÇ: günlük 3-5 g kreatin (zamanlama önemsiz) direnç antrenmanıyla güç kazanımını anlamlı artırdı.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC11547435/',
        ),
      ],
      caveat:
          'Bu kart kanıtı en güçlü bileşen olan kreatin içindir; kafein/beta-alanin/citrulline ayrıca değerlendirilmelidir. Kreatinin pre/post zamanlaması fark etmez, günlük tutarlılık önemlidir.',
      safety:
          'Kronik böbrek hastalığında hekime danışın. Kafein içeriği nedeniyle akşam antrenmanlarında düşük doz/kafeinsiz tercih edin (uyku korunması).',
    ),
    items: [
      TemplateItem(
        name: 'Kafein',
        detail: '200-400 mg',
        note: 'Vücut kg başına 3-6 mg. Geç saatte antrenman = düşük doz.',
      ),
      TemplateItem(
        name: 'Beta-Alanin',
        detail: '3-5 g',
        note: 'Karıncalanma hissi normal (paresthesia). 4 hafta yükleme.',
      ),
      TemplateItem(
        name: 'Citrulline Malate',
        detail: '6-8 g',
        note: 'Pump + endurance. 6g altında etkisiz.',
      ),
      TemplateItem(
        name: 'Creatine',
        detail: '5 g',
        note: 'Pre veya post fark etmez. Günlük olması önemli.',
      ),
    ],
  );

  static final _longevityStack = const PresetTemplate(
    id: 'longevity',
    title: 'Uzun Ömür Stack',
    subtitle: 'Bryan Johnson + Huberman + Sinclair',
    description:
        'NMN, Resveratrol, Omega-3, K2, CoQ10. Anti-aging araştırmalarının '
        'şu anki konsensüsü. Pahalı stack — kanıt seviyesi orta-yüksek.',
    rationale:
        'NMN: NAD+ prekürsörü (yaş ile düşer). Resveratrol: sirtuin '
        'aktivatörü. CoQ10: mitokondri sağlığı. Sinclair Lifespan kitabı + '
        'Bryan Johnson Blueprint protokolü.',
    icon: Icons.psychology_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.expert,
    duration: 'Sürekli',
    metadata: {'evidenceLevel': 'B', 'cost': 'high'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source: 'Khan SU et al. (2021) — eClinicalMedicine (Lancet)',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '38 RKÇ: omega-3 kardiyovasküler ölüm, non-fatal MI ve MACE riskini azalttı.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC8413259/',
        ),
        Citation(
          source: 'Jolliffe DA et al. (2025) — Lancet Diabetes & Endocrinology',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Günlük D3 solunum enfeksiyonu riskini ve depresif belirtileri azaltır.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/39993397/',
        ),
      ],
      caveat:
          'Bu stack\'in en kanıtlı bileşenleri omega-3 ve D3\'tür — NMN/resveratrol için insan kanıtı zayıf/ön aşamadır. Kardiyovasküler fayda sağlıklı düşük-riskte belirsiz; sinerji için doğrudan RKÇ yok.',
      safety:
          'Omega-3 >3 g/gün AF riski; D3 granülomatöz hastalıkta izlem; antikoagülan kullananlar doktor görüşü almalı.',
    ),
    items: [
      TemplateItem(
        name: 'NMN',
        detail: '500-1000 mg/sabah',
        note: 'Sublingual form daha iyi emilim. Pahalı.',
      ),
      TemplateItem(
        name: 'Resveratrol',
        detail: '500 mg/sabah',
        note: 'NMN ile sinerjik. Yağ ile al.',
      ),
      TemplateItem(
        name: 'Omega-3 (yüksek)',
        detail: '3 g',
        note: 'EPA+DHA min 2g.',
      ),
      TemplateItem(
        name: 'Vitamin K2 (MK-7)',
        detail: '180 mcg',
        note: 'D3 + K2 birlikte kalsiyum yönetimi.',
      ),
      TemplateItem(
        name: 'CoQ10 (Ubiquinol)',
        detail: '100-200 mg',
        note: 'Ubiquinol formu 40+ yaş için daha iyi.',
      ),
    ],
  );

  static final _sleepStack = const PresetTemplate(
    id: 'sleep',
    title: 'Uyku Optimizasyon Stack',
    subtitle: 'Derin uyku + REM artırma',
    description:
        'Magnezyum, Glisin, Apigenin (papatya), Melatonin (kısa süreli). '
        'Matt Walker (Why We Sleep) + Huberman önerileri.',
    rationale:
        'Melatonin uyku başlatır ama kalitesini düşürür — sadece jet lag '
        'için. Magnezyum + Glisin + Apigenin kombosu uyku kalitesini '
        'iyileştirir, sabah yorgun uyandırmaz.',
    icon: Icons.bedtime_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Gerektiğinde',
    metadata: {'timeOfDay': 'evening_45min_before_bed'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Rawji A et al. (2024) — Cureus',
          level: EvidenceLevel.systematicReview,
          finding:
              'Magnezyum (300-729 mg/gün) uyku/anksiyete çalışmalarının çoğunda pozitif; ≤100 mg yetersiz.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC11136869/',
        ),
        Citation(
          source: 'Ferracioli-Oda E et al. (2013) — PLOS ONE',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Melatonin uyku gecikmesini ~7 dk kısalttı, süreyi ~8 dk artırdı; bağımlılık saptanmadı.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC3656905/',
        ),
      ],
      caveat:
          'Etkiler istatistiksel ama mütevazı; kanıt kalitesi düşük-orta. Melatonin için DÜŞÜK doz (0.3-1 mg) fizyolojik — çoğu üründeki 5-10 mg daha etkili DEĞİL. Magnezyum faydası diyet eksikliği olanlarda daha olası.',
      safety:
          'Magnezyum: ciddi böbrek yetmezliğinde (eGFR<30) kontrendike; antibiyotiklerle 2 saat arayla. Melatonin: gebelik/çocukta doktor gözetimi; otoimmün/antikoagülanla dikkat.',
    ),
    items: [
      TemplateItem(
        name: 'Magnezyum Threonate',
        detail: '144 mg',
        note: 'Beyin-kan bariyerini geçer. Bilişsel + uyku.',
      ),
      TemplateItem(
        name: 'Apigenin',
        detail: '50 mg',
        note: 'Papatya özütü. GABA modülatörü.',
      ),
      TemplateItem(
        name: 'L-Theanine',
        detail: '100-200 mg',
        note: 'Anksiyete azaltır, hızlı uyku.',
      ),
      TemplateItem(
        name: 'Melatonin (ops.)',
        detail: '0.3-1 mg (DÜŞÜK)',
        note: 'Çoğu ürün 5-10 mg, gereksiz yüksek. Sadece jet lag için.',
      ),
    ],
  );

  static final _immunityStack = const PresetTemplate(
    id: 'immunity',
    title: 'Bağışıklık Stack',
    subtitle: 'Soğuk algınlığı + viral korunma',
    description:
        'Vitamin C, Zn, D3, Quercetin, Elderberry. Soğuk algınlığı '
        'başlangıcında veya soğuk mevsimde.',
    rationale:
        'Cochrane meta-analizler: Vitamin C süre azaltıyor. Çinko ilk 24 '
        'saatte etkili. D3 viral enfeksiyon riskini düşürür. Quercetin: '
        'Zn ionophore (hücreye Zn taşır).',
    icon: Icons.shield_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Mevsimsel',
    metadata: {'season': 'winter'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Jolliffe DA et al. (2025) — Lancet Diabetes & Endocrinology',
          level: EvidenceLevel.systematicReview,
          finding:
              'Mikrobesin desteğinin solunum yolu enfeksiyonu riskine etkisini doğrulayan sistematik inceleme.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/39993397/',
        ),
      ],
      caveat:
          'Çinkonun soğuk algınlığı süresini 1-2 gün kısalttığı meta-analizlerde tutarlı, ama çalışma kalitesi değişken. Pastil dozu ile takviye dozu farklıdır.',
      safety:
          'Uzun süre >40 mg/gün çinko bakır eksikliğine + nöropatiye yol açabilir. Antibiyotik/demir ile şelasyon (2 saat arayla); mide bulantısı için yemekle alın.',
    ),
    items: [
      TemplateItem(
        name: 'Vitamin C',
        detail: '1000-2000 mg',
        note: 'Bölünmüş doz daha iyi. Hastayken 500mg her 4 saatte.',
      ),
      TemplateItem(
        name: 'Çinko',
        detail: '15-30 mg',
        note: 'Bakır ile dengele (15:1). Aç karna emici daha iyi.',
      ),
      TemplateItem(
        name: 'D3',
        detail: '5000 IU',
        note: 'Bağışıklık için optimum 50-80 ng/mL.',
      ),
      TemplateItem(
        name: 'Quercetin',
        detail: '500 mg',
        note: 'Vitamin C ile sinerjik.',
      ),
      TemplateItem(
        name: 'Elderberry (ops.)',
        detail: '700 mg',
        note: 'İlk soğuk algınlığı belirtisinde.',
      ),
    ],
  );

  static final _veganStack = const PresetTemplate(
    id: 'vegan',
    title: 'Vegan/Vegetariyan Zorunlu Stack',
    subtitle: 'Eksiklik önleme — kritik',
    description:
        'Vegan diyetinde hayvansal kaynaktan gelen besinlerin yerini almak '
        'için zorunlu supplementler.',
    rationale:
        'EPIC-Oxford ve diğer çalışmalar: B12 sadece hayvansal kaynaklarda, '
        'eksikliği nörolojik. D3 (vegan formu lichen), Omega-3 (algae), '
        'demir ve çinko emilimi düşük bitki kaynaklarında.',
    icon: Icons.eco_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'mandatory': true, 'diet': 'vegan'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Fernandes A et al. (2024) — Nutrients',
          level: EvidenceLevel.systematicReview,
          finding:
              'Veganlarda B12 eksikliği yaygın; günlük 50-100 mcg veya haftalık 2.000 mcg önleme/tedavi için önerildi.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC11124153/',
        ),
      ],
      caveat:
          'Sıkı veganlarda B12 eksikliği gerçek, varsayımsal değil; nörolojik hasar yıllarca sessiz gelişebilir (subakut kombine dejenerasyon). Siyanokobalamin en stabil/çalışılmış form.',
      safety:
          'Veganlar için güvenlik açısından KRİTİK takviye — atlanmamalı. Leber kalıtsal optik nöropatisinde siyanokobalamin kontrendike → hidroksikobalamin kullanın.',
    ),
    items: [
      TemplateItem(
        name: 'B12 (Methylcobalamin)',
        detail: '1000 mcg/gün',
        note: 'ZORUNLU. Eksiklik nörolojik hasar.',
      ),
      TemplateItem(
        name: 'D3 (lichen kaynaklı)',
        detail: '2000-4000 IU',
        note: 'Vegan etiketli ürün ara.',
      ),
      TemplateItem(
        name: 'Algae Omega-3',
        detail: '300 mg DHA + 100 mg EPA',
        note: 'Balık yağı yerine. Aynı etkinlik.',
      ),
      TemplateItem(
        name: 'Demir',
        detail: '18 mg (kadın), 8 mg (erkek)',
        note: 'C vitamini ile emilim artar. Çay/kahve ile azalır.',
      ),
      TemplateItem(
        name: 'Çinko',
        detail: '15 mg',
        note: 'Bitki kaynaklarında fitik asit emilimi düşürür.',
      ),
      TemplateItem(
        name: 'İyot',
        detail: '150 mcg',
        note: 'Tiroid sağlığı. İyotlu tuz kullanılmıyorsa zorunlu.',
      ),
    ],
  );

  // ── Yeni: kadın fizyolojisi (eksik-alan araştırmasından) ──

  static final _pmsCalcium = const PresetTemplate(
    id: 'pms_calcium',
    title: 'PMS için Kalsiyum Takviyesi',
    subtitle: 'Luteal faz · semptom azaltma',
    description:
        'Luteal fazda PMS semptomların varsa ve diyetle yeterli kalsiyum '
        'alamıyorsan, günde 1000-1200 mg kalsiyum karbonat (bölünmüş doz: '
        '600 mg × 2) en az 3 döngü boyunca al. Önce diyet kalsiyumunu artır.',
    rationale:
        'Kalsiyum, PMS\'in psikolojik ve fiziksel semptomlarında tutarlı '
        'pozitif etki gösteren az sayıdaki müdahaleden biridir.',
    icon: Icons.medication_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: 'En az 3 döngü',
    metadata: {'dose': '1000-1200mg', 'phase': 'luteal'},
    items: [
      TemplateItem(name: 'Önce diyet', detail: 'Süt ürünleri/yeşillikle artır'),
      TemplateItem(
        name: 'Bölünmüş doz',
        detail: '600 mg × 2 (toplam 1000-1200)',
      ),
      TemplateItem(name: 'En az 3 döngü', detail: 'Etki birikimli'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.rct,
      citations: [
        Citation(
          source:
              'Thys-Jacobs S et al. (1998) — American J. of Obstetrics & Gynecology',
          level: EvidenceLevel.rct,
          finding:
              '466 kadınla çift-kör RKÇ: 1200 mg/gün kalsiyum, dört PMS faktöründe plaseboya kıyasla %48 semptom azalması sağladı.',
          url: 'https://www.ajog.org/article/S0002-9378(98)70377-1/abstract',
        ),
      ],
      caveat:
          'Orta-şiddetli PMS olan katılımcılara dayanır; hafif semptomlarda etki düşük olabilir. Kalsiyum takviyesinin kardiyovasküler risk (Bolland 2010, tartışmalı) ve böbrek taşı (~%17) riski göz önünde bulundurulmalı.',
      safety:
          'Hiperkalsemi, böbrek taşı öyküsü, hiperparatiroidizm veya kalp-damar hastalığı/risk faktörlerinde kullanmadan önce doktora danış. Tiazid diüretik kullananlar dikkatli olmalı.',
    ),
  );

  static final _menstrualIron = const PresetTemplate(
    id: 'menstrual_iron',
    title: 'Menstrüel Demir Takibi',
    subtitle: 'Ferritin izle · enerji & performans',
    description:
        'Yılda bir serum ferritin ölçtür. Sporcu eşiği ferritin <30 ng/mL ise '
        '(genel WHO klinik eşiği 15 ng/mL) doktor gözetiminde takviye '
        'değerlendir. C vitaminiyle birlikte, kahve/çaydan uzakta al.',
    rationale:
        'Demir yetersizliği üreme çağındaki kadınlarda aerobik performansı ve '
        'enerjiyi düşürür; takviye en çok demir-yetersiz kadınlarda fayda '
        'sağlar.',
    icon: Icons.bloodtype_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Yılda bir kontrol',
    metadata: {'biomarker': 'ferritin'},
    items: [
      TemplateItem(name: 'Yılda bir ferritin', detail: 'Kan testiyle ölç'),
      TemplateItem(
        name: 'Emilimi artır',
        detail: 'C vitaminiyle, çay/kahveden uzak',
      ),
      TemplateItem(
        name: 'Doktor gözetimi',
        detail: 'Doz kan sonucuna göre kişiselleştir',
      ),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Pasricha SR et al. (2014) — Journal of Nutrition',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '22 RKÇ meta-analizi: demir takviyesi üreme çağındaki kadınlarda VO2max ve submaksimal egzersiz performansını anlamlı iyileştirdi (en çok demir-yetersizlerde).',
          url: 'https://pubmed.ncbi.nlm.nih.gov/24717371/',
        ),
      ],
      caveat:
          'Ferritin <30 ng/mL eşiği sporcu popülasyonundan; genel WHO klinik eşiği 15 ng/mL. Tanı/klinisyen onayı olmadan yüksek doz (≥100 mg elemental; ÜL 45 mg) güvenli değildir.',
      safety:
          'Hemokromatoz veya hemoglobinopati öyküsünde KESİNLİKLE kullanma — kendi kendine yüksek doz demir hemokromatozu maskeleyebilir/ağırlaştırabilir. Her demir takviyesi için doktor onayı şart.',
    ),
  );

  // ── Yeni: bağırsak sağlığı / mikrobiyom (eksik-alan araştırmasından) ──

  static final _prebioticFiber = const PresetTemplate(
    id: 'prebiotic_fiber',
    title: 'Prebiyotik Lif (İnülin/FOS/GOS)',
    subtitle: 'Faydalı bakterileri besle',
    description:
        'Günde 5-10 g prebiyotik lif (inülin, FOS veya GOS) besinden ya da '
        'takviyeyle al. GI yan etkileri azaltmak için 3-5 g/gün ile başla, '
        '2 haftada artır.',
    rationale:
        'Prebiyotik lif faydalı bakterileri (Bifidobacterium, Lactobacillus) '
        'seçici olarak besler; ancak toplam mikrobiyom çeşitliliğini güvenilir '
        'biçimde artırmaz.',
    icon: Icons.grass_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'dose': '5-10g'},
    items: [
      TemplateItem(name: '3-5 g ile başla', detail: 'GI uyumu için'),
      TemplateItem(name: '2 haftada 5-10 g', detail: 'Kademeli artır'),
      TemplateItem(
        name: 'Besinden de al',
        detail: 'Soğan, sarımsak, pırasa, muz',
      ),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Vinelli V et al. (2022) — Nutrients',
          level: EvidenceLevel.systematicReview,
          finding:
              '44 RKÇ derlemesi: diyet lif müdahaleleri tutarlı biçimde Bifidobacterium\'u artırdı; alfa çeşitlilik çoğu çalışmada anlamlı değişmedi.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/35807739/',
        ),
      ],
      caveat:
          'Bifidobacterium/Lactobacillus\'u artırır ama toplam alfa çeşitliliği güvenilir biçimde yükseltmez. Yüksek doz FOS/GOS (≥16 g) glisemik metabolizma endişesiyle ilişkilendirildi; "yanıtsız" profiller yaygın; uzun-vade veri sınırlı.',
      safety:
          'SIBO kesin kontrendikasyon — prebiyotik fermentasyon bakteriyel aşırı büyümeyi kötüleştirir. IBS\'de dikkatli (düşük-FODMAP kaynaklar); >10 g/gün şişkinlik/gaz yaygın; prediyabet/insülin direncinde yüksek dozdan kaçın.',
    ),
  );

  static final _probioticGutBrain = const PresetTemplate(
    id: 'probiotic_gut_brain',
    title: 'Probiyotik — Bağırsak-Beyin Ekseni',
    subtitle: 'Ruh hali · tedavi yerine geçmez',
    description:
        'Lactobacillus + Bifidobacterium içeren çok-suşlu probiyotikler '
        '(≥10⁹ CFU/gün) 4-8 hafta, standart tedaviye EK olarak kullanıldığında '
        'depresyon/anksiyete semptomlarında mütevazı iyileşme sağlayabilir.',
    rationale:
        'Meta-analizler probiyotiklerin depresif/anksiyete semptomlarını '
        'azaltabileceğini gösteriyor; ama önyargı düzeltilince etki belirgin '
        'küçülüyor — destekleyici, tedavi değil.',
    icon: Icons.psychology_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.intermediate,
    duration: '4-8 hafta',
    metadata: {'cfu': '>=1e9', 'multistrain': true},
    items: [
      TemplateItem(
        name: 'Çok-suşlu',
        detail: 'Lactobacillus + Bifidobacterium',
      ),
      TemplateItem(name: '≥10⁹ CFU/gün', detail: 'Yeterli doz'),
      TemplateItem(name: '4-8 hafta', detail: 'Standart tedaviye EK olarak'),
    ],
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Asad A et al. (2024) — Nutrition Reviews',
          level: EvidenceLevel.systematicReview,
          finding:
              '23 RKÇ meta-analizi (n=1.401): probiyotikler depresif semptomları azalttı (SMD -0.96; yüksek-önyargı çalışmalar çıkınca -0.64); anksiyete -0.59.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/39731509/',
        ),
      ],
      caveat:
          'Ham etki büyük ama önyargı düzeltmesinde ~%33 azalıyor; diğer meta-analizler çok daha küçük etki bildiriyor (d≈0.24). Suş/doz heterojenitesi + yayın önyargısı yüksek; yalnızca 4-8 hafta verisi var. Probiyotikler psikiyatrik durumlar için ONAYLI tedavi DEĞİL.',
      safety:
          'Bağışıklığı baskılanmış bireyler (transplant, kemoterapi, ileri HIV, YBÜ) KULLANMAMALI — canlı probiyotiklerden bakteremi/fungemi belgelenmiştir (CDC 2024). Yapısal kalp hastalığında endokardit riski; psikiyatrik ilaç kullananlar hekim onayı almalı.',
    ),
  );

  // ── Dismenore için bitkisel/mineral destek ────────────────────────────
  static final _periodGinger = const PresetTemplate(
    id: 'period_ginger',
    title: 'Dismenore için Zencefil',
    subtitle: 'İlk 3-4 gün · 750-2000 mg',
    description:
        'Dismenoresi olanlar için: adet kanamasının ilk 3-4 günü boyunca '
        '(isteğe bağlı 1-2 gün önce başlayarak) günlük 750-2000 mg zencefil '
        'tozunu bölünmüş dozlarda (ör. 250-500 mg ×3) al. Yalnızca ağrılı '
        'döngülerde tetiklenen bir supplement alışkanlığı olarak işaretle.',
    rationale:
        'Meta-analiz (4 plasebo-kontrollü RKÇ): döngünün ilk 3-4 günü '
        '750-2000 mg/gün zencefil tozu ağrı skorunu anlamlı düşürdü. Mekanizma '
        'prostaglandin/lökotrien (COX) baskılanması; bazı çalışmalarda '
        'ibuprofen/mefenamik asit ile benzer etkinlik.',
    icon: Icons.medication_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Adetin ilk 3-4 günü',
    metadata: {'phase': 'menstrual', 'dose': '750-2000mg'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Daily JW et al. (2015) — Pain Medicine 16(12)',
          level: EvidenceLevel.systematicReview,
          finding:
              'Meta-analiz (4 RKÇ): döngünün ilk 3-4 günü 750-2000 mg/gün zencefil tozu ağrı skorunu anlamlı düşürdü (RR -1.85; %95 GA -2.87, -0.84).',
          url: 'https://pubmed.ncbi.nlm.nih.gov/26177393/',
        ),
      ],
      caveat:
          'Çalışmalar küçük ve çoğu İran kaynaklı; standardize edilmemiş zencefil preparatları arasında etki değişebilir. Etki orta derecelidir, NSAID alternatifi olarak konumlandırılabilir ama garanti değildir.',
      safety:
          'Yüksek doz zencefil mide rahatsızlığı yapabilir ve kan sulandırıcılarla (warfarin vb.) etkileşebilir; kanama bozukluğu, ameliyat öncesi dönem veya antikoagülan kullanımında hekime danış. Gebelikte yüksek dozdan kaçın. Şiddetli/ilerleyen adet ağrısında jinekolojik değerlendirme şart.',
    ),
    items: [
      TemplateItem(
        name: '750-2000 mg/gün',
        detail: 'Bölünmüş doz (250-500 mg ×3)',
      ),
      TemplateItem(
        name: 'İlk 3-4 gün',
        detail: 'İsteğe bağlı 1-2 gün önce başla',
      ),
      TemplateItem(
        name: 'Sadece ağrılı döngüde',
        detail: 'Tetiklenen alışkanlık',
      ),
    ],
  );

  static final _periodZinc = const PresetTemplate(
    id: 'period_zinc',
    title: 'Dismenore için Çinko',
    subtitle: 'İkincil seçenek · ≥8 hafta',
    description:
        'Dismenoresi olanlar için alternatif/ek bir supplement: en az 8 hafta '
        'boyunca günlük ~7-50 mg elementer çinko (ör. çinko glukonat), tercihen '
        'adet öncesi ve ilk günlerde düzenli al. Etkiyi döngü-bazlı ağrı '
        'skoruyla izle.',
    rationale:
        'Meta-analiz (6 RKÇ, n=739): çinko ağrıyı belirgin azalttı; düşük '
        'dozlar bile (~7 mg/gün) etkili olabilir, ≥8 hafta kullanım daha iyi '
        'sonuç verir. Zencefile göre daha az köklü kanıt — ikincil seçenek.',
    icon: Icons.medication_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: '≥8 hafta',
    metadata: {'phase': 'menstrual', 'dose': '7-50mg'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Hsu T-J et al. (2024) — Nutrients 16(23):4116',
          level: EvidenceLevel.systematicReview,
          finding:
              '6 RKÇ, n=739 meta-analizi: çinko ağrıyı belirgin azalttı (Hedges g -1.54; %95 GA -2.27, -0.81). ≥8 hafta daha çok fayda.',
          url: 'https://pubmed.ncbi.nlm.nih.gov/39683510/',
        ),
      ],
      caveat:
          'Yayın yanlılığı sinyali var (huni grafiği asimetrik) ve etki şişirilmiş olabilir; çalışmalar çoğunlukla küçük. Zencefile göre daha az köklü kanıt — ikincil bir seçenek olarak düşün.',
      safety:
          'Uzun süreli yüksek doz çinko (>40 mg/gün) bakır eksikliğine ve bağışıklık baskılanmasına yol açabilir; üst güvenli sınır genel olarak 40 mg/gün elementer çinkodur. Sürekli yüksek doz kullanmadan önce hekime danış. Şiddetli adet ağrısında jinekolojik değerlendirme şart.',
    ),
    items: [
      TemplateItem(
        name: '~7-50 mg elementer çinko',
        detail: 'Ör. çinko glukonat',
      ),
      TemplateItem(
        name: '≥8 hafta düzenli',
        detail: 'Adet öncesi + ilk günler',
        note: 'Etki birikimlidir; tek döngüde beklemeyin.',
      ),
      TemplateItem(name: 'UL 40 mg/gün', detail: 'Aşmayın (bakır eksikliği)'),
    ],
  );

  // ── Standalone mikrobesinler (D3 / Magnezyum / Omega-3) ───────────────
  static final _vitaminD3 = const PresetTemplate(
    id: 'vitamin_d3',
    title: 'D Vitamini (D3) — Hedefli',
    subtitle: 'Önce ölç, eksikse düzelt',
    description:
        'D vitamini takviyesinin faydası başlangıç düzeyine bağlıdır. En '
        'güvenli yol: önce kan 25-OH-D düzeyini ölçtür; yalnızca düşükse '
        'hedefe yönelik makul dozla (çoğu yetişkinde 800-2000 IU/gün) düzelt '
        've takip ettir. "Herkes yüksek doz almalı" fikri kanıtla '
        'desteklenmiyor.',
    rationale:
        'Gerçekten eksik kişilerde (güneş görmeyen yaşlılar) kalsiyumla '
        'birlikte makul doz kalça/toplam kırık riskini ~%16 azaltır. Ama eksik '
        'olmayan genel popülasyonda rutin yüksek doz (VITAL, 2000 IU, 5 yıl) '
        'kanser/KV/kırık açısından fayda göstermedi.',
    icon: Icons.wb_sunny_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Eksikse, takiple',
    metadata: {'measure_first': true, 'ul': 4000},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'Manson JE et al. (2019) — NEJM (VITAL)',
          level: EvidenceLevel.rct,
          finding:
              '25.871 yetişkin, 2000 IU/gün ~5 yıl: eksik-seçilmemiş popülasyonda kanser/major KV olayı azaltmadı.',
          url: 'https://www.nejm.org/doi/full/10.1056/NEJMoa1809944',
        ),
        Citation(
          source: 'LeBoff MS et al. (2022) — NEJM (VITAL Fractures)',
          level: EvidenceLevel.rct,
          finding:
              'Eksiklik için seçilmemiş yetişkinlerde D3 toplam/kalça kırığını azaltmadı (kalça HR 1.01).',
          url: 'https://www.nejm.org/doi/full/10.1056/NEJMoa2202106',
        ),
        Citation(
          source:
              'Chakhtoura M et al. (2022) — J Clin Endocrinol Metab (umbrella)',
          level: EvidenceLevel.systematicReview,
          finding:
              'Kalsiyum+D, kurumda yaşayan/eksik yaşlıda kalça kırığında ~%16 azalma; toplum bireylerinde fayda yok, D tek başına düşmede artış eğilimi.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC8852203/',
        ),
        Citation(
          source:
              'Institute of Medicine (2011) — DRI for Calcium and Vitamin D',
          level: EvidenceLevel.expertConsensus,
          finding:
              'Yetişkin için tolere edilebilir üst sınır (UL) 4000 IU/gün; ≥50.000 IU/gün haftalarca toksisite/hiperkalsemi yapar.',
          url: 'https://www.nationalacademies.org/read/13050/chapter/8',
        ),
      ],
      caveat:
          'Büyük RKÇ\'ler (VITAL) genelde EKSIK OLMAYAN popülasyonda yapıldı; gerçekten eksik, koyu tenli, güneş görmeyen kişilerdeki fayda yeterince temsil edilmemiş olabilir. Kırık faydası çoğunlukla KALSİYUMLA birlikte ve kurumdaki yaşlılarda görüldü. "Ne kadar çok o kadar iyi" YANLIŞ: çok yüksek bolus dozlar bazı çalışmalarda düşme/kırığı ARTIRDI.',
      safety:
          'Üst sınır 4000 IU/gün — rutin aşmayın; hekim önerisi olmadan mega-doz (≥10.000 IU/gün) ALMAYIN. Dikkat: hiperkalsemi/hiperparatiroidi/sarkoidoz/lenfoma (aşırı duyarlılık), böbrek taşı öyküsü (kalsiyum+D taş riskini ~%17 artırdı), tiazid/digoksin etkileşimi. Hiperkalsemi belirtileri (aşırı susama, bulantı, kabızlık, halsizlik, kafa karışıklığı) → durdurup hekime başvur. En güvenlisi: önce 25-OH-D ölçtür, yalnızca düşükse düzelt.',
    ),
    items: [
      TemplateItem(
        name: 'Önce 25-OH-D ölçtür',
        detail: 'Kan düzeyi',
        note: 'Körlemesine yüksek doz değil — hedefli.',
      ),
      TemplateItem(
        name: 'Eksikse 800-2000 IU/gün',
        detail: 'Çoğu yetişkin için',
      ),
      TemplateItem(name: 'UL 4000 IU/gün', detail: 'Aşma'),
    ],
  );

  static final _magnesium = const PresetTemplate(
    id: 'magnesium',
    title: 'Magnezyum Takviyesi',
    subtitle: 'Kabızlık/uyku · orta-karışık kanıt',
    description:
        'Magnezyum belirli durumlarda orta düzeyde fayda gösterir, "mucize" '
        'değildir. En tutarlı fayda kabızlıkta (oksit formu). Uykuya dalmada '
        'küçük fayda (~17 dk, düşük kalite). Kramp için anlamlı fayda olası '
        'değil. Form önemli: sitrat/glisinat oksitten iyi emilir.',
    rationale:
        'Kabızlıkta magnezyum oksit plaseboya net üstün (yanıt ~%71 vs %25). '
        'Uyku: meta-analizde uykuya dalma ~17 dk kısaldı ama kanıt düşük '
        'kalite. Kramp: Cochrane "anlamlı fayda olası değil". Migren '
        'profilaksisinde "muhtemelen etkili" (Grade C).',
    icon: Icons.medication_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Endikasyona göre',
    metadata: {'ul_supplement': 350, 'form': 'sitrat/glisinat'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source:
              'Mah J, Pitre T (2021) — BMC Complementary Medicine & Therapies',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '3 RKÇ/151 yaşlı: uykuya dalma ~17 dk kısaldı ama kanıt düşük/çok düşük kaliteli; literatür "yetersiz".',
          url: 'https://pubmed.ncbi.nlm.nih.gov/33865376/',
        ),
        Citation(
          source:
              'Garrison SR et al. (2020) — Cochrane Database (CD009402.pub3)',
          level: EvidenceLevel.systematicReview,
          finding:
              '11 RKÇ/735 kişi: genel/yaşlı popülasyonda kas kramplarına anlamlı fayda "olası değil".',
          url: 'https://pubmed.ncbi.nlm.nih.gov/32956536/',
        ),
        Citation(
          source: 'Mori S et al. (2019) — J Neurogastroenterol Motil 25(4)',
          level: EvidenceLevel.rct,
          finding:
              'Çift-kör RKÇ: magnezyum oksit kronik kabızlıkta yanıt oranı %70.6 (plasebo %25).',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC6786451/',
        ),
        Citation(
          source:
              'NIH Office of Dietary Supplements (2022) — Magnesium Fact Sheet',
          level: EvidenceLevel.expertConsensus,
          finding:
              'Takviye magnezyumu için üst sınır (UL) 350 mg/gün; böbrek yetmezliğinde toksisite riski.',
          url:
              'https://ods.od.nih.gov/factsheets/Magnesium-HealthProfessional/',
        ),
      ],
      caveat:
          'Fayda endikasyona özgüdür (kabızlık en tutarlı); uyku/kramp için kanıt düşük/karışık. Tanısız genel bir "sağlık iksiri" değil — düzey ve gerekçe değerlendirilmeli. Form önemli: oksit zayıf emilir (laksatif etkisi buradan gelir), sitrat/glisinat daha iyi emilir.',
      safety:
          'Takviye üst sınırı 350 mg/gün elementer magnezyum (gıdadan geleni kapsamaz). En sık yan etki ishal. BÖBREK YETMEZLİĞİ/kronik böbrek hastalığında birikir → hayatı tehdit eden hipermagnezemi (düşük tansiyon, kas güçsüzlüğü, solunum baskılanması, kalp durması); bu grupta hekim gözetimi olmadan KULLANILMAMALI. Antibiyotik (tetrasiklin/kinolon), bifosfonat ve tiroid ilacıyla en az 2 saat arayla alın.',
    ),
    items: [
      TemplateItem(name: 'Form: sitrat/glisinat', detail: 'Oksit zayıf emilir'),
      TemplateItem(name: 'Takviye UL 350 mg/gün', detail: 'Aşma'),
      TemplateItem(
        name: 'Böbrek hastalığında kullanma',
        detail: 'Hekim gözetimi şart',
        note: 'Hipermagnezemi riski.',
      ),
    ],
  );

  static final _omega3 = const PresetTemplate(
    id: 'omega3',
    title: 'Omega-3 (EPA+DHA)',
    subtitle: 'Trigliserit güçlü · genel KV karışık',
    description:
        'Omega-3 trigliserit düşürmede güçlü ve doza bağlı (>2 g/gün anlamlı, '
        '4 g/gün ~%20-30). Ama genel kardiyovasküler korumada kanıt karışık '
        '(REDUCE-IT olumlu ama plasebo tartışmalı; STRENGTH/VITAL nötr). Yüksek '
        'trigliserit yoksa haftada 2 porsiyon yağlı balık çoğu kişi için daha '
        'iyi bir yaklaşımdır.',
    rationale:
        'Trigliserit düşürme en sağlam kanıtlı fayda (90 RKÇ meta-analizi). '
        'Genel KV koruma çelişkili: yüksek-doz saf EPA (REDUCE-IT) %25 azaltma '
        'gösterdi ama mineral-yağ plasebosu faydayı abartmış olabilir; EPA+DHA '
        '(STRENGTH/VITAL) nötr.',
    icon: Icons.set_meal_outlined,
    domain: TemplateDomain.supplement,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'otc_max': '1-2g', 'high_dose': 'hekim'},
    evidence: EvidenceCard(
      level: EvidenceLevel.rct,
      citations: [
        Citation(
          source: 'Wang T et al. (2023) — J Am Heart Assoc',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '90 RKÇ/72.598 kişi: omega-3 doza bağlı trigliserit düşürür (>2 g/gün anlamlı); DHA LDL\'yi artırma eğiliminde.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC10381976/',
        ),
        Citation(
          source: 'Bhatt DL et al. — REDUCE-IT, NEJM (2019)',
          level: EvidenceLevel.rct,
          finding:
              'Yüksek riskli/yüksek-TG hastada 4 g/gün saf EPA major KV olayı %25 azalttı — ama mineral-yağ plasebosu tartışmalı.',
          url: 'https://www.nejm.org/doi/full/10.1056/NEJMoa1812792',
        ),
        Citation(
          source: 'Nicholls SJ et al. — STRENGTH, JAMA (2020)',
          level: EvidenceLevel.rct,
          finding:
              'Yüksek doz EPA+DHA (4 g/gün) KV olaylarda fayda göstermedi (nötr); AF riski arttı.',
          url: 'https://jamanetwork.com/journals/jama/fullarticle/2773120',
        ),
        Citation(
          source: 'Gencer B et al. (2021) — Circulation (AF meta-analizi)',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Omega-3 atriyal fibrilasyon riskini artırır; yüksek dozda (>1 g/gün) ~%49 artış.',
          url:
              'https://www.ahajournals.org/doi/10.1161/CIRCULATIONAHA.121.055654',
        ),
      ],
      caveat:
          'Kanıt sonuca göre keskin ayrışıyor: trigliserit düşürme için GÜÇLÜ (meta-analiz), genel KV koruma için ÇELİŞKİLİ ve büyük ölçüde tek tartışmalı çalışmaya (REDUCE-IT) dayanıyor. Reçeteli saf EPA (icosapent etil) ≠ market balık yağı kapsülü. Faydanın çoğu yüksek dozda, ama riskler (AF, kanama) de yüksek dozda artar.',
      safety:
          'Reçetesiz takviyede genel olarak ≤1-2 g/gün EPA+DHA makul; 3-4 g/gün yalnızca hekim gözetiminde. Dikkat/kaçınma: atriyal fibrilasyon öyküsü (yüksek doz AF riskini ~1.5×), kan sulandırıcı (varfarin/DOAK/aspirin) veya ameliyat öncesi (kanama — ~7 gün önce kesilmesi önerilir), yüksek LDL (DHA ağırlıklı ürünler LDL\'yi biraz yükseltebilir), balık alerjisi. Üçüncü-taraf test edilmiş (saflık/tazelik) ürün tercih et; acımış balık yağı pro-oksidandır.',
    ),
    items: [
      TemplateItem(
        name: 'OTC ≤1-2 g/gün EPA+DHA',
        detail: 'Yüksek doz hekimle',
      ),
      TemplateItem(
        name: 'AF/kan sulandırıcıda dikkat',
        detail: 'Ameliyattan ~7 gün önce kes',
      ),
      TemplateItem(name: 'Kaliteli ürün', detail: 'Üçüncü-taraf test edilmiş'),
    ],
  );
}
