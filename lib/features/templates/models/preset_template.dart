import 'package:flutter/material.dart';

/// Tüm "hazır şablon" kütüphanelerinin paylaşılan modeli.
///
/// Bu, kullanıcının hızlı seçim yapabileceği önceden tanımlı paketleri
/// (antrenman programları, beslenme planları, alışkanlık şablonları, vb.)
/// temsil eder.
class PresetTemplate {
  final String id;
  final String title;
  final String subtitle; // Tek satır özet
  final String description; // Uzun açıklama
  final String rationale; // "Neden bu öneriliyor" — bilimsel/pratik gerekçe
  final IconData icon;
  final TemplateDomain domain;
  final TemplateDifficulty difficulty;
  final String? duration; // "6 hafta", "30 dakika/gün", vb.
  final List<TemplateItem>
  items; // İçindeki öğeler (egzersizler, yemekler, vb.)
  final Map<String, dynamic> metadata; // Domain-specific ek alanlar

  /// İsteğe bağlı bilimsel dayanak kartı — kanıt seviyesi, gerçek kaynaklar,
  /// metodolojik sınırlar ve güvenlik uyarıları. Null ise bu şablon için
  /// henüz yapılandırılmış kanıt eklenmemiştir (mevcut kurucular kırılmaz).
  final EvidenceCard? evidence;

  const PresetTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.rationale,
    required this.icon,
    required this.domain,
    this.difficulty = TemplateDifficulty.beginner,
    this.duration,
    this.items = const [],
    this.metadata = const {},
    this.evidence,
  });
}

/// Bir şablonun içindeki tek bir öğe (örn. tek bir egzersiz, tek bir yemek).
class TemplateItem {
  final String name;
  final String? detail; // "4 set × 12 tekrar", "200 kcal", vb.
  final String? note; // İpucu, form notları, vb.
  final IconData? icon;
  final Map<String, dynamic> data;

  const TemplateItem({
    required this.name,
    this.detail,
    this.note,
    this.icon,
    this.data = const {},
  });
}

/// Şablon kategorileri.
enum TemplateDomain {
  workout('Antrenman', Icons.fitness_center),
  cardio('Kardiyo & Koşu', Icons.directions_run),
  nutrition('Beslenme', Icons.restaurant_menu),
  supplement('İlaç & Supplement', Icons.medication),
  habit('Alışkanlık', Icons.task_alt),
  meditation('Meditasyon', Icons.self_improvement),
  breathing('Nefes Egzersizi', Icons.air),
  study('Çalışma Tekniği', Icons.menu_book),
  pomodoro('Pomodoro Varyantı', Icons.timer),
  goal('Hedef Çerçevesi', Icons.flag_outlined),
  budget('Bütçe Sistemi', Icons.savings_outlined),
  investment('Yatırım Stratejisi', Icons.show_chart),
  debt('Borç Ödeme', Icons.payments_outlined),
  vehicle('Araç Bakımı', Icons.car_repair),
  gratitude('Şükran & Journal', Icons.menu_book_outlined);

  final String label;
  final IconData icon;
  const TemplateDomain(this.label, this.icon);
}

/// Şablon zorluk seviyesi.
enum TemplateDifficulty {
  beginner('Başlangıç', Color(0xFF6B8E5A)),
  intermediate('Orta', Color(0xFFB88A3E)),
  advanced('İleri', Color(0xFFC86B3C)),
  expert('Uzman', Color(0xFFA84A3A));

  final String label;
  final Color color;
  const TemplateDifficulty(this.label, this.color);
}

/// Bir önerinin dayandığı bilimsel kanıtın gücü — en güçlüden en zayıfa.
///
/// Amaç kullanıcıyı dürüstçe bilgilendirmek: zayıf kanıt asla güçlü gibi
/// gösterilmez. UI rozet rengi de bu seviyeye göre belirlenir.
enum EvidenceLevel {
  metaAnalysis(
    'Meta-Analiz',
    'En güçlü kanıt — çok sayıda çalışmanın istatistiksel sentezi',
  ),
  systematicReview(
    'Sistematik Derleme',
    'Güçlü kanıt — metodolojik literatür derlemesi',
  ),
  rct('RKÇ', 'Randomize kontrollü çalışma — nedensellik için güçlü'),
  cohort(
    'Gözlemsel',
    'Kohort / korelasyonel — ilişki var, nedensellik sınırlı',
  ),
  expertConsensus('Uzman Konsensüsü', 'Kılavuz veya otorite görüşü'),
  preliminary(
    'Ön / Mekanistik',
    'Sınırlı, dolaylı veya mekanistik kanıt — temkinli yaklaşın',
  );

  final String label;
  final String description;
  const EvidenceLevel(this.label, this.description);
}

/// Tek bir bilimsel kaynak / atıf.
class Citation {
  /// "Goyal M et al. (2014) — JAMA Internal Medicine" biçiminde kaynak.
  final String source;

  /// Bu kaynağın kısa bulgu özeti (opsiyonel).
  final String? finding;

  /// DOI / PubMed / yayın linki — dokununca dış tarayıcıda açılır (opsiyonel).
  final String? url;

  /// Bu spesifik kaynağın kanıt seviyesi.
  final EvidenceLevel level;

  const Citation({
    required this.source,
    required this.level,
    this.finding,
    this.url,
  });
}

/// Bir [PresetTemplate]'e iliştirilen yapılandırılmış bilimsel dayanak.
///
/// Serbest metin `rationale` alanının aksine bu kart; genel kanıt seviyesini,
/// gerçek kaynakları, metodolojik sınırları ([caveat]) ve güvenlik
/// uyarılarını ([safety]) ayrı ayrı taşır.
class EvidenceCard {
  /// Genel (en güçlü) kanıt seviyesi — başlık rozetinde gösterilir.
  final EvidenceLevel level;

  /// Bu öneriyi destekleyen kaynaklar.
  final List<Citation> citations;

  /// Metodolojik sınır / nüans ("küçük örneklem", "yalnızca erkeklerde" vb.).
  final String? caveat;

  /// Güvenlik uyarısı / kontrendikasyon — kırmızı vurguyla gösterilir.
  final String? safety;

  const EvidenceCard({
    required this.level,
    this.citations = const [],
    this.caveat,
    this.safety,
  });
}
