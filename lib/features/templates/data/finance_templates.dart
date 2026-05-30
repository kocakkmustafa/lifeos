import 'package:flutter/material.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// Finansal şablonlar — bütçe sistemleri, yatırım stratejileri, borç ödeme.
///
/// Referanslar: Elizabeth Warren (50/30/20), Dave Ramsey (Snowball),
/// Bogleheads (DCA), Mr. Money Mustache (FIRE), Ramit Sethi (CEO).
class FinanceTemplates {
  static List<PresetTemplate> get all => [
        ..._budgetSystems,
        ..._investmentStrategies,
        ..._debtPayoff,
        ..._fireMethodologies,
      ];

  // ════════════════════════════════════════════════════════════════════
  // BÜTÇE SİSTEMLERİ
  // ════════════════════════════════════════════════════════════════════

  static final _budgetSystems = [
    _fiftyThirtyTwenty,
    _zeroBased,
    _envelope,
    _payYourselfFirst,
  ];

  static final _fiftyThirtyTwenty = PresetTemplate(
    id: 'budget_50_30_20',
    title: '50/30/20 Kuralı',
    subtitle: 'Senator Elizabeth Warren · klasik',
    description:
        'Gelirin %50 ihtiyaç (kira, fatura, market), %30 istek '
        '(eğlence, restoran, hobi), %20 tasarruf + borç ödeme. Basit '
        'ama etkili.',
    rationale:
        'Elizabeth Warren "All Your Worth" kitabı: en geniş kullanılan '
        'bütçe kuralı. Spesifik kategori takip etmeye gerek yok — sadece '
        '3 büyük gruplama. Başlangıç için ideal.',
    icon: Icons.pie_chart_outline,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Aylık',
    metadata: const {'needs': 50, 'wants': 30, 'savings': 20},
    evidence: const EvidenceCard(
      level: EvidenceLevel.preliminary,
      citations: [
        Citation(
          source: 'Warren E, Tyagi AW (2005) — "All Your Worth"',
          level: EvidenceLevel.preliminary,
          finding:
              'Kural binlerce ABD iflasının gözlemsel analizinden türetildi: sabit maliyetlerin ~%50\'yi aşması finansal başarısızlıkla ilişkili.',
          url: 'https://www.bankrate.com/banking/what-is-the-50-30-20-rule/',
        ),
      ],
      caveat:
          '50/30/20\'nin deneysel doğrulaması YOK — iflaslardan türetilmiş bir buluşsal kuraldır. Birçok kentte konut tek başına gelirin %40-50\'sini aşıyor; bunu bir reçete değil, hizalanma sorununu tespit eden TANISAL araç olarak kullan.',
    ),
    items: const [
      TemplateItem(
        name: '%50 İhtiyaç',
        detail: 'Kira, fatura, market, ulaşım',
        note: 'Bunlar sabit/zorunlu giderler.',
      ),
      TemplateItem(
        name: '%30 İstek',
        detail: 'Restoran, eğlence, abonelik',
        note: 'Hayatı yaşanabilir kılan ama olmazsa olmaz değil.',
      ),
      TemplateItem(
        name: '%20 Tasarruf + Borç',
        detail: 'Acil fon → yatırım → borç ödeme',
        note: 'Yüksek faizli borç varsa, tasarruf %50 → borç gitsin.',
      ),
    ],
  );

  static final _zeroBased = PresetTemplate(
    id: 'zero_based',
    title: 'Sıfır-Bazlı Bütçe',
    subtitle: 'YNAB · her kuruşun görevi var',
    description:
        'Aylık gelirin son kuruşuna kadar bir kategori atanır. Gelir − '
        'giderler = 0. Hiçbir para "boşta" olmaz.',
    rationale:
        'You Need A Budget (YNAB) felsefesi: para her kategoride spesifik '
        'amacı olunca harcama disiplini kendiliğinden gelir. "Sürpriz" '
        'giderler ortadan kalkar.',
    icon: Icons.account_balance_wallet_outlined,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.advanced,
    duration: 'Aylık',
    metadata: const {'method': 'zero_sum', 'tool': 'YNAB'},
    items: const [
      TemplateItem(name: '1. Tüm geliri yaz', detail: 'Maaş + ek gelirler'),
      TemplateItem(
        name: '2. Sabit giderler',
        detail: 'Kira, fatura, abonelik — değişmez',
      ),
      TemplateItem(
        name: '3. Değişken giderler',
        detail: 'Market, ulaşım, eğlence — tahmin',
      ),
      TemplateItem(
        name: '4. Tasarruf hedefleri',
        detail: 'Acil fon, tatil, yatırım — kategori',
      ),
      TemplateItem(
        name: '5. Toplam = Gelir',
        detail: 'Her kuruş atanmış olmalı',
      ),
    ],
  );

