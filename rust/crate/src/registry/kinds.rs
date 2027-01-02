//! Sürümlü tür sözlüğü: 9 çekirdek tür (Dart `kind_registry.dart` karşılığı).
//!
//! Tasarım seçimi: tablo ELLE yazılır (şemadan çalışma anında üretilmez).
//! Gerekçe: şema `pattern`/`oneOf` gibi JSON Schema özelliklerini taşır; bunları
//! yorumlamak bir şema motoru (regex vb. yeni bağımlılık) ister. Elle tablo
//! sıfır bağımlılıkla hızlıdır; uyumu `registry::tests` içindeki şema uyum testi
//! (`include_str!` ile `kinds.schema.json`) sınar, tablo şemadan ayrışırsa test düşer.

use std::collections::BTreeSet;
use std::sync::LazyLock;

/// Yük alanı değer türü (Dart `PayloadFieldType`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FieldType {
    Str,
    Integer,
    Number,
    Boolean,
    StringList,
    UuidList,
    /// Sürüm 2 (L2-047): her metin, boş olan da (Dart `PayloadFieldType.text`).
    Text,
    /// Sürüm 3 (L2-230): saklandığı gibi duran herhangi bir JSON değeri (Dart `PayloadFieldType.any`).
    Any,
}

#[derive(Debug, Clone, Copy)]
pub struct PayloadField {
    pub name: &'static str,
    pub ty: FieldType,
    pub required: bool,
    /// Means something on this phone only: a file path, a handle, an id the device gave
    /// ([`is_local_field`]).
    pub local: bool,
}

/// Görünür grup kapalı kümesi (LIFE-133a, D10; Dart `kVisibleGroups`).
/// `system` yalnız görünmeyen türlerindir.
pub const VISIBLE_GROUPS: &[&str] = &["daily", "money", "system"];

/// Tür başına hazır alanlar `user_visible` + `visible_group` (D10); kayıt başına
/// zarf alanı `visible`/`group`tan ayrıdır.
#[derive(Debug, Clone, Copy)]
pub struct KindSpec {
    pub kind: &'static str,
    pub version: i64,
    pub fields: &'static [PayloadField],
    pub user_visible: bool,
    pub visible_group: &'static str,
}

impl KindSpec {
    pub fn field(&self, name: &str) -> Option<&PayloadField> {
        self.fields.iter().find(|f| f.name == name)
    }
}

const fn req(name: &'static str, ty: FieldType) -> PayloadField {
    PayloadField {
        name,
        ty,
        required: true,
        local: false,
    }
}

const fn opt(name: &'static str, ty: FieldType) -> PayloadField {
    PayloadField {
        name,
        ty,
        required: false,
        local: false,
    }
}

/// An optional field that stays on this phone.
const fn own(name: &'static str, ty: FieldType) -> PayloadField {
    PayloadField {
        name,
        ty,
        required: false,
        local: true,
    }
}

pub const KIND_MOVEMENT: &str = "movement";
pub const KIND_MEASUREMENT: &str = "measurement";
pub const KIND_ASSET: &str = "asset";
pub const KIND_INFERENCE: &str = "inference";

