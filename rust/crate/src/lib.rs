pub mod api;
pub mod registry;
pub mod rule_parser;
// Üretilmiş köprü kodu (flutter_rust_bridge); kendi kodumuzdaki sıkı clippy kuralları burada uygulanmaz.
#[allow(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::panic
)]
mod frb_generated;
