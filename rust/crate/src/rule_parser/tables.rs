//! Birim, para, ay ve gün tabloları (hepsi katlanmış yazımla; bkz. `text::fold_char`).

use super::types::{Currency, Lang, Unit};

#[derive(Clone, Copy, PartialEq, Eq)]
pub(super) enum Tag {
    Tr,
    En,
    Both,
}

fn allowed(tag: Tag, lang: Lang) -> bool {
    matches!(
        (tag, lang),
        (Tag::Both, _) | (_, Lang::Auto) | (Tag::Tr, Lang::Tr) | (Tag::En, Lang::En)
    )
}

#[derive(Clone, Copy)]
pub(super) enum UnitKind {
    Cur(Currency),
    Qty(Unit),
    /// Saniye çarpanı.
    Dur(i64),
}

struct Entry {
    stem: &'static str,
    kind: UnitKind,
    tag: Tag,
    /// true: kök + en çok 3 harf (TR ek / EN çoğul) kabul.
    suffix: bool,
}

const fn e(stem: &'static str, kind: UnitKind, tag: Tag, suffix: bool) -> Entry {
    Entry {
        stem,
        kind,
        tag,
        suffix,
    }
}

use Tag::{Both as B, En as E, Tr as T};
use UnitKind::{Cur, Dur, Qty};

const UNITS: &[Entry] = &[
    // para
    e("tl", Cur(Currency::Try), B, false),
    e("try", Cur(Currency::Try), B, false),
    e("lira", Cur(Currency::Try), T, true),
    e("usd", Cur(Currency::Usd), B, false),
    e("dolar", Cur(Currency::Usd), T, true),
    e("dollar", Cur(Currency::Usd), E, true),
    e("eur", Cur(Currency::Eur), B, false),
    e("euro", Cur(Currency::Eur), B, false),
    e("euros", Cur(Currency::Eur), E, false),
    e("euroluk", Cur(Currency::Eur), T, false),
    e("euroyu", Cur(Currency::Eur), T, false),
    e("euroya", Cur(Currency::Eur), T, false),
    e("gbp", Cur(Currency::Gbp), B, false),
    e("sterlin", Cur(Currency::Gbp), T, true),
    // miktar
    e("kg", Qty(Unit::Kg), B, false),
    e("kilo", Qty(Unit::Kg), T, true),
    e("kilogram", Qty(Unit::Kg), B, true),
    e("g", Qty(Unit::G), B, false),
    e("gr", Qty(Unit::G), T, false),
    e("gram", Qty(Unit::G), B, false),
    e("grams", Qty(Unit::G), E, false),
    e("gramlik", Qty(Unit::G), T, false),
    e("km", Qty(Unit::Km), B, false),
    e("kilometre", Qty(Unit::Km), B, true),
    e("kilometer", Qty(Unit::Km), E, true),
    e("m", Qty(Unit::M), B, false),
    e("metre", Qty(Unit::M), B, true),
    e("meter", Qty(Unit::M), E, true),
    e("l", Qty(Unit::L), B, false),
    e("lt", Qty(Unit::L), T, false),
    e("litre", Qty(Unit::L), B, true),
    e("liter", Qty(Unit::L), E, true),
    e("ml", Qty(Unit::Ml), B, false),
    e("mililitre", Qty(Unit::Ml), T, true),
    e("milliliter", Qty(Unit::Ml), E, true),
    e("kcal", Qty(Unit::Kcal), B, false),
    e("kalori", Qty(Unit::Kcal), T, true),
    e("calorie", Qty(Unit::Kcal), E, true),
    e("calories", Qty(Unit::Kcal), E, false),
    e("adim", Qty(Unit::Steps), T, true),
    e("step", Qty(Unit::Steps), E, false),
    e("steps", Qty(Unit::Steps), E, false),
    e("bardak", Qty(Unit::Glass), T, true),
    e("bardag", Qty(Unit::Glass), T, true),
    e("glass", Qty(Unit::Glass), E, true),
    // süre
    e("sn", Dur(1), T, false),
    e("saniye", Dur(1), T, true),
    e("sec", Dur(1), E, false),
    e("secs", Dur(1), E, false),
    e("second", Dur(1), E, true),
    e("dk", Dur(60), T, false),
    e("dakika", Dur(60), T, true),
    e("min", Dur(60), E, false),
    e("mins", Dur(60), E, false),
    e("minute", Dur(60), E, true),
    e("saat", Dur(3600), T, true),
    e("h", Dur(3600), E, false),
    e("hr", Dur(3600), E, false),
    e("hrs", Dur(3600), E, false),
    e("hour", Dur(3600), E, true),
];

