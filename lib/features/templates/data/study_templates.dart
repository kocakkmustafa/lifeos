import 'package:flutter/material.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// Pomodoro varyantları + çalışma teknikleri + ders rutinleri.
///
/// Referanslar: Francesco Cirillo (Pomodoro), Cal Newport (Deep Work),
/// Barbara Oakley (Learning How to Learn), Andrew Huberman ultradian rhythm.
class StudyTemplates {
  static List<PresetTemplate> get all => [
        ..._pomodoroVariants,
        ..._studyMethods,
      ];

  // ════════════════════════════════════════════════════════════════════
  // POMODORO VARYANTLARI
  // ════════════════════════════════════════════════════════════════════

  static final _pomodoroVariants = [
    _classicPomodoro,
    _fiftyTwoSeventeen,
    _ninetyMinUltradian,
    _flowmodoro,
    _animedoro,
  ];

  static final _classicPomodoro = PresetTemplate(
    id: 'classic_pomodoro',
    title: 'Klasik Pomodoro (25/5)',
    subtitle: 'Francesco Cirillo · 1992 orijinali',
    description:
        '25 dk odak + 5 dk mola. 4 pomodoro = 1 set. Set sonrası 15-30 dk '
        'uzun mola. Bilişsel iş için klasik yapı.',
    rationale:
        '25 dk: yetişkin sürekli odak süresinin %75-90 alt limiti. 5 dk '
        'mola: prefrontal cortex reset. Kısa molalar yetersiz hisseder '
        'ama bilişsel verimliliği maksimuma çıkarır.',
    icon: Icons.timer_outlined,
    domain: TemplateDomain.pomodoro,
    difficulty: TemplateDifficulty.beginner,
    duration: '2-4 saat çalışma',
    metadata: const {'focus': 25, 'shortBreak': 5, 'longBreak': 25, 'cyclesBeforeLong': 4},
    items: const [
      TemplateItem(name: '🍅 25 dk odak', detail: 'Tek görev, bildirim yok'),
      TemplateItem(name: '☕ 5 dk mola', detail: 'Su, yürü, gözleri dinlendir'),
      TemplateItem(name: '🍅 25 dk', detail: ''),
      TemplateItem(name: '☕ 5 dk mola', detail: ''),
      TemplateItem(name: '🍅 25 dk', detail: ''),
      TemplateItem(name: '☕ 5 dk mola', detail: ''),
      TemplateItem(name: '🍅 25 dk', detail: '4. pomodoro'),
      TemplateItem(name: '🌴 25-30 dk uzun mola', detail: 'Beslenme, sosyal, yürüyüş'),
    ],
  );

  static final _fiftyTwoSeventeen = PresetTemplate(
    id: '52_17',
    title: '52/17 Yöntemi',
    subtitle: 'DeskTime araştırması · maks. verim',
    description:
        '52 dk odak + 17 dk tam mola. Üretkenlik takip uygulaması '
        'DeskTime\'ın milyonlarca kullanıcı verisinden çıkardığı optimum '
        'oran.',
    rationale:
        'DeskTime 2014 araştırması: en üretken %10 kullanıcılar ortalama '
        '52 dk çalışıyordu, 17 dk mola veriyordu. Klasik 25/5\'in 2 katı '
        'gerçek iş çıktısı.',
    icon: Icons.timelapse_outlined,
    domain: TemplateDomain.pomodoro,
    difficulty: TemplateDifficulty.intermediate,
    duration: '2-4 saat',
    metadata: const {'focus': 52, 'break': 17},
    items: const [
      TemplateItem(name: '⚡ 52 dk', detail: 'Derin odak'),
      TemplateItem(name: '🌳 17 dk', detail: 'Tam mola — ekran dışı, hareket'),
      TemplateItem(name: 'Tekrar', detail: '2-4 kere'),
    ],
  );

