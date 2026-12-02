import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Hafıza hücresi metnini anlamsal indeks için vektöre çeviren TEK dikiş.
///
/// 2.0'da telefonda yapay zekâ modeli YOKTUR (LIFE-093; kurucu sözü K10: AI
/// yalnız API ile). Bugünkü tek uygulama [NoBrainEmbedder]dır ve boş liste
/// döner: çağıranlar indekslemeyi ve anlamsal kenar kurmayı sessizce atlar,
/// deterministik akış (mutabakat, hücre yazımı) etkilenmez. Canlı uygulamada
/// de eskiden hep böyleydi (cihaz modeli hiç bağlanmamıştı).
///
/// Bulut gömme gelirse (LIFE-103a) bu arayüzün arkasına bağlanır ve metin
/// paylaşım rızasıyla geçer; bu dosyadaki sağlayıcı o zaman değiştirilir.
abstract interface class BrainEmbedder {
  /// [text] için vektör; hazır değilse boş liste (hata fırlatmaz).
  Future<List<double>> embed(String text);
}

/// Gömme yokken güvenli boş uygulama.
class NoBrainEmbedder implements BrainEmbedder {
  const NoBrainEmbedder();

  @override
  Future<List<double>> embed(String text) async => const [];
}

final brainEmbedderProvider = Provider<BrainEmbedder>(
  (ref) => const NoBrainEmbedder(),
);
