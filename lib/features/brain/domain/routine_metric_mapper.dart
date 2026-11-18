/// Rutin → beyin-metrik eşlemesi (SAF Dart, deterministik, test-edilebilir).
///
/// Amaç: kullanıcının ELLE girdiği rutin tamamlamalarını ([RoutineLog]) beynin
/// anlayacağı **measurement** hücrelerine çevirmek için gereken iki saf kararı
/// tek yerde toplamak:
///   1. [routineDomainFromModule] — rutin modülü → [LifeDomain]
///   2. [routineMetricKind] — rutin adı/metadata → kararlı `kind` anahtarı
///
/// Tasarım: ad-temelli kanonik eşleme (su→water, uyku→sleep…) sayesinde aynı
/// kavram FARKLI kaynaklardan (rutin + Z-rapor) AYNI metrik serisine düşer →
/// alanlar-arası korelasyon motoru (BrainInsightService) onları hizalayabilir.
/// Eşleşmeyen adlar kararlı bir slug'a iner (her rutin kendi serisi olur).
///
/// SAF domain katmanı: yalnız dart:core + brain domain importu.
library;

import 'package:lifeos/features/brain/domain/cell.dart';

/// Rutin modül tipi (`health`/`life`/`education`/`finance`) → [LifeDomain].
/// Bilinmeyen/araç (`vehicle` modül tipi yok; şablonlar onu `life`'a eşler) →
/// [LifeDomain.life] (güvenli varsayılan).
LifeDomain routineDomainFromModule(String moduleType) {
  switch (moduleType.trim().toLowerCase()) {
    case 'health':
      return LifeDomain.health;
    case 'finance':
      return LifeDomain.finance;
    case 'education':
      return LifeDomain.education;
    case 'vehicle':
      return LifeDomain.vehicle;
    case 'life':
    default:
      return LifeDomain.life;
  }
}

/// Rutin → kararlı `kind` anahtarı.
///
/// Öncelik: (1) metadata'da açık `metricKind` varsa onu kullan; (2) ad anahtar
/// kelimelerinden kanonik metrik ([_canonicalKindFromName]); (3) ikisi de yoksa
/// addan türeyen kararlı slug (`routine_<slug>`) → her rutin kendi serisi.
///
/// Kanonik eşleme, rutin verisini Z-rapor metrikleriyle AYNI seriye getirir
/// (örn. "Su iç" rutini + Z-raporda "2L" → ikisi de `water`).
String routineMetricKind(String name, Map<String, Object?> metadata) {
  final explicit = metadata['metricKind'];
  if (explicit is String && explicit.trim().isNotEmpty) {
    return explicit.trim();
  }
  final canon = _canonicalKindFromName(name);
  if (canon != null) return canon;
  final slug = _slug(name);
  return slug.isEmpty ? 'routine' : 'routine_$slug';
}

/// Yaygın rutin adlarını (TR+EN) kanonik metrik anahtarlarına eşler. Eşleşme
/// yoksa null. Anahtar kelime İÇERME mantığı (büyük/küçük + Türkçe-fold sonrası).
String? _canonicalKindFromName(String name) {
  final n = _fold(name);
  // Sıra ÖNEMLİ: daha özgül anahtarlar önce (ör. "ekran" → screen_time).
  const groups = <String, List<String>>{
    'water': ['su ', 'su i', 'hidrasyon', 'water', 'hydrat'],
    'sleep': ['uyku', 'uy ', 'erken yat', 'sleep', 'yat '],
    'steps': ['adim', 'yuru', 'step', 'walk', '10k', 'yuruyus'],
    'workout': [
      'antren',
      'egzersiz',
      'spor',
      'workout',
      'gym',
      'fitness',
      'kardiyo',
      'cardio',
      'kos',
      'agirlik',
      'weight train',
    ],
    'meditation': [
      'meditasyon',
      'nefes',
      'breath',
      'mindfulness',
      'farkindalik',
    ],
    'caffeine': ['kahve', 'kafein', 'caffeine', 'coffee', 'cay '],
    'weight': ['kilo', 'tarti', 'body weight', 'vucut agirligi'],
    'reading': ['kitap', 'oku', 'read', 'study', 'ders calis'],
    'screen_time': ['ekran', 'screen', 'telefon suresi'],
    'gratitude': ['sukran', 'gratitude', 'minnet'],
    'mood': ['ruh hali', 'mood', 'mutluluk'],
  };
  for (final entry in groups.entries) {
    for (final kw in entry.value) {
      if (n.contains(kw)) return entry.key;
    }
  }
  return null;
}

/// Türkçe-fold + küçült: aksanları sadeleştirir (ç→c, ğ→g, ı→i, ö→o, ş→s, ü→u).
String _fold(String s) {
  final lower = s.toLowerCase();
  const map = {
    'ç': 'c',
    'ğ': 'g',
    'ı': 'i',
    'i̇': 'i',
    'ö': 'o',
    'ş': 's',
    'ü': 'u',
    'â': 'a',
    'î': 'i',
    'û': 'u',
  };
  final b = StringBuffer();
  for (final ch in lower.split('')) {
    b.write(map[ch] ?? ch);
  }
  return b.toString();
}

/// Addan kararlı slug: fold → alfasayısal-dışı `_` → kenar `_` kırp.
String _slug(String name) {
  final folded = _fold(name);
  final buf = StringBuffer();
  for (final ch in folded.split('')) {
    final isAlnum =
        (ch.codeUnitAt(0) >= 97 && ch.codeUnitAt(0) <= 122) ||
        (ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57);
    buf.write(isAlnum ? ch : '_');
  }
  // Çoklu `_` sadeleştir + kenarları kırp.
  return buf.toString().split('_').where((p) => p.isNotEmpty).join('_');
}
