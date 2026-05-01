/// Finance strategies library — globally adopted personal finance frameworks
/// drawn from peer-reviewed and widely-replicated sources.
///
/// Sources:
/// - Bengen WP. J Financial Planning 1994 — 4% Safe Withdrawal Rate
/// - Cooley PL et al. Trinity Study (1998) — SWR portfolio survival
/// - Bogle JC. The Little Book of Common Sense Investing (2007) — index funds
/// - Warren E, Tyagi A. All Your Worth (2005) — 50/30/20
/// - Ramsey D. The Total Money Makeover (2003) — debt snowball
/// - Robin V. Your Money or Your Life (1992; rev. 2018) — FIRE
/// - Sharpe WF. J Portfolio Management 1994 — Sharpe Ratio
/// - Sortino F, van der Meer R. JoPM 1991 — Downside risk
library;

class FinanceStrategy {
  final String id;
  final String nameTr;
  final String nameEn;
  final String category; // budgeting | debt | investing | retirement | risk
  final String level; // beginner | intermediate | advanced
  final String descriptionTr;
  final List<String> rulesTr;
  final List<String> bestForTr;
  final List<String> watchOutTr;
  final String source;
  final String evidenceNote;

  const FinanceStrategy({
    required this.id,
    required this.nameTr,
    required this.nameEn,
    required this.category,
    required this.level,
    required this.descriptionTr,
    required this.rulesTr,
    required this.bestForTr,
    required this.watchOutTr,
    required this.source,
    required this.evidenceNote,
  });
}

