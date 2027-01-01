//! LIFE-106 — içgörü güven düzeyi çekirdeği (Spearman + gecikme + BH-FDR).
//!
//! Dart eşi: `lib/domain/insights/insight_confidence.dart`. İkisi
//! `test/fixtures/insights/confidence_vectors.json` ile eşit çıkar (ρ için mutlak
//! tolerans 1e-9; p ve q için GÖRELİ tolerans |a−b| ≤ 1e-9·max(|a|,|b|) + 1e-300,
//! çünkü p kuyrukta 1e-30 gibi değerlere iner ve mutlak 1e-9 orada her yanlış
//! değeri geçirir; n, durum, düzey, işaret uyuşmazlığı birebir). Köprü yüzeyi `api/insights.rs`.
//! Yalnız ilişkinin güvenilirliğini söyler; nedensellik iddia etmez.
//!
//! Kurallar: yerel gün anahtarı `YYYY-MM-DD`; gecikme L ∈ {0,…,7}: x(gün d) ↔ y(gün d+L),
//! yalnız iki seride de gözlem olan günler (n). n < 14 → yetersiz veri (ρ/p/q/düzey yok).
//! Sabit seri → ρ tanımsız (`ConstantSeries`), NaN üretilmez; düzey `Insufficient` kalır
//! (sıralar ancak değerler sabitse sabittir, bu durumda Pearson da tanımsızdır ve içgörü
//! kartı hiç üretilmez → ekranda "yetersiz veri" yanlış okuması oluşmaz).
//! p: t = ρ·sqrt((n−2)/(1−ρ²)), df = n−2, iki yönlü; |ρ| = 1 → p = 0.
//! q: durumu `Ok` olan testlere BH-FDR.
//! İşaret uyuşmazlığı: ham değerlerdeki Pearson r ile ρ zıt işaretliyse (kart cümlesi Pearson'dan,
//! güven Spearman'dan gelir) `sign_conflict` true olur ve düzey en çok `Uncertain` olur.

pub mod fdr;
pub mod spearman;

#[cfg(test)]
mod tests;

use std::collections::BTreeMap;

/// Bir ilişkinin gösterilebilmesi için en az eşleşen gün (E7).
pub const MIN_CONFIDENCE_DAYS: usize = 14;
/// "Yüksek" düzey için en az eşleşen gün.
pub const HIGH_CONFIDENCE_DAYS: usize = 28;
/// Düzey eşikleri (q, kesin küçüktür).
pub const HIGH_CONFIDENCE_Q: f64 = 0.01;
pub const MEDIUM_CONFIDENCE_Q: f64 = 0.05;
pub const LOW_CONFIDENCE_Q: f64 = 0.10;
/// Taranan gecikmeler (gün): aynı gün + 7 güne kadar (LIFE-119).
pub const INSIGHT_LAGS: [u8; 8] = [0, 1, 2, 3, 4, 5, 6, 7];

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Confidence {
    Insufficient,
    Uncertain,
    Low,
    Medium,
    High,
}

impl Confidence {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Insufficient => "insufficient",
            Self::Uncertain => "uncertain",
            Self::Low => "low",
            Self::Medium => "medium",
            Self::High => "high",
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Status {
    Ok,
    InsufficientDays,
    ConstantSeries,
}

impl Status {
    pub fn as_str(self) -> &'static str {
        match self {
            Self::Ok => "ok",
            Self::InsufficientDays => "insufficient_days",
            Self::ConstantSeries => "constant_series",
        }
    }
}

/// Tek (çift × gecikme) testinin sonucu.
#[derive(Clone, Debug, PartialEq)]
pub struct LagTest {
    pub n: usize,
    pub lag: u8,
    pub status: Status,
    pub rho: Option<f64>,
    pub p: Option<f64>,
    pub q: Option<f64>,
    pub level: Confidence,
    /// Pearson r ile Spearman ρ zıt işaretli (aykırı değer etkisi şüphesi).
    pub sign_conflict: bool,
}

/// Düzey sınıflandırması (yalnız durumu `Ok` olan test için anlamlı).
pub fn classify(q: f64, n: usize) -> Confidence {
    if q < HIGH_CONFIDENCE_Q && n >= HIGH_CONFIDENCE_DAYS {
        Confidence::High
    } else if q < MEDIUM_CONFIDENCE_Q {
        Confidence::Medium
    } else if q < LOW_CONFIDENCE_Q {
        Confidence::Low
    } else {
        Confidence::Uncertain
    }
}

/// `YYYY-MM-DD` → takvim günü numarası; geçersizse `None`.
pub fn day_number(key: &str) -> Option<i64> {
    let b = key.as_bytes();
    if b.len() != 10 || b.get(4) != Some(&b'-') || b.get(7) != Some(&b'-') {
        return None;
    }
    let digits = |s: &str| s.bytes().all(|c| c.is_ascii_digit());
    let (ys, ms, ds) = (key.get(0..4)?, key.get(5..7)?, key.get(8..10)?);
    if !(digits(ys) && digits(ms) && digits(ds)) {
        return None;
    }
    let y: i64 = ys.parse().ok()?;
    let m: i64 = ms.parse().ok()?;
    let d: i64 = ds.parse().ok()?;
    if !(1..=12).contains(&m) || d < 1 {
        return None;
    }
    let leap = (y % 4 == 0 && y % 100 != 0) || y % 400 == 0;
    let max_day = match m {
        2 if leap => 29,
        2 => 28,
        4 | 6 | 9 | 11 => 30,
        _ => 31,
    };
    if d > max_day {
        return None;
    }
    // Howard Hinnant, days_from_civil.
    let yy = if m <= 2 { y - 1 } else { y };
    let era = yy.div_euclid(400);
    let yoe = yy - era * 400;
    let doy = (153 * (m + if m > 2 { -3 } else { 9 }) + 2) / 5 + d - 1;
    let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy;
    Some(era * 146_097 + doe - 719_468)
}