/// Kök + ek eşleşmesi. İngilizce kullanımda yalnız çekimler ("" ve "s"; "glasses" için "es"):
/// "secondary", "hourly", "minuteman" birim değildir. TR ekleri (en çok 3 harf) Tr etiketli
/// girdilerde her kipte, ortak girdilerde `En` dışı kiplerde serbest.
fn suffix_ok(en: &Entry, word: &str, lang: Lang) -> bool {
    let Some(rest) = word.strip_prefix(en.stem) else {
        return false;
    };
    if rest.len() > 3 {
        return false;
    }
    let english_inflection =
        rest.is_empty() || rest == "s" || (rest == "es" && en.stem.ends_with('s'));
    match en.tag {
        Tag::En => english_inflection,
        Tag::Tr => true,
        Tag::Both => lang != Lang::En || english_inflection,
    }
}

/// `word` katlanmış, `raw` özgün yazım. Büyük `G` (5G) gram sayılmaz; `try` yalnız `TRY` (fiil değil).
pub(super) fn lookup_unit(word: &str, raw: &str, lang: Lang) -> Option<(UnitKind, Tag)> {
    for en in UNITS {
        if !allowed(en.tag, lang) {
            continue;
        }
        let hit = if en.suffix {
            suffix_ok(en, word, lang)
        } else {
            word == en.stem
        };
        if !hit {
            continue;
        }
        if (en.stem == "g" && raw == "G") || (en.stem == "try" && raw != "TRY") {
            return None;
        }
        return Some((en.kind, en.tag));
    }
    None
}

/// Para simgesi.
pub(super) fn currency_symbol(c: char) -> Option<Currency> {
    match c {
        '$' => Some(Currency::Usd),
        '€' => Some(Currency::Eur),
        '₺' => Some(Currency::Try),
        '£' => Some(Currency::Gbp),
        _ => None,
    }
}

const MONTHS: &[(&str, u8, Tag, bool)] = &[
    ("ocak", 1, T, true),
    ("subat", 2, T, true),
    ("mart", 3, T, true),
    ("nisan", 4, T, true),
    ("mayis", 5, T, true),
    ("haziran", 6, T, true),
    ("temmuz", 7, T, true),
    ("agustos", 8, T, true),
    ("eylul", 9, T, true),
    ("ekim", 10, T, true),
    ("kasim", 11, T, true),
    ("aralik", 12, T, true),
    ("january", 1, E, false),
    ("february", 2, E, false),
    ("march", 3, E, false),
    ("april", 4, E, false),
    ("may", 5, E, false),
    ("june", 6, E, false),
    ("july", 7, E, false),
    ("august", 8, E, false),
    ("september", 9, E, false),
    ("october", 10, E, false),
    ("november", 11, E, false),
    ("december", 12, E, false),
    ("jan", 1, E, false),
    ("feb", 2, E, false),
    ("mar", 3, E, false),
    ("apr", 4, E, false),
    ("jun", 6, E, false),
    ("jul", 7, E, false),
    ("aug", 8, E, false),
    ("sep", 9, E, false),
    ("sept", 9, E, false),
    ("oct", 10, E, false),
    ("nov", 11, E, false),
    ("dec", 12, E, false),
];

pub(super) fn lookup_month(word: &str, lang: Lang) -> Option<u8> {
    MONTHS.iter().find_map(|(name, n, tag, suffix)| {
        if !allowed(*tag, lang) {
            return None;
        }
        let hit = if *suffix {
            word.starts_with(name) && word.len() - name.len() <= 3
        } else {
            word == *name
        };
        hit.then_some(*n)
    })
}

/// 0 = pazar … 6 = cumartesi.
pub(super) fn lookup_weekday(word: &str, lang: Lang) -> Option<u8> {
    let table: &[(&str, u8, Tag)] = &[
        ("pazar", 0, T),
        ("pazartesi", 1, T),
        ("sali", 2, T),
        ("carsamba", 3, T),
        ("persembe", 4, T),
        ("cuma", 5, T),
        ("cumartesi", 6, T),
        ("sunday", 0, E),
        ("monday", 1, E),
        ("tuesday", 2, E),
        ("wednesday", 3, E),
        ("thursday", 4, E),
        ("friday", 5, E),
        ("saturday", 6, E),
    ];
    table
        .iter()
        .find(|(n, _, tag)| *n == word && allowed(*tag, lang))
        .map(|(_, d, _)| *d)
}
