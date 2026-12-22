//! Kayıt kararı köprüsü (LIFE-205; `crate::registry` modülünün ince sarmalı).
//!
//! Kayıt geri DÖNMEZ, yalnız karar döner: saklanan ve geri verilen her zaman Dart'taki ham metindir.
//! Ortak örnekler: `test/fixtures/registry/vectors.json` (Dart: `rust/test/registry_bridge_test.dart`).

use crate::registry::{decide_record, RecordAccess};

/// `registry::RecordAccess` karşılığı.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RegistryAccess {
    Editable,
    ReadOnly,
    Rejected,
}

/// Karar + ihlal kodları (Dart `RegistryViolation` adları; sıralı, yinelenensiz).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RegistryDecisionDto {
    pub access: RegistryAccess,
    pub violations: Vec<String>,
}

/// Dart `decideRecord` ile aynı karar.
#[flutter_rust_bridge::frb(sync)]
pub fn registry_decide(text: String, now_ms: i64) -> RegistryDecisionDto {
    let d = decide_record(&text, now_ms);
    RegistryDecisionDto {
        access: match d.access {
            RecordAccess::Editable => RegistryAccess::Editable,
            RecordAccess::ReadOnly => RegistryAccess::ReadOnly,
            RecordAccess::Rejected => RegistryAccess::Rejected,
        },
        violations: d
            .violations
            .iter()
            .map(|v| v.as_str().to_string())
            .collect(),
    }
}
