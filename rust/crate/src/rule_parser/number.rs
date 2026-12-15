//! Sayı biçimi çözümü (TR `1.250,50` · EN `1,250.50`) ve yazıyla sayılar.

use super::types::{Decimal, Lang};

pub(super) enum Num {
    Val(Decimal),
    /// Dil verilmeden iki anlamlı (ör. `1.500`) ya da seçilen dille çelişen biçim.
    Ambiguous,
    /// Sayı değil (ör. `12.12.2026`).
    Invalid,
}

fn all_digits(s: &str) -> bool {
    !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit())
}

/// Binlik grupları: ilk 1-3 rakam (başı 0 değil), sonrakiler tam 3 rakam.
fn valid_groups(groups: &[&str]) -> bool {
    let Some((first, rest)) = groups.split_first() else {
        return false;
    };
    all_digits(first)
        && (1..=3).contains(&first.len())
        && !first.starts_with('0')
        && rest.iter().all(|g| g.len() == 3 && all_digits(g))
}

fn dec(int_part: &str, frac: &str) -> Num {
    Decimal::from_digits(int_part, frac).map_or(Num::Invalid, Num::Val)
}

fn thousands(groups: &[&str]) -> Num {
    if valid_groups(groups) {
        dec(&groups.concat(), "")
    } else {
        Num::Invalid
    }
}

pub(super) fn parse_number(raw: &str, lang: Lang) -> Num {
    if raw.is_empty()
        || !raw
            .chars()
            .all(|c| c.is_ascii_digit() || c == '.' || c == ',')
    {
        return Num::Invalid;
    }
    let dots = raw.matches('.').count();
    let commas = raw.matches(',').count();
    if dots == 0 && commas == 0 {
        return dec(raw, "");
    }
    if raw.split(['.', ',']).any(str::is_empty) {
        return Num::Invalid;
    }
    if dots > 0 && commas > 0 {
        // Son ayırıcı ondalıktır, öteki binliktir.
        let Some(dec_sep) = raw.chars().rev().find(|c| *c == '.' || *c == ',') else {
            return Num::Invalid;
        };
        let thou_sep = if dec_sep == '.' { ',' } else { '.' };
        if raw.matches(dec_sep).count() != 1 {
            return Num::Invalid;
        }
        let Some((int_part, frac)) = raw.split_once(dec_sep) else {
            return Num::Invalid;
        };
        let groups: Vec<&str> = int_part.split(thou_sep).collect();
        if !valid_groups(&groups) || !all_digits(frac) {
            return Num::Invalid;
        }
        let lang_ok = match lang {
            Lang::Tr => dec_sep == ',',
            Lang::En => dec_sep == '.',
            Lang::Auto => true,
        };
        if !lang_ok {
            return Num::Ambiguous;
        }
        return dec(&groups.concat(), frac);
    }
    let sep = if dots > 0 { '.' } else { ',' };
    let count = dots + commas;
    if count == 1 {
        let Some((a, b)) = raw.split_once(sep) else {
            return Num::Invalid;
        };
        let three = b.len() == 3 && (1..=3).contains(&a.len()) && !a.starts_with('0');
        if three {
            return match (lang, sep) {
                (Lang::Auto, _) => Num::Ambiguous,
                (Lang::Tr, '.') | (Lang::En, ',') => dec(&format!("{a}{b}"), ""),
                _ => dec(a, b),
            };
        }
        if lang == Lang::En && sep == ',' {
            return Num::Ambiguous;
        }
        return dec(a, b);
    }
    // Aynı ayırıcı birden çok kez: yalnız binlik olabilir.
    let groups: Vec<&str> = raw.split(sep).collect();
    if !valid_groups(&groups) {
        return Num::Invalid;
    }
    let lang_ok = match lang {
        Lang::Auto => true,
        Lang::Tr => sep == '.',
        Lang::En => sep == ',',
    };
    if lang_ok {
        thousands(&groups)
    } else {
        Num::Ambiguous
    }
}

#[derive(Clone, Copy)]
pub(super) enum NumWord {
    Unit(u32),
    Tens(u32),
    Hundred,
    Thousand,
}

/// Yazıyla sayı sözcüğü (katlanmış). TR: bir…dokuz, on…doksan, yüz, bin · EN: one…nineteen, twenty…ninety, hundred, thousand.
pub(super) fn numword(w: &str, lang: Lang) -> Option<NumWord> {
    use NumWord::{Hundred, Tens, Thousand, Unit};
    let tr = lang != Lang::En;
    let en = lang != Lang::Tr;
    if tr {
        let hit = match w {
            "bir" => Some(Unit(1)),
            "iki" => Some(Unit(2)),
            "uc" => Some(Unit(3)),
            "dort" => Some(Unit(4)),
            "bes" => Some(Unit(5)),
            "alti" => Some(Unit(6)),
            "yedi" => Some(Unit(7)),
            "sekiz" => Some(Unit(8)),
            "dokuz" => Some(Unit(9)),
            "on" => Some(Tens(10)),
            "yirmi" => Some(Tens(20)),
            "otuz" => Some(Tens(30)),
            "kirk" => Some(Tens(40)),
            "elli" => Some(Tens(50)),
            "altmis" => Some(Tens(60)),
            "yetmis" => Some(Tens(70)),
            "seksen" => Some(Tens(80)),
            "doksan" => Some(Tens(90)),
            "yuz" => Some(Hundred),
            "bin" => Some(Thousand),
            _ => None,
        };
        if hit.is_some() {
            return hit;
        }
    }
    if en {
        return match w {
            "one" => Some(Unit(1)),
            "two" => Some(Unit(2)),
            "three" => Some(Unit(3)),
            "four" => Some(Unit(4)),
            "five" => Some(Unit(5)),
            "six" => Some(Unit(6)),
            "seven" => Some(Unit(7)),
            "eight" => Some(Unit(8)),
            "nine" => Some(Unit(9)),
            "ten" => Some(Unit(10)),
            "eleven" => Some(Unit(11)),
            "twelve" => Some(Unit(12)),
            "thirteen" => Some(Unit(13)),
            "fourteen" => Some(Unit(14)),
            "fifteen" => Some(Unit(15)),
            "sixteen" => Some(Unit(16)),
            "seventeen" => Some(Unit(17)),
            "eighteen" => Some(Unit(18)),
            "nineteen" => Some(Unit(19)),
            "twenty" => Some(Tens(20)),
            "thirty" => Some(Tens(30)),
            "forty" => Some(Tens(40)),
            "fifty" => Some(Tens(50)),
            "sixty" => Some(Tens(60)),
            "seventy" => Some(Tens(70)),
            "eighty" => Some(Tens(80)),
            "ninety" => Some(Tens(90)),
            "hundred" => Some(Hundred),
            "thousand" => Some(Thousand),
            _ => None,
        };
    }
    None
}
