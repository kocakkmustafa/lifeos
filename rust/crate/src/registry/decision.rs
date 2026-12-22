//! Saklanan ham kayıt metni için karar (LIFE-205; saf). Dart eşi:
//! `lib/domain/registry/record_decision.dart`; ortak örnekler `vectors.json` `decisions[]`.

use serde_json::{Map, Value};

use super::envelope::Violation;
use super::validator::validate_json;

/// Kayıtla ne yapılabilir.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RecordAccess {
    /// Bu sürüm kaydı tam tanır.
    Editable,
    /// Türü ya da tür sürümü bu sürümde yok: ham metniyle aynen saklanır, düzenlenmez.
    ReadOnly,
    /// Kullanılmaz. Kaynağı silinmez.
    Rejected,
}

impl RecordAccess {
    pub fn as_str(self) -> &'static str {
        match self {
            RecordAccess::Editable => "editable",
            RecordAccess::ReadOnly => "readOnly",
            RecordAccess::Rejected => "rejected",
        }
    }
}

/// Karar + ihlaller (kod adına göre sıralı, yinelenensiz).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RecordDecision {
    pub access: RecordAccess,
    pub violations: Vec<Violation>,
}

/// `text`: kaydın ham JSON metni. Okunamayan metin `MalformedEnvelope`.
pub fn decide_record(text: &str, now_ms: i64) -> RecordDecision {
    let mut violations = match serde_json::from_str::<Map<String, Value>>(text) {
        Ok(map) => validate_json(&Value::Object(map), now_ms),
        Err(_) => vec![Violation::MalformedEnvelope],
    };
    violations.sort_by_key(|v| v.as_str());
    violations.dedup();
    let access = if violations.is_empty() {
        RecordAccess::Editable
    } else if violations
        .iter()
        .all(|v| matches!(v, Violation::UnknownKind | Violation::UnknownKindVersion))
    {
        RecordAccess::ReadOnly
    } else {
        RecordAccess::Rejected
    };
    RecordDecision { access, violations }
}
