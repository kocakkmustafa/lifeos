//! Kural tabanlı ayrıştırıcı (LIFE YENİ-19): TR+EN tutar, miktar+birim, süre, tarih.
//! Saf: saat okumaz, ağ/dosya yok; göreli tarihler `today` parametresine göre çözülür.
//! Emin olunmayan alan `Field::Ambiguous` döner (yanlış değer üretmekten iyidir).
//! Köprü/api DIŞINDA; uygulamaya bağlama LIFE-204'tedir.
//!
//! Sınırlar: tek değer/alan (iki farklı değer → belirsiz); yılsız tarih `today` yılını alır;
//! `1.500` gibi biçim `Lang::Auto`'da belirsizdir; gün/hafta dışı göreli süreler ve
//! "5 bin lira" gibi rakam+büyüklük sözcüğü desteklenmez (alan boş kalır).

mod civil;
mod number;
mod scan;
mod tables;
mod text;
mod types;

#[cfg(test)]
mod tests;

pub use text::lower_tr;
pub use types::{Amount, Currency, Decimal, Field, Lang, LocalDate, ParseResult, Quantity, Unit};

/// Cümleyi ayrıştırır. `today` yalnız göreli/yılsız tarihler içindir.
pub fn parse(input: &str, lang: Lang, today: LocalDate) -> ParseResult {
    let toks = text::tokenize(input);
    let mut ctx = scan::Ctx::new(&toks, lang);
    // Sıra önemli: tarih sayıları önce tüketilir, sonra süre, tutar, miktar.
    let dates = ctx.scan_dates(today);
    let durations = ctx.scan_durations();
    let amounts = ctx.scan_amounts();
    let quantities = ctx.scan_quantities();
    ParseResult {
        amount: scan::resolve(amounts),
        quantity: scan::resolve(quantities),
        duration_seconds: scan::resolve(durations),
        date: scan::resolve(dates),
    }
}
