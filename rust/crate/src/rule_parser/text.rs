//! Türkçe-doğru küçük harf, ASCII katlama ve jetonlayıcı.

/// Tek karakter için Türkçe küçük harf: İ→i, I→ı (std `to_lowercase` I→i yapar; TR için yanlış).
fn lower_tr_char(c: char) -> char {
    match c {
        'İ' => 'i',
        'I' => 'ı',
        _ => c.to_lowercase().next().unwrap_or(c),
    }
}

/// Türkçe kurallı küçük harfe çevirme.
pub fn lower_tr(s: &str) -> String {
    s.chars().map(lower_tr_char).collect()
}

/// Eşleştirme anahtarı: Türkçe küçük harf, sonra ı→i ş→s ç→c ğ→g ö→o ü→u.
pub(super) fn fold_char(c: char) -> char {
    match lower_tr_char(c) {
        'ı' => 'i',
        'ş' => 's',
        'ç' => 'c',
        'ğ' => 'g',
        'ö' => 'o',
        'ü' => 'u',
        x => x,
    }
}

pub(super) enum Kind {
    /// Rakamlar ve aralarındaki `.`/`,` ayırıcıları (ham).
    Num(String),
    /// Katlanmış sözcük (harf+rakam, harfle başlar).
    Word(String),
    Sym(char),
}

pub(super) struct Tok {
    pub kind: Kind,
    /// Özgün yazım (büyük/küçük harf denetimi için).
    pub raw: String,
    /// Önceki karakterle arada boşluk yok (ör. `-250` içindeki tire ile rakam).
    pub glued: bool,
}

pub(super) fn tokenize(input: &str) -> Vec<Tok> {
    let chars: Vec<char> = input.chars().collect();
    let glued = |s: usize| {
        s.checked_sub(1)
            .and_then(|p| chars.get(p))
            .is_some_and(|c| !c.is_whitespace())
    };
    let mut out = Vec::new();
    let mut i = 0usize;
    while let Some(&c) = chars.get(i) {
        if c.is_whitespace() {
            i += 1;
        } else if c.is_ascii_digit() {
            let start = i;
            i += 1;
            while let Some(&d) = chars.get(i) {
                let sep_then_digit =
                    (d == '.' || d == ',') && chars.get(i + 1).is_some_and(|n| n.is_ascii_digit());
                if d.is_ascii_digit() || sep_then_digit {
                    i += 1;
                } else {
                    break;
                }
            }
            let raw: String = chars.get(start..i).unwrap_or_default().iter().collect();
            out.push(Tok {
                kind: Kind::Num(raw.clone()),
                raw,
                glued: glued(start),
            });
        } else if c.is_alphabetic() {
            let start = i;
            i += 1;
            while chars.get(i).is_some_and(|d| d.is_alphanumeric()) {
                i += 1;
            }
            let raw: String = chars.get(start..i).unwrap_or_default().iter().collect();
            let folded: String = raw.chars().map(fold_char).collect();
            out.push(Tok {
                kind: Kind::Word(folded),
                raw,
                glued: glued(start),
            });
        } else {
            let s = match c {
                '’' => '\'',
                '–' | '−' => '-',
                _ => c,
            };
            out.push(Tok {
                kind: Kind::Sym(s),
                raw: c.to_string(),
                glued: glued(i),
            });
            i += 1;
        }
    }
    out
}
