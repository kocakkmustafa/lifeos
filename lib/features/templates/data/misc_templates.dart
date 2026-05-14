import 'package:flutter/material.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// Araç bakımı + Hedef çerçeveleri.
class MiscTemplates {
  static List<PresetTemplate> get vehicleTemplates => [
        _genericServiceSchedule,
        _gasolineService,
        _dieselService,
        _hybridEvService,
        _winterPrep,
        _summerPrep,
      ];

  static List<PresetTemplate> get goalFrameworks => [
        _smart,
        _okr,
        _bhag,
        _wholeLife,
      ];

  // ════════════════════════════════════════════════════════════════════
  // ARAÇ BAKIM ŞABLONLARI
  // ════════════════════════════════════════════════════════════════════

  static final _genericServiceSchedule = PresetTemplate(
    id: 'service_generic',
    title: 'Standart Servis Takvimi',
    subtitle: '10K · 20K · 40K · 60K km',
    description:
        'Üretici garanti şartlarına uygun standart bakım planı. Yağ + '
        'filtreler 10K\'da, debriyaj/buji 40K\'da, triger 60-80K\'da.',
    rationale:
        'Düzenli bakım = motor ömrü 2× uzar. Servis geçmişi araç değerini '
        '%15-20 artırır. Sigorta hasar talebinde kabul oranı yüksek.',
    icon: Icons.build_outlined,
    domain: TemplateDomain.vehicle,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Yıllık takvim',
    metadata: const {'fuel': 'any'},
    items: const [
      TemplateItem(
        name: '10,000 km / 1 yıl',
        detail: 'Yağ + yağ filtresi',
        note: 'En sık bakım. Düzenli kaçırma.',
      ),
      TemplateItem(
        name: '20,000 km / 2 yıl',
        detail: 'Yağ + hava filtresi + polen filtresi',
      ),
      TemplateItem(
        name: '40,000 km',
        detail: 'Buji + yakıt filtresi + fren hidroliği',
      ),
      TemplateItem(
        name: '60,000-80,000 km',
        detail: 'Triger seti + su devirdaim pompası',
        note: 'KRİTİK — kopuş motor patlatır.',
      ),
      TemplateItem(
        name: '100,000 km',
        detail: 'Şanzıman yağı + diferansiyel',
      ),
      TemplateItem(
        name: 'Yılda 1',
        detail: 'Akü test + balata + rot/balans',
      ),
    ],
  );

  static final _gasolineService = PresetTemplate(
    id: 'service_gasoline',
    title: 'Benzinli Araç',
    subtitle: 'Detaylı benzinli motor bakımı',
    description:
        'Benzinli motorlar için spesifik bakım. Buji 30-40K, hava filtresi '
        '20K\'da. Premium yakıt katma faydası tartışmalı.',
    rationale:
        'Buji aşınması = ateşleme problemi = %15 yakıt verimi düşüş. Hava '
        'filtresi temizliği = doğrudan yakıt tüketimi ile bağlantılı.',
    icon: Icons.local_gas_station_outlined,
    domain: TemplateDomain.vehicle,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Yıllık takvim',
    metadata: const {'fuel': 'gasoline'},
    items: const [
      TemplateItem(name: '10K km', detail: 'Motor yağı + yağ filtresi'),
      TemplateItem(name: '20K km', detail: 'Hava filtresi + polen filtresi'),
      TemplateItem(name: '30K km', detail: 'Buji (iridyum ise 60K)'),
      TemplateItem(name: '40K km', detail: 'Yakıt filtresi'),
      TemplateItem(name: '60K km', detail: 'Triger seti (motor tipine göre)'),
    ],
  );

