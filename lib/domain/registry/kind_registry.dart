/// Sürümlü tür sözlüğü: 8 çekirdek tip (LIFE-101a; Referans Kaydı §7).
///
/// `const` ve saf Dart. Kaynak şema `assets/registry/kinds.schema.json`
/// (JSON Schema 2020-12); bu dosya onun Dart karşılığıdır, uyum testi ikisini
/// eşler. Rust doğrulayıcı sonraki dilimdir (LIFE-203/204) ve
/// `test/fixtures/registry/vectors.json` aynı vektörleri okur.
library;

/// Yük alanı değer türü. `string` boşluktan ibaret olamaz; `stringList`
/// elemanları boşluktan ibaret olamaz; `uuidList` elemanları UUID biçimindedir.
/// `text` (sürüm 2, L2-047): her metin, boş olan da; eski bir metin değeri
/// olduğu gibi taşınır. Şema dosyası: `assets/registry/kinds.schema.json`
/// (uyum testi var).
enum PayloadFieldType {
  string,
  integer,
  number,
  boolean,
  stringList,
  uuidList,
  text,
}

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

/// Asset v2 `assetClass` kapalı kümesi: kaydın hangi eski kaynaktan geldiği
/// (L2-047 6.1.11; kopya kaynaktan yazar, değerden çıkarmaz).
const Set<String> kAssetClasses = {'financial', 'physical', 'snapshot'};

const PayloadFieldType _t = PayloadFieldType.text;
const PayloadFieldType _i = PayloadFieldType.integer;
const PayloadFieldType _n = PayloadFieldType.number;
const PayloadFieldType _b = PayloadFieldType.boolean;

