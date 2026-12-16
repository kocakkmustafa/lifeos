//! Türkçe-duyarlı arama katlaması.
//!
//! Dizine giren metin de sorgu da AYNI işlevden geçer (tek doğruluk kaynağı).
//!
//! Kural (agresif, bilinçli): `İ I ı i` hepsi `i` olur; `ş ç ğ ü ö â î û` (ve
//! büyükleri) ASCII karşılığına iner; birleşik işaretler (U+0300..U+036F) atılır;
//! kalan harfler Unicode küçük harfe çevrilir.
//!
//! Gerekçe:
//! - Yalın `unicode61` Türkçe'yi bozar: `I`→`i` ama `ı` olduğu gibi kalır, `İ`
//!   `i`+nokta olur; "ISPANAK" ile "ıspanak" ve "İstanbul" ile "ISTANBUL"
//!   eşleşmez (ölçüm: `tests.rs` katlamasız/katlamalı tablosu).
//! - Gerçek kullanıcı sık sık İngilizce klavyeyle ya da büyük harfle yazar
//!   ("Isik", "ISIK", "ışık"); ı/i ayrımını korumak bu aramalarda kayıp
//!   (recall) doğurur. Bedel: `ısı` ile `isi` aynı jetona düşer (arama aracında
//!   kabul edilebilir bir kesinlik kaybı; sıralama bm25 ile yine ayrışır).
//! - Katlama Rust'ta yapılır; SQLite'a bağımlı değildir ve tetikleyiciler
//!   Rust işlevi çağıramadığından katlanmış metin Dart tarafından `folded`
//!   sütununa yazılır (bkz. `schema`).

/// Katlama kuralının sürümü. `fold` ya da `search_tokens` davranışı değişirse
/// artırılır; uygulama saklı sürüm farklıysa dizini baştan kurar (LIFE-103 B4).
pub const SEARCH_FOLD_VERSION: u32 = 1;

/// Arama için katlanmış metin.
pub fn fold(input: &str) -> String {
    let mut out = String::with_capacity(input.len());
    for c in input.chars() {
        match c {
            '\u{0300}'..='\u{036F}' => {}
            'İ' | 'I' | 'ı' | 'i' => out.push('i'),
            'Ş' | 'ş' => out.push('s'),
            'Ç' | 'ç' => out.push('c'),
            'Ğ' | 'ğ' => out.push('g'),
            'Ü' | 'ü' | 'Û' | 'û' => out.push('u'),
            'Ö' | 'ö' => out.push('o'),
            'Â' | 'â' => out.push('a'),
            'Î' | 'î' => out.push('i'),
            other => out.extend(other.to_lowercase()),
        }
    }
    out
}

/// Katlanmış metni jetonlara böler: harf/rakam dışı her şey ayırıcıdır.
/// FTS5 sözdizimi karakterleri (`"` `*` `-` `:` `(` `)` ...) burada yok olur.
pub fn search_tokens(input: &str) -> Vec<String> {
    fold(input)
        .split(|c: char| !c.is_alphanumeric())
        .filter(|t| !t.is_empty())
        .map(str::to_owned)
        .collect()
}
