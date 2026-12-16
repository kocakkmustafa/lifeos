//! Niyet → parametreli SQL şablonu planlayıcısı.
//!
//! Güvenlik ilkeleri:
//! - Kullanıcı metni ASLA SQL dizgesine girmez; SQL yalnız sabit parçalar ve
//!   `?N` yer tutucularından oluşur. Metin/tür/gün/limit bağlı parametredir.
//! - FTS5 MATCH ifadesi de kullanıcı metninden değil, katlanıp harf/rakama
//!   bölünmüş JETONLARDAN kurulur; her jeton çift tırnaklıdır (`"tok"`). Jetonlarda
//!   `" * - : ( ) ^` yoktur; `NEAR/OR/AND/NOT` tırnaklı olduğundan düz kelimedir.
//!   Böylece FTS5 sözdizimi kullanıcı girdisinde anlam değiştiremez.
//!
//! YETKİ/ABONELİK: bu API'de yetki, abonelik ya da profil parametresi YOKTUR
//! (K7: arama ücretsiz profilde de tam çalışır; kapı koyacak bir girdi bile yok).

use super::fold::search_tokens;

pub const MAX_QUERY_CHARS: usize = 1024;
pub const MAX_TOKENS: usize = 16;
pub const MAX_KINDS: usize = 32;
pub const DEFAULT_LIMIT: u32 = 50;
pub const MAX_LIMIT: u32 = 10_000;

/// `search_docs.sensitive` bitleri (LIFE-103 B1). Dart `MemorySensitive`
/// anahtarlarıyla eşleme ortak vektörlerdedir. Bir kayıt birden çok kategoride
/// olabilir (ör. sağlık ve finans metriğinden türeyen içgörü): bitler VEYA'lanır.
/// Kategori, hücrenin kendi alanından değil, dayandığı verinin alanlarından gelir
/// (`memory_derivation.dart` kuralı); bunu yazan Dart belge kurucusudur (B3).
pub const SENSITIVE_HEALTH: u32 = 1;
pub const SENSITIVE_FINANCE: u32 = 2;
pub const SENSITIVE_RELATIONSHIPS: u32 = 4;
pub const SENSITIVE_ALL: u32 = SENSITIVE_HEALTH | SENSITIVE_FINANCE | SENSITIVE_RELATIONSHIPS;

/// Metin niyeti.
#[derive(Debug, Clone, Copy, PartialEq, Eq, Default)]
pub enum TextMode {
    /// Serbest metin: tüm jetonlar (VE), sırasız.
    #[default]
    Free,
    /// Tam ifade: jetonlar bitişik ve sıralı.
    Phrase,
    /// Önek: her jeton önek olarak eşleşir (arama-yazarken).
    Prefix,
}

/// Arama niyeti. `text` boş + süzgeç varsa yalnız süzgeçli listeleme olur.
#[derive(Debug, Clone, PartialEq, Eq, Default)]
pub struct SearchIntent {
    pub text: String,
    pub mode: TextMode,
    /// Tür (kind) süzgeci; boşsa süzgeç yok, doluysa herhangi biri (VEYA).
    pub kinds: Vec<String>,
    /// Hariç tutulan hassas kategoriler, bit maskesi ([`SENSITIVE_HEALTH`],
    /// [`SENSITIVE_FINANCE`], [`SENSITIVE_RELATIONSHIPS`]); `(d.sensitive & m) = 0`,
    /// LIMIT'ten önce. 0 = süzgeç yok. Yalnız mekanizma: hangi kategorinin dışarıda
    /// kalacağı çağıranın (ürün) kararıdır. Süzgeç sayılmaz.
    pub exclude_sensitive: u32,
    /// Görünürlük kapsamı (LIFE-103 B1; `BrainFinanceOwnership` ile aynı kural):
    /// `None` → yalnız sahipsiz satırlar (`d.owner IS NULL`); `Some(o)` → sahipsiz
    /// satırlar + `o` sahibinin satırları. Boş sahip reddedilir; sahiplenilmemiş
    /// finans arşivi `''` ile yazılır ve böylece hiçbir oturumda eşleşmez.
    /// Her planda bulunur; süzgeç sayılmaz.
    pub owner: Option<String>,
    /// Dahil alt sınır (sıralanabilir gün tamsayısı).
    pub from_day: Option<i64>,
    /// Dahil üst sınır.
    pub to_day: Option<i64>,
    /// 0 = varsayılan (`DEFAULT_LIMIT`); `MAX_LIMIT`e kırpılır.
    pub limit: u32,
}

