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
    ..._moneyHabits,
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

  static final _fiftyThirtyTwenty = const PresetTemplate(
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
    metadata: {'needs': 50, 'wants': 30, 'savings': 20},
    evidence: EvidenceCard(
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
    items: [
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

  static final _zeroBased = const PresetTemplate(
    id: 'zero_based',
    title: 'Sıfır-Bazlı Bütçe',
    subtitle: 'YNAB · her kuruşun görevi var',
    description:
        'Aylık gelirin son kuruşuna kadar bir kategori atanır. Gelir − '
        'giderler = 0. Hiçbir para "boşta" olmaz.',
    rationale:
        'You Need A Budget (YNAB) felsefesi: her kategoriye bir amaç atamak harcama disiplinini '
        'destekleyebilir. Beklenmedik giderler yine de ortaya çıkabilir.',
    icon: Icons.account_balance_wallet_outlined,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.advanced,
    duration: 'Aylık',
    metadata: {'method': 'zero_sum', 'tool': 'YNAB'},
    evidence: EvidenceCard(
      level: EvidenceLevel.expertConsensus,
      citations: [
        Citation(
          source: 'Thaler RH (1999) — Journal of Behavioral Decision Making',
          level: EvidenceLevel.expertConsensus,
          finding:
              'Zihinsel muhasebe: parayı kategorilere ayırmak öz-kontrolü destekler — ama harcamayı azaltacağını garanti etmez.',
          url:
              'https://onlinelibrary.wiley.com/doi/abs/10.1002/(SICI)1099-0771(199909)12:3%3C183::AID-BDM318%3E3.0.CO;2-F',
        ),
        Citation(
          source: 'FCAC (2019) — Bütçe boylamsal mobil-app çalışması',
          level: EvidenceLevel.cohort,
          finding:
              'Bütçe tutanlar harcamayı düşürmeye daha yatkın (%83 vs %68) — ama gözlemsel/öz-seçim, nedensellik değil.',
          url:
              'https://www.canada.ca/en/financial-consumer-agency/programs/research/financial-education-budgeting-mobile-technology-follow-up-study.html',
        ),
        Citation(
          source: 'BehavioralEconomics.com (2023) — The Budgeting App Trap',
          level: EvidenceLevel.preliminary,
          finding:
              'Ters yön: harcama bilgisine erişim dönem sonunda harcamayı ARTIRABİLİYOR.',
          url:
              'https://www.behavioraleconomics.com/the-budgeting-app-trap-when-spending-information-backfires/',
        ),
      ],
      caveat:
          'ZBB\'yi tek başına izole eden hane-bazlı RCT YOK; pozitif kanıt ya kurumsal finanstan (bireye transfer edilemez) ya gözlemsel anketlerden. Genel bütçeleme RCT\'leri karma: mali stres düşebilir ama tasarrufta çoğu kez anlamlı fark çıkmaz. "Kanıtlanmış üstün yöntem" söylemi abartılı — etkisi tutarlı uygulamaya bağlı.',
      safety:
          'Saf ZBB bakiyeyi sıfırladığı için önce acil-durum fonu + gerçekçi "tampon kategori" ayır, yoksa beklenmedik giderde kart borcuna düşersin. Sürekli kalem-kalem izleme yorucudur; bırakılırsa sistem çöker — terk edilen ZBB yerine tutarlı bir 50/30/20 daha iyidir. Bu bir bütçe disiplinidir, getiri stratejisi değil.',
    ),
    items: [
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

  static final _envelope = const PresetTemplate(
    id: 'envelope',
    title: 'Zarf Yöntemi',
    subtitle: 'Klasik nakit disiplini',
    description:
        'Her kategori için ayrı zarf/hesap. Ayın başında nakit/kart ayır. '
        'Zarf bitince o kategoride harcama dur.',
    rationale:
        'Ayrı zarflar veya hesaplar kategori sınırlarını daha görünür kılabilir. Harcama '
        'üzerindeki etki değişir; dijital bir zarf sistemi de kullanılabilir.',
    icon: Icons.mail_outline,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Aylık',
    metadata: {'physical': 'cash_or_separate_accounts'},
    evidence: EvidenceCard(
      level: EvidenceLevel.preliminary,
      citations: [
        Citation(
          source:
              'Soman & Cheema (2011) — Journal of Marketing Research 48(SPL)',
          level: EvidenceLevel.rct,
          finding:
              'Hindistan saha RKÇ\'si: parayı iki zarfa bölmek (partitioning) tasarrufu ~%72 artırdı — ama tasarruf hakkında, harcama azaltma değil.',
          url: 'https://journals.sagepub.com/doi/10.1509/jmkr.48.SPL.S14',
        ),
        Citation(
          source: 'Prelec & Simester (2001) — Marketing Letters 12(1)',
          level: EvidenceLevel.preliminary,
          finding:
              'Küçük-N lab: kartla ödeyenler nakde göre ~2× teklif verdi ("ödeme acısı"). Nakit/zarf primi.',
          url: 'https://link.springer.com/article/10.1023/A:1008196717017',
        ),
        Citation(
          source:
              'Trutmann et al. / van der Cruijsen (2024) — pain of paying revisited',
          level: EvidenceLevel.cohort,
          finding:
              'Yeni kanıt KARIŞIK: nakit-kart farkı zamanla zayıflıyor, dijital bildirimler de "ödeme acısı" yaratabiliyor.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC11444724/',
        ),
      ],
      caveat:
          'Partitioning kanıtı gerçek ama tek/küçük (N=146, tek popülasyon) ve TASARRUF hakkında. "Nakitle daha az harcarsın" inancı modern dijital ödemede giderek daha az geçerli (karışık kanıt). Mekanizma makul, etki bireysel — "kanıtlanmış genel çözüm" değil.',
      safety:
          'Bu harcama-azaltma için, getiri tavsiyesi değil. Büyük nakit tutmak hırsızlık/enflasyon riski — dijital "zarf" (kategori bütçe uygulaması) aynı partitioning faydasını nakit riski olmadan sağlar. Otomatik sabit giderlere (kira/fatura) zarf uygun değil.',
    ),
    items: [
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

  static final _payYourselfFirst = const PresetTemplate(
    id: 'pay_yourself_first',
    title: 'Pay Yourself First',
    subtitle: 'David Bach · otomatik tasarruf',
    description:
        'Maaş gelir gelmez ilk önce tasarruf hesabına %20 otomatik gönder. Kalanla yaşa. '
        'Otomasyon düzenli tasarrufu destekleyebilir; harcama tercihleri yine de önemlidir.',
    rationale:
        'The Automatic Millionaire (David Bach): "Görmediğin parayı harcamazsın." Otomatik '
        'transferler düzenli tasarrufu destekleyebilir; diğer yatırım yaklaşımlarından daha iyi '
        'getiri sağlamayı garanti etmez.',
    icon: Icons.savings_outlined,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'automation': true, 'percent_first': 20},
    evidence: EvidenceCard(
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
    items: [
      TemplateItem(
        name: '1. Maaş yatınca',
        detail: 'Otomatik %20 tasarruf hesabına',
        note: 'Banka otomatik transferi kur.',
      ),
      TemplateItem(name: '2. Acil fon', detail: '6 ay gider tamamlanana kadar'),
      TemplateItem(
        name: '3. Sonra yatırım',
        detail: 'Aynı otomatik transfer endeks fonuna',
      ),
      TemplateItem(name: '4. Kalan ile yaşa', detail: 'Geri kalanı serbestçe'),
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

  static final _dollarCostAveraging = const PresetTemplate(
    id: 'dca',
    title: 'Dollar Cost Averaging (DCA)',
    subtitle: 'Bogleheads · zamana dağıt',
    description:
        'Belirli bir miktarı düzenli aralıklarla (aylık) endeks fonu satın '
        'al. Piyasa zirve mi dip mi düşünme. Otomatik.',
    rationale:
        'Düzenli alımlar tutarlı bir yatırım alışkanlığını destekleyebilir ve tekrar tekrar '
        'zamanlama kararı verme ihtiyacını azaltabilir. 20+ yıldaki getiriler belirsizdir ve '
        'zarar olasılığı sürer.',
    icon: Icons.show_chart_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli (uzun vade)',
    metadata: {'frequency': 'monthly', 'horizon': '10+ years'},
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Vanguard (Finlay & Zorn, 2023) — Invest now or hold cash?',
          level: EvidenceLevel.cohort,
          finding:
              'MSCI World 1976-2022: lump-sum DCA\'yı zamanın ~%68\'inde GETİRİ olarak yendi (medyan ~%2.2 daha yüksek).',
          url:
              'https://corporate.vanguard.com/content/dam/corp/research/pdf/cost_averaging_invest_now_or_temporarily_hold_your_cash.pdf',
        ),
        Citation(
          source:
              'Constantinides GM (1979) — J. Financial & Quantitative Analysis 14(2)',
          level: EvidenceLevel.expertConsensus,
          finding:
              'Teorik kanıt: DCA lump-sum\'a göre SUBOPTIMAL (yeni bilgiyi yok sayar).',
          url:
              'https://www.cambridge.org/core/journals/journal-of-financial-and-quantitative-analysis/article/abs/note-on-the-suboptimality-of-dollarcost-averaging-as-an-investment-policy/0C483B96429655B24F34FB628CF9CEEB',
        ),
      ],
      caveat:
          'ÖNEMLİ: DCA bir GETİRİ stratejisi DEĞİLDİR — elinde toplu para varsa hemen yatırmak (lump-sum) zamanın ~2/3\'ünde daha çok kazandırır (Vanguard). DCA\'nın gerçek faydası zamanlama-riskini + pişmanlığı azaltması (psikolojik sigorta) ve düzenli yatırım alışkanlığıdır. Maaştan düzenli yatırım zaten doğal DCA\'dır.',
      safety:
          'Hiçbir strateji kayba karşı koruma SAĞLAMAZ; DCA sadece ortalama maliyeti yumuşatır. "Düşüşte daha çok al" yalnızca çeşitlendirilmiş, düşük-maliyetli geniş endeks için geçerlidir — tek hisse/kriptoda DCA zararı BÜYÜTEBİLİR. Önce acil fon + yüksek-faizli borç tasfiyesi.',
    ),
    items: [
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

  static final _threeFundPortfolio = const PresetTemplate(
    id: 'three_fund',
    title: 'Three-Fund Portfolio',
    subtitle: 'Bogleheads · 3 fon ile tam diversifikasyon',
    description:
        '%60 yerli endeks + %30 yabancı endeks + %10 tahvil. Bu 3 ETF/fon seçilen piyasalara '
        'erişim sağlar; kapsam seçilen fonlara bağlıdır.',
    rationale:
        'Bogleheads üç fon yaklaşımı sadeliği ve düşük maliyeti vurgular. 3 fonun uygun kapsam '
        'sağlayıp sağlamadığı ve ücretleri, seçilen fonlara ve yatırımcının koşullarına bağlıdır; '
        'daha iyi getiri garanti değildir.',
    icon: Icons.donut_small_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Uzun vade',
    metadata: {'funds': 3, 'rebalance': 'yearly'},
    evidence: EvidenceCard(
      level: EvidenceLevel.systematicReview,
      citations: [
        Citation(
          source: 'S&P Dow Jones — SPIVA U.S. Scorecard Year-End 2024',
          level: EvidenceLevel.systematicReview,
          finding:
              '20 yılda büyük-sermaye fonlarının %88-97\'si S&P 500\'ü yenemedi; süre uzadıkça aktif fonun yenilme oranı artar.',
          url:
              'https://www.spglobal.com/spdji/en/documents/spiva/spiva-us-year-end-2024.pdf',
        ),
        Citation(
          source: 'Sharpe WF (1991) — Financial Analysts Journal 47(1)',
          level: EvidenceLevel.expertConsensus,
          finding:
              'Maliyetlerden sonra aktif yönetim matematiksel olarak ortalamada kaybeder ("aktif yönetimin aritmetiği").',
          url: 'https://www.tandfonline.com/doi/abs/10.2469/faj.v47.n1.7',
        ),
      ],
      caveat:
          '"Düşük-maliyetli pasif endeks üstündür" kanıtı GÜÇLÜ (RCT değil, on-yıllık SPIVA verisi). Ama üç fonun TAM oranları optimal değil, makul bir varsayılandır — ideal dağılım yaş/risk/para birimine bağlı. SPIVA "endeks daha çok kazandırır" demez; "aktif fonların çoğu benchmark\'ı yenemez" der. Beklenti piyasayı DÜŞÜK maliyetle yakalamak, aşmak değil.',
      safety:
          'Geçmiş getiri geleceği garanti etmez; düşüşlerde ciddi geçici kayıp (-%30/-%50) olabilir, panik satışı kalıcı zarara çevirir. Türkiye\'de: yüksek enflasyon, TL değer kaybı, yerel fon/ETF\'lerde yüksek gider oranı (TER) ve döviz/vergi-stopaj kurallarını kontrol et — "düşük maliyet" avantajı yüksek komisyon/vergiyle silinebilir.',
    ),
    items: [
      TemplateItem(name: '%60 Yerli', detail: 'BIST 100 endeks fonu'),
      TemplateItem(name: '%30 Yabancı', detail: 'MSCI World veya S&P 500 ETF'),
      TemplateItem(
        name: '%10 Tahvil',
        detail: 'Devlet tahvili veya tahvil fonu',
      ),
      TemplateItem(name: 'Yıllık rebalans', detail: 'Oranlar bozulursa düzelt'),
    ],
  );

  static final _sixtyForty = const PresetTemplate(
    id: '60_40',
    title: '60/40 Klasik Portföy',
    subtitle: 'Modern Portfolio Theory · dengeli',
    description:
        '%60 hisse senedi + %40 tahvil. Markowitz Modern Portfolio Theory\'sinin '
        'temeli. Risk/getiri dengesi orta seviye.',
    rationale:
        'Uzun süredir kullanılan bir dağılım çerçevesidir. Hisse ve tahvil birlikte düşebilir; bu '
        'dağılım her düşüşte koruma sağlamaz. Uygunluğu yatırımcının koşullarına bağlıdır; '
        '%80/%20 başka bir örnektir, her genç yatırımcı için öneri değildir.',
    icon: Icons.scale_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Uzun vade',
    metadata: {'stocks': 60, 'bonds': 40, 'age_adjusted': true},
    evidence: EvidenceCard(
      level: EvidenceLevel.expertConsensus,
      citations: [
        Citation(
          source: 'Markowitz H (1952) — The Journal of Finance 7',
          level: EvidenceLevel.expertConsensus,
          finding:
              '60/40\'ın teorik temeli: mean-variance optimizasyonu (Modern Portföy Teorisi).',
          url:
              'https://onlinelibrary.wiley.com/doi/abs/10.1111/j.1540-6261.1952.tb01525.x',
        ),
        Citation(
          source: 'Morgan Stanley IM (2023) — Return of the 60/40',
          level: EvidenceLevel.expertConsensus,
          finding:
              '60/40 2022\'de %17.5 düştü — 1937\'den beri en kötü yıl; hisse-tahvil korelasyonu pozitife döndü.',
          url:
              'https://www.morganstanley.com/im/publication/insights/articles/article_bigpicturereturnofthe6040_ltr.pdf',
        ),
        Citation(
          source: 'CFA Institute (Pham et al., 2025) — 60/40 performansı',
          level: EvidenceLevel.systematicReview,
          finding:
              'Dimson-Marsh-Staunton 1901-2022 çok-ülkeli backtest: reel getiriler ülkeye göre değişir; korelasyon sabit değil.',
          url:
              'https://rpc.cfainstitute.org/research/reports/2025/performance-of-the-60-40-portfolio',
        ),
      ],
      caveat:
          'Kanıt RCT değil, tarihsel backtest + portföy teorisi. "60/40 çeşitlenme sağlar, ikisi birden düşmez" inancı 2022\'de çöktü: hisse-tahvil korelasyonu pozitife dönüp portföy %17.5 düştü. Performans faiz rejimine bağlı; "her koşulda güvenli denge" algısı abartılı — bir başlangıç çerçevesidir, yaşa/ufka/faize göre ayarlanmalı.',
      safety:
          '2022 gösterdi: 60/40 tek yılda %17-25 kaybedebilir ve hisse+tahvil AYNI ANDA düşebilir — "tahvil dengeler" koruması her zaman çalışmaz. Kısa vadede gerekecek parayı bu portföyde tutma; tek-ülkeye (yalnız ABD veya BIST) aşırı yüklenme.',
    ),
    items: [
      TemplateItem(name: '%60 Hisse', detail: 'Endeks fonu (BIST + global)'),
      TemplateItem(name: '%40 Tahvil', detail: 'Devlet + corporate'),
      TemplateItem(
        name: 'Yaşa göre ayarla',
        detail: 'Yaş = Tahvil yüzdesi (35 yaş → %35)',
      ),
    ],
  );

  static final _allWeather = const PresetTemplate(
    id: 'all_weather',
    title: 'All Weather (Ray Dalio)',
    subtitle: 'Bridgewater · her piyasa için',
    description:
        'Örnek dağılım: %30 hisse + %40 uzun vadeli tahvil + %15 orta vadeli tahvil + %7.5 altın '
        '+ %7.5 emtia. Enflasyon, deflasyon, büyüme ve durgunluk koşullarında çeşitlendirmeyi '
        'amaçlar. Çeşitlendirme kayıpları önlemez veya her senaryoda koruma garantisi vermez.',
    rationale:
        'Farklı varlıklar piyasa koşullarına farklı tepkiler verir. Bu sabit dağılım örneği, '
        'düşük oynaklık veya tutarlı getiri garantisi değildir; korelasyonlar, faiz oranları ve '
        'ücretler önemlidir.',
    icon: Icons.cloud_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.advanced,
    duration: 'Uzun vade',
    metadata: {'risk_parity': true, 'creator': 'Ray Dalio'},
    evidence: EvidenceCard(
      level: EvidenceLevel.preliminary,
      citations: [
        Citation(
          source:
              'Asness, Frazzini & Pedersen (2012) — Financial Analysts Journal 68(1)',
          level: EvidenceLevel.preliminary,
          finding:
              'Risk-parity\'nin akademik dayanağı (kaldıraçtan kaçınma) — ama yazarlar stratejiyi satan AQR\'dan (çıkar çatışması).',
          url:
              'https://www.aqr.com/-/media/AQR/Documents/Insights/Journal-Article/Leverage-Aversion-and-Risk-Parity.pdf',
        ),
        Citation(
          source:
              'Markov Processes / CAIA (2024) — Risk Parity Not Performing?',
          level: EvidenceLevel.preliminary,
          finding:
              'Canlı kanıt: 2022 risk-parity için 1937\'den beri en kötü yıl; hisse+tahvil birlikte düşünce diversifikasyon kayboldu (-%30\'a varan).',
          url:
              'https://caia.org/blog/2024/01/02/risk-parity-not-performing-blame-weather',
        ),
      ],
      caveat:
          'Cazibesi büyük ölçüde geriye-dönük backtest + teoriden gelir; canlı performans karışık. "Altın çağı" (1990-2020) tarihteki en büyük faiz-düşürme rejimine denk geldi (tahvile yüklü portföye tailwind). 2020\'de S&P Risk Parity %28, 2022\'de ~%19.5 düştü. Dalio\'nun popüler "All Weather" versiyonu KALDIRAÇSIZDIR — akademik makalenin test ettiği kaldıraçlı versiyon DEĞİL.',
      safety:
          'Teorik avantaj KALDIRAÇA bağlı; kaldıraç faiz şoklarında + hisse/tahvil birlikte düşünce kayıpları büyütür (2022). Kaldıraçsız versiyon riski azaltır ama getiriyi de düşürür ve faiz artışında 60/40\'ın gerisinde kalabilir. 1990-2020 tailwind\'i büyük ölçüde tükendi.',
    ),
    items: [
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

  static final _debtSnowball = const PresetTemplate(
    id: 'snowball',
    title: 'Snowball (Kar Topu)',
    subtitle: 'Dave Ramsey · psikolojik kazanım',
    description:
        'En küçük borçtan başla, hızlıca kapat. Sonra bir sonrakine '
        'odaklan. Faiz oranını değil, miktarı dikkate al.',
    rationale:
        'Küçük borçların kapanması ilerleme hissi sağlayabilir ve motivasyonu destekleyebilir. Bu '
        'yaklaşım daha hızlı borç bitişini veya daha düşük toplam faizi garanti etmez.',
    icon: Icons.ac_unit_outlined,
    domain: TemplateDomain.debt,
    difficulty: TemplateDifficulty.beginner,
    duration: '6-36 ay',
    metadata: {'method': 'smallest_first', 'creator': 'Dave Ramsey'},
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Kettle KL et al. (2016) — Journal of Consumer Research',
          level: EvidenceLevel.rct,
          finding:
              'Saha çalışması + 3 deney: ödemeleri tek hesaba (en küçük bakiye) yoğunlaştırmak motivasyonu anlamlı artırdı.',
          url: 'https://academic.oup.com/jcr/article-abstract/43/3/460/2200459',
        ),
      ],
      caveat:
          'Hiçbir RKÇ kar topunu çığa karşı doğrudan rastgele atamadı; psikolojik üstünlük motivasyon çalışmalarıyla desteklenir, uzun-vadeli borçsuzluk çıktısıyla değil. Faizler birbirine yakınsa pratik fark minimumdur.',
    ),
    items: [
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
        detail:
            'Süre; borç tutarlarına, faize, ücretlere ve ödemelere bağlıdır.',
      ),
    ],
  );

  static final _debtAvalanche = const PresetTemplate(
    id: 'avalanche',
    title: 'Avalanche (Çığ)',
    subtitle: 'Matematiksel optimum',
    description:
        'En yüksek FAİZLİ borçtan başla. Snowball gibi ama tutara göre değil faiz oranına göre. '
        'Toplam faiz; borç tutarlarına, oranlara, ücretlere ve ödemelere bağlıdır.',
    rationale:
        'Matematiksel yaklaşım: en pahalı borcu önce kapat. 5 yıllık kredi kartı %25 vs 1 yıl '
        'kredisi %10 → kart önce. Faiz tasarrufu borç tutarlarına, oranlara, ücretlere ve '
        'ödemelere bağlıdır.',
    icon: Icons.trending_down_outlined,
    domain: TemplateDomain.debt,
    difficulty: TemplateDifficulty.intermediate,
    duration: '12-48 ay',
    metadata: {'method': 'highest_interest_first'},
    evidence: EvidenceCard(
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
    items: [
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

  static final _debtConsolidation = const PresetTemplate(
    id: 'consolidation',
    title: 'Borç Birleştirme',
    subtitle: 'Düşük faizli tek kredi',
    description:
        'Birden fazla borç tek kredide birleştirilebilir. Oran, vade, ücretler ve toplam geri '
        'ödeme teklife bağlıdır; daha düşük aylık taksit her zaman daha düşük toplam maliyet '
        'anlamına gelmez.',
    rationale:
        'Örnekteki %25 yerine %12-15 gibi daha düşük bir oran faizi azaltabilir; toplam geri '
        'ödeme vade ve ücretlere bağlıdır. Tek ödeme takibi kolaylaştırabilir; yeni borç alma '
        'riski sürer.',
    icon: Icons.merge_outlined,
    domain: TemplateDomain.debt,
    difficulty: TemplateDifficulty.intermediate,
    duration: '12-60 ay',
    metadata: {'method': 'consolidation_loan'},
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'TransUnion (2023) — Debt Consolidation & Credit Performance',
          level: EvidenceLevel.cohort,
          finding:
              'Konsolide edenlerde bakiyeler düşüyor ama davranış değişmezse ~18 ayda eski seviyeye geri dönebiliyor.',
          url: 'https://newsroom.transunion.com/debt-consolidation-aug2023/',
        ),
        Citation(
          source: 'CFPB — Ask CFPB: Consolidating credit card debt',
          level: EvidenceLevel.expertConsensus,
          finding:
              'Konsolidasyon borcu yok etmez, yeniden yapılandırır; fayda yeni faizin gerçekten düşük olmasına + davranış değişimine bağlı.',
          url:
              'https://www.consumerfinance.gov/ask-cfpb/what-do-i-need-to-know-if-im-thinking-about-consolidating-my-credit-card-debt-en-1861/',
        ),
      ],
      caveat:
          'Borç birleştirme bir "azaltma" değil "yeniden yapılandırma" aracıdır — tek başına borcu yok etmez. Kanıt gözlemsel (TransUnion) + regülatör görüşü, RCT yok (konsolide edenler zaten daha disiplinli olabilir → seçilim yanlılığı). Faydası İKİ koşula bağlı: yeni faiz gerçekten düşük + harcama davranışı değişir.',
      safety:
          'Yeniden-borçlanma tuzağı belgelenmiş: boşalan kartları tekrar doldurursan çift borç olur — kartları kapat/limit düşür. Düşük aylık taksit genelde daha UZUN vade = daha çok toplam faiz; kararı "toplam geri ödeme + APR"ye göre ver. Teminatlı konsolidasyon (ev/araç) ödeyemezsen teminatı kaybettirir.',
    ),
    items: [
      TemplateItem(
        name: '1. Tüm borç tutarını topla',
        detail: 'Kart + kredi + ödemeler',
      ),
      TemplateItem(
        name: '2. Düşük faizli kredi araştır',
        detail: 'Ihtiyac kredisi veya 0% transfer',
      ),
      TemplateItem(name: '3. Tüm borçları kapat', detail: 'Tek krediyle'),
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

  static final _fire25x = const PresetTemplate(
    id: 'fire_25x',
    title: 'FIRE 25× Kuralı',
    subtitle: 'Trinity Study · 4% withdrawal',
    description:
        '25× kuralı planlama için pratik bir yaklaşımdır: yıllık giderlerini 25 ile çarp. Örneğin '
        '₺120.000/yıl gider, ₺3.000.000 portföye karşılık gelir. Yıllık %4 çekimin sürmesi '
        'garanti değildir; sonuçlar yatırım süresine, getirilere, enflasyona, vergilere ve '
        'harcamalara bağlıdır.',
    rationale:
        'Trinity Study (1998): %4 çekim oranı 30 yıl boyunca %95 başarı '
        'göstermiş. Mr. Money Mustache 30\'larda emekli oldu bu kuralla. '
        'Vergi etkisini hesaba kat.',
    icon: Icons.beach_access_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.advanced,
    duration: '15-25 yıl',
    metadata: {'rule': '25x', 'withdrawal_rate': 4},
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source: 'Bengen WP (1994) — Journal of Financial Planning',
          level: EvidenceLevel.cohort,
          finding:
              '%4 kuralının kökeni: ABD tarihsel verisinde 30 yıl için ~%4 güvenli çekim oranı (SAFEMAX).',
          url:
              'https://www.financialplanningassociation.org/article/journal/OCT94-determining-withdrawal-rates-using-historical-data',
        ),
        Citation(
          source: 'Cooley, Hubbard & Walz (1998) — Trinity Study, AAII Journal',
          level: EvidenceLevel.cohort,
          finding:
              '30 yıllık ufukta ~%4 çekim tarihsel olarak ~%95 başarı oranıyla sürdü.',
          url: 'https://www.aaii.com/journal/199802/feature.pdf',
        ),
        Citation(
          source:
              'Pfau WD (2010) — An International Perspective on Safe Withdrawal Rates',
          level: EvidenceLevel.cohort,
          finding:
              '17 ülke verisinde çoğu ülke için güvenli oran %4\'ün ALTINDA — %4 bir ABD istisnası olabilir.',
          url: 'https://papers.ssrn.com/sol3/papers.cfm?abstract_id=1699526',
        ),
      ],
      caveat:
          '%4 kuralı RCT değil, ABD\'ye özgü tarihsel backtest; geleceğin geçmişe benzeyeceğini varsayar. Üç zayıflık: (1) ABD-istisnası yanlılığı (Pfau: çoğu ülke <%4); (2) sıralı-getiri riski (erken kötü piyasa) tükenmenin asıl sebebi; (3) kural 30 YIL içindir — FIRE 40-50+ yıl ister, bu güvenli oranı ~%3.25-3.5\'e indirir (yani 25x değil ~28-31x). "25x" sadece %4\'ün matematiksel tersi.',
      safety:
          '%4 garanti değil tarihsel olasılık; Pfau senaryolarında ~%30 başarısızlık ihtimali. Erken/uzun ufukta sabit %4 fazla agresif — daha temkinli %3.25-3.5 başlangıç, kötü piyasada harcama kısma esnekliği (guardrails), nakit tamponu düşün. TR\'ye özgü enflasyon/kur/vergi gerçeğinde ABD backtest\'i doğrudan geçerli olmayabilir.',
    ),
    items: [
      TemplateItem(name: 'Yıllık giderini hesapla', detail: 'Aylık gider × 12'),
      TemplateItem(name: '25 ile çarp', detail: 'Hedef portföy büyüklüğü'),
      TemplateItem(
        name: 'Tasarruf oranı',
        detail:
            'Daha yüksek tasarruf oranı hedefe ulaşma süresini kısaltabilir; süre, harcamalara ve '
            'yatırım getirilerine bağlıdır.',
      ),
      TemplateItem(name: 'Yatırım', detail: 'Endeks fonları (DCA)'),
    ],
  );

  static final _leanFire = const PresetTemplate(
    id: 'lean_fire',
    title: 'Lean FIRE',
    subtitle: 'Minimalizm · daha az gerekli',
    description:
        'Yıllık ₺50-100k düzeyinde minimalist yaşam ve planlama örneği olarak 25× kuralı. '
        'Finansal özgürlük veya daha hızlı bir sonuç garanti değildir.',
    rationale:
        'Planlanan harcamanın azalması portföy hedefini küçültebilir. 10-15 yıllık emeklilik '
        'süresi örnektir, kesin değildir; sonuçlar harcamaya, tasarrufa ve belirsiz getirilere '
        'bağlıdır.',
    icon: Icons.eco_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.expert,
    duration: '10-15 yıl',
    metadata: {'lifestyle': 'minimal', 'annual_expense': '50-100k'},
    evidence: EvidenceCard(
      level: EvidenceLevel.expertConsensus,
      citations: [
        Citation(
          source: 'Bengen WP (1994) — Journal of Financial Planning',
          level: EvidenceLevel.preliminary,
          finding:
              '%4 kuralı temeli (ABD tarihsel backtest, 30 yıl); FIRE varyantlarının dayandığı çekim oranı.',
          url:
              'https://www.financialplanningassociation.org/article/journal/OCT94-determining-withdrawal-rates-using-historical-data',
        ),
        Citation(
          source:
              'Jeske K (Early Retirement Now) — Safe Withdrawal Rate Series',
          level: EvidenceLevel.expertConsensus,
          finding:
              '50-60 yıl ufuk için güvenli oran ~%3.25-3.5; %4/25x uzun ufukta iyimser.',
          url: 'https://earlyretirementnow.com/safe-withdrawal-rate-series/',
        ),
      ],
      caveat:
          'Lean FIRE ampirik kanıt değil, ARİTMETİK çerçeve: 25x/%4 kuralı bilinçli düşük tutulmuş harcamaya uygulanır. Lean\'e özgü dürüst açı: mutlak tampon düşük olduğu için aynı yüzdelik şok (enflasyon, kriz, sağlık gideri) reel olarak daha çok acıtır — kesilecek "lüks" yoktur, harcama zaten kemikte. 50+ yıl ufukta %4 yetersiz.',
      safety:
          'Düşük tampon, beklenmedik büyük gider veya yüksek enflasyonda portföyü hızla tüketebilir; kemer sıkma çoğu zaman mümkün değil. Erken emeklilikte %3.25-3.5 daha savunulabilir (= daha büyük birikim). Kırılganlığı azaltmak için: esnek çekim kuralı, 1-2 yıl nakit tampon, yarı-zamanlı gelir (Barista FIRE), ayrı sağlık/acil fonu.',
    ),
    items: [
      TemplateItem(name: 'Yıllık gider', detail: '₺50-100k'),
      TemplateItem(name: 'Hedef portföy', detail: '₺1.5M-₺2.5M'),
      TemplateItem(name: 'Yaşam', detail: 'Küçük ev, eski araba, ev yemeği'),
      TemplateItem(name: 'Tasarruf oranı', detail: '%60-70'),
    ],
  );

  static final _coastFire = const PresetTemplate(
    id: 'coast_fire',
    title: 'Coast FIRE',
    subtitle: '"Yeterli yatırım" sonra rahatla',
    description:
        'Coast FIRE bir planlama çerçevesidir: erken yatırım birikimi oluşturup büyümesinin '
        'ilerideki emeklilik hedefini destekleyip destekleyemeyeceğini değerlendirirsin. 50-65 '
        'yaşlarında büyüme garanti değildir; ek tasarruf yine de gerekebilir.',
    rationale:
        '25 yaşında yatırılan ₺200k\'nın 65 yaşına kadar büyümesi örneği %7 reel getiri varsayar. '
        'Bu getiri ve gelecekteki değer garanti değildir; erken birikim tasarruf ve harcamaları '
        'gözden geçirme ihtiyacını ortadan kaldırmaz.',
    icon: Icons.umbrella_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.intermediate,
    duration: '5-10 yıl yoğun yatırım',
    metadata: {'phase': 'front_loaded'},
    evidence: EvidenceCard(
      level: EvidenceLevel.expertConsensus,
      citations: [
        Citation(
          source:
              'Dimson, Marsh & Staunton — UBS Global Investment Returns Yearbook 2025',
          level: EvidenceLevel.systematicReview,
          finding:
              '125 yıl, 23 ülke: dünya hisseleri için ~%5.2 reel getiri — popüler %7 (ABD) varsayımı iyimser/yanlı.',
          url:
              'https://www.jbs.cam.ac.uk/2025/report-stocks-have-far-outperformed-over-the-long-term/',
        ),
        Citation(
          source:
              'DALBAR QAIB (2024-25) — Quantitative Analysis of Investor Behavior',
          level: EvidenceLevel.cohort,
          finding:
              '"Dokunmadan beklet" varsayımı davranışsal olarak kırılır: yatırımcılar paniğe kapılıp endeksin altında kalır.',
          url:
              'https://www.prnewswire.com/news-releases/investors-missed-the-best-of-times-302401590.html',
        ),
      ],
      caveat:
          'Coast FIRE\'ın bileşik-büyüme aritmetiği doğru ama TEK varsayıma — beklenen reel getiriye — aşırı duyarlı; t=30+ yılda duyarlılık katlanır. Popüler %7 reel (ABD) yerine küresel ~%5.2 (Dimson-Marsh-Staunton) kullanmak terminal serveti kabaca yarıya indirir — varsayım değişince çerçeve çöker. RCT değil, backtest.',
      safety:
          'Katkıları erken kesip yanlış (iyimser) getiri varsayarsan, uzun ayı piyasası/enflasyon gerçeğini ancak 15-20 yıl sonra, telafisi zorken görürsün. %5-6 gibi muhafazakâr reel getiriyle planla, periyodik yeniden hesapla, güvenlik marjı bırak.',
    ),
    items: [
      TemplateItem(name: 'Yoğun yatırım', detail: '5-10 yıl agresif'),
      TemplateItem(
        name: 'Coast formülü',
        detail:
            '%7 getiri varsayımıyla örnek: şimdiki para × (1.07)^yıl = hedef. Gerçek getiriler '
            'değişir.',
      ),
      TemplateItem(
        name: 'Sonra rahatla',
        detail:
            'Güncel giderlerini ve ek tasarruf gerekip gerekmediğini gözden geçir.',
      ),
      TemplateItem(
        name: 'Emeklilik varsayımlarını gözden geçir',
        detail: 'Getiriler değişebilir; büyüme garanti değildir.',
      ),
    ],
  );

  static final _baristaFire = const PresetTemplate(
    id: 'barista_fire',
    title: 'Barista FIRE',
    subtitle: 'Yarı emekli · part-time iş',
    description:
        'Örnek hedef: yatırımlar giderlerin yarısını, yarı zamanlı çalışma kalanını karşılar. '
        'Yatırım geliri ve iş bulma garanti değildir; bu bir planlama çerçevesidir, kesin bir '
        'emeklilik sonucu değildir.',
    rationale:
        'Yarı zamanlı çalışma gelir ve sosyal iletişim sağlayabilir. Sağlık sigortası olanakları '
        'işe ve yerel kurallara bağlıdır; kurumsal işten ayrılma sonucu kesin değildir.',
    icon: Icons.coffee_outlined,
    domain: TemplateDomain.investment,
    difficulty: TemplateDifficulty.intermediate,
    duration: '10-15 yıl',
    metadata: {'phase': 'semi_retirement'},
    evidence: EvidenceCard(
      level: EvidenceLevel.expertConsensus,
      citations: [
        Citation(
          source: 'Kitces M (2018) — Understanding Sequence of Returns Risk',
          level: EvidenceLevel.expertConsensus,
          finding:
              'Yarı-zamanlı gelir köprüsü, portföy düşüşlerinde dipte çok hisse satmayı (sıralı-getiri riski) azaltır — finansal-ekonomi açısından sağlam.',
          url:
              'https://www.kitces.com/blog/understanding-sequence-of-return-risk-safe-withdrawal-rate-bear-market-bad-decade/',
        ),
        Citation(
          source: 'Bengen WP (1994) — Journal of Financial Planning',
          level: EvidenceLevel.expertConsensus,
          finding:
              '25x/%4 temeli; Barista FIRE bunu yarı-zamanlı gelirle düşürür (gereken birikimi azaltır).',
          url:
              'https://www.financialplanningassociation.org/article/journal/OCT94-determining-withdrawal-rates-using-historical-data',
        ),
        Citation(
          source: 'KFF (2025) — ACA Premium Tax Credit "subsidy cliff"',
          level: EvidenceLevel.expertConsensus,
          finding:
              'ABD\'de sağlık-sigortası köprüsü kırılgan: 2026\'da subsidy cliff geri dönüyor, gelir eşiği aşılırsa prim desteği tamamen kesilir.',
        ),
      ],
      caveat:
          'Barista FIRE kanıt değil planlama çerçevesidir: yarı-zamanlı gelir harcamaların bir kısmını (~%30-50) karşılar, gereken birikimi düşürür. İki gerçek mekanizma: (1) portföy düşüşünde gelir köprüsü (sıralı-getiri riskini azaltır — Kitces); (2) ABD\'de yarı-zamanlı iş sağlık sigortasını ucuzlatabilir. Ama dayandığı %4 kuralı 30 yıllık ABD tarihine bağlı.',
      safety:
          'Sağlık-sigortası köprüsü kırılgan (ABD ACA subsidy cliff 2026\'da dönüyor; iş kaybıyla işveren sigortası anında yok olur). Sıralı-getiri riski: erken yıllarda piyasa düşükse ve çekmek zorunda kalırsan kalıcı hasar — barista geliri yetmezse %4 uzun ufukta sürdürülemez (~%3.25-3.5).',
    ),
    items: [
      TemplateItem(
        name: 'Yatırımlar = giderin yarısı',
        detail: '12.5× yıllık gider',
      ),
      TemplateItem(
        name: 'Part-time iş',
        detail:
            'Kalanı + sosyal iletişim; sigorta işe ve yerel kurallara bağlıdır.',
      ),
      TemplateItem(name: 'Stres azalır', detail: 'Tam emekli baskısı yok'),
    ],
  );

  // ════════════════════════════════════════════════════════════════════
  // PARA MİKRO-ALIŞKANLIKLARI (davranışsal finans)
  // ════════════════════════════════════════════════════════════════════

  static final _moneyHabits = [
    _savingsReminder,
    _selfSpendingRule,
    _earmarkPartition,
    _shoppingListFirst,
    _subscriptionAudit,
    _expenseJournal,
  ];

  static final _savingsReminder = const PresetTemplate(
    id: 'savings_reminder',
    title: 'Hedefe-Özgü Birikim Hatırlatması',
    subtitle: 'Haftalık · "ne için" biriktirdiğini hatırla',
    description:
        'Haftada bir sabit bir hatırlatma kur: o haftaki birikim HEDEFİNİ '
        'adıyla (ör. "tatil", "acil fon") hatırla ve mümkünse o an küçük bir '
        'transfer yap. Genel "biriktir" değil, hedefin ADINI içeren hatırlatma '
        'kullan.',
    rationale:
        'Çok-bankalı saha deneylerinde hedefe-özgü hatırlatmalar genel '
        'olanlara göre ~2 kat daha etkili oldu; mekanizma "akılda tutma" '
        '(top-of-mind). Hedefin adı dikkati canlı tutar.',
    icon: Icons.notifications_active_outlined,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Haftalık',
    metadata: {'cadence': 'weekly'},
    evidence: EvidenceCard(
      level: EvidenceLevel.rct,
      citations: [
        Citation(
          source:
              'Karlan, McConnell, Mullainathan & Zinman (2016) — Management Science 62(12)',
          level: EvidenceLevel.rct,
          finding:
              'Üç ülkede saha RCT\'leri: hatırlatmalar birikimi artırdı; hedefe-özgü hatırlatma genel olana göre ~2× etkili.',
          url: 'https://doi.org/10.1287/mnsc.2015.2296',
        ),
        Citation(
          source:
              'Rodriguez & Saavedra (2019) — Journal of Development Economics',
          level: EvidenceLevel.rct,
          finding:
              'Kolombiya ulusal SMS RCT\'si: metin-mesajı hatırlatmaları gençlerde mevduatı 8 ay boyunca kalıcı artırdı.',
          url: 'https://pmc.ncbi.nlm.nih.gov/articles/PMC6469704/',
        ),
      ],
      caveat:
          'Etki büyüklüğü mütevazı (birkaç % ila bir miktar mevduat artışı) ve kanıt gelişmekte olan ülkelerdeki banka-hesabı bağlamlarından geliyor; yüksek gelirli bağlamda etki daha küçük olabilir. Çok sık bildirim "hatırlatma yorgunluğu" yaratıp etkiyi zayıflatabilir.',
    ),
    items: [
      TemplateItem(
        name: 'Hedefi adıyla yaz',
        detail: '"Tatil", "acil fon" — somut isim',
        note: 'Genel "biriktir" değil, hedefin adı dikkati canlı tutar.',
      ),
      TemplateItem(name: 'Haftalık sabit hatırlatma', detail: 'Aynı gün/saat'),
      TemplateItem(name: 'O an küçük transfer', detail: 'Mümkünse hemen aktar'),
    ],
  );

  static final _selfSpendingRule = const PresetTemplate(
    id: 'self_spending_rule',
    title: 'Kendi Harcama-Frenleme Kuralın',
    subtitle: 'Kendi yazdığın kural · d=0.57',
    description:
        'Bir uzmanın kuralını ezberlemek yerine KENDİ harcama-frenleme kuralını '
        'kendin üret ve harcama anında uygula. Ör: "Sepete 500 TL üstü istek '
        'koyduysam önce bakiyemi açıp kontrol ederim" veya "Online sepette 1 '
        'gece beklerim". Kuralı kendi dilinle yaz, görünür yere koy.',
    rationale:
        '29 çalışmalı bir meta-analiz, finansal öz-denetim stratejileriyle harcamada azalma veya '
        'tasarrufta artış bildirdi (d=0.57). Kişinin kendi ürettiği kuralların daha iyi '
        'işlediğine dair kanıt sınırlıdır; günlük bütçedeki etkiler değişir.',
    icon: Icons.edit_note_outlined,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'type': 'self_generated_rule'},
    evidence: EvidenceCard(
      level: EvidenceLevel.metaAnalysis,
      citations: [
        Citation(
          source:
              'Davydenko, Kolbuszewska & Peetz (2021) — PLOS ONE 16(7):e0253938',
          level: EvidenceLevel.metaAnalysis,
          finding:
              '29 çalışma / 12 strateji meta-analizi: finansal öz-denetim harcamayı azalttı/birikimi artırdı (d=0.57).',
          url: 'https://doi.org/10.1371/journal.pone.0253938',
        ),
        Citation(
          source:
              'Peetz & Davydenko (2021) — Journal of Experimental Social Psychology 97',
          level: EvidenceLevel.rct,
          finding:
              'Kişinin kendi ürettiği stratejiler, uzman stratejilerine göre harcamayı daha çok azalttı.',
        ),
      ],
      caveat:
          'Meta-analiz yüksek heterojenlik (I²=%88) ve yayın yanlılığı içeriyor; çalışmaların büyük çoğunluğu laboratuvar ortamlı, gerçek-hayat bütçe etkisi daha belirsiz. "Kendin-üret" bulgusu tek bir araştırma grubundan.',
    ),
    items: [
      TemplateItem(
        name: 'Kuralı kendin yaz',
        detail: 'Kendi dilinle, somut eşik',
        note:
            'Kendi sözlerinle yazdığın bir kuralı kullanmak daha kolay olabilir; daha iyi işleyeceği '
            'garanti değildir.',
      ),
      TemplateItem(name: 'Görünür yere koy', detail: 'Telefon/kart/cüzdan'),
      TemplateItem(
        name: 'Harcama anında uygula',
        detail: 'O an dur ve kontrol et',
      ),
    ],
  );

  static final _earmarkPartition = const PresetTemplate(
    id: 'earmark_partition',
    title: 'Birikimi Etiketle ve Ayır',
    subtitle: 'İsimlendir + böl · ~%72 artış',
    description:
        'Birikimini hedefe göre ETİKETLE ve fiziksel/zihinsel olarak AYIR: tek '
        'genel hesap yerine isimlendirilmiş ayrı bir hesaba/zarfa koy, hedefin '
        'görsel hatırlatıcısını parayla birlikte tut. Mümkünse birikimi iki '
        'parçaya böl.',
    rationale:
        'Hindistan saha RCT\'si: birikimi etiketleyip iki zarfa bölenler tek '
        'zarfa göre ortalama ~%72 daha fazla biriktirdi. Mekanizma zihinsel '
        'muhasebe + harcamaya kısmi engel (partitioning).',
    icon: Icons.account_balance_wallet_outlined,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: {'mechanism': 'mental_accounting'},
    evidence: EvidenceCard(
      level: EvidenceLevel.rct,
      citations: [
        Citation(
          source:
              'Soman & Cheema (2011) — Journal of Marketing Research 48(SPL)',
          level: EvidenceLevel.rct,
          finding:
              'Düşük gelirli işçilerle randomize saha denemesi: etiketleme + parayı iki zarfa bölme birikimi tek zarfa göre ~%72 artırdı.',
          url: 'https://doi.org/10.1509/jmkr.48.SPL.S14',
        ),
      ],
      caveat:
          'Tek bir bağlamdan (Hindistan kentsel yoksul, günlük nakit gelirli işçiler) geliyor; yüksek gelirli/dijital-bankacılık kullanıcılarına genellenebilirliği sınırlı.',
      safety:
          'Aşırı katı "dokunulmazlık" ters tepebilir: acil ihtiyaçta etiketli birikime erişmekten kaçınmak yüksek faizli borca yol açabilir. Acil durumlar için etiketli fonu kullanmak normaldir.',
    ),
    items: [
      TemplateItem(name: 'Hedefe göre isimlendir', detail: 'Ayrı hesap/zarf'),
      TemplateItem(
        name: 'İkiye böl',
        detail: 'Biri "dokunulmaz", biri esnek',
        note: 'Bölme, harcamaya psikolojik bir engel ekler.',
      ),
      TemplateItem(
        name: 'Görsel hatırlatıcı ekle',
        detail: 'Hedef etiketi/foto',
      ),
    ],
  );

  static final _shoppingListFirst = const PresetTemplate(
    id: 'shopping_list_first',
    title: 'Önce Liste, Sonra Alışveriş',
    subtitle: 'Plansız (impulse) alımı azalt',
    description:
        'Alışverişten (market, online sepet) ÖNCE ne alacağını liste yap ve '
        'sadece listedekini al. Listeyi satın alma anından önce, sakin bir anda '
        'oluştur; plan dışı ürünleri "sonra" kutusuna ayır.',
    rationale:
        'Online market deneyi: önceden liste yapmak ortalama harcamayı ve '
        'plan-dışı alımları azalttı. Liste, alışverişi somut bir eylem planına '
        '(implementation intention) çevirip anlık dikkat dağılmasını azaltır.',
    icon: Icons.checklist_outlined,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Her alışveriş',
    metadata: {'type': 'pre_commitment'},
    evidence: EvidenceCard(
      level: EvidenceLevel.rct,
      citations: [
        Citation(
          source:
              'Davydenko & Peetz (2020) — Journal of Consumer Behaviour 19(3)',
          level: EvidenceLevel.rct,
          finding:
              'Online markette önceden liste yapmak harcamayı ve plan-dışı alımları azalttı.',
          url: 'https://doi.org/10.1002/cb.1812',
        ),
        Citation(
          source:
              'Davydenko, Kolbuszewska & Peetz (2021) — PLOS ONE meta-analizi',
          level: EvidenceLevel.metaAnalysis,
          finding:
              'Alışveriş listesi yazma, harcamayı azaltan yüksek-etkili öz-denetim stratejileri arasında.',
        ),
      ],
      caveat:
          'Birincil deney online market bağlamında ve görece küçük örneklemli; mutlak tasarruf mütevazı (~10-13 dolar). Mağaza-içi uzun-vadeli bütçe etkisi daha az test edilmiş.',
    ),
    items: [
      TemplateItem(
        name: 'Listeyi önceden yap',
        detail: 'Sakin bir anda, alıştan önce',
        note: 'Acıkken/yorgunken değil — sakin kafayla.',
      ),
      TemplateItem(name: 'Sadece listedekini al', detail: 'Sapma = dur'),
      TemplateItem(name: 'Plan dışını "sonra"ya at', detail: 'Hemen değil'),
    ],
  );

  static final _subscriptionAudit = const PresetTemplate(
    id: 'subscription_audit',
    title: 'Aylık Abonelik Denetimi',
    subtitle: 'Kullanmadığını iptal et',
    description:
        'Ayda bir tüm tekrarlayan ödemeleri (streaming, uygulama, üyelik) '
        'listele, son 30 günde gerçekten kullandıklarını işaretle, '
        'kullanmadıklarını iptal et. Mümkünse otomatik-yenilemeyi kapat.',
    rationale:
        'Büyük ödeme-kartı verisi: iptal sürtünmesi/ataleti satıcı gelirini '
        '~2 katına çıkarıyor — yani çoğu kişi artık değer vermediği aboneliği '
        'sırf atalet yüzünden ödüyor. Periyodik aktif gözden geçirme bu '
        'sızıntıyı keser.',
    icon: Icons.subscriptions_outlined,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Aylık',
    metadata: {'cadence': 'monthly'},
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source:
              'Einav, Klopack & Mahoney (2025) — American Economic Review 115(5)',
          level: EvidenceLevel.cohort,
          finding:
              'Ödeme-kartı ağı doğal deneyi: iptal ataleti satıcı gelirini ~2× artırıyor; kart değişimi/aktif yenileme iptalleri zıplatıyor.',
          url: 'https://doi.org/10.1257/aer.20231612',
        ),
        Citation(
          source: 'Strulov-Shlain (çalışma makalesi) — 2.1M abone saha deneyi',
          level: EvidenceLevel.rct,
          finding:
              'Oto-yenileme sözleşmesi alanların ~yarısı istemedikleri bir aboneliği ödemeye devam etti.',
        ),
      ],
      caveat:
          'Kanıt esas olarak SATICILARIN atalet kaynaklı kâr ettiğini gösteriyor; "düzenli denetimin tüketici tasarrufunu artırdığı" makul bir çıkarım ama doğrudan bir tüketici-müdahalesi RCT\'siyle test edilmiş değil. Yine de kullanılmayan aboneliği iptal etmek net tasarruf sağlar.',
    ),
    items: [
      TemplateItem(
        name: 'Tekrarlayan ödemeleri listele',
        detail: 'Hepsi tek yerde',
      ),
      TemplateItem(
        name: 'Son 30 günde kullandığını işaretle',
        detail: 'Gerçek kullanım',
      ),
      TemplateItem(
        name: 'Kullanmadığını iptal et',
        detail: 'Oto-yenilemeyi kapat',
        note: 'Atalet en pahalı abone tuzağıdır.',
      ),
    ],
  );

  static final _expenseJournal = const PresetTemplate(
    id: 'expense_journal',
    title: 'Elle Harcama Günlüğü',
    subtitle: 'Manuel kayıt · farkındalık',
    description:
        'Harcamalarını ELLE günlüğe yaz (otomatik kategorize eden uygulamaya '
        'tam güvenme): her gün ya da harcama anında tutarı ve ne için olduğunu '
        'kısaca kaydet. Amaç mükemmel muhasebe değil, harcama-farkındalığını '
        'canlı tutmak; haftada bir 1-2 dk kayıtlara bak.',
    rationale:
        'Kırsal Bangladeş RCT\'si (n=2.364): finansal günlük tutmak, formel '
        'finansal okuryazarlık eğitimi kadar etkili biçimde birikim ve borç '
        'yönetimini iyileştirdi. Elle/aktif kayıt dikkati ve öz-farkındalığı '
        'artırır.',
    icon: Icons.receipt_long_outlined,
    domain: TemplateDomain.budget,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Günlük',
    metadata: {'type': 'manual_tracking'},
    evidence: EvidenceCard(
      level: EvidenceLevel.cohort,
      citations: [
        Citation(
          source:
              'Islam, Nguyen, Smyth & Iqbal (2022) — RCT, 2.364 kadın, kırsal Bangladeş',
          level: EvidenceLevel.rct,
          finding:
              'Finansal günlük tutma, formel finansal eğitim kadar birikim ve borç yönetimini iyileştirdi.',
          url: 'https://papers.ssrn.com/sol3/papers.cfm?abstract_id=4012854',
        ),
        Citation(
          source:
              'Davydenko, Kolbuszewska & Peetz (2021) — PLOS ONE meta-analizi',
          level: EvidenceLevel.systematicReview,
          finding:
              'Harcama izleme/kaydetme, harcamayı azaltan öz-denetim stratejileri arasında.',
        ),
      ],
      caveat:
          'Birincil RCT düşük-gelirli kırsal kadın örneklemli; genellenebilirliği sınırlı. "Manuel > otomatik" üstünlüğü mekanizma düzeyinde/gözlemsel — doğrudan randomize karşılaştırma zayıf (bu yüzden seviye kohort\'a çekildi). Aşırı ayrıntılı kayıt yorgunluk yaratıp bıraktırabilir; basit tut.',
    ),
    items: [
      TemplateItem(name: 'Harcama anında yaz', detail: 'Tutar + ne için'),
      TemplateItem(
        name: 'Basit tut',
        detail: 'Mükemmel muhasebe değil',
        note: 'Amaç farkındalık; aşırı ayrıntı yorar.',
      ),
      TemplateItem(name: 'Haftada bir bak', detail: '1-2 dk gözden geçir'),
    ],
  );
}