/// Çekirdek tür sözlüğü. Sürüm 2 (L2-047) eklemedir: sürüm 1 aynen kalır;
/// sürüm 2 eski Drift kaynaklarının alanlarını taşır (Dart ile aynı tablo).
/// Sürüm 3, memory 2 ve setting 1 (L2-230) henüz taşınmamış depoların alanlarını ekler.
pub static KINDS: &[KindSpec] = &[
    KindSpec {
        kind: "capture_input",
        version: 1,
        user_visible: false,
        visible_group: "system",
        fields: &[
            req("rawText", FieldType::Str),
            req("channel", FieldType::Str),
        ],
    },
    KindSpec {
        kind: "event",
        version: 1,
        user_visible: true,
        visible_group: "daily",
        fields: &[
            req("title", FieldType::Str),
            opt("durationMs", FieldType::Integer),
        ],
    },
    KindSpec {
        kind: KIND_MEASUREMENT,
        version: 1,
        user_visible: true,
        visible_group: "daily",
        fields: &[
            req("metric", FieldType::Str),
            req("unit", FieldType::Str),
            opt("value", FieldType::Number),
            opt("absent", FieldType::Boolean),
        ],
    },
    KindSpec {
        kind: KIND_MOVEMENT,
        version: 1,
        user_visible: true,
        visible_group: "money",
        fields: &[
            req("amountMinor", FieldType::Integer),
            req("currency", FieldType::Str),
            req("direction", FieldType::Str),
            opt("category", FieldType::Str),
        ],
    },
    KindSpec {
        kind: KIND_ASSET,
        version: 1,
        user_visible: true,
        visible_group: "money",
        fields: &[
            req("name", FieldType::Str),
            req("assetType", FieldType::Str),
            opt("amountMinor", FieldType::Integer),
            opt("currency", FieldType::Str),
        ],
    },
    KindSpec {
        kind: "memory",
        version: 1,
        user_visible: true,
        visible_group: "daily",
        fields: &[
            req("text", FieldType::Str),
            opt("relatedIds", FieldType::UuidList),
        ],
    },
    KindSpec {
        kind: "intent",
        version: 1,
        user_visible: true,
        visible_group: "daily",
        fields: &[req("title", FieldType::Str), req("status", FieldType::Str)],
    },
    KindSpec {
        kind: KIND_INFERENCE,
        version: 1,
        user_visible: false,
        visible_group: "system",
        fields: &[
            req("statement", FieldType::Str),
            req("confidence", FieldType::Number),
            req("basisIds", FieldType::UuidList),
        ],
    },
    KindSpec {
        kind: "event",
        version: 2,
        user_visible: true,
        visible_group: "daily",
        fields: &[
            opt("title", FieldType::Text),
            opt("durationMs", FieldType::Integer),
            opt("durationMinutes", FieldType::Integer),
            opt("courseId", FieldType::Text),
            opt("completed", FieldType::Boolean),
            opt("routineId", FieldType::Text),
            opt("skipped", FieldType::Boolean),
            opt("value", FieldType::Number),
            opt("note", FieldType::Text),
            opt("assetId", FieldType::Text),
            opt("maintenanceType", FieldType::Text),
            opt("amount", FieldType::Number),
            opt("odometerKm", FieldType::Number),
            opt("energyKwh", FieldType::Number),
            opt("financeTxId", FieldType::Text),
            opt("updatedAt", FieldType::Integer),
        ],
    },
    KindSpec {
        kind: "measurement",
        version: 2,
        user_visible: true,
        visible_group: "daily",
        fields: &[
            opt("metric", FieldType::Str),
            opt("unit", FieldType::Str),
            opt("value", FieldType::Number),
            opt("absent", FieldType::Boolean),
            opt("caloriesConsumed", FieldType::Integer),
            opt("protein", FieldType::Integer),
            opt("carbs", FieldType::Integer),
            opt("fats", FieldType::Integer),
            opt("waterMl", FieldType::Integer),
            opt("sleepHours", FieldType::Number),
            opt("workoutCompleted", FieldType::Boolean),
            opt("cardioMinutes", FieldType::Integer),
            opt("stretchCompleted", FieldType::Boolean),
            opt("goalId", FieldType::Text),
            opt("progressPercent", FieldType::Number),
            opt("updatedAt", FieldType::Integer),
        ],
    },
    KindSpec {
        kind: "movement",
        version: 2,
        user_visible: true,
        visible_group: "money",
        fields: &[
            opt("amountMinor", FieldType::Integer),
            opt("currency", FieldType::Str),
            opt("direction", FieldType::Str),
            opt("category", FieldType::Text),
            opt("amount", FieldType::Number),
            opt("txType", FieldType::Text),
            opt("note", FieldType::Text),
            opt("updatedAt", FieldType::Integer),
        ],
    },
    KindSpec {
        kind: "asset",
        version: 2,
        user_visible: true,
        visible_group: "money",
        fields: &[
            req("assetClass", FieldType::Str),
            opt("name", FieldType::Text),
            opt("assetType", FieldType::Text),
            opt("amountMinor", FieldType::Integer),
            opt("currency", FieldType::Text),
            opt("quantity", FieldType::Number),
            opt("avgPrice", FieldType::Number),
            opt("currentValueOverride", FieldType::Number),
            opt("totalValue", FieldType::Number),
            opt("dailyChange", FieldType::Number),
            opt("physicalKind", FieldType::Text),
            opt("purchaseDate", FieldType::Text),
            opt("purchaseCost", FieldType::Number),
            opt("warrantyUntil", FieldType::Text),
            opt("insuranceRenewal", FieldType::Text),
            opt("serialNo", FieldType::Text),
            opt("make", FieldType::Text),
            opt("model", FieldType::Text),
            opt("modelYear", FieldType::Integer),
            opt("mileageKm", FieldType::Number),
            opt("fuelType", FieldType::Text),
            opt("updatedAt", FieldType::Integer),
        ],
    },
    KindSpec {
        kind: "intent",
        version: 2,
        user_visible: true,
        visible_group: "daily",
        fields: &[
            opt("title", FieldType::Text),
            opt("status", FieldType::Text),
            opt("horizon", FieldType::Text),
            opt("description", FieldType::Text),
            opt("targetDate", FieldType::Text),
            opt("linkedModule", FieldType::Text),
            opt("measurableTarget", FieldType::Text),
            opt("milestonesJson", FieldType::Text),
            opt("targetAmount", FieldType::Number),
            opt("currentAmount", FieldType::Number),
            opt("monthlyContribution", FieldType::Number),
            opt("currency", FieldType::Text),
            opt("category", FieldType::Text),
            opt("monthlyLimit", FieldType::Number),
            opt("amount", FieldType::Number),
            opt("period", FieldType::Text),
            opt("nextChargeDate", FieldType::Text),
            opt("subscriptionKind", FieldType::Text),
            opt("txType", FieldType::Text),
            opt("moduleType", FieldType::Text),
            opt("frequency", FieldType::Text),
            opt("frequencyType", FieldType::Text),
            opt("specificDaysJson", FieldType::Text),
            opt("critical", FieldType::Boolean),
            opt("streakType", FieldType::Text),
            opt("metadataJson", FieldType::Text),
            opt("assetId", FieldType::Text),
            opt("reminderKind", FieldType::Text),
            opt("dueDate", FieldType::Text),
            opt("dueMileageKm", FieldType::Number),
            opt("programId", FieldType::Text),
            opt("startDate", FieldType::Text),
            opt("completedDaysJson", FieldType::Text),
            opt("updatedAt", FieldType::Integer),
        ],
    },
    KindSpec {
        kind: "event",
        version: 3,
        user_visible: true,
        visible_group: "daily",
        fields: &[
            opt("title", FieldType::Text),
            opt("durationMs", FieldType::Integer),
            opt("durationMinutes", FieldType::Integer),
            opt("courseId", FieldType::Text),
            opt("completed", FieldType::Boolean),
            opt("routineId", FieldType::Text),
            opt("skipped", FieldType::Boolean),
            opt("value", FieldType::Number),
            opt("note", FieldType::Text),
            opt("assetId", FieldType::Text),
            opt("maintenanceType", FieldType::Text),
            opt("amount", FieldType::Number),
            opt("odometerKm", FieldType::Number),
            opt("energyKwh", FieldType::Number),
            opt("financeTxId", FieldType::Text),
            opt("updatedAt", FieldType::Integer),
            opt("habitId", FieldType::Text),
            opt("count", FieldType::Integer),
            opt("notes", FieldType::Text),
            opt("from", FieldType::Text),
            opt("to", FieldType::Text),
            opt("type", FieldType::Any),
            opt("programName", FieldType::Text),
            opt("sessionName", FieldType::Text),
            opt("sets", FieldType::Any),
            opt("avgHeartRate", FieldType::Integer),
            opt("maxHeartRate", FieldType::Integer),
            opt("hrZoneMinutes", FieldType::Any),
            opt("caloriesBurned", FieldType::Integer),
            opt("hasInjuryFlag", FieldType::Boolean),
            opt("injuryNotes", FieldType::Text),
            opt("source", FieldType::Any),
            opt("activityName", FieldType::Text),
            opt("distanceKm", FieldType::Number),
            opt("zoneMinutes", FieldType::Any),
            opt("mealType", FieldType::Any),
            opt("mealName", FieldType::Text),
            opt("mealTime", FieldType::Text),
            opt("calories", FieldType::Any),
            opt("proteinG", FieldType::Number),
            opt("carbsG", FieldType::Number),
            opt("fatG", FieldType::Number),
            opt("fiberG", FieldType::Number),
            opt("sodiumMg", FieldType::Number),
            opt("potassiumMg", FieldType::Number),
            opt("magnesiumMg", FieldType::Number),
            opt("omega3G", FieldType::Number),
            opt("ironMg", FieldType::Number),
            opt("vitB12Mcg", FieldType::Number),
            opt("vitDIu", FieldType::Number),
            opt("zincMg", FieldType::Number),
            opt("glycemicLoad", FieldType::Number),
            opt("waterMl", FieldType::Integer),
            opt("barcode", FieldType::Text),
            opt("foodItemId", FieldType::Text),
            opt("foodName", FieldType::Text),
            opt("portionGrams", FieldType::Number),
            opt("medicineId", FieldType::Text),
            opt("name", FieldType::Text),
            opt("dosage", FieldType::Text),
            opt("scheduledTime", FieldType::Text),
            opt("isTaken", FieldType::Boolean),
        ],
    },
    KindSpec {
        kind: "measurement",
        version: 3,
        user_visible: true,
        visible_group: "daily",
        fields: &[
            opt("metric", FieldType::Str),
            opt("unit", FieldType::Text),
            opt("value", FieldType::Number),
            opt("absent", FieldType::Boolean),
            opt("caloriesConsumed", FieldType::Integer),
            opt("protein", FieldType::Integer),
            opt("carbs", FieldType::Integer),
            opt("fats", FieldType::Integer),
            opt("waterMl", FieldType::Integer),
            opt("sleepHours", FieldType::Number),
            opt("workoutCompleted", FieldType::Boolean),
            opt("cardioMinutes", FieldType::Integer),
            opt("stretchCompleted", FieldType::Boolean),
            opt("goalId", FieldType::Text),
            opt("progressPercent", FieldType::Number),
            opt("updatedAt", FieldType::Integer),
            opt("metricKey", FieldType::Text),
            opt("timestamp", FieldType::Text),
            opt("source", FieldType::Any),
            opt("chestCm", FieldType::Number),
            opt("waistCm", FieldType::Number),
            opt("hipsCm", FieldType::Number),
            opt("leftArmCm", FieldType::Number),
            opt("rightArmCm", FieldType::Number),
            opt("leftThighCm", FieldType::Number),
            opt("rightThighCm", FieldType::Number),
            opt("leftCalfCm", FieldType::Number),
            opt("rightCalfCm", FieldType::Number),
            opt("neckCm", FieldType::Number),
            opt("shouldersCm", FieldType::Number),
            opt("category", FieldType::Any),
            opt("labName", FieldType::Text),
            opt("markers", FieldType::Any),
            opt("notes", FieldType::Text),
            opt("mood", FieldType::Any),
            opt("anxietyScore", FieldType::Integer),
            opt("burnoutScore", FieldType::Integer),
            opt("mentalClarity", FieldType::Integer),
            opt("deepWorkHours", FieldType::Number),
            opt("screenTimeHours", FieldType::Number),
            opt("breathworkMinutes", FieldType::Integer),
            opt("energy", FieldType::Any),
            opt("anxiety", FieldType::Any),
            opt("factors", FieldType::Any),
            opt("note", FieldType::Text),
            opt("gratitude", FieldType::Text),
            opt("instrument", FieldType::Text),
            opt("responses", FieldType::Any),
            opt("scores", FieldType::Any),
            opt("totalScore", FieldType::Any),
            opt("week", FieldType::Text),
            opt("alignmentScore", FieldType::Number),
            opt("score", FieldType::Any),
            opt("text", FieldType::Text),
        ],
    },
    KindSpec {
        kind: "movement",
        version: 3,
        user_visible: true,
        visible_group: "money",
        fields: &[
            opt("amountMinor", FieldType::Integer),
            opt("currency", FieldType::Str),
            opt("direction", FieldType::Str),
            opt("category", FieldType::Text),
            opt("amount", FieldType::Number),
            opt("txType", FieldType::Text),
            opt("note", FieldType::Text),
            opt("updatedAt", FieldType::Integer),
            opt("targetAssetId", FieldType::Text),
            opt("source", FieldType::Text),
            opt("sourceRowKey", FieldType::Text),
            opt("subscriptionId", FieldType::Text),
            opt("dueDay", FieldType::Text),
            opt("onlyIn", FieldType::Text),
        ],
    },
    KindSpec {
        kind: "intent",
        version: 3,
        user_visible: true,
        visible_group: "daily",
        fields: &[
            opt("title", FieldType::Text),
            opt("status", FieldType::Text),
            opt("horizon", FieldType::Text),
            opt("description", FieldType::Text),
            opt("targetDate", FieldType::Text),
            opt("linkedModule", FieldType::Text),
            opt("measurableTarget", FieldType::Text),
            opt("milestonesJson", FieldType::Text),
            opt("targetAmount", FieldType::Number),
            opt("currentAmount", FieldType::Number),
            opt("monthlyContribution", FieldType::Number),
            opt("currency", FieldType::Text),
            opt("category", FieldType::Text),
            opt("monthlyLimit", FieldType::Number),
            opt("amount", FieldType::Number),
            opt("period", FieldType::Text),
            opt("nextChargeDate", FieldType::Text),
            opt("subscriptionKind", FieldType::Text),
            opt("txType", FieldType::Text),
            opt("moduleType", FieldType::Text),
            opt("frequency", FieldType::Text),
            opt("frequencyType", FieldType::Text),
            opt("specificDaysJson", FieldType::Text),
            opt("critical", FieldType::Boolean),
            opt("streakType", FieldType::Text),
            opt("metadataJson", FieldType::Text),
            opt("assetId", FieldType::Text),
            opt("reminderKind", FieldType::Text),
            opt("dueDate", FieldType::Text),
            opt("dueMileageKm", FieldType::Number),
            opt("programId", FieldType::Text),
            opt("startDate", FieldType::Text),
            opt("completedDaysJson", FieldType::Text),
            opt("updatedAt", FieldType::Integer),
            opt("name", FieldType::Text),
            opt("type", FieldType::Any),
            opt("endDate", FieldType::Text),
            opt("platform", FieldType::Text),
            opt("progressPct", FieldType::Number),
            opt("certificateUrl", FieldType::Text),
            opt("courseId", FieldType::Text),
            opt("scheduledDay", FieldType::Text),
            opt("plannedMinutes", FieldType::Integer),
            opt("trackerId", FieldType::Text),
            opt("dueDateTime", FieldType::Text),
            opt("priority", FieldType::Any),
            opt("estimatedMinutes", FieldType::Integer),
            opt("completedAt", FieldType::Text),
            opt("targetProgress", FieldType::Number),
            opt("isRecurring", FieldType::Boolean),
            opt("goal", FieldType::Any),
            opt("provider", FieldType::Text),
            opt("link", FieldType::Text),
            opt("notes", FieldType::Text),
            opt("deadlineDate", FieldType::Text),
            opt("weeklyTargetMinutes", FieldType::Integer),
            opt("monthlyTargetMinutes", FieldType::Integer),
            opt("yearlyTargetMinutes", FieldType::Integer),
            opt("minimumDailyMinutesForStreak", FieldType::Integer),
            opt("isActive", FieldType::Boolean),
            opt("colorTag", FieldType::Any),
            opt("scheduleTemplateId", FieldType::Text),
            opt("metadata", FieldType::Any),
            opt("archivedAt", FieldType::Text),
            opt("date", FieldType::Text),
            opt("focusMode", FieldType::Any),
            opt("timeBudgetMinutes", FieldType::Integer),
            opt("items", FieldType::Any),
            opt("days", FieldType::Any),
            opt("cycleId", FieldType::Text),
            opt("isCompleted", FieldType::Boolean),
            opt("objectiveId", FieldType::Text),
            opt("targetValue", FieldType::Number),
            opt("currentValue", FieldType::Number),
            opt("score", FieldType::Number),
            opt("unit", FieldType::Text),
            opt("healthCheck", FieldType::Any),
            opt("metricLinks", FieldType::Any),
            opt("vision", FieldType::Text),
            opt("goals", FieldType::Any),
            opt("icon", FieldType::Text),
            opt("color", FieldType::Text),
            opt("targetCount", FieldType::Integer),
            opt("weeklyTarget", FieldType::Integer),
            opt("stackedAfter", FieldType::Text),
            opt("anchorBehavior", FieldType::Text),
            opt("tinyBehavior", FieldType::Text),
            opt("celebration", FieldType::Text),
            opt("dosage", FieldType::Text),
            opt("dose", FieldType::Text),
            opt("intakeTiming", FieldType::Any),
            opt("isCyclic", FieldType::Boolean),
            opt("cycleDaysOn", FieldType::Integer),
            opt("cycleDaysOff", FieldType::Integer),
            opt("scheduledTimes", FieldType::Any),
            opt("sideEffects", FieldType::Any),
            opt("effectivenessRating", FieldType::Integer),
            opt("monthlyCost", FieldType::Number),
            opt("hour", FieldType::Integer),
            opt("minute", FieldType::Integer),
            opt("weekdays", FieldType::Any),
            opt("enabled", FieldType::Boolean),
        ],
    },
    KindSpec {
        kind: "memory",
        version: 2,
        user_visible: true,
        visible_group: "daily",
        fields: &[
            opt("text", FieldType::Text),
            opt("relatedIds", FieldType::UuidList),
            opt("title", FieldType::Text),
            opt("content", FieldType::Text),
            opt("mood", FieldType::Any),
            opt("sentiment", FieldType::Text),
            opt("tags", FieldType::Any),
            opt("extractedItems", FieldType::Any),
            opt("line", FieldType::Integer),
            opt("name", FieldType::Text),
            opt("isRole", FieldType::Boolean),
            opt("mentions", FieldType::Any),
            opt("category", FieldType::Text),
            opt("confidence", FieldType::Number),
            opt("derivedKey", FieldType::Text),
            opt("sourceRefs", FieldType::Any),
            opt("sensitive", FieldType::Text),
            opt("lagDays", FieldType::Integer),
            opt("positive", FieldType::Boolean),
            opt("rejectionMarker", FieldType::Boolean),
            opt("pending", FieldType::Boolean),
            opt("unsupported", FieldType::Boolean),
            opt("cellKind", FieldType::Text),
            opt("label", FieldType::Text),
            opt("value", FieldType::Any),
            opt("data", FieldType::Any),
            opt("type", FieldType::Any),
            opt("description", FieldType::Text),
            opt("mimeType", FieldType::Text),
            opt("fileSizeBytes", FieldType::Integer),
            own("encryptedFilePath", FieldType::Text),
            opt("updatedAt", FieldType::Integer),
        ],
    },
    KindSpec {
        kind: "setting",
        version: 1,
        user_visible: false,
        visible_group: "system",
        fields: &[req("key", FieldType::Str), opt("value", FieldType::Any)],
    },
];