/// One daily series, ready for many tests: day numbers ascending, each once, with finite values.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct DaySeries {
    days: Vec<i64>,
    values: Vec<f64>,
}

impl DaySeries {
    /// Keys that are no valid day and values that are not finite are left out.
    pub fn of(series: &BTreeMap<String, f64>) -> Self {
        Self::from_days(
            series
                .iter()
                .filter_map(|(k, v)| day_number(k).map(|d| (d, *v))),
        )
    }

    /// From day numbers in any order. Of a repeated day the last value counts.
    pub fn from_days(entries: impl IntoIterator<Item = (i64, f64)>) -> Self {
        let by_day: BTreeMap<i64, f64> = entries.into_iter().collect();
        let (days, values) = by_day.into_iter().filter(|(_, v)| v.is_finite()).unzip();
        Self { days, values }
    }

    /// The values of both series on the days that `self` has and `y` has `lag` days later.
    fn paired(&self, y: &Self, lag: u8) -> (Vec<f64>, Vec<f64>) {
        let most = self.days.len().min(y.days.len());
        let (mut xs, mut ys) = (Vec::with_capacity(most), Vec::with_capacity(most));
        let mut later = y.days.iter().zip(&y.values).peekable();
        for (day, x) in self.days.iter().zip(&self.values) {
            let wanted = day + i64::from(lag);
            while later.next_if(|(d, _)| **d < wanted).is_some() {}
            if let Some((_, v)) = later.next_if(|(d, _)| **d == wanted) {
                xs.push(*x);
                ys.push(*v);
            }
        }
        (xs, ys)
    }
}

/// x(gün d) ↔ y(gün d + lag) testi. q ve düzey [`apply_fdr`] ile dolar.
pub fn assess_lag(x: &BTreeMap<String, f64>, y: &BTreeMap<String, f64>, lag: u8) -> LagTest {
    assess_lag_days(&DaySeries::of(x), &DaySeries::of(y), lag)
}

/// [`assess_lag`] on series whose day keys are already read.
pub fn assess_lag_days(x: &DaySeries, y: &DaySeries, lag: u8) -> LagTest {
    let (xs, ys) = x.paired(y, lag);
    let n = xs.len();
    let base = LagTest {
        n,
        lag,
        status: Status::InsufficientDays,
        rho: None,
        p: None,
        q: None,
        level: Confidence::Insufficient,
        sign_conflict: false,
    };
    if n < MIN_CONFIDENCE_DAYS {
        return base;
    }
    match spearman::spearman_rho(&xs, &ys) {
        None => LagTest {
            status: Status::ConstantSeries,
            ..base
        },
        Some(rho) => {
            let conflict = spearman::pearson_r(&xs, &ys)
                .is_some_and(|pr| (pr > 0.0 && rho < 0.0) || (pr < 0.0 && rho > 0.0));
            LagTest {
                status: Status::Ok,
                rho: Some(rho),
                p: Some(spearman::spearman_p(rho, n)),
                sign_conflict: conflict,
                ..base
            }
        }
    }
}

/// The tests of one scan, after BH-FDR over all of them, in the order of the Dart twin
/// (`confidenceFamilyOf`): every i != j, every lag; at lag 0 a pair is tested once (i < j).
/// x = `series[i]`, y = `series[j]`.
pub fn confidence_family_days(series: &[DaySeries], lags: &[u8]) -> Vec<LagTest> {
    let mut tests = Vec::new();
    for (i, x) in series.iter().enumerate() {
        for (j, y) in series.iter().enumerate() {
            if i == j {
                continue;
            }
            for &lag in lags.iter().filter(|lag| **lag != 0 || i < j) {
                tests.push(assess_lag_days(x, y, lag));
            }
        }
    }
    apply_fdr(&mut tests);
    tests
}

/// [`confidence_family_days`] with names: (a, b, lag, test). A kind without a series counts as
/// an empty one.
pub fn confidence_family(
    kinds: &[&str],
    series: &BTreeMap<String, BTreeMap<String, f64>>,
    lags: &[u8],
) -> Vec<(String, String, u8, LagTest)> {
    let days: Vec<DaySeries> = kinds
        .iter()
        .map(|k| series.get(*k).map(DaySeries::of).unwrap_or_default())
        .collect();
    let mut names = Vec::new();
    for (i, a) in kinds.iter().enumerate() {
        for (j, b) in kinds.iter().enumerate() {
            if i != j {
                for _ in lags.iter().filter(|lag| **lag != 0 || i < j) {
                    names.push(((*a).to_string(), (*b).to_string()));
                }
            }
        }
    }
    names
        .into_iter()
        .zip(confidence_family_days(&days, lags))
        .map(|((a, b), t)| (a, b, t.lag, t))
        .collect()
}

/// Aynı taramadaki testlere BH-FDR uygular (yerinde); yalnız `Ok` testler m'ye girer.
pub fn apply_fdr(tests: &mut [LagTest]) {
    let ok: Vec<(usize, f64)> = tests
        .iter()
        .enumerate()
        .filter(|(_, t)| t.status == Status::Ok)
        .filter_map(|(i, t)| t.p.map(|p| (i, p)))
        .collect();
    let ps: Vec<f64> = ok.iter().map(|(_, p)| *p).collect();
    let qs = fdr::benjamini_hochberg(&ps);
    for ((i, _), q) in ok.iter().zip(qs) {
        if let Some(t) = tests.get_mut(*i) {
            t.q = Some(q);
            t.level = if t.sign_conflict {
                Confidence::Uncertain
            } else {
                classify(q, t.n)
            };
        }
    }
}