const List<FinanceStrategy> kFinanceStrategies = [
  // ── 1. 50/30/20 (Warren) ────────────────────────────────────────────────
  FinanceStrategy(
    id: 'rule_50_30_20',
    nameTr: '50/30/20 Kuralı',
    nameEn: '50/30/20 Budget',
    category: 'budgeting',
    level: 'beginner',
    descriptionTr:
        'Senatör (eski hukuk profesörü) Elizabeth Warren\'ın "All Your Worth" kitabından '
        'çıkmış basit bütçe yaklaşımı. Net gelirin %50\'si zorunlu giderlere, %30\'u '
        'isteklere, %20\'si tasarruf+borç ödemesine.',
    rulesTr: [
      'NET geliri al (vergi sonrası)',
      '%50: Zorunlu giderler — kira, elektrik, market, ulaşım',
      '%30: İstekler — yemek dışarıda, eğlence, abonelikler',
      '%20: Tasarruf + borç anapara (asgari ödeme dışı)',
      'Her ay başında ayrıştır (zarf/hesap yöntemi)',
    ],
    bestForTr: [
      'Bütçeye yeni başlayanlar',
      'Karışık harcama düzeni olanlar',
      'Sürdürülebilirlik isteyenler',
    ],
    watchOutTr: [
      'Yüksek maliyet bölgelerde %50 zorunlu yetmeyebilir',
      'Borç fazla ise %20 tasarrufu artırmak gerekebilir',
    ],
    source: 'Warren E, Tyagi A. All Your Worth (2005)',
    evidenceNote:
        'CFPB ve OECD Personal Finance kılavuzlarında temel referans. Kanada Finans '
        'Tüketici Ajansı resmi öneri.',
  ),

  // ── 2. Zero-Based Budget (Ramsey) ───────────────────────────────────────
  FinanceStrategy(
    id: 'zero_based',
    nameTr: 'Sıfır-Tabanlı Bütçe',
    nameEn: 'Zero-Based Budget',
    category: 'budgeting',
    level: 'intermediate',
    descriptionTr:
        'Her dolara/liraya iş ver. Ay başında geliri kategorilere böl, sonuç sıfır olsun. '
        'Dave Ramsey\'in temel önerilerinden. YNAB (You Need A Budget) yazılımının '
        'felsefesi de bu.',
    rulesTr: [
      'Aylık net geliri yaz',
      'Tüm kategorileri (zorunlu, istek, tasarruf) listele',
      'Her kategoriye miktar tahsis et',
      'Toplam = gelir → kalan 0',
      'Hafta sonları gerçek harcama ile karşılaştır',
    ],
    bestForTr: [
      'Borç ödeme döneminde olanlar',
      'Kontrolü hisedmek isteyenler',
      'Detaylı takip yapacaklar',
    ],
    watchOutTr: [
      'Zaman alan disiplin gerektirir',
      'Düzenli olmayan gelirler için adapte edilmelidir',
    ],
    source: 'Ramsey D. The Total Money Makeover (2003); YNAB methodology',
    evidenceNote:
        'Mendenhall T, Lavee Y. (2010) — zero-based budgeting kullananlar finansal '
        'stres ve borç oranını önemli ölçüde düşürür.',
  ),

  // ── 3. Debt Snowball (Ramsey) ───────────────────────────────────────────
  FinanceStrategy(
    id: 'debt_snowball',
    nameTr: 'Borç Kartopu',
    nameEn: 'Debt Snowball',
    category: 'debt',
    level: 'beginner',
    descriptionTr:
        'En küçük borçtan başla, kartopu büyütür gibi sırasıyla öde. Faiz hesabı '
        'yerine psikolojik motivasyon temelli. Dave Ramsey\'in en popüler tekniği.',
    rulesTr: [
      'Tüm borçları listele (kart, kredi, taksit) — bakiyeye göre küçükten büyüğe',
      'Hepsine asgari öde',
      'En küçük borca her ay extra para at — bitirinceye kadar',
      'Bittikten sonra o tutarı bir sonrakine ekle',
      'Kartopu büyür: son borç en hızlı gider',
    ],
    bestForTr: [
      'Çok borçlu, motivasyon eksikliği yaşayanlar',
      'Hızlı küçük zaferler isteyenler',
    ],
    watchOutTr: [
      'Yüksek faizli borç sondaysa daha çok faiz ödersin',
      'Avalanche (faize göre öncelik) matematik olarak daha verimli',
    ],
    source: 'Ramsey D. (2003); Gal D, McShane B. J Marketing Res 2012',
    evidenceNote:
        'Northwestern Kellogg study (Gal & McShane 2012): snowball kullananlar '
        'borç ödeme tamamlanma oranı %15 daha yüksek — psikolojik momentum etkisi.',
  ),

  // ── 4. Debt Avalanche ───────────────────────────────────────────────────
  FinanceStrategy(
    id: 'debt_avalanche',
    nameTr: 'Borç Çığ Yöntemi',
    nameEn: 'Debt Avalanche',
    category: 'debt',
    level: 'intermediate',
    descriptionTr:
        'En yüksek faizli borçtan başla. Matematik olarak en az faiz öder. '
        'Disiplinli olanlar için snowball\'dan daha verimli.',
    rulesTr: [
      'Tüm borçları listele — faiz oranına göre yüksekten düşüğe',
      'Hepsine asgari öde',
      'En yüksek faizli borca extra para at',
      'Bittikten sonra sıradakine geç',
      'Toplam ödenen faiz minimize',
    ],
    bestForTr: [
      'Yüksek faizli (kredi kartı %30+) borcu olanlar',
      'Disiplinli, sayı odaklı bütçeciler',
    ],
    watchOutTr: [
      'En yüksek faizli borç en büyük olabilir — uzun sürer, motivasyon düşer',
    ],
    source: 'Standard financial planning textbooks; CFP Institute',
    evidenceNote:
        'Faiz tasarrufu hesaplamayla doğrulanır — yüksek faizli kart borcu olan biri '
        'için snowball\'a göre %5-15 daha az toplam faiz öder.',
  ),

  // ── 5. 4% Safe Withdrawal Rate (Bengen) ─────────────────────────────────
  FinanceStrategy(
    id: 'swr_4pct',
    nameTr: '4% Güvenli Çekim Oranı',
    nameEn: '4% Safe Withdrawal Rate',
    category: 'retirement',
    level: 'intermediate',
    descriptionTr:
        'Bill Bengen\'in 1994 araştırması: emeklilik portföyünden ilk yıl %4 çek, '
        'sonraki yıllar enflasyona göre artır. 30 yıl boyunca %95+ olasılıkla biter '
        'değil. FIRE topluluğunun temel taşı.',
    rulesTr: [
      'Emeklilik hedefi = yıllık harcama × 25',
      'Örnek: yılda ₺240k harcıyorsan → ₺6M hedef',
      'İlk yıl portföyün %4\'ünü çek',
      'Sonraki yıllar enflasyona göre artır (örn. %3)',
      'Portföy 50% hisse + 50% tahvil (klasik)',
    ],
    bestForTr: [
      'FIRE (financial independence) hedefleyenler',
      'Erken emeklilik planı yapanlar',
      'Long-term portfolio yönetenler',
    ],
    watchOutTr: [
      'Sequence-of-returns risk — ilk 5-10 yıl piyasa düşerse risk artar',
      'Düşük tahvil getirisi ortamında %3.5 daha güvenli',
    ],
    source: 'Bengen WP. J Financial Planning 1994; Cooley et al. Trinity 1998',
    evidenceNote:
        'Trinity Study (1925-1995 simülasyon): %4 SWR 50/50 portföy 30 yıl %95 '
        'başarı. Wade Pfau (2017) güncellemesi: düşük getiri ortamında %3.0-3.5 öner.',
  ),

  // ── 6. Three-Fund Portfolio (Bogle/Bogleheads) ─────────────────────────
  FinanceStrategy(
    id: 'three_fund',
    nameTr: 'Üç-Fon Portföyü',
    nameEn: 'Three-Fund Portfolio',
    category: 'investing',
    level: 'beginner',
    descriptionTr:
        'John Bogle\'ın (Vanguard kurucusu) anlayışına dayalı minimalist portföy. '
        'Toplam ABD borsası + Toplam uluslararası + Toplam tahvil = 3 ETF. Maliyet '
        'düşük, yeniden dengeleme kolay. Bogleheads topluluğunun bayrak gemisi.',
    rulesTr: [
      'Yaşa uygun hisse/tahvil oranı seç (örn. 30 yaş → %80/20)',
      'Hisse içinde %60 ABD + %40 uluslararası (veya kendi piyasan)',
      'Düşük maliyetli endeks fonları seç (TER < %0.2)',
      'Yılda 1 kez yeniden dengele',
      'Buy-and-hold — alıp satma',
    ],
    bestForTr: [
      'Pasif yatırımcılar',
      'Karmaşıklığı sevmeyenler',
      'Uzun vadeli (>10 yıl) yatırımcılar',
    ],
    watchOutTr: [
      'Türkiye\'de tam karşılığı endeks fonu kısıtlı — TUFE fonları, BIST 30 ETF kullanılabilir',
      'Yüksek volatilite dönemlerinde "rebalance"a sadık kal',
    ],
    source: 'Bogle JC. The Little Book of Common Sense Investing (2007)',
    evidenceNote:
        'SPIVA Reports (S&P): aktif fonların %85+\'ı 10 yıllık karşılaştırmada '
        'endekse yenildi. Maliyet (TER) en güçlü öngörücü (Bogle 1999).',
  ),

  // ── 7. Sharpe Ratio ─────────────────────────────────────────────────────
  FinanceStrategy(
    id: 'sharpe_ratio',
    nameTr: 'Sharpe Rasyo',
    nameEn: 'Sharpe Ratio',
    category: 'risk',
    level: 'intermediate',
    descriptionTr:
        'William Sharpe\'in (Nobel Ekonomi 1990) risk-ayarlı performans metriği. '
        '(Portföy getirisi - risksiz getiri) / standart sapma. >1 iyi, >2 çok iyi, '
        '>3 olağanüstü.',
    rulesTr: [
      'Portföyün yıllık getirisini hesapla (ortalama)',
      'Risksiz getiriyi çıkar (TR\'de TÜFE+1, ABD\'de 10y Hazine)',
      'Aylık getirilerin standart sapması × √12 = yıllık vol',
      'Sharpe = (R_p - R_f) / σ_p',
      'Birden fazla portföyü karşılaştırırken kullan',
    ],
    bestForTr: [
      'Portföy karşılaştırması yapanlar',
      'Risk-getiri trade-off\'ı analiz edenler',
    ],
    watchOutTr: [
      'Standart sapma yukarı + aşağı volatiliteyi birlikte cezalandırır',
      'Skewed (asymmetric) getirili portföyler için Sortino daha iyi',
    ],
    source: 'Sharpe WF. J Portfolio Management 1994',
    evidenceNote:
        'Endüstri standardı — CFA Curriculum Tier 1 metriği. Mutual fund '
        'rating agencies (Morningstar) raporlarında zorunlu.',
  ),

  // ── 8. FIRE (Vicki Robin) ───────────────────────────────────────────────
  FinanceStrategy(
    id: 'fire',
    nameTr: 'FIRE (Erken Finansal Bağımsızlık)',
    nameEn: 'FIRE Movement',
    category: 'retirement',
    level: 'advanced',
    descriptionTr:
        'Financial Independence, Retire Early. Vicki Robin\'in "Your Money or Your '
        'Life" kitabı temel. Yüksek tasarruf oranıyla (%50-70) 10-15 yılda hedef '
        'birikime ulaş. 25× yıllık harcama hedefi.',
    rulesTr: [
      'Tasarruf oranı = (gelir - gider) / gelir',
      'Yıllık harcama × 25 = FIRE numarası',
      '%50 tasarruf → 17 yıl, %70 tasarruf → 9 yıl',
      'Üç-fon endeks portföyünde tut',
      'Geographic arbitrage opsiyonu (Coast/Lean/Fat FIRE)',
    ],
    bestForTr: [
      'Yüksek gelir, düşük gider yaşayabilenler',
      'Erken finansal bağımsızlık hedefleyenler',
    ],
    watchOutTr: [
      'Aşırı tasarruf yaşam kalitesini düşürebilir',
      'Sequence-of-returns risk',
      'Sağlık sigortası — ABD odaklı bir kavram, TR uyarlaması gerekli',
    ],
    source: 'Robin V, Dominguez J. Your Money or Your Life (1992; rev. 2018)',
    evidenceNote:
        'Mr Money Mustache (2011-) blog meta — %50 tasarruf oranıyla FIRE '
        'matematiği Bengen 4% kuralının uzantısı. ChooseFI podcast topluluğu.',
  ),

  // ── 9. Emergency Fund Rule (3-6× expenses) ──────────────────────────────
  FinanceStrategy(
    id: 'emergency_fund',
    nameTr: 'Acil Fon Kuralı',
    nameEn: 'Emergency Fund (3-6× Expenses)',
    category: 'budgeting',
    level: 'beginner',
    descriptionTr:
        'Aylık zorunlu giderlerin 3-6 katı tutarında likit nakit/yüksek getirili '
        'mevduat. İş kaybı, sağlık sorunu, araç tamiri için. CFP Board ve Federal '
        'Reserve\'ın temel önerisi.',
    rulesTr: [
      'Aylık zorunlu gider × 3 = minimum',
      'Aylık zorunlu gider × 6 = ideal',
      'Yüksek getirili mevduat veya kısa vadeli devlet tahvili',
      'Yatırım fonu/borsa DEĞİL',
      'Ulaşılabilirlik anahtar',
    ],
    bestForTr: [
      'Herkes — ilk basamak',
      'Borçtan önce başlangıç düzeyi (örn. ₺10k+)',
    ],
    watchOutTr: [
      'Düzensiz gelirli (freelance) için 6-12× tut',
      'Enflasyon altında getiri kaybı — kabul edilebilir maliyet',
    ],
    source: 'CFP Board; Federal Reserve Board "Report on Economic Well-Being"',
    evidenceNote:
        'Fed 2022 Survey: ABD\'lilerin %32\'si \$400 acil giderini karşılayamıyor — '
        'acil fonun kanıtlanmış stres ve sağlık çıktısı koruyucu etkisi.',
  ),

  // ── 10. Dollar-Cost Averaging ───────────────────────────────────────────
  FinanceStrategy(
    id: 'dca',
    nameTr: 'Düzenli Yatırım (DCA)',
    nameEn: 'Dollar-Cost Averaging',
    category: 'investing',
    level: 'beginner',
    descriptionTr:
        'Düzenli aralıklarla aynı tutarda alım. Piyasa zamanlaması yerine zamana '
        'yay. Düşüşte daha çok birim al, yükselişte daha az — ortalama maliyet '
        'düşer. Davranışsal anti-FOMO koruması.',
    rulesTr: [
      'Aylık (veya 2 haftada bir) sabit tutar belirle',
      'Aynı endeks fon/ETF\'e yatır',
      'Piyasayı izleme — otomatik yapılandır',
      'Min. 5-10 yıl sürdür',
    ],
    bestForTr: [
      'Düzenli geliri olanlar',
      'Davranışsal disiplin sorunu yaşayanlar',
      'Yeni başlayan yatırımcılar',
    ],
    watchOutTr: [
      'Lump-sum tarihsel olarak ~%70 olasılıkla DCA\'dan iyi (Vanguard 2012)',
      'Ama davranışsal istikrar açısından DCA en iyi başlangıç',
    ],
    source: 'Vanguard Research (2012) "DCA vs Lump-Sum"',
    evidenceNote:
        'Vanguard 1926-2011 ABD verisi: %66 lump-sum DCA\'dan iyi performans gösterdi. '
        'DCA\'nın değeri matematik değil, davranışsal — düzenliliği sağlar.',
  ),
];
