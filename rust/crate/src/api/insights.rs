//! The statistics of the connection scan for Dart (thin wrapper of `crate::insights`).
//!
//! Only numbers cross: day numbers and values in, one column per result out. Names stay in Dart.
//! Dart twin: `confidenceFamilyOf` in `lib/domain/insights/insight_confidence.dart`; shared
//! examples: `test/fixtures/insights/`.

use crate::insights::{confidence_family_days, Confidence, DaySeries, LagTest, Status};

/// One entry per test, in the order of the Dart twin.
#[derive(Debug, Clone, PartialEq)]
pub struct InsightFamily {
    pub n: Vec<i32>,
    /// 0 ok, 1 insufficient days, 2 constant series.
    pub status: Vec<u8>,
    /// `rho`, `p` and `q` are NaN unless the status is ok.
    pub rho: Vec<f64>,
    pub p: Vec<f64>,
    pub q: Vec<f64>,
    /// 0 insufficient, 1 uncertain, 2 low, 3 medium, 4 high.
    pub level: Vec<u8>,
    /// 1 where Pearson and Spearman have opposite signs.
    pub sign_conflict: Vec<u8>,
}

fn status_code(s: Status) -> u8 {
    match s {
        Status::Ok => 0,
        Status::InsufficientDays => 1,
        Status::ConstantSeries => 2,
    }
}

fn level_code(c: Confidence) -> u8 {
    match c {
        Confidence::Insufficient => 0,
        Confidence::Uncertain => 1,
        Confidence::Low => 2,
        Confidence::Medium => 3,
        Confidence::High => 4,
    }
}

/// `days` and `values` hold all series one after the other, `lengths` the days of each.
#[flutter_rust_bridge::frb(sync)]
pub fn insight_family(
    lengths: Vec<i32>,
    days: Vec<i32>,
    values: Vec<f64>,
    lags: Vec<u8>,
) -> Result<InsightFamily, String> {
    if days.len() != values.len() {
        return Err("days and values differ in length".to_string());
    }
    let mut entries = days.into_iter().map(i64::from).zip(values);
    let mut series = Vec::with_capacity(lengths.len());
    for length in lengths {
        let length = usize::try_from(length).map_err(|_| "negative length".to_string())?;
        if entries.len() < length {
            return Err("more days announced than sent".to_string());
        }
        series.push(DaySeries::from_days(entries.by_ref().take(length)));
    }
    if entries.len() != 0 {
        return Err("more days sent than announced".to_string());
    }
    let tests = confidence_family_days(&series, &lags);
    let number = |f: fn(&LagTest) -> Option<f64>| -> Vec<f64> {
        tests.iter().map(|t| f(t).unwrap_or(f64::NAN)).collect()
    };
    Ok(InsightFamily {
        n: tests
            .iter()
            .map(|t| i32::try_from(t.n).unwrap_or(i32::MAX))
            .collect(),
        status: tests.iter().map(|t| status_code(t.status)).collect(),
        rho: number(|t| t.rho),
        p: number(|t| t.p),
        q: number(|t| t.q),
        level: tests.iter().map(|t| level_code(t.level)).collect(),
        sign_conflict: tests.iter().map(|t| u8::from(t.sign_conflict)).collect(),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn lengths_that_do_not_fit_are_refused() {
        for (lengths, days, values) in [
            (vec![2], vec![1], vec![1.0]),
            (vec![1], vec![1, 2], vec![1.0, 2.0]),
            (vec![-1], vec![], vec![]),
            (vec![1], vec![1], vec![]),
        ] {
            assert!(insight_family(lengths, days, values, vec![0]).is_err());
        }
        let none = insight_family(vec![0, 0], vec![], vec![], vec![0]);
        assert_eq!(none.map(|f| f.status), Ok(vec![1]));
    }
}
