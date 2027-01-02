//! Ortak vektör testleri (Dart ile aynı JSON).
// Test kodunda unwrap/expect/indexing/panic bilinçli: başarısızlık = test düşmesi.
#![allow(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::panic
)]

use std::collections::BTreeMap;
use std::collections::BTreeSet;
use std::sync::OnceLock;

use serde_json::Value;

use super::fdr::benjamini_hochberg;
use super::spearman::{spearman_rho, student_t_two_sided_p};
use super::*;

const VECTORS_JSON: &str =
    include_str!("../../../../test/fixtures/insights/confidence_vectors.json");

fn doc() -> &'static Value {
    static V: OnceLock<Value> = OnceLock::new();
    V.get_or_init(|| serde_json::from_str(VECTORS_JSON).unwrap())
}

fn list(key: &str) -> &'static Vec<Value> {
    doc()[key].as_array().unwrap()
}

fn tol() -> f64 {
    doc()["tolerance"].as_f64().unwrap()
}

/// civil_from_days (Hinnant) — testte gün anahtarı üretmek için.
fn day_key(days: i64) -> String {
    let z = days + 719_468;
    let era = z.div_euclid(146_097);
    let doe = z - era * 146_097;
    let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146_096) / 365;
    let y = yoe + era * 400;
    let doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
    let mp = (5 * doy + 2) / 153;
    let d = doy - (153 * mp + 2) / 5 + 1;
    let m = if mp < 10 { mp + 3 } else { mp - 9 };
    let y = if m <= 2 { y + 1 } else { y };
    format!("{y:04}-{m:02}-{d:02}")
}

fn series(v: &Value) -> BTreeMap<String, f64> {
    let v = match v.as_str() {
        Some(name) => &doc()["shared"][name],
        None => v,
    };
    let start = day_number(v["start"].as_str().unwrap()).unwrap();
    v["values"]
        .as_array()
        .unwrap()
        .iter()
        .enumerate()
        .filter(|(_, x)| !x.is_null())
        .map(|(i, x)| (day_key(start + i as i64), x.as_f64().unwrap()))
        .collect()
}

fn nums(v: &Value) -> Vec<f64> {
    v.as_array()
        .unwrap()
        .iter()
        .map(|x| x.as_f64().unwrap())
        .collect()
}

fn close(expected: &Value, actual: Option<f64>, t: f64, what: &str) {
    match (expected.as_f64(), actual) {
        (None, None) => {}
        (Some(e), Some(a)) => assert!((e - a).abs() <= t, "{what}: beklenen {e}, bulunan {a}"),
        (e, a) => panic!("{what}: beklenen {e:?}, bulunan {a:?}"),
    }
}

/// p/q için GÖRELİ tolerans: |a−b| ≤ t·max(|a|,|b|) + 1e-300. Kuyrukta p 1e-30 gibi
/// değerlere iner; mutlak 1e-9 orada her yanlış değeri geçirirdi.
fn close_rel(expected: &Value, actual: Option<f64>, t: f64, what: &str) {
    match (expected.as_f64(), actual) {
        (None, None) => {}
        (Some(e), Some(a)) => assert!(
            (e - a).abs() <= t * e.abs().max(a.abs()) + 1e-300,
            "{what}: beklenen {e}, bulunan {a}"
        ),
        (e, a) => panic!("{what}: beklenen {e:?}, bulunan {a:?}"),
    }
}

fn check(e: &Value, r: &LagTest, name: &str) {
    assert_eq!(r.n as u64, e["n"].as_u64().unwrap(), "{name} n");
    assert_eq!(
        r.status.as_str(),
        e["status"].as_str().unwrap(),
        "{name} status"
    );
    close(&e["rho"], r.rho, tol(), &format!("{name} rho"));
    close_rel(&e["p"], r.p, tol(), &format!("{name} p"));
    assert_eq!(
        r.sign_conflict,
        e["sign_conflict"].as_bool().unwrap_or(false),
        "{name} sign_conflict"
    );
    if e.get("q").is_some() {
        close_rel(&e["q"], r.q, tol(), &format!("{name} q"));
        assert_eq!(
            r.level.as_str(),
            e["level"].as_str().unwrap(),
            "{name} level"
        );
    }
}

#[test]
fn vector_counts_and_names() {
    assert!(list("cases").len() >= 25);
    assert_eq!(list("cases").len(), 34);
    assert_eq!(list("families").len(), 6);
    assert_eq!(list("scan_families").len(), 3);
    let names: Vec<&str> = list("cases")
        .iter()
        .chain(list("families").iter())
        .chain(list("scan_families").iter())
        .map(|c| c["name"].as_str().unwrap())
        .collect();
    assert_eq!(names.iter().collect::<BTreeSet<_>>().len(), names.len());
    assert_eq!(doc()["tolerance"].as_f64().unwrap(), 1e-9);
}

