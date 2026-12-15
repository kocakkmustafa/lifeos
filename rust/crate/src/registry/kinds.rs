//! Sürümlü tür sözlüğü: 8 çekirdek tür (Dart `kind_registry.dart` karşılığı).
//!
//! Tasarım seçimi: tablo ELLE yazılır (şemadan çalışma anında üretilmez).
//! Gerekçe: şema `pattern`/`oneOf` gibi JSON Schema özelliklerini taşır; bunları
//! yorumlamak bir şema motoru (regex vb. yeni bağımlılık) ister. Elle tablo
//! sıfır bağımlılıkla hızlıdır; uyumu `registry::tests` içindeki şema uyum testi
//! (`include_str!` ile `kinds.schema.json`) sınar, tablo şemadan ayrışırsa test düşer.

/// Yük alanı değer türü (Dart `PayloadFieldType`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum FieldType {
    Str,
    Integer,
    Number,
    Boolean,
    StringList,
    UuidList,
}

#[derive(Debug, Clone, Copy)]
pub struct PayloadField {
    pub name: &'static str,
    pub ty: FieldType,
    pub required: bool,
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
    }
}

const fn opt(name: &'static str, ty: FieldType) -> PayloadField {
    PayloadField {
        name,
        ty,
        required: false,
    }
}

pub const KIND_MOVEMENT: &str = "movement";
pub const KIND_MEASUREMENT: &str = "measurement";
pub const KIND_ASSET: &str = "asset";
pub const KIND_INFERENCE: &str = "inference";

/// Çekirdek tür sözlüğü. Şimdilik her tür sürüm 1.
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
];

/// Movement yük yönleri.
pub const MOVEMENT_DIRECTIONS: &[&str] = &["in", "out"];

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