  static final _dieselService = PresetTemplate(
    id: 'service_diesel',
    title: 'Dizel Araç',
    subtitle: 'DPF, EGR, common rail dikkat',
    description:
        'Dizel motorlar için bakım. DPF rejenerasyon önemli, EGR temizliği '
        'düzenli. Yakıt filtresi 20K\'da. Şehir içi yoğun kullanım = '
        'sorun riski yüksek.',
    rationale:
        'Modern dizeller DPF (partikül filtre) ile geliyor. Sık kısa '
        'mesafe = DPF tıkanır → arıza lambası. Düzenli otoyol gerek. '
        'EGR temizliği 80K\'da problem önler.',
    icon: Icons.local_shipping_outlined,
    domain: TemplateDomain.vehicle,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Yıllık takvim',
    metadata: const {'fuel': 'diesel'},
    items: const [
      TemplateItem(name: '10K km', detail: 'Motor yağı + yağ filtresi'),
      TemplateItem(name: '15-20K km', detail: 'Yakıt filtresi (zorunlu)'),
      TemplateItem(name: '40K km', detail: 'AdBlue tankı (varsa) kontrol'),
      TemplateItem(
        name: '80K km',
        detail: 'EGR temizlik + DPF kontrol',
        note: 'Şehir kullanımı yoğunsa erken yap.',
      ),
      TemplateItem(name: '100K km', detail: 'Common rail enjektör kontrol'),
    ],
  );

  static final _hybridEvService = PresetTemplate(
    id: 'service_ev',
    title: 'Hybrid / Elektrikli',
    subtitle: 'Batarya odaklı bakım',
    description:
        'EV/Hybrid daha az bakım gerektirir. Motor yağ yok (saf EV). '
        'Batarya soğutma sıvısı kritik. Fren ömrü 2× uzun (regen).',
    rationale:
        'EV bakım maliyeti benzinliye göre %40 az. Ancak batarya termal '
        'yönetimi şart — hot/cold araç ömrünü kısaltır. Yıllık batarya '
        'sağlık kontrolü.',
    icon: Icons.electric_car_outlined,
    domain: TemplateDomain.vehicle,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Yıllık takvim',
    metadata: const {'fuel': 'ev_hybrid'},
    items: const [
      TemplateItem(name: '15K km', detail: 'Lastik rotasyonu + fren kontrol'),
      TemplateItem(name: '30K km', detail: 'Klima filtresi + cabin filter'),
      TemplateItem(
        name: '50K km',
        detail: 'Batarya termal yönetim kontrolü',
        note: 'EV için en kritik bakım.',
      ),
      TemplateItem(
        name: '80K km',
        detail: 'Şanzıman yağı (hybrid)',
      ),
      TemplateItem(
        name: 'Yıllık',
        detail: 'Batarya sağlık raporu',
      ),
    ],
  );

  static final _winterPrep = PresetTemplate(
    id: 'winter_prep',
    title: 'Kış Hazırlığı (Ekim-Kasım)',
    subtitle: 'Donmadan önce kontroller',
    description:
        'Ekim sonu / Kasım başı yapılacak kontroller. Antifriz, akü, '
        'lastik, sileceği unutma.',
    rationale:
        '0°C\'nin altında akü kapasitesi %50 düşer. Antifriz seviyesi '
        'düşükse motor donar = blok çatlaması = pert. Kış lastiği '
        '7°C\'altında yaz lastiğinden 2× tutuş.',
    icon: Icons.ac_unit_outlined,
    domain: TemplateDomain.vehicle,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sezonluk',
    metadata: const {'season': 'winter_prep'},
    items: const [
      TemplateItem(
        name: 'Kış lastiği',
        detail: '7°C\'altında zorunlu (Aralık-Mart)',
      ),
      TemplateItem(
        name: 'Antifriz',
        detail: 'Konsantrasyon -25°C\'ye kadar',
      ),
      TemplateItem(
        name: 'Akü test',
        detail: 'Voltaj + soğuk akım (CCA)',
      ),
      TemplateItem(
        name: 'Cam suyu',
        detail: 'Kışlık (donmaz) sıvı doldur',
      ),
      TemplateItem(
        name: 'Silecek',
        detail: 'Lastiği eskimişse değiştir',
      ),
      TemplateItem(
        name: 'Acil kit',
        detail: 'Battaniye, takoz, halat, ışık',
      ),
    ],
  );