  static final _ninetyMinUltradian = PresetTemplate(
    id: '90min_ultradian',
    title: '90 dk Ultradian Ritim',
    subtitle: 'Beyin doğal döngüsü · Tony Schwartz',
    description:
        '90 dk yoğun odak + 20-30 dk mola. Beynin doğal aktivite döngüsü. '
        'Günde 2-4 blok.',
    rationale:
        'Nathaniel Kleitman 1950\'lerde keşfetti: uyku ve uyanıklık 90 dk '
        'döngüler. Tony Schwartz (The Energy Project): yüksek performanslı '
        'profesyoneller bu ritmle çalışır. Pomodoro\'dan üstün — beyin '
        'tam ısınma fırsatı bulur.',
    icon: Icons.psychology_outlined,
    domain: TemplateDomain.pomodoro,
    difficulty: TemplateDifficulty.advanced,
    duration: '4-8 saat',
    metadata: const {'focus': 90, 'break': 25, 'blocks': '2-4'},
    items: const [
      TemplateItem(name: '🧠 90 dk', detail: 'Derin iş — flow hedefi'),
      TemplateItem(name: '🚶 25-30 dk', detail: 'Yürüyüş + protein atıştırma'),
      TemplateItem(name: 'Blok 2-4', detail: 'Günde toplam 2-4 blok'),
      TemplateItem(name: 'Gün sonu', detail: 'En zor 5-8 saat derin iş tamamlandı'),
    ],
  );

  static final _flowmodoro = PresetTemplate(
    id: 'flowmodoro',
    title: 'Flowmodoro — Flow Korumalı',
    subtitle: 'Mihaly Csikszentmihalyi · esnek',
    description:
        'Pomodoro\'nun esnek versiyonu. Timer kullanma — flow\'a girdiğin '
        'sürece çalış. Doğal çıkış noktasında 5-15 dk mola ver.',
    rationale:
        'Flow araştırmaları (Csikszentmihalyi): timer flow\'u bozabilir. '
        'Yaratıcı/programlama gibi flow-dependent işler için klasik '
        'pomodoro karşı-üretken. Doğal döngü daha verimli.',
    icon: Icons.water_outlined,
    domain: TemplateDomain.pomodoro,
    difficulty: TemplateDifficulty.advanced,
    duration: 'Esnek (flow süresine bağlı)',
    metadata: const {'timer': false, 'flow_dependent': true},
    items: const [
      TemplateItem(name: '🌊 Flow\'a gir', detail: 'Zaman bilinci olmadan çalış'),
      TemplateItem(
        name: 'Doğal çıkış',
        detail: 'İhtiyaç hissedince dur',
        note: 'Yorgunluk, takılma, hedef bitince.',
      ),
      TemplateItem(name: '5-15 dk mola', detail: 'Yoğunluğuna göre'),
      TemplateItem(name: 'Tekrar gir', detail: 'Hazır olduğunda'),
    ],
  );

  static final _animedoro = PresetTemplate(
    id: 'animedoro',
    title: 'Animedoro — Ödül Tabanlı',
    subtitle: 'Öğrenciler için motivasyon protokolü',
    description:
        '40-60 dk çalışma + 20 dk dizi/anime bölümü. Ödül uzun ve net = '
        'motivasyon. Gen-Z öğrenciler için viral oldu.',
    rationale:
        '"Premack principle" — yüksek olasılıklı davranış (dizi) düşük '
        'olasılıklı davranışı (ders) pekiştirir. Önceden net bir ödül '
        'dopamine sistemi çalışır. Sınırlı süreli kullan (sınav haftası).',
    icon: Icons.movie_outlined,
    domain: TemplateDomain.pomodoro,
    difficulty: TemplateDifficulty.beginner,
    duration: '3-5 saat',
    metadata: const {'study': '40-60', 'reward': 20, 'reward_type': 'media'},
    items: const [
      TemplateItem(name: '📚 40-60 dk çalışma', detail: 'Hiçbir distraction yok'),
      TemplateItem(name: '📺 20 dk anime/dizi', detail: '1 bölüm'),
      TemplateItem(name: 'Tekrar', detail: '3-5 cycle'),
    ],
  );

