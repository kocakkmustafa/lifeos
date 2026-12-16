//! FTS5 dizini ve sorgu planlayıcısı (LIFE-133b, YENİ-21; SAF).
//!
//! Mimari karar (🦀 Rust Planı): veritabanını yalnız Dart/Drift açar; bu modül
//! veritabanına dokunmaz. Verdiği şeyler: (1) şema/tetikleyici SQL dizgeleri
//! (`schema`), (2) Türkçe-duyarlı arama katlaması (`fold`), (3) niyet → parametreli
//! SQL şablonu planlayıcısı (`planner`). Köprüye (frb) bağlama bu işte yok.

pub mod fold;
pub mod planner;
pub mod schema;

pub use fold::{fold, search_tokens};
pub use planner::{plan_search, Param, PlanError, SearchIntent, SearchPlan, TextMode};
pub use schema::{schema_statements, REBUILD_SQL};

#[cfg(test)]
mod tests;