#[test]
fn constants_match_dart() {
    assert_eq!(MIN_CONFIDENCE_DAYS, 14);
    assert_eq!(HIGH_CONFIDENCE_DAYS, 28);
    assert_eq!(HIGH_CONFIDENCE_Q, 0.01);
    assert_eq!(MEDIUM_CONFIDENCE_Q, 0.05);
    assert_eq!(LOW_CONFIDENCE_Q, 0.10);
    assert_eq!(INSIGHT_LAGS, [0, 1, 2, 3, 4, 5, 6, 7]);
}

#[test]
fn cases_match_vectors() {
    for c in list("cases") {
        let name = c["name"].as_str().unwrap();
        let r = assess_lag(
            &series(&c["x"]),
            &series(&c["y"]),
            c["lag"].as_u64().unwrap() as u8,
        );
        check(&c["expected"], &r, name);
        for v in [r.rho, r.p].into_iter().flatten() {
            assert!(!v.is_nan(), "{name}: NaN sızdı");
        }
    }
}

#[test]
fn scan_families_match_vectors() {
    let expected_counts = [45usize, 45, 30];
    for (f, want) in list("scan_families").iter().zip(expected_counts) {
        let name = f["name"].as_str().unwrap();
        let kinds: Vec<&str> = f["kinds"]
            .as_array()
            .unwrap()
            .iter()
            .map(|k| k.as_str().unwrap())
            .collect();
        let by_kind: BTreeMap<String, BTreeMap<String, f64>> = kinds
            .iter()
            .map(|k| ((*k).to_string(), series(&f["series"][*k])))
            .collect();
        let lags: Vec<u8> = f["lags"]
            .as_array()
            .unwrap()
            .iter()
            .map(|l| l.as_u64().unwrap() as u8)
            .collect();
        let res = confidence_family(&kinds, &by_kind, &lags);
        let exp = f["expected"].as_array().unwrap();
        let k = kinds.len();
        assert_eq!(exp.len(), want, "{name} beklenen sayı");
        assert_eq!(exp.len(), k * (k - 1) / 2 + k * (k - 1) * (lags.len() - 1));
        assert_eq!(res.len(), exp.len(), "{name} sayı");
        for (i, (r, e)) in res.iter().zip(exp).enumerate() {
            let what = format!("{name}[{i}]");
            assert_eq!(r.0, e["a"].as_str().unwrap(), "{what} a");
            assert_eq!(r.1, e["b"].as_str().unwrap(), "{what} b");
            assert_eq!(u64::from(r.2), e["lag"].as_u64().unwrap(), "{what} lag");
            assert_eq!(r.3.n as u64, e["n"].as_u64().unwrap(), "{what} n");
            assert_eq!(
                r.3.status.as_str(),
                e["status"].as_str().unwrap(),
                "{what} status"
            );
            close_rel(&e["q"], r.3.q, tol(), &format!("{what} q"));
            assert_eq!(
                r.3.level.as_str(),
                e["level"].as_str().unwrap(),
                "{what} level"
            );
        }
    }
    // Varsayılan lag listesi = INSIGHT_LAGS.
    let f = &list("scan_families")[0];
    let by_kind: BTreeMap<String, BTreeMap<String, f64>> = ["alfa", "beta", "gama"]
        .iter()
        .map(|k| ((*k).to_string(), series(&f["series"][*k])))
        .collect();
    assert_eq!(
        confidence_family(&["alfa", "beta", "gama"], &by_kind, &INSIGHT_LAGS).len(),
        45
    );
}

#[test]
fn families_match_vectors() {
    for f in list("families") {
        let name = f["name"].as_str().unwrap();
        let mut res: Vec<LagTest> = f["tests"]
            .as_array()
            .unwrap()
            .iter()
            .map(|t| {
                assess_lag(
                    &series(&t["x"]),
                    &series(&t["y"]),
                    t["lag"].as_u64().unwrap() as u8,
                )
            })
            .collect();
        apply_fdr(&mut res);
        let exp = f["expected"].as_array().unwrap();
        assert_eq!(res.len(), exp.len(), "{name}");
        for (i, (r, e)) in res.iter().zip(exp).enumerate() {
            check(e, r, &format!("{name}[{i}]"));
        }
    }
}

#[test]
fn hand_rho() {
    let t = doc()["rho_hand_tolerance"].as_f64().unwrap();
    for v in list("rho_hand") {
        let r = spearman_rho(&nums(&v["x"]), &nums(&v["y"]));
        close(&v["expected"], r, t, v["name"].as_str().unwrap());
    }
}

#[test]
fn textbook_t_distribution() {
    for v in list("tdist_textbook") {
        let p = student_t_two_sided_p(v["t"].as_f64().unwrap(), v["df"].as_u64().unwrap() as u32);
        close_rel(&v["expected"], Some(p), tol(), v["name"].as_str().unwrap());
    }
}

