/// Sürümlü tür sözlüğü: 9 çekirdek tip (LIFE-101a; Referans Kaydı §7).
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

  /// Any JSON value, kept exactly as it is stored (version 3, L2-230): a list,
  /// a nested object, or a field that two forms of one kind store differently.
  any,
}

class PayloadField {
  final String name;
  final PayloadFieldType type;
  final bool required;

  /// Means something on this phone only: a file path, a handle, an id the
  /// device gave. It is never sent, never taken from another phone and never
  /// lost when versions meet ([kLocalFields]).
  final bool local;

  const PayloadField(
    this.name,
    this.type, {
    this.required = true,
    this.local = false,
  });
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

/// A choice of the person (L2-229): `key` and the value as it is stored. Not
/// shown as a record.
const String kKindSetting = 'setting';

/// Movement yük yönleri.
const Set<String> kMovementDirections = {'in', 'out'};

/// Asset v2 `assetClass` kapalı kümesi: kaydın hangi eski kaynaktan geldiği
/// (L2-047 6.1.11; kopya kaynaktan yazar, değerden çıkarmaz).
const Set<String> kAssetClasses = {'financial', 'physical', 'snapshot'};

const PayloadFieldType _t = PayloadFieldType.text;
const PayloadFieldType _i = PayloadFieldType.integer;
const PayloadFieldType _n = PayloadFieldType.number;
const PayloadFieldType _b = PayloadFieldType.boolean;
const PayloadFieldType _a = PayloadFieldType.any;

/// Çekirdek tür sözlüğü (kind → sürüm → spec). Sürüm 2 (L2-047) eklemedir:
/// sürüm 1 aynen kalır ve geçerli kayıtları geçerli kalır. Sürüm 2 yalnız
/// eski Drift kaynaklarının taşıdığı alanları ekler (sözleşme L2-045 §6.4);
/// sürüm 1'in zorunlu alanları sürüm 2'de isteğe bağlıdır, metinler `text`.
///
/// Version 3 (event, measurement, movement, intent), memory 2 and setting 1
/// (L2-229 section 5, L2-230) add the fields of the stores that are not moved
/// yet; every field of the version before keeps its name. No writer uses them
/// before its stores move.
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
    3: KindSpec(
      kind: kKindEvent,
      version: 3,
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
        PayloadField('habitId', _t, required: false),
        PayloadField('count', _i, required: false),
        PayloadField('notes', _t, required: false),
        PayloadField('from', _t, required: false),
        PayloadField('to', _t, required: false),
        PayloadField('type', _a, required: false),
        PayloadField('programName', _t, required: false),
        PayloadField('sessionName', _t, required: false),
        PayloadField('sets', _a, required: false),
        PayloadField('avgHeartRate', _i, required: false),
        PayloadField('maxHeartRate', _i, required: false),
        PayloadField('hrZoneMinutes', _a, required: false),
        PayloadField('caloriesBurned', _i, required: false),
        PayloadField('hasInjuryFlag', _b, required: false),
        PayloadField('injuryNotes', _t, required: false),
        PayloadField('source', _a, required: false),
        PayloadField('activityName', _t, required: false),
        PayloadField('distanceKm', _n, required: false),
        PayloadField('zoneMinutes', _a, required: false),
        PayloadField('mealType', _a, required: false),
        PayloadField('mealName', _t, required: false),
        PayloadField('mealTime', _t, required: false),
        PayloadField('calories', _a, required: false),
        PayloadField('proteinG', _n, required: false),
        PayloadField('carbsG', _n, required: false),
        PayloadField('fatG', _n, required: false),
        PayloadField('fiberG', _n, required: false),
        PayloadField('sodiumMg', _n, required: false),
        PayloadField('potassiumMg', _n, required: false),
        PayloadField('magnesiumMg', _n, required: false),
        PayloadField('omega3G', _n, required: false),
        PayloadField('ironMg', _n, required: false),
        PayloadField('vitB12Mcg', _n, required: false),
        PayloadField('vitDIu', _n, required: false),
        PayloadField('zincMg', _n, required: false),
        PayloadField('glycemicLoad', _n, required: false),
        PayloadField('waterMl', _i, required: false),
        PayloadField('barcode', _t, required: false),
        PayloadField('foodItemId', _t, required: false),
        PayloadField('foodName', _t, required: false),
        PayloadField('portionGrams', _n, required: false),
        PayloadField('medicineId', _t, required: false),
        PayloadField('name', _t, required: false),
        PayloadField('dosage', _t, required: false),
        PayloadField('scheduledTime', _t, required: false),
        PayloadField('isTaken', _b, required: false),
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
    3: KindSpec(
      kind: kKindMeasurement,
      version: 3,
      userVisible: true,
      visibleGroup: kVisibleGroupDaily,
      fields: [
        PayloadField('metric', PayloadFieldType.string, required: false),
        PayloadField('unit', _t, required: false),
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
        PayloadField('metricKey', _t, required: false),
        PayloadField('timestamp', _t, required: false),
        PayloadField('source', _a, required: false),
        PayloadField('chestCm', _n, required: false),
        PayloadField('waistCm', _n, required: false),
        PayloadField('hipsCm', _n, required: false),
        PayloadField('leftArmCm', _n, required: false),
        PayloadField('rightArmCm', _n, required: false),
        PayloadField('leftThighCm', _n, required: false),
        PayloadField('rightThighCm', _n, required: false),
        PayloadField('leftCalfCm', _n, required: false),
        PayloadField('rightCalfCm', _n, required: false),
        PayloadField('neckCm', _n, required: false),
        PayloadField('shouldersCm', _n, required: false),
        PayloadField('category', _a, required: false),
        PayloadField('labName', _t, required: false),
        PayloadField('markers', _a, required: false),
        PayloadField('notes', _t, required: false),
        PayloadField('mood', _a, required: false),
        PayloadField('anxietyScore', _i, required: false),
        PayloadField('burnoutScore', _i, required: false),
        PayloadField('mentalClarity', _i, required: false),
        PayloadField('deepWorkHours', _n, required: false),
        PayloadField('screenTimeHours', _n, required: false),
        PayloadField('breathworkMinutes', _i, required: false),
        PayloadField('energy', _a, required: false),
        PayloadField('anxiety', _a, required: false),
        PayloadField('factors', _a, required: false),
        PayloadField('note', _t, required: false),
        PayloadField('gratitude', _t, required: false),
        PayloadField('instrument', _t, required: false),
        PayloadField('responses', _a, required: false),
        PayloadField('scores', _a, required: false),
        PayloadField('totalScore', _a, required: false),
        PayloadField('week', _t, required: false),
        PayloadField('alignmentScore', _n, required: false),
        PayloadField('score', _a, required: false),
        PayloadField('text', _t, required: false),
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
    3: KindSpec(
      kind: kKindMovement,
      version: 3,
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
        PayloadField('targetAssetId', _t, required: false),
        PayloadField('source', _t, required: false),
        PayloadField('sourceRowKey', _t, required: false),
        PayloadField('subscriptionId', _t, required: false),
        PayloadField('dueDay', _t, required: false),
        // `day` or `movements`: an entry of an old build that stood in only
        // one of the two lists, and is shown in that one alone.
        PayloadField('onlyIn', _t, required: false),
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
    2: KindSpec(
      kind: kKindMemory,
      version: 2,
      userVisible: true,
      visibleGroup: kVisibleGroupDaily,
      fields: [
        PayloadField('text', _t, required: false),
        PayloadField('relatedIds', PayloadFieldType.uuidList, required: false),
        PayloadField('title', _t, required: false),
        PayloadField('content', _t, required: false),
        PayloadField('mood', _a, required: false),
        PayloadField('sentiment', _t, required: false),
        PayloadField('tags', _a, required: false),
        PayloadField('extractedItems', _a, required: false),
        PayloadField('line', _i, required: false),
        PayloadField('name', _t, required: false),
        PayloadField('isRole', _b, required: false),
        PayloadField('mentions', _a, required: false),
        PayloadField('category', _t, required: false),
        PayloadField('confidence', _n, required: false),
        PayloadField('derivedKey', _t, required: false),
        PayloadField('sourceRefs', _a, required: false),
        PayloadField('sensitive', _t, required: false),
        PayloadField('lagDays', _i, required: false),
        PayloadField('positive', _b, required: false),
        PayloadField('rejectionMarker', _b, required: false),
        PayloadField('pending', _b, required: false),
        PayloadField('unsupported', _b, required: false),
        PayloadField('cellKind', _t, required: false),
        PayloadField('label', _t, required: false),
        PayloadField('value', _a, required: false),
        PayloadField('data', _a, required: false),
        PayloadField('type', _a, required: false),
        PayloadField('description', _t, required: false),
        PayloadField('mimeType', _t, required: false),
        PayloadField('fileSizeBytes', _i, required: false),
        PayloadField('encryptedFilePath', _t, required: false, local: true),
        PayloadField('updatedAt', _i, required: false),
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
    3: KindSpec(
      kind: kKindIntent,
      version: 3,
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
        PayloadField('name', _t, required: false),
        PayloadField('type', _a, required: false),
        PayloadField('endDate', _t, required: false),
        PayloadField('platform', _t, required: false),
        PayloadField('progressPct', _n, required: false),
        PayloadField('certificateUrl', _t, required: false),
        PayloadField('courseId', _t, required: false),
        PayloadField('scheduledDay', _t, required: false),
        PayloadField('plannedMinutes', _i, required: false),
        PayloadField('trackerId', _t, required: false),
        PayloadField('dueDateTime', _t, required: false),
        PayloadField('priority', _a, required: false),
        PayloadField('estimatedMinutes', _i, required: false),
        PayloadField('completedAt', _t, required: false),
        PayloadField('targetProgress', _n, required: false),
        PayloadField('isRecurring', _b, required: false),
        PayloadField('goal', _a, required: false),
        PayloadField('provider', _t, required: false),
        PayloadField('link', _t, required: false),
        PayloadField('notes', _t, required: false),
        PayloadField('deadlineDate', _t, required: false),
        PayloadField('weeklyTargetMinutes', _i, required: false),
        PayloadField('monthlyTargetMinutes', _i, required: false),
        PayloadField('yearlyTargetMinutes', _i, required: false),
        PayloadField('minimumDailyMinutesForStreak', _i, required: false),
        PayloadField('isActive', _b, required: false),
        PayloadField('colorTag', _a, required: false),
        PayloadField('scheduleTemplateId', _t, required: false),
        PayloadField('metadata', _a, required: false),
        PayloadField('archivedAt', _t, required: false),
        PayloadField('date', _t, required: false),
        PayloadField('focusMode', _a, required: false),
        PayloadField('timeBudgetMinutes', _i, required: false),
        PayloadField('items', _a, required: false),
        PayloadField('days', _a, required: false),
        PayloadField('cycleId', _t, required: false),
        PayloadField('isCompleted', _b, required: false),
        PayloadField('objectiveId', _t, required: false),
        PayloadField('targetValue', _n, required: false),
        PayloadField('currentValue', _n, required: false),
        PayloadField('score', _n, required: false),
        PayloadField('unit', _t, required: false),
        PayloadField('healthCheck', _a, required: false),
        PayloadField('metricLinks', _a, required: false),
        PayloadField('vision', _t, required: false),
        PayloadField('goals', _a, required: false),
        PayloadField('icon', _t, required: false),
        PayloadField('color', _t, required: false),
        PayloadField('targetCount', _i, required: false),
        PayloadField('weeklyTarget', _i, required: false),
        PayloadField('stackedAfter', _t, required: false),
        PayloadField('anchorBehavior', _t, required: false),
        PayloadField('tinyBehavior', _t, required: false),
        PayloadField('celebration', _t, required: false),
        PayloadField('dosage', _t, required: false),
        PayloadField('dose', _t, required: false),
        PayloadField('intakeTiming', _a, required: false),
        PayloadField('isCyclic', _b, required: false),
        PayloadField('cycleDaysOn', _i, required: false),
        PayloadField('cycleDaysOff', _i, required: false),
        PayloadField('scheduledTimes', _a, required: false),
        PayloadField('sideEffects', _a, required: false),
        PayloadField('effectivenessRating', _i, required: false),
        PayloadField('monthlyCost', _n, required: false),
        PayloadField('hour', _i, required: false),
        PayloadField('minute', _i, required: false),
        PayloadField('weekdays', _a, required: false),
        PayloadField('enabled', _b, required: false),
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
  kKindSetting: {
    1: KindSpec(
      kind: kKindSetting,
      version: 1,
      userVisible: false,
      visibleGroup: kVisibleGroupSystem,
      fields: [
        PayloadField('key', PayloadFieldType.string),
        PayloadField('value', _a, required: false),
      ],
    ),
  },
};

/// The names of every field that is [PayloadField.local]. The name decides, not
/// the kind: a form or version this app does not know keeps it here too.
final Set<String> kLocalFields = {
  for (final versions in kKindRegistry.values)
    for (final spec in versions.values)
      for (final f in spec.fields)
        if (f.local) f.name,
};

/// Tür + sürüm için spec; bilinmeyen tür ya da sürüm için null.
KindSpec? lookupKind(String kind, int version) => kKindRegistry[kind]?[version];