  static final _summerPrep = PresetTemplate(
    id: 'summer_prep',
    title: 'Yaz Hazırlığı (Mart-Nisan)',
    subtitle: 'Tatil rotaları öncesi',
    description:
        'Yaz başında ve uzun yolculuk öncesi kontroller. Klima, lastik, '
        'fren — sıcaklık ve uzun mesafe stres.',
    rationale:
        'Yaz kazaları %30 daha fazla — sürücü yorgun, lastik daha çok '
        'aşınır, klima arızası yorgunluğu artırır. Tatile çıkmadan kapsamlı '
        'kontrol = güvenli yol.',
    icon: Icons.wb_sunny_outlined,
    domain: TemplateDomain.vehicle,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sezonluk',
    metadata: const {'season': 'summer_prep'},
    items: const [
      TemplateItem(name: 'Yaz lastiği', detail: 'Kış lastiğini değiştir'),
      TemplateItem(name: 'Klima gaz dolumu', detail: '2 yılda 1 zorunlu'),
      TemplateItem(name: 'Fren kontrolü', detail: 'Balata + disk + hidrolik'),
      TemplateItem(name: 'Akü voltaj', detail: 'Sıcak akü test'),
      TemplateItem(name: 'Tüm sıvılar', detail: 'Motor, fren, direksiyon, klima'),
      TemplateItem(name: 'Uzun yol kiti', detail: 'Yedek, takoz, ilk yardım'),
    ],
  );

  // ════════════════════════════════════════════════════════════════════
  // HEDEF ÇERÇEVELERİ
  // ════════════════════════════════════════════════════════════════════

  static final _smart = PresetTemplate(
    id: 'smart_goal',
    title: 'SMART Hedef',
    subtitle: 'Klasik · 5 kriter',
    description:
        'Specific (spesifik), Measurable (ölçülebilir), Achievable '
        '(ulaşılabilir), Relevant (alakalı), Time-bound (zaman sınırlı). '
        'Her hedefi 5 kriterden geçir.',
    rationale:
        'George Doran 1981\'de yarattı. 40 yıldır iş ve kişisel hedef '
        'belirleme standardı. "Daha iyi olmak istiyorum" → "Aralık sonuna '
        'kadar 10 kg vermek" — SMART farkı.',
    icon: Icons.gps_fixed_outlined,
    domain: TemplateDomain.goal,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Hedef başına',
    metadata: const {'framework': 'SMART'},
    items: const [
      TemplateItem(name: 'S — Specific', detail: 'Ne tam olarak başaracaksın?'),
      TemplateItem(name: 'M — Measurable', detail: 'Nasıl ölçeceksin?'),
      TemplateItem(name: 'A — Achievable', detail: 'Gerçekçi mi?'),
      TemplateItem(name: 'R — Relevant', detail: 'Hayatınla bağlantılı mı?'),
      TemplateItem(name: 'T — Time-bound', detail: 'Ne zamana kadar?'),
    ],
  );

  static final _okr = PresetTemplate(
    id: 'okr',
    title: 'OKR (Objectives & Key Results)',
    subtitle: 'Google · John Doerr · 3 ay döngü',
    description:
        '1 Objective (vizyoner hedef) + 3-5 Key Results (ölçülebilir '
        'sonuçlar). 3 ayda 1 kere değerlendir. Hedef %70 tamamlanma '
        'optimum.',
    rationale:
        'Andy Grove (Intel) yarattı, John Doerr Google\'a getirdi. Şu an '
        'tech şirketlerinin standardı. Vizyon + ölçüm dengesi. Birey '
        'hayatına da uygulanabilir.',
    icon: Icons.flag_outlined,
    domain: TemplateDomain.goal,
    difficulty: TemplateDifficulty.intermediate,
    duration: '3 ay',
    metadata: const {'framework': 'OKR', 'cadence': 'quarterly'},
    items: const [
      TemplateItem(
        name: 'Objective',
        detail: 'Ne istiyorum? — vizyoner, ilham verici',
        note: 'Örn: "Hayatımın en sağlıklı dönemine geç"',
      ),
      TemplateItem(
        name: 'KR1',
        detail: 'Sayısal sonuç #1',
        note: 'Örn: "Vücut yağı %18\'den %12\'ye düşür"',
      ),
      TemplateItem(
        name: 'KR2',
        detail: 'Sayısal sonuç #2',
        note: 'Örn: "Squat 1RM 80kg→110kg"',
      ),
      TemplateItem(
        name: 'KR3',
        detail: 'Sayısal sonuç #3',
        note: 'Örn: "HRV ortalama 45ms→55ms"',
      ),
      TemplateItem(
        name: '3 ay sonu',
        detail: 'Her KR\'yı %0-100 puanla',
        note: '%70 tamamlanma optimum (Google standardı).',
      ),
    ],
  );