  // ════════════════════════════════════════════════════════════════════
  // ÇALIŞMA TEKNİKLERİ
  // ════════════════════════════════════════════════════════════════════

  static final _studyMethods = [
    _spacedRepetition,
    _activeRecall,
    _feynmanTechnique,
    _interleaving,
    _examPrep30Day,
  ];

  static final _spacedRepetition = PresetTemplate(
    id: 'spaced_repetition',
    title: 'Spaced Repetition (Aralıklı Tekrar)',
    subtitle: 'Anki/SuperMemo algoritması',
    description:
        'Bilgiyi tam unutmadan önce tekrar et. Algoritma: 1 gün → 3 gün → '
        '7 gün → 14 gün → 30 gün → 90 gün. Anki bunu otomatikleştirir.',
    rationale:
        'Ebbinghaus unutma eğrisi (1885): bilgi üstel hızda unutuluyor. '
        'Aralıklı tekrar = uzun süreli hafızaya transfer. Tıp öğrencileri '
        'arasında en yaygın yöntem (>%80 USMLE öğrencisi).',
    icon: Icons.repeat_outlined,
    domain: TemplateDomain.study,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Sürekli pratik',
    metadata: const {'intervals': [1, 3, 7, 14, 30, 90], 'tool': 'Anki'},
    items: const [
      TemplateItem(name: 'Gün 0 (öğren)', detail: 'İlk karşılaşma'),
      TemplateItem(name: 'Gün 1', detail: '1. tekrar'),
      TemplateItem(name: 'Gün 4', detail: '2. tekrar'),
      TemplateItem(name: 'Gün 11', detail: '3. tekrar'),
      TemplateItem(name: 'Gün 25', detail: '4. tekrar'),
      TemplateItem(name: 'Gün 55', detail: '5. tekrar (uzun vade)'),
    ],
  );

  static final _activeRecall = PresetTemplate(
    id: 'active_recall',
    title: 'Active Recall — Beyin Patlatma',
    subtitle: 'Pasif okuma yerine aktif geri çağırma',
    description:
        'Bölümü oku → kitabı kapat → yazılı/sözlü anlat → boşlukları '
        'kontrol et. Highlighting + tekrar okuma %10, recall %80 öğrenme '
        'verir.',
    rationale:
        'Roediger & Karpicke (Science 2008): testing-effect. Geri çağırma '
        'sinaptik bağları güçlendirir. Highlight \'ı bırak — aktif çağırma '
        'çok daha güçlü. Tıp öğrencisi pasifte 70 saatte yapılan, aktif '
        '20 saatte.',
    icon: Icons.psychology_alt_outlined,
    domain: TemplateDomain.study,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Her çalışma seansı',
    metadata: const {'method': 'recall', 'evidenceLevel': 'A'},
    items: const [
      TemplateItem(name: '1. Oku', detail: 'Bölüm/konu, normal hız'),
      TemplateItem(name: '2. Kapat', detail: 'Kitap/notlar uzakta'),
      TemplateItem(
        name: '3. Yaz veya anlat',
        detail: 'Hatırladığın her şey',
        note: 'Sesli daha iyi. Kimseye değil — kendine.',
      ),
      TemplateItem(name: '4. Kontrol', detail: 'Eksikleri belirle'),
      TemplateItem(name: '5. Tekrar oku', detail: 'Sadece eksik kısımlar'),
    ],
  );