  static final _envelope = PresetTemplate(
    id: 'envelope',
    title: 'Zarf Yöntemi',
    subtitle: 'Klasik nakit disiplini',
    description:
        'Her kategori için ayrı zarf/hesap. Ayın başında nakit/kart ayır. '
        'Zarf bitince o kategoride harcama dur.',
    rationale:
        'Davranışsal ekonomi: nakit "ağrı"sı kart\'tan 2× fazla. Fiziksel '
        'sınır = harcamaya psikolojik bariyer. Banka kartlı zarf '
        'sistemiyle dijital de yapılabilir.',
    icon: Icons.mail_outline,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Aylık',
    metadata: const {'physical': 'cash_or_separate_accounts'},
    items: const [
      TemplateItem(name: '📩 Market', detail: '₺2,500 — ay başında nakit/kart'),
      TemplateItem(name: '📩 Eğlence', detail: '₺1,000'),
      TemplateItem(name: '📩 Yakıt/Ulaşım', detail: '₺1,500'),
      TemplateItem(name: '📩 Giyim', detail: '₺500'),
      TemplateItem(
        name: '📩 Sürpriz',
        detail: '₺500',
        note: 'Beklenmedikler için tampon.',
      ),
    ],
  );

  static final _payYourselfFirst = PresetTemplate(
    id: 'pay_yourself_first',
    title: 'Pay Yourself First',
    subtitle: 'David Bach · otomatik tasarruf',
    description:
        'Maaş gelir gelmez ilk önce tasarruf hesabına %20 otomatik gönder. '
        'Kalanla yaşa. Otomasyon = irade sorunu yok.',
    rationale:
        'The Automatic Millionaire (David Bach): "Görmediğin parayı '
        'harcamazsın." Otomatik transfer = davranış değişikliği gerekmiyor. '
        '20 yılda komplike yatırım stratejilerinden daha iyi sonuç verir.',
    icon: Icons.savings_outlined,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: const {'automation': true, 'percent_first': 20},
    evidence: const EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Thaler RH, Benartzi S (2004) — Journal of Political Economy',
          level: EvidenceLevel.cohort,
          finding:
              '"Save More Tomorrow": otomatik kademeli artış 40 ayda ortalama tasarruf oranını %3.5\'ten %13.6\'ya çıkardı.',
          url:
              'https://clear.dol.gov/study/save-more-tomorrow%E2%84%A2-using-behavioral-economics-increase-employee-saving-thaler-benartzi-2004',
        ),
        Citation(
          source: 'Madrian BC, Shea DF (2001) — Quarterly Journal of Economics',
          level: EvidenceLevel.cohort,
          finding:
              'Varsayılanı opt-out yapmak 401(k) katılımını 37 puan artırdı (eylemsizliğin gücü).',
          url:
              'https://clear.dol.gov/study/power-suggestion-inertia-401k-participation-and-savings-behavior-madrian-shea-2001',
        ),
      ],
      caveat:
          'Nedensellik kanıtı (DOL/CLEAR) DÜŞÜK kalite — tek işveren, randomize kontrol kolu yok. Otomasyon davranışsal olarak güçlü, ama sayısal etki bağlama bağlı.',
      safety:
          'Yüksek faizli borcun varsa önce borç-tasarruf matematiğini kontrol et — borç faizi tasarruf getirisini aşıyorsa önceliği borca ver.',
    ),
    items: const [
      TemplateItem(
        name: '1. Maaş yatınca',
        detail: 'Otomatik %20 tasarruf hesabına',
        note: 'Banka otomatik transferi kur.',
      ),
      TemplateItem(
        name: '2. Acil fon',
        detail: '6 ay gider tamamlanana kadar',
      ),
      TemplateItem(
        name: '3. Sonra yatırım',
        detail: 'Aynı otomatik transfer endeks fonuna',
      ),
      TemplateItem(
        name: '4. Kalan ile yaşa',
        detail: 'Geri kalanı serbestçe',
      ),
    ],
  );

  // ════════════════════════════════════════════════════════════════════
  // YATIRIM STRATEJİLERİ
  // ════════════════════════════════════════════════════════════════════

  static final _investmentStrategies = [
    _dollarCostAveraging,
    _threeFundPortfolio,
    _sixtyForty,
    _allWeather,
  ];

  static final _dollarCostAveraging = PresetTemplate(
    id: 'dca',
    title: 'Dollar Cost Averaging (DCA)',
    subtitle: 'Bogleheads · zamana dağıt',
    description:
        'Belirli bir miktarı düzenli aralıklarla (aylık) endeks fonu satın '
        'al. Piyasa zirve mi dip mi düşünme. Otomatik.',
    rationale:
        'Vanguard araştırması: piyasayı zamanlamaya çalışan yatırımcılar '
        'piyasa getirisinin %50\'sini kaybeder. DCA emotional decision\'ı '
        'eler. 20+ yıl pozitif beklenti.',
    icon: Icons.show_chart_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli (uzun vade)',
    metadata: const {'frequency': 'monthly', 'horizon': '10+ years'},
    items: const [
      TemplateItem(
        name: 'Aylık miktar belirle',
        detail: '₺500-₺5,000 (geliriin %10-25)',
      ),
      TemplateItem(
        name: 'Endeks fonu seç',
        detail: 'BIST 100, MSCI World, S&P 500',
        note: 'Düşük TER (<%0.5) tercih.',
      ),
      TemplateItem(
        name: 'Otomatik talimat',
        detail: 'Her ayın 5\'i otomatik alım',
      ),
      TemplateItem(
        name: 'Bakma',
        detail: 'Yıl 1 kez gözden geçir',
        note: 'Sık bakmak panik karara yol açar.',
      ),
    ],
  );

  static final _threeFundPortfolio = PresetTemplate(
    id: 'three_fund',
    title: 'Three-Fund Portfolio',
    subtitle: 'Bogleheads · 3 fon ile tam diversifikasyon',
    description:
        '%60 yerli endeks + %30 yabancı endeks + %10 tahvil. 3 ETF/fon '
        'ile tüm dünya pazarlarına maruz kalırsın.',
    rationale:
        'Taylor Larimore (Bogleheads kurucusu): basitlik > karmaşıklık. '
        'Aktif fonların %85\'i pasif endeksleri yenemiyor (SPIVA raporu). '
        '3 fon yeterli, fee minimum.',
    icon: Icons.donut_small_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Uzun vade',
    metadata: const {'funds': 3, 'rebalance': 'yearly'},
    items: const [
      TemplateItem(
        name: '%60 Yerli',
        detail: 'BIST 100 endeks fonu',
      ),
      TemplateItem(
        name: '%30 Yabancı',
        detail: 'MSCI World veya S&P 500 ETF',
      ),
      TemplateItem(
        name: '%10 Tahvil',
        detail: 'Devlet tahvili veya tahvil fonu',
      ),
      TemplateItem(
        name: 'Yıllık rebalans',
        detail: 'Oranlar bozulursa düzelt',
      ),
    ],
  );

  static final _sixtyForty = PresetTemplate(
    id: '60_40',
    title: '60/40 Klasik Portföy',
    subtitle: 'Modern Portfolio Theory · dengeli',
    description:
        '%60 hisse senedi + %40 tahvil. Markowitz Modern Portfolio Theory\'sinin '
        'temeli. Risk/getiri dengesi orta seviye.',
    rationale:
        '50+ yıl test edildi. Düşüş dönemlerinde tahvil hisseyi dengeler. '
        'Emekliliğe yakın yatırımcılar için klasik. Genç yatırımcılara '
        '%80/%20 önerilir.',
    icon: Icons.scale_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Uzun vade',
    metadata: const {'stocks': 60, 'bonds': 40, 'age_adjusted': true},
    items: const [
      TemplateItem(name: '%60 Hisse', detail: 'Endeks fonu (BIST + global)'),
      TemplateItem(name: '%40 Tahvil', detail: 'Devlet + corporate'),
      TemplateItem(
        name: 'Yaşa göre ayarla',
        detail: 'Yaş = Tahvil yüzdesi (35 yaş → %35)',
      ),
    ],
  );

  static final _allWeather = PresetTemplate(
    id: 'all_weather',
    title: 'All Weather (Ray Dalio)',
    subtitle: 'Bridgewater · her piyasa için',
    description:
        '%30 hisse + %40 uzun vadeli tahvil + %15 orta vadeli tahvil + '
        '%7.5 altın + %7.5 emtia. Enflasyon, deflasyon, büyüme, durgunluk '
        'her senaryoda korumalı.',
    rationale:
        'Ray Dalio (Bridgewater - dünyanın en büyük hedge fund\'ı): hiçbir '
        'tek varlık her piyasada iyi performans göstermez. Risk parite '
        'yaklaşımı. Volatilite düşük, tutarlı.',
    icon: Icons.cloud_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.advanced,
    duration: 'Uzun vade',
    metadata: const {'risk_parity': true, 'creator': 'Ray Dalio'},
    items: const [
      TemplateItem(name: '%30 Hisse senedi', detail: 'Endeks fonları'),
      TemplateItem(name: '%40 Uzun vadeli tahvil', detail: '20+ yıl vade'),
      TemplateItem(name: '%15 Orta vadeli tahvil', detail: '7-10 yıl'),
      TemplateItem(name: '%7.5 Altın', detail: 'Fiziki veya ETF'),
      TemplateItem(name: '%7.5 Emtia', detail: 'Geniş emtia fonu'),
    ],
  );

  // ════════════════════════════════════════════════════════════════════
  // BORÇ ÖDEME STRATEJİLERİ
  // ════════════════════════════════════════════════════════════════════

  static final _debtPayoff = [
    _debtSnowball,
    _debtAvalanche,
    _debtConsolidation,
  ];

  static final _debtSnowball = PresetTemplate(
    id: 'snowball',
    title: 'Snowball (Kar Topu)',
    subtitle: 'Dave Ramsey · psikolojik kazanım',
    description:
        'En küçük borçtan başla, hızlıca kapat. Sonra bir sonrakine '
        'odaklan. Faiz oranını değil, miktarı dikkate al.',
    rationale:
        'Matematiksel olarak optimum değil ama davranışsal en başarılı. '
        'Hızlı küçük zaferler dopamine sistemini aktive eder, motivasyon '
        'yüksek kalır. Ramsey: %78 tamamlama oranı.',
    icon: Icons.ac_unit_outlined,
    domain: TemplateDomain.debt,
    difficulty: TemplateDifficulty.beginner,
    duration: '6-36 ay',
    metadata: const {'method': 'smallest_first', 'creator': 'Dave Ramsey'},
    evidence: const EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Kettle KL et al. (2016) — Journal of Consumer Research',
          level: EvidenceLevel.rct,
          finding:
              'Saha çalışması + 3 deney: ödemeleri tek hesaba (en küçük bakiye) yoğunlaştırmak motivasyonu anlamlı artırdı.',
          url:
              'https://academic.oup.com/jcr/article-abstract/43/3/460/2200459',
        ),
      ],
      caveat:
          'Hiçbir RKÇ kar topunu çığa karşı doğrudan rastgele atamadı; psikolojik üstünlük motivasyon çalışmalarıyla desteklenir, uzun-vadeli borçsuzluk çıktısıyla değil. Faizler birbirine yakınsa pratik fark minimumdur.',
    ),
    items: const [
      TemplateItem(
        name: '1. Tüm borçları listele',
        detail: 'Miktar + faiz oranı + min ödeme',
      ),
      TemplateItem(
        name: '2. En küçük borca odaklan',
        detail: 'Diğerlerine sadece min ödeme',
      ),
      TemplateItem(
        name: '3. Kapatınca bir sonrakine',
        detail: 'Önceki borcun ödemesini ekle',
        note: 'Snowball etkisi — gittikçe büyür.',
      ),
      TemplateItem(
        name: '4. Borçsuz ol',
        detail: 'Genelde 18-36 ayda',
      ),
    ],
  );

  static final _debtAvalanche = PresetTemplate(
    id: 'avalanche',
    title: 'Avalanche (Çığ)',
    subtitle: 'Matematiksel optimum',
    description:
        'En yüksek FAİZLİ borçtan başla. Snowball gibi ama miktar yerine '
        'faiz oranı baz alınır. Daha az toplam faiz öder.',
    rationale:
        'Math\'in dediği: en pahalı borcu önce kapat. 5 yıllık kredi '
        'kartı %25 vs 1 yıl kredisi %10 → kart önce. Snowball\'dan %5-15 '
        'daha az toplam faiz.',
    icon: Icons.trending_down_outlined,
    domain: TemplateDomain.debt,
    difficulty: TemplateDifficulty.intermediate,
    duration: '12-48 ay',
    metadata: const {'method': 'highest_interest_first'},
    evidence: const EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Gathergood J et al. (2019) — American Economic Review',
          level: EvidenceLevel.cohort,
          finding:
              'UK kredi kartı verisi: çoğu kişi faizi minimize etmek yerine "bakiye-eşleştirme" yapıyor → sistematik fazla faiz maliyeti.',
          url: 'https://www.aeaweb.org/articles?id=10.1257/aer.20180288',
        ),
      ],
      caveat:
          'Çığ (en yüksek faiz önce) matematiksel olarak en az faizi öder, ama insanlar doğal olarak bunu yapmaz; en yüksek faizli borç çok büyükse motivasyonel olarak kar topu daha sürdürülebilir olabilir. İkisinden BİRİNE odaklanmak, dağıtmaktan iyidir.',
    ),
    items: const [
      TemplateItem(
        name: '1. Borçları faize göre sırala',
        detail: 'Yüksek faiz en üstte',
      ),
      TemplateItem(
        name: '2. En yüksek faizliyi at',
        detail: 'Tüm ekstra para oraya',
      ),
      TemplateItem(
        name: '3. Devam et',
        detail: 'Bir kapanınca sonraki yüksek faize',
      ),
    ],
  );

  static final _debtConsolidation = PresetTemplate(
    id: 'consolidation',
    title: 'Borç Birleştirme',
    subtitle: 'Düşük faizli tek kredi',
    description:
        'Birden fazla yüksek faizli borcu, tek bir düşük faizli krediye '
        'çevir. Tek ödeme, daha düşük faiz, daha kısa süre.',
    rationale:
        'Birden fazla %25 kart borcunu %12-15\'lik ihtiyaç kredisine '
        'çevirmek ciddi tasarruf. Tek ödeme = kaçırma riski düşer. '
        'Tehlike: yeni borç almak.',
    icon: Icons.merge_outlined,
    domain: TemplateDomain.debt,
    difficulty: TemplateDifficulty.intermediate,
    duration: '12-60 ay',
    metadata: const {'method': 'consolidation_loan'},
    items: const [
      TemplateItem(
        name: '1. Tüm borç tutarını topla',
        detail: 'Kart + kredi + ödemeler',
      ),
      TemplateItem(
        name: '2. Düşük faizli kredi araştır',
        detail: 'Ihtiyac kredisi veya 0% transfer',
      ),
      TemplateItem(
        name: '3. Tüm borçları kapat',
        detail: 'Tek krediyle',
      ),
      TemplateItem(
        name: '⚠️ Tehlike',
        detail: 'Yeni kart açma!',
        note: 'En sık yapılan hata: aynı yere düşmek.',
      ),
    ],
  );

  // ════════════════════════════════════════════════════════════════════
  // FIRE METODOLOJİLERİ
  // ════════════════════════════════════════════════════════════════════

  static final _fireMethodologies = [
    _fire25x,
    _leanFire,
    _coastFire,
    _baristaFire,
  ];

  static final _fire25x = PresetTemplate(
    id: 'fire_25x',
    title: 'FIRE 25× Kuralı',
    subtitle: 'Trinity Study · 4% withdrawal',
    description:
        'Yıllık giderinin 25 katı = finansal özgürlük. ₺120k/yıl '
        'harcıyorsan ₺3M\'na ihtiyacın var. %4 yıllık çekim ile portföy '
        'sonsuza tükenmiyor.',
    rationale:
        'Trinity Study (1998): %4 çekim oranı 30 yıl boyunca %95 başarı '
        'göstermiş. Mr. Money Mustache 30\'larda emekli oldu bu kuralla. '
        'Vergi etkisini hesaba kat.',
    icon: Icons.beach_access_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.advanced,
    duration: '15-25 yıl',
    metadata: const {'rule': '25x', 'withdrawal_rate': 4},
    items: const [
      TemplateItem(
        name: 'Yıllık giderini hesapla',
        detail: 'Aylık gider × 12',
      ),
      TemplateItem(
        name: '25 ile çarp',
        detail: 'Hedef portföy büyüklüğü',
      ),
      TemplateItem(
        name: 'Tasarruf oranı',
        detail: '%50+ tasarruf = 15 yılda FIRE',
      ),
      TemplateItem(
        name: 'Yatırım',
        detail: 'Endeks fonları (DCA)',
      ),
    ],
  );

  static final _leanFire = PresetTemplate(
    id: 'lean_fire',
    title: 'Lean FIRE',
    subtitle: 'Minimalizm · daha az gerekli',
    description:
        'Yıllık ₺50-100k\'lık minimalist hayat tarzı + 25× kuralı. '
        '₺1.5M-₺2.5M ile finansal özgürlük. Daha hızlı ulaş.',
    rationale:
        'Az tüket = daha hızlı FIRE. Mr. Money Mustache: ortalama tüketim '
        'modelinin yarısıyla 10-15 yılda emekli olunabilir. Sade hayat '
        'mutluluğu artırır (UCLA happiness research).',
    icon: Icons.eco_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.expert,
    duration: '10-15 yıl',
    metadata: const {'lifestyle': 'minimal', 'annual_expense': '50-100k'},
    items: const [
      TemplateItem(name: 'Yıllık gider', detail: '₺50-100k'),
      TemplateItem(name: 'Hedef portföy', detail: '₺1.5M-₺2.5M'),
      TemplateItem(name: 'Yaşam', detail: 'Küçük ev, eski araba, ev yemeği'),
      TemplateItem(name: 'Tasarruf oranı', detail: '%60-70'),
    ],
  );

  static final _coastFire = PresetTemplate(
    id: 'coast_fire',
    title: 'Coast FIRE',
    subtitle: '"Yeterli yatırım" sonra rahatla',
    description:
        'Genç yaşta agresif yatırım yap → 50-65\'te kendi kendine büyüsün. '
        'Şimdi çok harcayabilirsin, sadece tasarruf yapma.',
    rationale:
        'Bileşik getiri sihri: 25 yaşında ₺200k yatırıp bir daha eklemezsen, '
        '%7 reel getiriyle 65\'te ₺1.5M olur. Erken birikim = sonraki '
        'yıllar serbest harcama.',
    icon: Icons.umbrella_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.intermediate,
    duration: '5-10 yıl yoğun yatırım',
    metadata: const {'phase': 'front_loaded'},
    items: const [
      TemplateItem(
        name: 'Yoğun yatırım',
        detail: '5-10 yıl agresif',
      ),
      TemplateItem(
        name: 'Coast formülü',
        detail: 'Şimdiki para × (1.07)^yıl = Hedef',
      ),
      TemplateItem(
        name: 'Sonra rahatla',
        detail: 'Sadece günlük gideri karşıla',
      ),
      TemplateItem(
        name: 'Emeklilik garanti',
        detail: 'Yatırımlar otomatik büyür',
      ),
    ],
  );

  static final _baristaFire = PresetTemplate(
    id: 'barista_fire',
    title: 'Barista FIRE',
    subtitle: 'Yarı emekli · part-time iş',
    description:
        'Yatırımlar giderin yarısını karşılıyor, kalanı part-time iş '
        '(barista, freelance). Tam emekli değil ama kurumsal işten çık.',
    rationale:
        'Full FIRE çok uzun sürer. Yarı yolda part-time iş = sosyal '
        'bağlantı + sağlık sigortası + ek gelir. Stresli kurumsal işten '
        'çıkma + tutku işi geçişi.',
    icon: Icons.coffee_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.intermediate,
    duration: '10-15 yıl',
    metadata: const {'phase': 'semi_retirement'},
    items: const [
      TemplateItem(
        name: 'Yatırımlar = giderin yarısı',
        detail: '12.5× yıllık gider',
      ),
      TemplateItem(
        name: 'Part-time iş',
        detail: 'Kalanı + sigorta + sosyal',
      ),
      TemplateItem(
        name: 'Stres azalır',
        detail: 'Tam emekli baskısı yok',
      ),
    ],
  );
}
