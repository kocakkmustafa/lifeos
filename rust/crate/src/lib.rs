pub mod api;
pub mod conflict_rules;
pub mod human_code;
pub mod insights;
pub mod record_conflicts;
pub mod record_rules;
pub mod record_seal;
pub mod record_version;
pub mod registry;
pub mod rule_parser;
pub mod search;
pub mod sync_format;
pub mod write_rules;
// Üretilmiş köprü kodu (flutter_rust_bridge); kendi kodumuzdaki sıkı clippy kuralları burada uygulanmaz.
#[allow(
    unsafe_code,
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::panic
)]
mod frb_generated;