  static final _bhag = PresetTemplate(
    id: 'bhag',
    title: 'BHAG — Big Hairy Audacious Goal',
    subtitle: 'Jim Collins · 10 yıllık vizyon',
    description:
        'Cesur, kıllı, korkutucu büyük hedef. 10-30 yıl ileriye. Bugünden '
        'ulaşılması imkânsız görünür. Tüm enerji yönlendirir.',
    rationale:
        'Collins & Porras (Built to Last): vizyoner şirketler BHAG belirler. '
        'Microsoft\'un "her masaya bir bilgisayar" — 1975\'te imkansız, '
        '2000\'de gerçek. Bireye uygulanan vizyon ekseni.',
    icon: Icons.rocket_launch_outlined,
    domain: TemplateDomain.goal,
    difficulty: TemplateDifficulty.expert,
    duration: '10-30 yıl',
    metadata: const {'horizon': '10+ years'},
    items: const [
      TemplateItem(
        name: '1. Görev tanımı',
        detail: 'Hayatımın amacı nedir?',
        note: '"Neden buradayım?" sorusuna cevap.',
      ),
      TemplateItem(
        name: '2. BHAG',
        detail: '10 yıl sonra ne olacağım?',
        note: 'Korku verici büyüklükte hedef.',
      ),
      TemplateItem(
        name: '3. Yıllık hedef',
        detail: 'BHAG\'a 1 yıllık adım',
      ),
      TemplateItem(
        name: '4. Çeyreklik OKR',
        detail: 'Yıllık hedefin 3 aylık parçası',
      ),
    ],
  );

  static final _wholeLife = PresetTemplate(
    id: 'whole_life',
    title: 'Whole Life Goals — 8 Alan',
    subtitle: 'Dengeli yaşam çerçevesi',
    description:
        'Hayatı 8 alana böl: Sağlık, Kariyer, Finans, İlişki, Aile, '
        'Kişisel Gelişim, Eğlence, Ruhsal. Her birinde 1 hedef.',
    rationale:
        'Tony Robbins, Brendon Burchard, Hal Elrod gibi koçların ortak '
        'çerçevesi. Tek alanda başarı + diğer alanlarda boşluk = '
        'sürdürülemez. Denge mutluluk için kritik.',
    icon: Icons.dashboard_outlined,
    domain: TemplateDomain.goal,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Yıllık',
    metadata: const {'areas': 8},
    items: const [
      TemplateItem(name: '1. Sağlık', detail: 'Fiziksel + mental'),
      TemplateItem(name: '2. Kariyer', detail: 'İş + profesyonel gelişim'),
      TemplateItem(name: '3. Finans', detail: 'Birikim + yatırım'),
      TemplateItem(name: '4. Romantik ilişki', detail: 'Eş/partner'),
      TemplateItem(name: '5. Aile/sosyal', detail: 'Aile + arkadaşlar'),
      TemplateItem(name: '6. Kişisel gelişim', detail: 'Öğrenme + beceriler'),
      TemplateItem(name: '7. Eğlence', detail: 'Hobi + dinlenme'),
      TemplateItem(name: '8. Anlam', detail: 'Ruhsal + amaç'),
    ],
  );
}
