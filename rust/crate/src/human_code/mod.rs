//! İnsan Kodu Biçimi v1 (RK1 kurtarma, TC1 taşıma) — yalnız biçim (LIFE-186).
//! Kriptografi Rust'a taşınmaz; tek istisna sağlama simgeleri için gereken
//! SHA-256 özetidir (std'de yok, yeni bağımlılık eklenmedi). Dart
//! `lib/core/crypto/human_code.dart` ile aynı vektörleri
//! (`test/fixtures/human_code/vectors.json`) geçer.

pub(crate) mod sha256;

#[cfg(test)]
mod tests;

/// Kod türü; önek ve sağlama alan adı türe bağlıdır.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Kind {
    Recovery,
    Transfer,
}

impl Kind {
    pub fn prefix(self) -> &'static str {
        match self {
            Kind::Recovery => "RK1",
            Kind::Transfer => "TC1",
        }
    }

    fn domain_kind(self) -> &'static str {
        match self {
            Kind::Recovery => "recovery",
            Kind::Transfer => "transfer",
        }
    }
}

/// Kodlama hatası: bayt uzunluğu 16 değil.
#[derive(Debug, PartialEq, Eq)]
pub struct BadLength;

pub const BYTE_LENGTH: usize = 16;
const ALPHABET: &[u8; 32] = b"0123456789ABCDEFGHJKMNPQRSTVWXYZ";
const DATA_SYMBOLS: usize = 26;
const CHECK_SYMBOLS: usize = 6;
const TOTAL_SYMBOLS: usize = DATA_SYMBOLS + CHECK_SYMBOLS;

fn bits_of(bytes: &[u8]) -> Vec<u8> {
    bytes
        .iter()
        .flat_map(|b| (0..8).rev().map(move |i| (b >> i) & 1))
        .collect()
}

fn symbols_of(bits: &[u8]) -> String {
    bits.chunks(5)
        .map(|chunk| {
            let idx = chunk
                .iter()
                .fold(0usize, |acc, b| (acc << 1) | usize::from(*b));
            ALPHABET.get(idx).copied().map_or('?', char::from)
        })
        .collect()
}

fn check_of(kind: Kind, bytes: &[u8]) -> String {
    let mut msg = format!("lifeos.human-code.v1.{}", kind.domain_kind()).into_bytes();
    msg.push(0);
    msg.extend_from_slice(bytes);
    let digest = sha256::sha256(&msg);
    let bits = bits_of(&digest);
    symbols_of(bits.get(..5 * CHECK_SYMBOLS).unwrap_or(&[]))
}

/// `PREFIX-XXXX-…-XXXX` (43 karakter).
pub fn encode(kind: Kind, bytes: &[u8]) -> Result<String, BadLength> {
    if bytes.len() != BYTE_LENGTH {
        return Err(BadLength);
    }
    let mut bits = bits_of(bytes);
    bits.extend([0u8, 0u8]); // 128 → 130 bit
    let full = symbols_of(&bits) + &check_of(kind, bytes);
    let groups: Vec<&str> = full
        .as_bytes()
        .chunks(4)
        .filter_map(|c| std::str::from_utf8(c).ok())
        .collect();
    Ok(format!("{}-{}", kind.prefix(), groups.join("-")))
}

const TRIM_CHARS: &str = "\"'()[]<>.,;:";

fn is_dropped(c: char) -> bool {
    c.is_whitespace()
        || c == '-'
        || matches!(
            c,
            '\u{00a0}'
                | '\u{2010}'..='\u{2015}'
                | '\u{fe58}'
                | '\u{fe63}'
                | '\u{ff0d}'
                | '\u{200b}'..='\u{200d}'
                | '\u{2212}'
                | '\u{2060}'
                | '\u{feff}'
        )
}

fn normalize(input: &str) -> Option<String> {
    let trimmable = |c: char| TRIM_CHARS.contains(c) || is_dropped(c);
    let trimmed = input.trim_matches(trimmable);
    if trimmed.is_empty() {
        return None;
    }
    Some(
        trimmed
            .chars()
            .filter(|c| !is_dropped(*c))
            // Yalnız ASCII, `ı` ve `ſ`: Dart eşiyle aynı sonuç (`ß` harf kalır).
            .map(|c| match c.to_ascii_uppercase() {
                'O' => '0',
                'I' | 'L' | 'ı' => '1',
                'ſ' => 'S',
                other => other,
            })
            .collect(),
    )
}

const MIN_NEWER_SYMBOLS: usize = 16;

/// Kod bu türün DAHA YENİ bir biçimine mi benziyor (`TC2-…`, `RK3-…`)? Yalnız
/// doğru iletiyi seçmek içindir; [`parse`] yine `None` verir. Dart eşi:
/// `HumanCode.looksNewer`.
pub fn looks_newer(kind: Kind, input: &str) -> bool {
    let Some(normalized) = normalize(input) else {
        return false;
    };
    let Some(family) = kind.prefix().strip_suffix('1') else {
        return false;
    };
    let Some(rest) = normalized.strip_prefix(family) else {
        return false;
    };
    let Some(symbols) = rest.strip_prefix(|c: char| ('2'..='9').contains(&c)) else {
        return false;
    };
    symbols.chars().count() >= MIN_NEWER_SYMBOLS
        && symbols
            .chars()
            .all(|c| ALPHABET.iter().any(|a| char::from(*a) == c))
        && parse(kind, &format!("{}{symbols}", kind.prefix())).is_none()
}

fn constant_time_eq(a: &[u8], b: &[u8]) -> bool {
    if a.len() != b.len() {
        return false;
    }
    a.iter().zip(b).fold(0u8, |acc, (x, y)| acc | (x ^ y)) == 0
}

/// Yapıştırılan metni ayrıştırır; geçersizse `None` (neden söylenmez).
pub fn parse(kind: Kind, input: &str) -> Option<Vec<u8>> {
    let normalized = normalize(input)?;
    let symbols = normalized.strip_prefix(kind.prefix())?;
    if symbols.chars().count() != TOTAL_SYMBOLS {
        return None;
    }
    let mut values = Vec::with_capacity(TOTAL_SYMBOLS);
    for c in symbols.chars() {
        let idx = ALPHABET.iter().position(|a| char::from(*a) == c)?;
        values.push(idx);
    }
    let mut bits: Vec<u8> = Vec::with_capacity(DATA_SYMBOLS * 5);
    for v in values.iter().take(DATA_SYMBOLS) {
        for i in (0..5).rev() {
            bits.push(u8::from((v >> i) & 1 == 1));
        }
    }
    // Tek kanonik yazım: dolgu bitleri 0 olmalı.
    if bits.get(BYTE_LENGTH * 8..)?.iter().any(|b| *b != 0) {
        return None;
    }
    let bytes: Vec<u8> = bits
        .get(..BYTE_LENGTH * 8)?
        .chunks(8)
        .map(|c| c.iter().fold(0u8, |acc, b| (acc << 1) | b))
        .collect();
    let expected = check_of(kind, &bytes);
    let actual: String = symbols.chars().skip(DATA_SYMBOLS).collect();
    constant_time_eq(expected.as_bytes(), actual.as_bytes()).then_some(bytes)
}
