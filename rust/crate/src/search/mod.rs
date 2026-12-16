//! FTS5 dizini ve sorgu planlayıcısı (LIFE-133b, YENİ-21; SAF).
//!
//! Mimari karar (🦀 Rust Planı): veritabanını yalnız Dart/Drift açar; bu modül
//! veritabanına dokunmaz. Verdiği şeyler: (1) şema/tetikleyici SQL dizgeleri
//! (`schema`), (2) Türkçe-duyarlı arama katlaması (`fold`), (3) niyet → parametreli
//! SQL şablonu planlayıcısı (`planner`). Köprü yüzeyi: `crate::api::search`
//! (LIFE-103 B1); uygulamaya bağlama LIFE-204'te.

pub mod fold;
pub mod planner;
pub mod schema;

pub use fold::{fold, search_tokens, SEARCH_FOLD_VERSION};
pub use planner::{
    plan_search, Param, PlanError, SearchIntent, SearchPlan, TextMode, SENSITIVE_ALL,
    SENSITIVE_FINANCE, SENSITIVE_HEALTH, SENSITIVE_RELATIONSHIPS,
};
pub use schema::{schema_statements, REBUILD_SQL};

#[cfg(test)]
mod tests;