#[test]
fn hand_bh() {
    for v in list("bh_hand") {
        let q = benjamini_hochberg(&nums(&v["p"]));
        let e = nums(&v["expected"]);
        assert_eq!(q.len(), e.len());
        for (a, b) in q.iter().zip(e.iter()) {
            assert!((a - b).abs() <= 1e-12, "{}: {a} != {b}", v["name"]);
        }
    }
}

#[test]
fn classify_table() {
    for v in list("classify") {
        let l = classify(v["q"].as_f64().unwrap(), v["n"].as_u64().unwrap() as usize);
        assert_eq!(l.as_str(), v["level"].as_str().unwrap());
    }
}

#[test]
fn day_numbers() {
    for v in list("days") {
        assert_eq!(
            day_number(v["key"].as_str().unwrap()),
            v["expected"].as_i64(),
            "{}",
            v["key"]
        );
    }
}

#[test]
fn sign_conflict_caps_level_at_uncertain() {
    let f = list("families")
        .iter()
        .find(|f| {
            f["name"]
                .as_str()
                .unwrap()
                .starts_with("isaret uyusmazligi")
        })
        .unwrap();
    let t = &f["tests"][0];
    let raw = assess_lag(&series(&t["x"]), &series(&t["y"]), 0);
    assert!(raw.sign_conflict);
    let mut r = vec![raw];
    apply_fdr(&mut r);
    assert!(r[0].rho.unwrap() < 0.0);
    assert!(r[0].q.unwrap() < MEDIUM_CONFIDENCE_Q);
    // Kural olmasaydı sınıflandırma "orta" olurdu (n=14 < 28).
    assert_eq!(classify(r[0].q.unwrap(), r[0].n), Confidence::Medium);
    assert_eq!(r[0].level, Confidence::Uncertain);
}

#[test]
fn rho_one_edge_and_insufficient() {
    let c = &list("cases")[2];
    let mut r = vec![assess_lag(&series(&c["x"]), &series(&c["y"]), 0)];
    apply_fdr(&mut r);
    assert_eq!(r[0].rho, Some(1.0));
    assert_eq!(r[0].p, Some(0.0));
    assert_eq!(r[0].q, Some(0.0));
    assert_eq!(r[0].level, Confidence::Medium);

    let c = &list("cases")[5];
    let mut r = vec![assess_lag(&series(&c["x"]), &series(&c["y"]), 0)];
    apply_fdr(&mut r);
    assert_eq!(r[0].n, 13);
    assert!(r[0].rho.is_none() && r[0].p.is_none() && r[0].q.is_none());
    assert_eq!(r[0].level, Confidence::Insufficient);
}

/// Whole scans through the function Dart calls, held to what the Dart code answers.
#[test]
fn family_vectors_match_dart() {
    let doc: Value = serde_json::from_str(include_str!(
        "../../../../test/fixtures/insights/family_vectors.json"
    ))
    .unwrap();
    let families = doc["families"].as_array().unwrap();
    assert_eq!(families.len(), 24);
    for f in families {
        let (mut lengths, mut days, mut values) = (vec![], vec![], vec![]);
        for s in f["series"].as_array().unwrap() {
            let s = series(s);
            lengths.push(s.len() as i32);
            days.extend(s.keys().map(|k| day_number(k).unwrap() as i32));
            values.extend(s.values());
        }
        let got =
            crate::api::insights::insight_family(lengths, days, values, INSIGHT_LAGS.to_vec())
                .unwrap();
        let want = |column: &str| f["expected"][column].as_array().unwrap();
        assert_eq!(got.n.len(), want("n").len());
        for (i, n) in got.n.iter().enumerate() {
            let what = format!("{}[{i}]", f["name"]);
            assert_eq!(i64::from(*n), want("n")[i].as_i64().unwrap(), "{what} n");
            let status = ["ok", "insufficient_days", "constant_series"][got.status[i] as usize];
            assert_eq!(status, want("status")[i], "{what} status");
            let level =
                ["insufficient", "uncertain", "low", "medium", "high"][got.level[i] as usize];
            assert_eq!(level, want("level")[i], "{what} level");
            assert_eq!(
                got.sign_conflict[i] == 1,
                want("sign_conflict")[i],
                "{what} sign_conflict"
            );
            for (name, v) in [("rho", got.rho[i]), ("p", got.p[i]), ("q", got.q[i])] {
                let v = (!v.is_nan()).then_some(v);
                close_rel(&want(name)[i], v, tol(), &format!("{what} {name}"));
            }
        }
    }
}

#[test]
fn series_keep_finite_values_in_day_order() {
    let s = DaySeries::from_days([(3, 1.0), (1, f64::NAN), (2, f64::INFINITY), (0, 4.0)]);
    assert_eq!(s, DaySeries::from_days([(0, 4.0), (3, 1.0)]));
}
