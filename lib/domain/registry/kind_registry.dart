/// Sürümlü tür sözlüğü: 8 çekirdek tip (LIFE-101a; Referans Kaydı §7).
///
/// `const` ve saf Dart. Kaynak şema `assets/registry/kinds.schema.json`
/// (JSON Schema 2020-12); bu dosya onun Dart karşılığıdır, uyum testi ikisini
/// eşler. Rust doğrulayıcı sonraki dilimdir (LIFE-203/204) ve
/// `test/fixtures/registry/vectors.json` aynı vektörleri okur.
library;

/// Yük alanı değer türü. `string` boşluktan ibaret olamaz; `stringList`
/// elemanları boşluktan ibaret olamaz; `uuidList` elemanları UUID biçimindedir.
/// Şema dosyası: `assets/registry/kinds.schema.json` (uyum testi var).
enum PayloadFieldType { string, integer, number, boolean, stringList, uuidList }

class PayloadField {
  final String name;
  final PayloadFieldType type;
  final bool required;

  const PayloadField(this.name, this.type, {this.required = true});
}

/// Görünür grup kapalı kümesi (LIFE-133a, D10: kullanıcıya görünen sınıflama
/// az kalsın). `kVisibleGroupSystem` yalnız görünmeyen (sistem) türlerindir.
const String kVisibleGroupDaily = 'daily';
const String kVisibleGroupMoney = 'money';
const String kVisibleGroupSystem = 'system';
const Set<String> kVisibleGroups = {
  kVisibleGroupDaily,
  kVisibleGroupMoney,
  kVisibleGroupSystem,
};

/// Bir türün belirli bir sürümü: ad + sürüm + yük alanları.
///
/// `userVisible` ve `visibleGroup` TÜR başına hazır alandır (D10; arayüz sonraki
/// dilim). Kayıt başına `visible`/`group` zarf alanından ayrıdır, zarf değişmez.
class KindSpec {
  final String kind;
  final int version;
  final List<PayloadField> fields;
  final bool userVisible;
  final String visibleGroup;

  const KindSpec({
    required this.kind,
    required this.version,
    required this.fields,
    required this.userVisible,
    required this.visibleGroup,
  });

  Iterable<PayloadField> get requiredFields => fields.where((f) => f.required);

  PayloadField? field(String name) {
    for (final f in fields) {
      if (f.name == name) return f;
    }
    return null;
  }
}

const String kKindCaptureInput = 'capture_input';
const String kKindEvent = 'event';
const String kKindMeasurement = 'measurement';
const String kKindMovement = 'movement';
const String kKindAsset = 'asset';
const String kKindMemory = 'memory';
const String kKindIntent = 'intent';
const String kKindInference = 'inference';

/// Movement yük yönleri.
const Set<String> kMovementDirections = {'in', 'out'};

/// Çekirdek tür sözlüğü (kind → sürüm → spec). Şimdilik her tür sürüm 1.
const Map<String, Map<int, KindSpec>> kKindRegistry = {
  kKindCaptureInput: {
    1: KindSpec(
      kind: kKindCaptureInput,
      version: 1,
      userVisible: false,
      visibleGroup: kVisibleGroupSystem,
      fields: [
        PayloadField('rawText', PayloadFieldType.string),
        PayloadField('channel', PayloadFieldType.string),
      ],
    ),
  },
  kKindEvent: {
    1: KindSpec(
      kind: kKindEvent,
      version: 1,
      userVisible: true,
      visibleGroup: kVisibleGroupDaily,
      fields: [
        PayloadField('title', PayloadFieldType.string),
        PayloadField('durationMs', PayloadFieldType.integer, required: false),
      ],
    ),
  },
  kKindMeasurement: {
    // `value` yok ise `absent: true` olmalı (E18: bahsedilmedi ≠ olmadı).
    // `metric`, `kNarrativeKinds` anahtarlarıyla eşlenir (eşleme testi).
    1: KindSpec(
      kind: kKindMeasurement,
      version: 1,
      userVisible: true,
      visibleGroup: kVisibleGroupDaily,
      fields: [
        PayloadField('metric', PayloadFieldType.string),
        PayloadField('unit', PayloadFieldType.string),
        PayloadField('value', PayloadFieldType.number, required: false),
        PayloadField('absent', PayloadFieldType.boolean, required: false),
      ],
    ),
  },
  kKindMovement: {
    // Para zorunlu: amountMinor (> 0) + currency; yön `kMovementDirections`.
    1: KindSpec(
      kind: kKindMovement,
      version: 1,
      userVisible: true,
      visibleGroup: kVisibleGroupMoney,
      fields: [
        PayloadField('amountMinor', PayloadFieldType.integer),
        PayloadField('currency', PayloadFieldType.string),
        PayloadField('direction', PayloadFieldType.string),
        PayloadField('category', PayloadFieldType.string, required: false),
      ],
    ),
  },
  kKindAsset: {
    1: KindSpec(
      kind: kKindAsset,
      version: 1,
      userVisible: true,
      visibleGroup: kVisibleGroupMoney,
      fields: [
        PayloadField('name', PayloadFieldType.string),
        PayloadField('assetType', PayloadFieldType.string),
        PayloadField('amountMinor', PayloadFieldType.integer, required: false),
        PayloadField('currency', PayloadFieldType.string, required: false),
      ],
    ),
  },
  kKindMemory: {
    1: KindSpec(
      kind: kKindMemory,
      version: 1,
      userVisible: true,
      visibleGroup: kVisibleGroupDaily,
      fields: [
        PayloadField('text', PayloadFieldType.string),
        PayloadField('relatedIds', PayloadFieldType.uuidList, required: false),
      ],
    ),
  },
  kKindIntent: {
    1: KindSpec(
      kind: kKindIntent,
      version: 1,
      userVisible: true,
      visibleGroup: kVisibleGroupDaily,
      fields: [
        PayloadField('title', PayloadFieldType.string),
        PayloadField('status', PayloadFieldType.string),
      ],
    ),
  },
  kKindInference: {
    1: KindSpec(
      kind: kKindInference,
      version: 1,
      userVisible: false,
      visibleGroup: kVisibleGroupSystem,
      fields: [
        PayloadField('statement', PayloadFieldType.string),
        PayloadField('confidence', PayloadFieldType.number),
        PayloadField('basisIds', PayloadFieldType.uuidList),
      ],
    ),
  },
};

/// Tür + sürüm için spec; bilinmeyen tür ya da sürüm için null.
KindSpec? lookupKind(String kind, int version) => kKindRegistry[kind]?[version];
