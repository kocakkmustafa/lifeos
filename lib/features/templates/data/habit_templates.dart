import 'package:flutter/material.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// Alışkanlık şablonları — bilinen alışkanlık çerçeveleri ve günlük rutinler.
///
/// Referanslar: James Clear (Atomic Habits), Hal Elrod (Miracle Morning),
/// Tim Ferriss morning routines, BJ Fogg (Tiny Habits), Cal Newport (Deep Work).
class HabitTemplates {
  static List<PresetTemplate> get all => [
        _atomicHabits,
        _miracleMorning,
        _seventyFiveHard,
        _tinyHabits,
        _deepWorkRoutine,
        _morningStack,
        _eveningStack,
        _digitalDetox,
      ];

  static final _atomicHabits = PresetTemplate(
    id: 'atomic_habits',
    title: 'Atomic Habits — Temel 4',
    subtitle: 'James Clear · %1 günlük gelişim',
    description:
        'Her gün küçük %1 iyileştirme. 4 temel alışkanlık: hareket, '
        'beslenme, öğrenme, derin ilişki. Her biri 2 dakikada başlatılabilir.',
    rationale:
        'Habit stacking + 2-dakika kuralı: yeni alışkanlık önceki '
        'alışkanlığa bağlanırsa süreklilik 3× artar. Küçük başlamak '
        'irade gerektirmiyor → otomatik tetikleyici.',
    icon: Icons.eco_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: '90 gün',
    metadata: const {'framework': 'atomic_habits', 'author': 'James Clear'},
    items: const [
      TemplateItem(
        name: '1. Hareket',
        detail: '2 dk yürüyüş veya 10 push-up',
        note: 'Sabah ilk şey. Asıl iş hareketi başlatmak.',
      ),
      TemplateItem(
        name: '2. Beslenme',
        detail: '1 bardak su · 1 meyve/sebze',
        note: 'İlk besin kalitesini belirler. Tetikleyici: kahve makinesi.',
      ),
      TemplateItem(
        name: '3. Öğrenme',
        detail: '5 sayfa okuma',
        note: 'Aynı yer, aynı saat. Tetikleyici: işten sonra koltuğa otur.',
      ),
      TemplateItem(
        name: '4. İlişki',
        detail: '5 dk eşle/aileyle konuşma',
        note: 'Telefonsuz, kaliteli temas. Tetikleyici: akşam yemeği.',
      ),
    ],
  );

  static final _miracleMorning = PresetTemplate(
    id: 'miracle_morning',
    title: 'Miracle Morning (SAVERS)',
    subtitle: 'Hal Elrod · Sabah 60 dk rutini',
    description:
        '6 alışkanlık (SAVERS): Silence, Affirmations, Visualization, '
        'Exercise, Reading, Scribing. Her biri 10 dk. Toplam 60 dk sabah.',
    rationale:
        'Erken kalkmak motivasyon değil sistem. 6 alışkanlık tetikleyici '
        'zinciri oluşturur — birini yapmak diğerini başlatır. '
        '2 milyondan fazla kişi uyguladı (kitap satışı).',
    icon: Icons.wb_sunny_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.intermediate,
    duration: '30 gün challenge',
    metadata: const {'framework': 'SAVERS', 'totalMinutes': 60},
    items: const [
      TemplateItem(name: 'S — Silence', detail: '10 dk meditasyon/sessizlik'),
      TemplateItem(name: 'A — Affirmations', detail: '10 dk olumlu beyanlar'),
      TemplateItem(name: 'V — Visualization', detail: '10 dk gün/hedef görselleştirme'),
      TemplateItem(name: 'E — Exercise', detail: '10 dk antrenman/yoga'),
      TemplateItem(name: 'R — Reading', detail: '10 dk gelişim kitabı'),
      TemplateItem(name: 'S — Scribing', detail: '10 dk günlük/yazı'),
    ],
  );

