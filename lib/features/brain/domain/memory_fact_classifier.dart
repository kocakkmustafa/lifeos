import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/brain/integrations/local_ai_service.dart';

/// v2 L-029(a) — AI Hafıza kaydının GERÇEK kategori + güven skoru.
///
/// Ekranın önizleme balonu her zaman sabit "%72 güvenle 'yaşam' kategorisi"
/// diyordu; gerçek yazım ise `confidence = 1.0, category = null` idi — yani
/// hiçbir kategorileme/skorlama çalışmıyordu, kullanıcıya var olmayan bir
/// yetenek gösteriliyordu.
///
/// Sınıflandırma **şema-bağlı** yapılır ([LocalAiService.extractStructured]):
/// v2 araştırmasının bulgusu, Gemma'nın yapılandırılmış çıkarımda güvenli,
/// serbest üretimde %79+ halüsinasyonlu olduğuydu. Model yoksa/çıktı
/// tanınmazsa **kategori verilmez** — uydurma yerine boşluk.
class MemoryFactClassification {
  const MemoryFactClassification({this.category, required this.confidence});

  /// Kanonik kategori anahtarı ([MemoryFactClassifier.categories]) ya da null
  /// (AI yok / emin değil).
  final String? category;

  /// 0..1. AI çalışmadıysa 1.0'dır: kullanıcının kendi beyanı kesindir,
  /// belirsiz olan yalnız KATEGORİDİR.
  final double confidence;
}

class MemoryFactClassifier {
  const MemoryFactClassifier(this._ai);

  final LocalAiService _ai;

  /// Kanonik kategori kümesi — modele enum olarak verilir, dönüşü buna göre
  /// doğrulanır. Serbest metin kategori KABUL EDİLMEZ.
  /// Denetim düzeltmesi: küme, AI Hafıza ekranının GERÇEKTEN bildiği
  /// kategorilerle birebir aynı olmalı. Eskiden 'work'/'relationships'
  /// üretiliyordu ama ekran onları tanımıyordu → kart "YAŞAM" yazıyor, hiçbir
  /// filtre çipi kaydı göstermiyordu; 'vehicle' çipi ise hep 0 kalıyordu.
  static const categories = <String>[
    'health',
    'finance',
    'education',
    'life',
    'vehicle',
  ];

  static const _schema = <String, Object?>{
    'type': 'object',
    'properties': {
      'category': {'type': 'string', 'enum': categories},
      'confidence': {'type': 'number'},
    },
    'required': ['category', 'confidence'],
  };

  /// [content] için kategori + güven üretir. AI hazır değilse ya da çıktı
  /// şemaya uymuyorsa kategorisiz (ama tam güvenli) sonuç döner.
  Future<MemoryFactClassification> classify(String content) async {
    final text = content.trim();
    if (text.isEmpty) return const MemoryFactClassification(confidence: 1.0);
    try {
      if (!await _ai.isAvailable()) {
        return const MemoryFactClassification(confidence: 1.0);
      }
      final out = await _ai.extractStructured(
        'Classify this personal memory fact into exactly one category from the '
        'allowed list and give your confidence between 0 and 1. '
        'Do not invent categories. Fact: "$text"',
        _schema,
      );
      final category = out['category'];
      if (category is! String || !categories.contains(category)) {
        return const MemoryFactClassification(confidence: 1.0);
      }
      final raw = out['confidence'];
      if (raw is! num || !raw.isFinite) {
        return const MemoryFactClassification(confidence: 1.0);
      }
      final conf = raw.toDouble().clamp(0.0, 1.0);
      return MemoryFactClassification(category: category, confidence: conf);
    } catch (_) {
      // Sınıflandırma başarısız → kayıt YİNE de yapılır, sadece kategorisiz.
      return const MemoryFactClassification(confidence: 1.0);
    }
  }
}

final memoryFactClassifierProvider = Provider<MemoryFactClassifier>(
  (ref) => MemoryFactClassifier(ref.watch(localAiServiceProvider)),
);

/// AI'ın kategorileme yapıp yapamayacağı — ekran, kullanıcıya ne vaat
/// edeceğine buna bakarak karar verir (sabit "%72" vaadi yerine).
final memoryClassifierAvailableProvider = FutureProvider<bool>(
  (ref) => ref.watch(localAiServiceProvider).isAvailable(),
);