/// Çekirdek tür sözlüğü (kind → sürüm → spec). Sürüm 2 (L2-047) eklemedir:
/// sürüm 1 aynen kalır ve geçerli kayıtları geçerli kalır. Sürüm 2 yalnız
/// eski Drift kaynaklarının taşıdığı alanları ekler (sözleşme L2-045 §6.4);
/// sürüm 1'in zorunlu alanları sürüm 2'de isteğe bağlıdır, metinler `text`.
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
    2: KindSpec(
      kind: kKindEvent,
      version: 2,
      userVisible: true,
      visibleGroup: kVisibleGroupDaily,
      fields: [
        PayloadField('title', _t, required: false),
        PayloadField('durationMs', _i, required: false),
        PayloadField('durationMinutes', _i, required: false),
        PayloadField('courseId', _t, required: false),
        PayloadField('completed', _b, required: false),
        PayloadField('routineId', _t, required: false),
        PayloadField('skipped', _b, required: false),
        PayloadField('value', _n, required: false),
        PayloadField('note', _t, required: false),
        PayloadField('assetId', _t, required: false),
        PayloadField('maintenanceType', _t, required: false),
        PayloadField('amount', _n, required: false),
        PayloadField('odometerKm', _n, required: false),
        PayloadField('energyKwh', _n, required: false),
        PayloadField('financeTxId', _t, required: false),
        PayloadField('updatedAt', _i, required: false),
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
    2: KindSpec(
      kind: kKindMeasurement,
      version: 2,
      userVisible: true,
      visibleGroup: kVisibleGroupDaily,
      fields: [
        PayloadField('metric', PayloadFieldType.string, required: false),
        PayloadField('unit', PayloadFieldType.string, required: false),
        PayloadField('value', _n, required: false),
        PayloadField('absent', _b, required: false),
        PayloadField('caloriesConsumed', _i, required: false),
        PayloadField('protein', _i, required: false),
        PayloadField('carbs', _i, required: false),
        PayloadField('fats', _i, required: false),
        PayloadField('waterMl', _i, required: false),
        PayloadField('sleepHours', _n, required: false),
        PayloadField('workoutCompleted', _b, required: false),
        PayloadField('cardioMinutes', _i, required: false),
        PayloadField('stretchCompleted', _b, required: false),
        PayloadField('goalId', _t, required: false),
        PayloadField('progressPercent', _n, required: false),
        PayloadField('updatedAt', _i, required: false),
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
    2: KindSpec(
      kind: kKindMovement,
      version: 2,
      userVisible: true,
      visibleGroup: kVisibleGroupMoney,
      fields: [
        PayloadField('amountMinor', _i, required: false),
        PayloadField('currency', PayloadFieldType.string, required: false),
        PayloadField('direction', PayloadFieldType.string, required: false),
        PayloadField('category', _t, required: false),
        PayloadField('amount', _n, required: false),
        PayloadField('txType', _t, required: false),
        PayloadField('note', _t, required: false),
        PayloadField('updatedAt', _i, required: false),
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
    2: KindSpec(
      kind: kKindAsset,
      version: 2,
      userVisible: true,
      visibleGroup: kVisibleGroupMoney,
      fields: [
        PayloadField('assetClass', PayloadFieldType.string),
        PayloadField('name', _t, required: false),
        PayloadField('assetType', _t, required: false),
        PayloadField('amountMinor', _i, required: false),
        PayloadField('currency', _t, required: false),
        PayloadField('quantity', _n, required: false),
        PayloadField('avgPrice', _n, required: false),
        PayloadField('currentValueOverride', _n, required: false),
        PayloadField('totalValue', _n, required: false),
        PayloadField('dailyChange', _n, required: false),
        PayloadField('physicalKind', _t, required: false),
        PayloadField('purchaseDate', _t, required: false),
        PayloadField('purchaseCost', _n, required: false),
        PayloadField('warrantyUntil', _t, required: false),
        PayloadField('insuranceRenewal', _t, required: false),
        PayloadField('serialNo', _t, required: false),
        PayloadField('make', _t, required: false),
        PayloadField('model', _t, required: false),
        PayloadField('modelYear', _i, required: false),
        PayloadField('mileageKm', _n, required: false),
        PayloadField('fuelType', _t, required: false),
        PayloadField('updatedAt', _i, required: false),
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
    2: KindSpec(
      kind: kKindIntent,
      version: 2,
      userVisible: true,
      visibleGroup: kVisibleGroupDaily,
      fields: [
        PayloadField('title', _t, required: false),
        PayloadField('status', _t, required: false),
        PayloadField('horizon', _t, required: false),
        PayloadField('description', _t, required: false),
        PayloadField('targetDate', _t, required: false),
        PayloadField('linkedModule', _t, required: false),
        PayloadField('measurableTarget', _t, required: false),
        PayloadField('milestonesJson', _t, required: false),
        PayloadField('targetAmount', _n, required: false),
        PayloadField('currentAmount', _n, required: false),
        PayloadField('monthlyContribution', _n, required: false),
        PayloadField('currency', _t, required: false),
        PayloadField('category', _t, required: false),
        PayloadField('monthlyLimit', _n, required: false),
        PayloadField('amount', _n, required: false),
        PayloadField('period', _t, required: false),
        PayloadField('nextChargeDate', _t, required: false),
        PayloadField('subscriptionKind', _t, required: false),
        PayloadField('txType', _t, required: false),
        PayloadField('moduleType', _t, required: false),
        PayloadField('frequency', _t, required: false),
        PayloadField('frequencyType', _t, required: false),
        PayloadField('specificDaysJson', _t, required: false),
        PayloadField('critical', _b, required: false),
        PayloadField('streakType', _t, required: false),
        PayloadField('metadataJson', _t, required: false),
        PayloadField('assetId', _t, required: false),
        PayloadField('reminderKind', _t, required: false),
        PayloadField('dueDate', _t, required: false),
        PayloadField('dueMileageKm', _n, required: false),
        PayloadField('programId', _t, required: false),
        PayloadField('startDate', _t, required: false),
        PayloadField('completedDaysJson', _t, required: false),
        PayloadField('updatedAt', _i, required: false),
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