/// Movement yük yönleri.
pub const MOVEMENT_DIRECTIONS: &[&str] = &["in", "out"];

/// Asset sürüm 2 `assetClass` kapalı kümesi (Dart `kAssetClasses`).
pub const ASSET_CLASSES: &[&str] = &["financial", "physical", "snapshot"];

pub fn kind_known(kind: &str) -> bool {
    KINDS.iter().any(|k| k.kind == kind)
}

/// Tür + sürüm için spec; bilinmeyen tür ya da sürüm için `None`.
pub fn lookup_kind(kind: &str, version: i64) -> Option<&'static KindSpec> {
    KINDS
        .iter()
        .find(|k| k.kind == kind && k.version == version)
}

/// Ölçüm metriği sözleşmesi (Dart `kNarrativeKinds` içinden SAYISAL olanlar).
/// Para birimli (`expense`, `income`) ve yalnız-metin (`*_note`) türler Dart'ta
/// ölçüm olarak reddedilir; burada tabloda yoktur, yani bilinmeyen metrikle aynı
/// sonucu (`invalidPayload`) verir.
#[derive(Debug, Clone, Copy)]
pub struct MetricSpec {
    pub metric: &'static str,
    pub unit: &'static str,
    pub min: f64,
    pub max: f64,
    pub integer: bool,
}

