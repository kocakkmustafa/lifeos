/// Tek kayıt defteri zarfı (LIFE-101a; Referans Kaydı §7).
///
/// Zarf (header) ile yük (payload) ayrıdır. Bu sınıf doğrulamaz; doğrulama
/// `registry_validator.dart` içindedir. Uygulamaya henüz bağlı değildir
/// (yazma kapısı LIFE-099'da).
library;

/// Sahipsiz eski veri göçte bu açık değere geçer (A-05). Boş metin geçersizdir.
const String kGuestOwnerRef = 'guest';

/// Kaydın kaynağı/kökeni.
enum RegistrySource {
  userStated,
  apiFetched,
  aiInferred,
  deterministic,
  sync;

  static RegistrySource? tryParse(String name) {
    for (final s in values) {
      if (s.name == name) return s;
    }
    return null;
  }
}

/// Zarf JSON'u okunamadı. [code]: `unknownEnvelopeField` | `malformedEnvelope`.
class EnvelopeFormatException implements Exception {
  final String code;
  final String message;
  const EnvelopeFormatException(this.code, this.message);

  @override
  String toString() => 'EnvelopeFormatException($code): $message';
}

class RegistryEnvelope {
  final String id;
  final String ownerRef;
  final String kind;
  final int kindVersion;

  /// UTC epoch ms: olayın olduğu an.
  final int occurredAt;

  /// UTC epoch ms: kaydın yazıldığı an (gelecekte olamaz).
  final int recordedAt;

  /// `YYYY-MM-DD`; `occurredAt` + [utcOffsetMinutes] ile tutarlı olmalı.
  final String localDay;

  /// Olay anındaki UTC ofseti (dakika). `localDay` doğrulaması için gerekir.
  final int utcOffsetMinutes;
  final RegistrySource source;
  final int revision;
  final int? deletedAt;

  /// LIFE-133 hazır alanları (arayüz orada): kullanıcıya görünür mü, hangi grup.
  final bool visible;
  final String? group;
  final Map<String, Object?> payload;

  const RegistryEnvelope({
    required this.id,
    required this.ownerRef,
    required this.kind,
    required this.kindVersion,
    required this.occurredAt,
    required this.recordedAt,
    required this.localDay,
    required this.utcOffsetMinutes,
    required this.source,
    required this.revision,
    required this.payload,
    this.deletedAt,
    this.visible = true,
    this.group,
  });

  /// `deletedAt`/`group` null'a döndürülemez (null = "değiştirme"); bunun için
  /// `clearDeletedAt` / `clearGroup` verilir.
  RegistryEnvelope copyWith({
    String? id,
    String? ownerRef,
    String? kind,
    int? kindVersion,
    int? occurredAt,
    int? recordedAt,
    String? localDay,
    int? utcOffsetMinutes,
    RegistrySource? source,
    int? revision,
    Map<String, Object?>? payload,
    int? deletedAt,
    bool? visible,
    String? group,
    bool clearDeletedAt = false,
    bool clearGroup = false,
  }) {
    return RegistryEnvelope(
      id: id ?? this.id,
      ownerRef: ownerRef ?? this.ownerRef,
      kind: kind ?? this.kind,
      kindVersion: kindVersion ?? this.kindVersion,
      occurredAt: occurredAt ?? this.occurredAt,
      recordedAt: recordedAt ?? this.recordedAt,
      localDay: localDay ?? this.localDay,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      source: source ?? this.source,
      revision: revision ?? this.revision,
      payload: payload ?? this.payload,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
      visible: visible ?? this.visible,
      group: clearGroup ? null : (group ?? this.group),
    );
  }

  /// JSON'dan zarf. TEK null kuralı: açık `null` = alan yok. `deletedAt`,
  /// `group`, `visible` (varsayılan true) yoksa/null ise varsayılana düşer;
  /// diğer zarf alanları yoksa/null ise [EnvelopeFormatException]. Zarf
  /// düzeyinde bilinmeyen alan ve yanlış tür de reddedilir. Değer doğrulaması
  /// (UUID, aralık, tür sözlüğü) `RegistryValidator`dadır.
  factory RegistryEnvelope.fromJson(Map<String, Object?> json) {
    for (final k in json.keys) {
      if (!_envelopeKeys.contains(k)) {
        throw EnvelopeFormatException(
          'unknownEnvelopeField',
          'bilinmeyen zarf alanı: $k',
        );
      }
    }
    T req<T>(String key) {
      final v = json[key];
      if (v is T) return v;
      throw EnvelopeFormatException(
        'malformedEnvelope',
        '$key eksik ya da yanlış tür',
      );
    }

    T? opt<T>(String key) {
      final v = json[key];
      if (v == null) return null;
      if (v is T) return v as T;
      throw EnvelopeFormatException('malformedEnvelope', '$key yanlış tür');
    }

    final source = RegistrySource.tryParse(req<String>('source'));
    if (source == null) {
      throw const EnvelopeFormatException(
        'malformedEnvelope',
        'source bilinmeyen değer',
      );
    }
    return RegistryEnvelope(
      id: req<String>('id'),
      ownerRef: req<String>('ownerRef'),
      kind: req<String>('kind'),
      kindVersion: req<int>('kindVersion'),
      occurredAt: req<int>('occurredAt'),
      recordedAt: req<int>('recordedAt'),
      localDay: req<String>('localDay'),
      utcOffsetMinutes: req<int>('utcOffsetMinutes'),
      source: source,
      revision: req<int>('revision'),
      deletedAt: opt<int>('deletedAt'),
      visible: opt<bool>('visible') ?? true,
      group: opt<String>('group'),
      payload: Map<String, Object?>.of(req<Map<String, Object?>>('payload')),
    );
  }

  static const Set<String> _envelopeKeys = {
    'id',
    'ownerRef',
    'kind',
    'kindVersion',
    'occurredAt',
    'recordedAt',
    'localDay',
    'utcOffsetMinutes',
    'source',
    'revision',
    'deletedAt',
    'visible',
    'group',
    'payload',
  };

  Map<String, Object?> toJson() => {
    'id': id,
    'ownerRef': ownerRef,
    'kind': kind,
    'kindVersion': kindVersion,
    'occurredAt': occurredAt,
    'recordedAt': recordedAt,
    'localDay': localDay,
    'utcOffsetMinutes': utcOffsetMinutes,
    'source': source.name,
    'revision': revision,
    'deletedAt': deletedAt,
    'visible': visible,
    'group': group,
    'payload': payload,
  };
}
