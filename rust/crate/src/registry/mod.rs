//! Saf kayıt doğrulayıcısı (LIFE-101c). Köprü/api DIŞINDA; Dart
//! `lib/domain/registry/` ile aynı ortak vektörleri (`test/fixtures/registry/
//! vectors.json`) geçer. Uygulamaya bağlama LIFE-204'tedir.

mod effective;
mod envelope;
mod kinds;
mod validator;

#[cfg(test)]
mod tests;

pub use effective::{effective_visibility, effective_visibility_of, EffectiveVisibility};
pub use envelope::{Envelope, EnvelopeFormatError, Source, Violation, ENVELOPE_KEYS};
pub use kinds::{
    kind_known, lookup_kind, lookup_metric, FieldType, KindSpec, MetricSpec, PayloadField, KINDS,
    METRICS, VISIBLE_GROUPS,
};
pub use validator::{is_valid, validate, validate_json, validate_transition, MAX_TIMESTAMP_MS};
