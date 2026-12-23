//! İki sürüm arasındaki karar köprüsü (LIFE-208; `crate::conflict_rules` modülünün ince sarmalı).
//! Örnekler `test/fixtures/conflict_rules/vectors.json`.

use crate::conflict_rules::{decide_conflict, ConflictDecision, VersionLookup};

/// Dart `decideConflict` ile aynı karar.
#[flutter_rust_bridge::frb(sync)]
pub fn conflict_decide(
    owner: String,
    stored: VersionLookup,
    incoming: VersionLookup,
) -> ConflictDecision {
    decide_conflict(&owner, &stored, &incoming)
}
