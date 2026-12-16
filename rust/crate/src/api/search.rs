//! LIFE-103 B1: arama köprü yüzeyi (LIFE-133b `search` modülünün Dart'a açılan ince sarmalı).
//!
//! Yalnız SAF işlevler: veritabanı, dosya, ağ, saat yok. Veritabanını Dart/Drift açar;
//! buradan dönen SQL dizgeleri ve parametreler orada çalıştırılır (B4/B6, ayrı işler).
//! Mantık `crate::search` içinde kalır; bu dosya yalnız köprü türlerine çevirir.
//! Uygulama bu paketi henüz kullanmaz (bağlama LIFE-204).
//!
//! Ortak vektörler: `test/fixtures/search/vectors.json` (Rust: bu dosyanın testleri,
//! Dart: `rust/test/search_bridge_test.dart`). Dart'a dönüş gerekirse (K-122) Dart
//! karşılığı aynı dosyayı geçmek zorundadır.

use crate::search::{self, Param, PlanError, SearchIntent, TextMode};

/// Metin niyeti (`search::TextMode` karşılığı).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum SearchTextMode {
    /// Tüm jetonlar (VE), sırasız.
    Free,
    /// Jetonlar bitişik ve sıralı.
    Phrase,
    /// Her jeton önek olarak eşleşir.
    Prefix,
}

/// Arama niyeti (`search::SearchIntent` karşılığı). Gün: sıralanabilir tamsayı (YYYYMMDD).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SearchIntentDto {
    pub text: String,
    pub mode: SearchTextMode,
    pub kinds: Vec<String>,
    /// Hassas kategori bit maskesi (bkz. [`search_sensitive_bits`]); 0 = süzgeç yok.
    /// Dart'ta zorunlu alandır: çağıran maskeyi her seferinde açıkça verir.
    pub exclude_sensitive: u32,
    /// `None` → yalnız sahipsiz kayıtlar; `Some(o)` → sahipsiz + `o` sahibininkiler.
    pub owner: Option<String>,
    pub from_day: Option<i64>,
    pub to_day: Option<i64>,
    /// 0 = varsayılan sınır.
    pub limit: u32,
}

/// Hassas kategori bitleri (`MemorySensitive` anahtarlarıyla aynı adlar).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SearchSensitiveBits {
    pub health: u32,
    pub finance: u32,
    pub relationships: u32,
}

/// Bağlı parametre (`search::Param` karşılığı): alanlardan TAM OLARAK biri dolu.
/// Veri taşıyan enum yerine yapı: Dart tarafı `freezed` bağımlılığı istemesin.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SearchParam {
    pub text: Option<String>,
    /// Tamsayı değer (Dart'ta `int` tür adıyla çakışmasın diye `number`).
    pub number: Option<i64>,
}

impl SearchParam {
    fn of(p: Param) -> Self {
        match p {
            Param::Text(t) => Self {
                text: Some(t),
                number: None,
            },
            Param::Int(i) => Self {
                text: None,
                number: Some(i),
            },
        }
    }
}

/// Plan: sabit SQL şablonu + sırayla `?1..?N` parametreleri.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SearchPlanDto {
    pub sql: String,
    pub params: Vec<SearchParam>,
}

/// Plan hatasının kararlı kodu (Dart'ta istisna metni olarak gelir; vektörlerde aynı).
fn error_code(e: PlanError) -> &'static str {
    match e {
        PlanError::EmptyQuery => "empty_query",
        PlanError::QueryTooLong => "query_too_long",
        PlanError::TooManyKinds => "too_many_kinds",
        PlanError::EmptyKind => "empty_kind",
        PlanError::UnknownSensitiveBit => "unknown_sensitive_bit",
        PlanError::EmptyOwner => "empty_owner",
        PlanError::InvalidRange => "invalid_range",
    }
}

fn to_intent(dto: SearchIntentDto) -> SearchIntent {
    SearchIntent {
        text: dto.text,
        mode: match dto.mode {
            SearchTextMode::Free => TextMode::Free,
            SearchTextMode::Phrase => TextMode::Phrase,
            SearchTextMode::Prefix => TextMode::Prefix,
        },
        kinds: dto.kinds,
        exclude_sensitive: dto.exclude_sensitive,
        owner: dto.owner,
        from_day: dto.from_day,
        to_day: dto.to_day,
        limit: dto.limit,
    }
}

/// Arama katlaması: dizine yazılan `folded` sütunu ve sorgu AYNI işlevden geçer.
#[flutter_rust_bridge::frb(sync)]
pub fn search_fold(input: String) -> String {
    search::fold(&input)
}

/// Katlanmış metnin jetonları (harf/rakam dışı her şey ayırıcı).
#[flutter_rust_bridge::frb(sync)]
pub fn search_tokens(input: String) -> Vec<String> {
    search::search_tokens(&input)
}

/// Niyetten parametreli SQL planı (`SELECT d.ref ...`). Hata: kararlı kod
/// (`empty_query`, `query_too_long`, `too_many_kinds`, `empty_kind`,
/// `unknown_sensitive_bit`, `empty_owner`, `invalid_range`); Dart'ta istisna olur.
#[flutter_rust_bridge::frb(sync)]
pub fn search_plan(intent: SearchIntentDto) -> Result<SearchPlanDto, String> {
    search::plan_search(&to_intent(intent))
        .map(|p| SearchPlanDto {
            sql: p.sql,
            params: p.params.into_iter().map(SearchParam::of).collect(),
        })
        .map_err(|e| error_code(e).to_string())
}

/// Sırayla ve ayrı ayrı çalıştırılacak şema deyimleri (göç B4'te; burada yalnız dizge).
#[flutter_rust_bridge::frb(sync)]
pub fn search_schema_statements() -> Vec<String> {
    search::schema_statements()
        .iter()
        .map(|s| (*s).to_string())
        .collect()
}

/// Var olan `search_docs` satırlarından dizini baştan kuran deyim.
#[flutter_rust_bridge::frb(sync)]
pub fn search_rebuild_sql() -> String {
    search::REBUILD_SQL.to_string()
}

/// Katlama kuralı sürümü; değişirse `folded` yeniden katlanır, sonra dizin kurulur.
#[flutter_rust_bridge::frb(sync)]
pub fn search_fold_version() -> u32 {
    search::SEARCH_FOLD_VERSION
}

/// `search_docs.sensitive` bitleri.
#[flutter_rust_bridge::frb(sync)]
pub fn search_sensitive_bits() -> SearchSensitiveBits {
    SearchSensitiveBits {
        health: search::SENSITIVE_HEALTH,
        finance: search::SENSITIVE_FINANCE,
        relationships: search::SENSITIVE_RELATIONSHIPS,
    }
}

#[cfg(test)]
mod tests;
