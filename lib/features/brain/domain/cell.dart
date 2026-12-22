/// LifeOS v2 "beyin" — PKG (kişisel bilgi grafiği) çekirdek alan modelleri.
///
/// SAF domain katmanı: hiçbir data/Drift/impl importu YOK (architecture_check
/// uyumlu). Beyin tamamen cihazda yaşar; bu modeller hücre (nöron) + kenar
/// (sinaps) yapısının değişmez temelidir.
library;

/// Yaşam alanları — merkez hücreye bağlı 5+ nokta (MVP'den önce artabilir).
enum LifeDomain { health, life, education, vehicle, finance }

/// Hücre aileleri (nöron tipleri).
enum CellFamily {
  /// Olay: bir şey oldu (antrenman yapıldı, ilaç alındı, işe gidildi).
  event,

  /// Ölçüm: sayısal değer (su, kalori, adım, kilo, hisse fiyatı).
  measurement,

  /// Varlık: kalıcı nesne (araç, hisse, hastalık, alerji, ilaç, hesap).
  entity,

  /// Kavram: soyut/etiket (ruh hali, "yalan söylemek", stres, konum).
  concept,

  /// Hedef: kısa/uzun vadeli amaç (somut veya soyut).
  goal,

  /// Çıkarım: AI veya deterministik motor tarafından türetilmiş içgörü.
  inference,
}

/// Kenar (sinaps) tipleri — beyindeki bağ katmanları.
enum EdgeType {
  /// Yapısal: şemadan gelen kesin bağ (rutin↔program↔kanıt).
  structural,

  /// Zamansal: aynı pencere/sıra (aynı gün olan, X'ten sonra Y).
  temporal,

  /// Anlamsal: embedding benzerliği ("yorgunluk" ↔ uyku rutini).
  semantic,

  /// AI-çıkarım: LLM önerdi (nedensellik adayı, açıklamalı).
  inferred,
}

/// Veri kökeni — her hücre/kenarda zorunlu. Güven ağırlığı + mutabakat
/// survivorship'i için authority sırası buradan türer.
enum Provenance {
  /// Kullanıcı elle beyan etti / onayladı (en yüksek yetki).
  userStated,

  /// Dış public API / barkod / etiket-OCR.
  apiFetched,

  /// Ses/foto/serbest-metin AI çıkarımı.
  aiInferred,

  /// Deterministik motor hesabı / cihaz-içi vizyon kaba tahmin (en düşük).
  deterministic,
}

/// Bir hücre = beyindeki tek bir bilgi nöronu.
class Cell {
  final String id;
  final CellFamily family;
  final LifeDomain domain;

  /// Makine-okur tür anahtarı: 'water_intake', 'workout', 'medication',
  /// 'investment_trade', 'allergy', 'abstract_goal'...
  final String kind;

  /// İnsan-okur kısa etiket.
  final String label;

  /// Yapılandırılmış yük (tür-özel alanlar).
  final Map<String, Object?> data;

  /// Olayın gerçekleştiği an (ölçümün/aksiyonun zamanı).
  final DateTime occurredAt;

  /// Bizim kaydettiğimiz an.
  final DateTime recordedAt;

  final Provenance provenance;

  /// 0..1 — düşük güvende AI teyit ister, UI'da gizlenebilir.
  final double confidence;

  const Cell({
    required this.id,
    required this.family,
    required this.domain,
    required this.kind,
    required this.label,
    required this.occurredAt,
    required this.recordedAt,
    required this.provenance,
    this.confidence = 1.0,
    this.data = const {},
  });

  /// Same cell under another id.
  Cell withId(String newId) => newId == id
      ? this
      : Cell(
          id: newId,
          family: family,
          domain: domain,
          kind: kind,
          label: label,
          occurredAt: occurredAt,
          recordedAt: recordedAt,
          provenance: provenance,
          confidence: confidence,
          data: data,
        );

  Cell copyWith({
    String? label,
    Map<String, Object?>? data,
    Provenance? provenance,
    double? confidence,
  }) {
    return Cell(
      id: id,
      family: family,
      domain: domain,
      kind: kind,
      label: label ?? this.label,
      occurredAt: occurredAt,
      recordedAt: recordedAt,
      provenance: provenance ?? this.provenance,
      confidence: confidence ?? this.confidence,
      data: data ?? this.data,
    );
  }
}

/// Bir kenar = iki hücre arasındaki bağ (sinaps). Yönlü (from→to).
class Edge {
  final String id;
  final String fromCellId;
  final String toCellId;
  final EdgeType type;

  /// İlişki gücü / benzerlik 0..1.
  final double weight;

  /// 0..1 — özellikle AI-çıkarım kenarlarında kritik.
  final double confidence;

  final Provenance provenance;

  /// AI-çıkarım kenarları için doğal-dil açıklama ("X'i yaptığın günler Y").
  final String? rationale;

  /// Geçerlilik penceresi (kenar zamanla geçersizleşebilir).
  final DateTime? validFrom;
  final DateTime? validTo;

  const Edge({
    required this.id,
    required this.fromCellId,
    required this.toCellId,
    required this.type,
    required this.provenance,
    this.weight = 1.0,
    this.confidence = 1.0,
    this.rationale,
    this.validFrom,
    this.validTo,
  });

  /// Same edge under other ids.
  Edge withIds({
    required String id,
    required String fromCellId,
    required String toCellId,
  }) => Edge(
    id: id,
    fromCellId: fromCellId,
    toCellId: toCellId,
    type: type,
    provenance: provenance,
    weight: weight,
    confidence: confidence,
    rationale: rationale,
    validFrom: validFrom,
    validTo: validTo,
  );
}