  static final _seventyFiveHard = PresetTemplate(
    id: '75_hard',
    title: '75 Hard Challenge',
    subtitle: 'Andy Frisella · Mental dayanıklılık',
    description:
        '75 gün boyunca her gün: 2× 45 dk antrenman (1 outdoor), diet, '
        '4L su, 10 sayfa nonfic okuma, progress foto. Tek gün kaçırırsan '
        'gün 1\'den başla.',
    rationale:
        'Mental dayanıklılık + disiplin çekirdek programı. Mağlubiyet '
        'kabul edilmiyor — sıfırlama mekanizması davranışı kemikleştiriyor. '
        '#75Hard topluluğu güçlü destek sağlıyor.',
    icon: Icons.local_fire_department_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.expert,
    duration: '75 gün (kesintisiz)',
    metadata: const {'restartOnSkip': true, 'difficulty': 'extreme'},
    items: const [
      TemplateItem(
        name: '1. İki antrenman',
        detail: '2× 45 dk · 1\'i mutlaka açık hava',
        note: 'En zoru. Sabah + akşam.',
      ),
      TemplateItem(
        name: '2. Bir diyet',
        detail: 'Seçtiğin diyete %100 sadakat',
        note: 'Alkol yok. Cheat yok.',
      ),
      TemplateItem(
        name: '3. 4L su',
        detail: 'Her gün',
        note: '1L kap kullan, gün boyunca yenile.',
      ),
      TemplateItem(
        name: '4. 10 sayfa kurgu-dışı',
        detail: 'Gelişim/iş kitabı',
        note: 'Sesli kitap sayılmaz.',
      ),
      TemplateItem(
        name: '5. Progress foto',
        detail: 'Her gün ayna selfie',
        note: 'Aynı pozisyon, aynı ışık.',
      ),
    ],
  );

  static final _tinyHabits = PresetTemplate(
    id: 'tiny_habits',
    title: 'Tiny Habits (BJ Fogg)',
    subtitle: 'Stanford davranış lab — ufak adımlar',
    description:
        'Her alışkanlığı ABSOLUTE minimum versiyona indir: "1 push-up", '
        '"1 sayfa", "1 dakika". Sonra zafer dansı (kutlama) yap.',
    rationale:
        'BJ Fogg davranış modeli: B = MAP (Behavior = Motivation × Ability × '
        'Prompt). Motivasyon dalgalı, prompt zayıf — sadece "ability"\'i '
        'maksimuma çıkar (= ufak adım). Kutlama dopamin → kalıcılık.',
    icon: Icons.water_drop_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: const {'framework': 'Fogg Behavior Model'},
    items: const [
      TemplateItem(
        name: 'Antrenman',
        detail: '2 push-up sabah tuvalet sonrası',
        note: 'Önce: "Tuvaletten çıkınca". Sonra: "1 push-up = zafer dansı"',
      ),
      TemplateItem(
        name: 'Okuma',
        detail: '1 paragraf yatağa girince',
        note: 'Kitap yastığın yanında. Çıkarmaya gerek yok.',
      ),
      TemplateItem(
        name: 'Diş ipi',
        detail: '1 diş için ipliği geçir',
        note: 'Her gün 1 diş. Yarın 2 diş istek olursa fazlası bonus.',
      ),
      TemplateItem(
        name: 'Su',
        detail: 'Kahveden önce 1 yudum',
        note: 'Kahve = trigger. Su bardağı kahve makinesi yanında.',
      ),
    ],
  );

  static final _deepWorkRoutine = PresetTemplate(
    id: 'deep_work',
    title: 'Deep Work Routine — Cal Newport',
    subtitle: 'Bilişsel ürün için zaman bloğu',
    description:
        '90 dk kesintisiz odak bloğu × 2-4 günde. Telefon başka oda, '
        'bildirim kapalı, tek görev. Aralarda 30 dk yürüyüş.',
    rationale:
        'Cal Newport (Georgetown CS profesörü): bilişsel ekonomide rekabet '
        'için derin iş şart. Ultradian rhythm: beyin 90 dk\'da en verimli, '
        'sonra mola gerekli. Bilgi işçileri günde 2-4 saat derin iş = '
        'üst seviye performans.',
    icon: Icons.psychology_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.advanced,
    duration: 'Çalışma günleri',
    metadata: const {'blockMinutes': 90, 'blocksPerDay': '2-4'},
    items: const [
      TemplateItem(
        name: 'Bloks 1: 09:00-10:30',
        detail: 'En zor görev',
        note: 'Cortisol peak\'i — bilişsel maksimum.',
      ),
      TemplateItem(
        name: 'Mola: 30 dk yürüyüş',
        detail: 'Açık hava + telefon yok',
        note: 'Default mode network → yaratıcılık.',
      ),
      TemplateItem(
        name: 'Bloks 2: 11:00-12:30',
        detail: 'İkinci yoğun görev',
        note: 'Hala yüksek bilişsel performans.',
      ),
      TemplateItem(
        name: 'Öğle: 12:30-14:00',
        detail: 'Yemek + dinlenme',
        note: 'Power nap (20 dk) ops.',
      ),
      TemplateItem(
        name: 'Bloks 3 (ops): 14:00-15:30',
        detail: 'Daha hafif derin iş',
        note: 'Yazı, planlama, e-posta toplu.',
      ),
    ],
  );