const fn metric(
    metric: &'static str,
    unit: &'static str,
    min: f64,
    max: f64,
    integer: bool,
) -> MetricSpec {
    MetricSpec {
        metric,
        unit,
        min,
        max,
        integer,
    }
}

pub static METRICS: &[MetricSpec] = &[
    metric("sleep_hours", "h", 0.0, 24.0, false),
    metric("water_ml", "ml", 0.0, 10000.0, false),
    metric("caffeine_count", "count", 0.0, 30.0, true),
    metric("calories", "kcal", 0.0, 10000.0, false),
    metric("workout_minutes", "min", 0.0, 1440.0, false),
    metric("steps", "count", 0.0, 200000.0, true),
    metric("study_minutes", "min", 0.0, 1440.0, false),
    metric("mood_score", "score5", 1.0, 5.0, true),
    metric("energy_score", "score5", 1.0, 5.0, true),
];

pub fn lookup_metric(name: &str) -> Option<&'static MetricSpec> {
    METRICS.iter().find(|m| m.metric == name)
}

/// Whether `name` is never sent, never taken from another phone and never lost when versions meet.
/// The name decides, not the kind: a form or version this app does not know keeps it here too.
pub fn is_local_field(name: &str) -> bool {
    static NAMES: LazyLock<BTreeSet<&str>> = LazyLock::new(|| {
        KINDS
            .iter()
            .flat_map(|k| k.fields)
            .filter(|f| f.local)
            .map(|f| f.name)
            .collect()
    });
    NAMES.contains(name)
}
