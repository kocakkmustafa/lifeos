//! Açık veri tipleri (saf; saat okumaz, dış bağımlılık yok).

use std::fmt;

use super::civil::{civil_from_days, days_from_civil};

/// Ayrıştırma dili. `Auto`: iki dilin sözcükleri açık, sayı biçimi belirsizse `Ambiguous`.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Lang {
    Tr,
    En,
    Auto,
}

/// Takvim günü (saat dilimsiz).
#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
pub struct LocalDate {
    pub year: i32,
    pub month: u8,
    pub day: u8,
}

impl LocalDate {
    /// Geçersiz gün/ay için `None` (ör. 31 Şubat).
    pub fn new(year: i32, month: u8, day: u8) -> Option<Self> {
        if !(1..=12).contains(&month) || day == 0 {
            return None;
        }
        let (y2, m2, d2) = civil_from_days(days_from_civil(
            i64::from(year),
            i64::from(month),
            i64::from(day),
        ));
        if y2 == i64::from(year) && m2 == i64::from(month) && d2 == i64::from(day) {
            Some(Self { year, month, day })
        } else {
            None
        }
    }

    fn days(self) -> i64 {
        days_from_civil(
            i64::from(self.year),
            i64::from(self.month),
            i64::from(self.day),
        )
    }

    /// `n` gün sonrası (negatif: önce).
    pub fn add_days(self, n: i64) -> Self {
        let (y, m, d) = civil_from_days(self.days().saturating_add(n));
        Self {
            year: i32::try_from(y).unwrap_or(self.year),
            month: u8::try_from(m).unwrap_or(self.month),
            day: u8::try_from(d).unwrap_or(self.day),
        }
    }

    /// 0 = pazar … 6 = cumartesi.
    pub fn weekday(self) -> u8 {
        u8::try_from((self.days() + 4).rem_euclid(7)).unwrap_or(0)
    }
}

impl fmt::Display for LocalDate {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "{:04}-{:02}-{:02}", self.year, self.month, self.day)
    }
}

/// Bir alanın sonucu: yok · kesin değer · belirsiz (yanlış değer yerine).
#[derive(Clone, Debug, PartialEq, Eq)]
pub enum Field<T> {
    Absent,
    Value(T),
    Ambiguous,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Currency {
    Try,
    Usd,
    Eur,
    Gbp,
}

impl Currency {
    /// ISO 4217 kodu.
    pub fn code(self) -> &'static str {
        match self {
            Currency::Try => "TRY",
            Currency::Usd => "USD",
            Currency::Eur => "EUR",
            Currency::Gbp => "GBP",
        }
    }
}

/// Tutar: küçük birim (kuruş/cent) + para birimi.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Amount {
    pub minor: i64,
    pub currency: Currency,
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Unit {
    Kg,
    G,
    Km,
    M,
    L,
    Ml,
    Kcal,
    Steps,
    Glass,
}

impl Unit {
    /// Kanonik birim adı.
    pub fn canonical(self) -> &'static str {
        match self {
            Unit::Kg => "kg",
            Unit::G => "g",
            Unit::Km => "km",
            Unit::M => "m",
            Unit::L => "l",
            Unit::Ml => "ml",
            Unit::Kcal => "kcal",
            Unit::Steps => "steps",
            Unit::Glass => "glass",
        }
    }
}

/// Ondalık sayı: `mantissa / 10^scale`, sondaki sıfırlar atılmış (karşılaştırma doğru çalışır).
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Decimal {
    mantissa: i64,
    scale: u8,
}

impl Decimal {
    pub fn new(mut mantissa: i64, mut scale: u8) -> Self {
        while scale > 0 && mantissa % 10 == 0 {
            mantissa /= 10;
            scale -= 1;
        }
        Self { mantissa, scale }
    }

    pub fn from_int(n: i64) -> Self {
        Self::new(n, 0)
    }

    /// Yalnız rakamlardan; en çok 18 rakam.
    pub(super) fn from_digits(int_part: &str, frac: &str) -> Option<Self> {
        let all = format!("{int_part}{frac}");
        if all.is_empty() || all.len() > 18 || !all.bytes().all(|b| b.is_ascii_digit()) {
            return None;
        }
        let m: i64 = all.parse().ok()?;
        Some(Self::new(m, u8::try_from(frac.len()).ok()?))
    }

    pub fn scale(self) -> u8 {
        self.scale
    }

    /// Tam sayıysa değeri.
    pub fn as_int(self) -> Option<i64> {
        (self.scale == 0).then_some(self.mantissa)
    }

    /// +0,5 (yalnız tam sayıya).
    pub(super) fn plus_half(self) -> Option<Self> {
        let m = self.as_int()?.checked_mul(10)?.checked_add(5)?;
        Some(Self::new(m, 1))
    }

    fn den(self) -> i128 {
        10_i128.pow(u32::from(self.scale))
    }

    /// `değer × factor` tam sayıysa o, değilse `None`.
    pub(super) fn exact_times(self, factor: i64) -> Option<i64> {
        let num = i128::from(self.mantissa).checked_mul(i128::from(factor))?;
        let den = self.den();
        if num % den != 0 {
            return None;
        }
        i64::try_from(num / den).ok()
    }

    /// `değer × factor`, yarıdan yukarı yuvarlanmış.
    pub(super) fn rounded_times(self, factor: i64) -> Option<i64> {
        let num = i128::from(self.mantissa).checked_mul(i128::from(factor))?;
        let den = self.den();
        i64::try_from((num * 2 + den) / (den * 2)).ok()
    }
}

impl fmt::Display for Decimal {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        let digits = self.mantissa.unsigned_abs().to_string();
        let sign = if self.mantissa < 0 { "-" } else { "" };
        let scale = usize::from(self.scale);
        if scale == 0 {
            return write!(f, "{sign}{digits}");
        }
        let padded = format!("{digits:0>width$}", width = scale + 1);
        let split = padded.len() - scale;
        let (int_part, frac) = padded.split_at(split);
        write!(f, "{sign}{int_part}.{frac}")
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct Quantity {
    pub value: Decimal,
    pub unit: Unit,
}

/// Tek cümlenin alanları. Her alan için `Absent` / `Value` / `Ambiguous`.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ParseResult {
    pub amount: Field<Amount>,
    pub quantity: Field<Quantity>,
    /// Süre, saniye cinsinden.
    pub duration_seconds: Field<i64>,
    pub date: Field<LocalDate>,
}
