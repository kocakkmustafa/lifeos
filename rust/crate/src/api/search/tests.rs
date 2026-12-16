//! Ortak vektörler: Dart köprü testiyle aynı dosya, birebir aynı sonuç.
// Test kodunda unwrap/expect/indexing/panic bilinçli: başarısızlık = test düşmesi.
#![allow(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::panic
)]

use serde_json::Value;

use super::*;
use crate::search::planner::{MAX_KINDS, MAX_QUERY_CHARS};

const VECTORS_JSON: &str = include_str!("../../../../../test/fixtures/search/vectors.json");

fn vectors() -> Value {
    serde_json::from_str(VECTORS_JSON).unwrap()
}

fn arr<'a>(v: &'a Value, key: &str) -> &'a Vec<Value> {
    v[key].as_array().unwrap()
}

fn intent_of(v: &Value) -> SearchIntentDto {
    SearchIntentDto {
        text: v["text"].as_str().unwrap().to_string(),
        mode: match v["mode"].as_str().unwrap() {
            "free" => SearchTextMode::Free,
            "phrase" => SearchTextMode::Phrase,
            "prefix" => SearchTextMode::Prefix,
            other => panic!("bilinmeyen kip {other}"),
        },
        kinds: v["kinds"]
            .as_array()
            .unwrap()
            .iter()
            .map(|k| k.as_str().unwrap().to_string())
            .collect(),
        exclude_sensitive: u32::try_from(v["excludeSensitive"].as_u64().unwrap()).unwrap(),
        owner: v["owner"].as_str().map(str::to_string),
        from_day: v["fromDay"].as_i64(),
        to_day: v["toDay"].as_i64(),
        limit: u32::try_from(v["limit"].as_u64().unwrap()).unwrap(),
    }
}

fn param_of(v: &Value) -> SearchParam {
    let p = SearchParam {
        text: v.get("text").map(|t| t.as_str().unwrap().to_string()),
        number: v.get("int").map(|i| i.as_i64().unwrap()),
    };
    // vektörde de tam olarak biri dolu
    assert!(p.text.is_some() != p.number.is_some(), "{v}");
    p
}

#[test]
fn every_param_has_exactly_one_value() {
    for c in arr(&vectors(), "plans") {
        for p in search_plan(intent_of(&c["intent"])).unwrap().params {
            assert!(p.text.is_some() != p.number.is_some());
        }
    }
}

#[test]
fn vector_counts() {
    let v = vectors();
    assert_eq!(arr(&v, "fold").len(), 13);
    assert_eq!(arr(&v, "tokens").len(), 6);
    assert_eq!(arr(&v, "plans").len(), 5);
    assert_eq!(arr(&v, "errors").len(), 7);
    assert_eq!(arr(&v, "generatedErrors").len(), 2);
}

#[test]
fn constants_match_vectors() {
    let v = vectors();
    assert_eq!(
        u64::from(search_fold_version()),
        v["foldVersion"].as_u64().unwrap()
    );
    let b = search_sensitive_bits();
    let want = &v["sensitiveBits"];
    assert_eq!(u64::from(b.health), want["health"].as_u64().unwrap());
    assert_eq!(u64::from(b.finance), want["finance"].as_u64().unwrap());
    assert_eq!(
        u64::from(b.relationships),
        want["relationships"].as_u64().unwrap()
    );
}

#[test]
fn fold_vectors() {
    for c in arr(&vectors(), "fold") {
        let input = c["in"].as_str().unwrap();
        assert_eq!(
            search_fold(input.to_string()),
            c["out"].as_str().unwrap(),
            "in={input:?}"
        );
    }
}

#[test]
fn token_vectors() {
    for c in arr(&vectors(), "tokens") {
        let input = c["in"].as_str().unwrap();
        let want: Vec<String> = c["out"]
            .as_array()
            .unwrap()
            .iter()
            .map(|t| t.as_str().unwrap().to_string())
            .collect();
        assert_eq!(search_tokens(input.to_string()), want, "in={input:?}");
    }
}

#[test]
fn plan_vectors() {
    for c in arr(&vectors(), "plans") {
        let got = search_plan(intent_of(&c["intent"])).unwrap();
        assert_eq!(got.sql, c["sql"].as_str().unwrap());
        let want: Vec<SearchParam> = c["params"]
            .as_array()
            .unwrap()
            .iter()
            .map(param_of)
            .collect();
        assert_eq!(got.params, want, "intent={}", c["intent"]);
    }
}

#[test]
fn error_vectors() {
    for c in arr(&vectors(), "errors") {
        assert_eq!(
            search_plan(intent_of(&c["intent"])),
            Err(c["error"].as_str().unwrap().to_string()),
            "intent={}",
            c["intent"]
        );
    }
}

fn base() -> SearchIntentDto {
    SearchIntentDto {
        text: "a".into(),
        mode: SearchTextMode::Free,
        kinds: vec![],
        exclude_sensitive: 0,
        owner: None,
        from_day: None,
        to_day: None,
        limit: 0,
    }
}

#[test]
fn generated_error_vectors() {
    // Dart testi aynı iki girdiyi kurar; sınırlar burada sabitlenir.
    assert_eq!(MAX_QUERY_CHARS, 1024);
    assert_eq!(MAX_KINDS, 32);
    let long = SearchIntentDto {
        text: "a".repeat(1025),
        ..base()
    };
    assert_eq!(search_plan(long), Err("query_too_long".into()));
    let at_limit = SearchIntentDto {
        text: "a".repeat(1024),
        ..base()
    };
    assert!(search_plan(at_limit).is_ok());
    let many = SearchIntentDto {
        kinds: vec!["k".into(); 33],
        ..base()
    };
    assert_eq!(search_plan(many), Err("too_many_kinds".into()));
    let at_kinds = SearchIntentDto {
        kinds: vec!["k".into(); 32],
        ..base()
    };
    assert!(search_plan(at_kinds).is_ok());
}

#[test]
fn bridge_equals_core_planner() {
    // Sarmal mantık eklemez: her vektör niyetinde çekirdekle birebir aynı.
    for c in arr(&vectors(), "plans")
        .iter()
        .chain(arr(&vectors(), "errors"))
    {
        let dto = intent_of(&c["intent"]);
        let core = crate::search::plan_search(&to_intent(dto.clone()));
        match (search_plan(dto), core) {
            (Ok(b), Ok(p)) => {
                assert_eq!(b.sql, p.sql);
                assert_eq!(b.params.len(), p.params.len());
            }
            (Err(code), Err(e)) => assert_eq!(code, error_code(e)),
            other => panic!("ayrıştı: {other:?}"),
        }
    }
}

#[test]
fn every_error_has_a_distinct_code() {
    let all = [
        PlanError::EmptyQuery,
        PlanError::QueryTooLong,
        PlanError::TooManyKinds,
        PlanError::EmptyKind,
        PlanError::UnknownSensitiveBit,
        PlanError::EmptyOwner,
        PlanError::InvalidRange,
    ];
    let mut codes: Vec<&str> = all.iter().map(|e| error_code(*e)).collect();
    codes.sort_unstable();
    codes.dedup();
    assert_eq!(codes.len(), all.len());
}

#[test]
fn schema_and_rebuild_are_the_core_strings() {
    let got = search_schema_statements();
    let core = crate::search::schema_statements();
    assert_eq!(got.len(), core.len());
    for (g, c) in got.iter().zip(core) {
        assert_eq!(g, c);
    }
    assert_eq!(search_rebuild_sql(), crate::search::REBUILD_SQL);
}