/// Bağlı parametre.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Param {
    Text(String),
    Int(i64),
}

/// Plan: sabit SQL şablonu + sırayla `?1..?N` parametreleri.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SearchPlan {
    pub sql: String,
    pub params: Vec<Param>,
}

/// Plan hataları (panik yok).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PlanError {
    /// Metinde jeton yok (boş/yalnız noktalama) ve süzgeç de yok.
    EmptyQuery,
    QueryTooLong,
    TooManyKinds,
    EmptyKind,
    /// Maskede tanımsız bit var.
    UnknownSensitiveBit,
    /// `owner == Some("")`.
    EmptyOwner,
    /// `from_day > to_day`.
    InvalidRange,
}

fn match_expr(tokens: &[String], mode: TextMode) -> String {
    let quoted = |t: &String| format!("\"{}\"", t.replace('"', "\"\""));
    match mode {
        TextMode::Free => tokens.iter().map(quoted).collect::<Vec<_>>().join(" "),
        TextMode::Prefix => tokens
            .iter()
            .map(|t| format!("{}*", quoted(t)))
            .collect::<Vec<_>>()
            .join(" "),
        TextMode::Phrase => format!("\"{}\"", tokens.join(" ").replace('"', "\"\"")),
    }
}

/// Niyetten parametreli SQL planı üretir.
pub fn plan_search(intent: &SearchIntent) -> Result<SearchPlan, PlanError> {
    if intent.text.chars().count() > MAX_QUERY_CHARS {
        return Err(PlanError::QueryTooLong);
    }
    if intent.kinds.len() > MAX_KINDS {
        return Err(PlanError::TooManyKinds);
    }
    if intent.kinds.iter().any(String::is_empty) {
        return Err(PlanError::EmptyKind);
    }
    if intent.exclude_sensitive & !SENSITIVE_ALL != 0 {
        return Err(PlanError::UnknownSensitiveBit);
    }
    if intent.owner.as_deref() == Some("") {
        return Err(PlanError::EmptyOwner);
    }
    if let (Some(a), Some(b)) = (intent.from_day, intent.to_day) {
        if a > b {
            return Err(PlanError::InvalidRange);
        }
    }
    let mut tokens = search_tokens(&intent.text);
    tokens.truncate(MAX_TOKENS);
    let has_filter =
        !intent.kinds.is_empty() || intent.from_day.is_some() || intent.to_day.is_some();
    if tokens.is_empty() && !has_filter {
        return Err(PlanError::EmptyQuery);
    }

    let mut params: Vec<Param> = Vec::new();
    let mut sql;
    let order;
    if tokens.is_empty() {
        sql = String::from("SELECT d.ref FROM search_docs d WHERE 1 = 1");
        order = " ORDER BY d.day DESC, d.id DESC";
    } else {
        params.push(Param::Text(match_expr(&tokens, intent.mode)));
        sql = String::from(
            "SELECT d.ref FROM search_fts JOIN search_docs d ON d.id = search_fts.rowid \
             WHERE search_fts MATCH ?1",
        );
        order = " ORDER BY search_fts.rank, d.id";
    }
    match &intent.owner {
        None => sql.push_str(" AND d.owner IS NULL"),
        Some(o) => {
            params.push(Param::Text(o.clone()));
            sql.push_str(&format!(
                " AND (d.owner IS NULL OR d.owner = ?{})",
                params.len()
            ));
        }
    }
    if intent.exclude_sensitive != 0 {
        params.push(Param::Int(i64::from(intent.exclude_sensitive)));
        sql.push_str(&format!(" AND (d.sensitive & ?{}) = 0", params.len()));
    }
    if !intent.kinds.is_empty() {
        let mut holders = Vec::new();
        for k in &intent.kinds {
            params.push(Param::Text(k.clone()));
            holders.push(format!("?{}", params.len()));
        }
        sql.push_str(&format!(" AND d.kind IN ({})", holders.join(", ")));
    }
    if let Some(a) = intent.from_day {
        params.push(Param::Int(a));
        sql.push_str(&format!(" AND d.day >= ?{}", params.len()));
    }
    if let Some(b) = intent.to_day {
        params.push(Param::Int(b));
        sql.push_str(&format!(" AND d.day <= ?{}", params.len()));
    }
    sql.push_str(order);
    let limit = if intent.limit == 0 {
        DEFAULT_LIMIT
    } else {
        intent.limit.min(MAX_LIMIT)
    };
    params.push(Param::Int(i64::from(limit)));
    sql.push_str(&format!(" LIMIT ?{}", params.len()));
    Ok(SearchPlan { sql, params })
}