  static final _feynmanTechnique = PresetTemplate(
    id: 'feynman',
    title: 'Feynman Tekniği',
    subtitle: 'Nobel\'li fizikçi · 4 adım',
    description:
        '1) Konuyu yaz · 2) Çocuğa anlatıyormuş gibi açıkla · 3) '
        'Boşlukları belirle · 4) Basitleştir + analoji ekle. Anlamadığını '
        'fark etmek için en güçlü test.',
    rationale:
        'Richard Feynman: "Eğer bir 6 yaşına anlatamıyorsan, gerçekten '
        'anlamamışsındır." Anlatım derin işlem (deep processing) '
        'gerektirir → bilgi uzun vadeye geçer.',
    icon: Icons.school_outlined,
    domain: TemplateDomain.study,
    difficulty: TemplateDifficulty.intermediate,
    duration: '30-60 dk/konu',
    metadata: const {'steps': 4, 'name': 'Feynman'},
    items: const [
      TemplateItem(name: '1. Konuyu yaz', detail: 'Boş kağıdın üstüne'),
      TemplateItem(
        name: '2. 6 yaşına anlat',
        detail: 'Jargon kullanma — basit kelimeler',
      ),
      TemplateItem(
        name: '3. Boşlukları gör',
        detail: 'Takıldığın yer = anlamadığın yer',
      ),
      TemplateItem(
        name: '4. Basitleştir + analoji',
        detail: 'Sokakta açıklayabilecek hale getir',
      ),
    ],
  );

  static final _interleaving = PresetTemplate(
    id: 'interleaving',
    title: 'Interleaving — Karışık Çalışma',
    subtitle: 'Blok çalışma yerine karıştır',
    description:
        '60 dk matematik → 60 dk fizik → 60 dk kimya. Aynı dersi blok '
        'çalışma yerine konuları karıştır.',
    rationale:
        'Rohrer & Pashler (2010): karışık çalışma blok çalışmadan %43 '
        'daha iyi uzun vade öğrenme. İlk başta zor hissettiriyor — sonuç '
        'beyne "kullanım" sinyali. Sporcular da set düzenini karıştırır.',
    icon: Icons.shuffle_outlined,
    domain: TemplateDomain.study,
    difficulty: TemplateDifficulty.intermediate,
    duration: 'Çoklu ders günleri',
    metadata: const {'evidenceLevel': 'A', 'method': 'interleaving'},
    items: const [
      TemplateItem(name: 'Blok 1 (60 dk)', detail: 'Ders A'),
      TemplateItem(name: 'Blok 2 (60 dk)', detail: 'Ders B (farklı konu)'),
      TemplateItem(name: 'Blok 3 (60 dk)', detail: 'Ders C'),
      TemplateItem(name: 'Blok 4 (60 dk)', detail: 'Ders A tekrar'),
    ],
  );

  static final _examPrep30Day = PresetTemplate(
    id: 'exam_prep_30',
    title: 'Sınav Hazırlık — 30 Günlük',
    subtitle: 'Sistematik strateji',
    description:
        '30 gün öncesinden başla. Gün 1-15: konu çalışma. Gün 16-25: '
        'aktif tekrar + soru çözme. Gün 26-30: deneme sınavları + zayıf '
        'noktalar.',
    rationale:
        'Cramming (tıkanırcasına çalışma) öğrenme değil unutma getirir. '
        '30 günlük plan spaced repetition + active recall + interleaving '
        'üçlüsünü kullanır. Uyku ve dinlenme şarttır.',
    icon: Icons.event_note_outlined,
    domain: TemplateDomain.study,
    difficulty: TemplateDifficulty.intermediate,
    duration: '30 gün',
    metadata: const {'phases': 3, 'totalDays': 30},
    items: const [
      TemplateItem(
        name: 'Faz 1: Gün 1-15',
        detail: 'Konu çalışma · 4-6 saat/gün',
        note: 'Feynman + Active Recall. Anki cards oluştur.',
      ),
      TemplateItem(
        name: 'Faz 2: Gün 16-25',
        detail: 'Soru çözme · 5-7 saat/gün',
        note: 'Önceki sınav soruları + tematik testler.',
      ),
      TemplateItem(
        name: 'Faz 3: Gün 26-29',
        detail: 'Deneme sınavları · 8 saat/gün',
        note: 'Gerçek sınav koşulları. Hata analizi.',
      ),
      TemplateItem(
        name: 'Gün 30',
        detail: 'Hafif tekrar · Erken uyku',
        note: 'Yeni konu YOK. Sadece güveni pekiştir.',
      ),
    ],
  );
}
