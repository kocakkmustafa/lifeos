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
  final List<TemplateItem> items; // İçindeki öğeler (egzersizler, yemekler, vb.)
  final Map<String, dynamic> metadata; // Domain-specific ek alanlar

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