  static final _morningStack = PresetTemplate(
    id: 'morning_routine_60',
    title: 'Sabah Rutini — 60 dk minimal',
    subtitle: 'Pratik · sürdürülebilir',
    description:
        'Süper insan rutinlerine alternatif. 60 dakikada beden + zihin + '
        'plan. Hafta içi sürdürülebilir.',
    rationale:
        'Miracle Morning gibi yoğun rutinler %80 kişi 2 hafta sonra '
        'bırakıyor. Bu rutin 60 dk maksimum, sürdürülebilir + temel '
        'faydaları içerir.',
    icon: Icons.alarm_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: const {'totalMinutes': 60},
    items: const [
      TemplateItem(name: '06:30 Uyanış', detail: 'Alarm dışarıda — kalkmak için yürümeli'),
      TemplateItem(name: '06:35 Güneş ışığı', detail: '10 dk dışarı (Huberman protokolü)'),
      TemplateItem(name: '06:45 1 bardak su', detail: 'Sodyum + limon ops.'),
      TemplateItem(name: '06:50 Hareket', detail: '15 dk yoga/yürüyüş/mobility'),
      TemplateItem(name: '07:05 Duş + giyinme', detail: 'Soğuk duş ops. (Huberman)'),
      TemplateItem(name: '07:20 Kahvaltı', detail: 'Protein + lif ağırlıklı'),
      TemplateItem(name: '07:30 Günlük planlama', detail: '3 öncelik + 1 derin iş'),
    ],
  );

  static final _eveningStack = PresetTemplate(
    id: 'evening_routine_45',
    title: 'Akşam Rutini — Uyku Hazırlığı',
    subtitle: 'Matt Walker uyku hijyeni',
    description:
        'Yatmadan 90 dk önce başlayan rutin. Ekran azalır, ışık kısılır, '
        'sıcaklık düşer, zihin yavaşlar.',
    rationale:
        'Why We Sleep (Walker): mavi ışık melatoninin 50% bastırır. Sıcak '
        'duş cilt damarlarını genişletir → çekirdek vücut sıcaklığı düşer = '
        'uyku tetiklenir. Aynı uyku saati = sirkadyan ritim.',
    icon: Icons.bedtime_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.beginner,
    duration: 'Sürekli',
    metadata: const {'startBeforeBed': 90},
    items: const [
      TemplateItem(name: '21:30 Ekran kapansın', detail: 'Mavi ışık filtresi açık'),
      TemplateItem(name: '21:35 Sıcak duş', detail: 'Cilt damarları açılır'),
      TemplateItem(name: '21:50 Loş ışık', detail: 'Sadece kırmızı/sarı lamba'),
      TemplateItem(name: '22:00 Okuma', detail: 'Fiziksel kitap, kurgu tercih'),
      TemplateItem(name: '22:20 Şükran journal', detail: '3 madde gün için minnet'),
      TemplateItem(name: '22:30 Yatak', detail: 'Aynı saat her gece'),
    ],
  );

  static final _digitalDetox = PresetTemplate(
    id: 'digital_detox',
    title: 'Dijital Detoks — 7 Gün',
    subtitle: 'Sosyal medya bağımlılığı kırma',
    description:
        '7 gün boyunca sosyal medya yok. Bildirim minimize. Telefon başka '
        'oda. Çıktığında dopamin sıfırlanır.',
    rationale:
        'Cal Newport (Digital Minimalism): 30 gün önerse de 7 gün bile '
        'dopamin baseline sıfırlamak için yeterli. Anksiyete + odak %40 '
        'iyileşme raporlandı (Stanford studies).',
    icon: Icons.phone_disabled_outlined,
    domain: TemplateDomain.habit,
    difficulty: TemplateDifficulty.advanced,
    duration: '7 gün challenge',
    metadata: const {'social_media_block': true},
    items: const [
      TemplateItem(name: 'Gün 1', detail: 'Bütün sosyal app sil (geri yüklenebilir)'),
      TemplateItem(name: 'Gün 2-3', detail: 'En zor 48 saat. Sıkıntı normal.'),
      TemplateItem(name: 'Gün 4-5', detail: 'Odak ve uyku iyileşmeye başlar'),
      TemplateItem(name: 'Gün 6-7', detail: 'Net zihin. Bağımlılık kırıldı.'),
      TemplateItem(
        name: 'Sonrası',
        detail: 'Geri yüklerken kuralları belirle',
        note: 'Belirli saat aralığı, masaüstü hesabı, vs.',
      ),
    ],
  );
}
