//! Saf kayıt doğrulayıcısı (LIFE-101c) ve kayıt kararı (LIFE-205). Dart
//! `lib/domain/registry/` ile aynı ortak vektörleri (`test/fixtures/registry/
//! vectors.json`) geçer. Köprü yüzeyi `api/registry.rs`.

mod decision;
mod effective;
mod envelope;
mod kinds;
mod validator;

#[cfg(test)]
mod tests;

pub use decision::{decide_record, RecordAccess, RecordDecision};
pub use effective::{effective_visibility, effective_visibility_of, EffectiveVisibility};
pub use envelope::{Envelope, EnvelopeFormatError, Source, Violation, ENVELOPE_KEYS};
pub use kinds::{
    kind_known, lookup_kind, lookup_metric, FieldType, KindSpec, MetricSpec, PayloadField, KINDS,
    METRICS, VISIBLE_GROUPS,
};
pub(crate) use validator::is_blank;
pub use validator::{is_valid, validate, validate_json, validate_transition, MAX_TIMESTAMP_MS};
