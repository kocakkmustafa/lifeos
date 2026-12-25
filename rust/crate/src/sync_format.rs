//! Şifreli eşitleme kayıtlarının biçimi (L2-127; saf): bu uygulamanın okuduğu tür ve sürümler, bir
//! reddin sınıfı, bilinmeyen alanlar ve kaydı zarfa bağlayan ek veri metni. Şifre yok; zarfı Dart
//! açar.
//!
//! Dart eşi: `lib/core/sync/sync_record_format.dart`. Ortak örnekler
//! `test/fixtures/sync_envelopes/v1.json`.

use serde_json::{Map, Value};

/// Bir kaydın neden uygulanmadığı; her sınıf başka bir yanıt ister.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Refusal {
    /// Başka hesabın kaydı.
    NotYours,
    /// Daha yeni bir uygulamanın yazdığı tür ya da sürüm; üstüne yazılmaz.
    UpdateApp,
    /// Şimdi okunamıyor; sunucuda kalır, yeniden okunur.
    TryAgain,
}

impl Refusal {
    pub fn name(self) -> &'static str {
        match self {
            Refusal::NotYours => "notYours",
            Refusal::UpdateApp => "updateApp",
            Refusal::TryAgain => "tryAgain",
        }
    }
}

/// Bu uygulamanın yazdığı ve okuduğu biçim sürümü.
pub fn known_version(kind: &str) -> Option<i64> {
    match kind {
        "tracker" | "entry" | "plan" | "tombstone" => Some(1),
        _ => None,
    }
}

/// Türün bilinen üst düzey alanları: modelin yazdıkları ve hâlâ okunan eski adlar.
pub fn known_fields(kind: &str) -> &'static [&'static str] {
    match kind {
        "tracker" => &[
            "id",
            "title",
            "icon",
            "colorHex",
            "sortOrder",
            "isArchived",
            "pinnedRank",
            "targetValue",
            "targetDirection",
            "aggregation",
            "valueType",
            "unit",
            "scaleMin",
            "scaleMax",
            "deviceId",
            "createdAtEpochMs",
            "updatedAtEpochMs",
            "iconCodePoint",
            "orderIndex",
            "isDeleted",
        ],
        "entry" => &[
            "id",
            "trackerId",
            "categoryId",
            "occurredAtEpochMs",
            "entryDateEpochMs",
            "dateEpochMs",
            "valueNum",
            "value",
            "valueBool",
            "valueText",
            "note",
            "meta",
            "createdAtEpochMs",
            "updatedAtEpochMs",
            "deviceId",
            "isDeleted",
        ],
        "plan" => &[
            "id",
            "trackerId",
            "categoryId",
            "cadence",
            "title",
            "body",
            "deviceId",
            "createdAtEpochMs",
            "updatedAtEpochMs",
        ],
        "tombstone" => &["id", "entityType", "deletedAtEpochMs", "deviceId"],
        _ => &[],
    }
}

/// Satırın düz sütunlarından red; okunabilen tür ve sürümde `None`.
pub fn classify(kind: &str, schema_version: i64) -> Option<Refusal> {
    match known_version(kind) {
        None => Some(Refusal::UpdateApp),
        Some(known) if schema_version > known => Some(Refusal::UpdateApp),
        Some(_) if schema_version < 1 => Some(Refusal::TryAgain),
        Some(_) => None,
    }
}

/// Yerelde bilinmeyen alanların saklandığı anahtar; kendisi hiçbir zaman yük alanı değildir.
pub const UNKNOWN_KEY: &str = "syncUnknown";

/// Yükün bu uygulamanın tanımadığı üst düzey alanları.
pub fn unknown_fields(kind: &str, payload: &Map<String, Value>) -> Map<String, Value> {
    let known = known_fields(kind);
    payload
        .iter()
        .filter(|(key, _)| !known.contains(&key.as_str()) && key.as_str() != UNKNOWN_KEY)
        .map(|(key, value)| (key.clone(), value.clone()))
        .collect()
}

/// Kaydı zarfa bağlayan ek veri metni: `user_id|record_type|id|schema_version|key_version|
/// updated_at`. `updated_at` satırdaki metniyle alınır; Dart onu UTC, milisaniyeli ISO yazar ve
/// okurken o biçime çevirir. Başka biçimdeki bir metin (`+00:00`) burada çevrilmez. Eksik ya da
/// yanlış tipte sütun: `None`.
pub fn aad(row: &Map<String, Value>) -> Option<String> {
    Some(
        [
            text(row, "user_id")?.to_owned(),
            text(row, "record_type")?.to_owned(),
            text(row, "id")?.to_owned(),
            number(row, "schema_version")?.to_string(),
            number(row, "key_version")?.to_string(),
            text(row, "updated_at")?.to_owned(),
        ]
        .join("|"),
    )
}

fn text<'a>(row: &'a Map<String, Value>, name: &str) -> Option<&'a str> {
    row.get(name).and_then(Value::as_str)
}

fn number(row: &Map<String, Value>, name: &str) -> Option<i64> {
    row.get(name).and_then(Value::as_i64)
}

#[cfg(test)]
mod tests;
