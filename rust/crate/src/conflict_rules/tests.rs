//! Ortak örnekler ve üretilmiş geçmişler (sabit tohum).
// Test kodunda unwrap/expect/indexing/panic bilinçli: başarısızlık = test düşmesi.
#![allow(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::panic
)]

use proptest::prelude::*;
use proptest::test_runner::RngSeed;
use serde_json::{json, Value};

use super::*;

const VECTORS_JSON: &str = include_str!("../../../../test/fixtures/conflict_rules/vectors.json");

fn text(v: &Value) -> String {
    v.as_str().unwrap().to_owned()
}

fn version(v: &Value) -> VersionFact {
    VersionFact {
        owner: text(&v["owner"]),
        record_id: text(&v["recordId"]),
        state: match v["state"].as_str().unwrap() {
            "live" => VersionState::Live,
            "deleted" => VersionState::Deleted,
            "erased" => VersionState::Erased,
            other => panic!("{other}"),
        },
        updated_at_ms: v["updatedAtMs"].as_i64().unwrap(),
        device_id: text(&v["deviceId"]),
        content_key: text(&v["contentKey"]),
        changed: v["changed"].as_bool().unwrap(),
    }
}

fn lookup(v: &Value) -> VersionLookup {
    VersionLookup {
        readable: v != "unreadable",
        found: v.is_object().then(|| version(v)),
    }
}

fn name(v: impl std::fmt::Debug) -> String {
    let s = format!("{v:?}");
    s[..1].to_lowercase() + &s[1..]
}

/// Kararı uygulayan cihaz.
fn arrive(stored: Option<VersionFact>, incoming: &VersionFact) -> Option<VersionFact> {
    let found = |v: Option<VersionFact>| VersionLookup {
        readable: true,
        found: v,
    };
    let got = decide_conflict(
        "u-1",
        &found(stored.clone()),
        &found(Some(incoming.clone())),
    );
    match got.action {
        ConflictAction::Take | ConflictAction::Erase => Some(incoming.clone()),
        ConflictAction::Keep => stored,
        other => panic!("{other:?}"),
    }
}

fn orders(n: usize) -> Vec<Vec<usize>> {
    if n == 0 {
        return vec![vec![]];
    }
    let mut out = Vec::new();
    for rest in orders(n - 1) {
        for i in 0..n {
            let mut next = rest.clone();
            next.insert(i, n - 1);
            out.push(next);
        }
    }
    out
}

fn same(a: &VersionFact, b: &VersionFact) -> bool {
    match (a.state, b.state) {
        (VersionState::Erased, VersionState::Erased) => true,
        (VersionState::Erased, _) | (_, VersionState::Erased) => false,
        _ => compare_versions(a, b) == Ordering::Equal,
    }
}

#[test]
fn shared_examples() {
    let doc: Value = serde_json::from_str(VECTORS_JSON).unwrap();
    let decisions = doc["decisions"].as_array().unwrap();
    assert_eq!(decisions.len(), 61);
    for v in decisions {
        let got = decide_conflict(
            v["owner"].as_str().unwrap(),
            &lookup(&v["stored"]),
            &lookup(&v["incoming"]),
        );
        let got = json!({
            "action": name(got.action),
            "reason": name(got.reason),
            "keepOther": got.keep_other,
            "review": got.review,
        });
        assert_eq!(got, v["expected"], "{}", v["name"]);
    }
}

#[test]
fn shared_orders() {
    let doc: Value = serde_json::from_str(VECTORS_JSON).unwrap();
    let all = doc["orders"].as_array().unwrap();
    assert_eq!(all.len(), 9);
    for v in all {
        let versions: Vec<_> = v["versions"]
            .as_array()
            .unwrap()
            .iter()
            .map(version)
            .collect();
        for order in orders(versions.len()) {
            let once: Vec<_> = order.iter().map(|i| &versions[*i]).collect();
            let twice: Vec<_> = once.iter().flat_map(|a| [*a, *a]).collect();
            let later: Vec<_> = once.iter().chain(&once).copied().collect();
            for arrivals in [once, twice, later] {
                let got = arrivals.into_iter().fold(None, arrive).unwrap();
                match v["end"].as_u64() {
                    None => assert_eq!(got.state, VersionState::Erased, "{}", v["name"]),
                    Some(end) => assert!(
                        same(&got, &versions[end as usize]),
                        "{} {order:?}",
                        v["name"]
                    ),
                }
            }
        }
    }
}

fn arb_version() -> impl Strategy<Value = VersionFact> {
    (0u8..12, 0i64..4, 0usize..3, 0u8..4, any::<bool>()).prop_map(
        |(state, updated_at_ms, device, content, changed)| VersionFact {
            owner: "u-1".into(),
            record_id: "r-1".into(),
            state: match state {
                0 => VersionState::Erased,
                1..=5 => VersionState::Deleted,
                _ => VersionState::Live,
            },
            updated_at_ms,
            device_id: ["", "dev-a", "dev-b"][device].into(),
            content_key: format!("c-{content}"),
            changed,
        },
    )
}

proptest! {
    #![proptest_config(ProptestConfig {
        rng_seed: RngSeed::Fixed(126),
        ..ProptestConfig::with_cases(512)
    })]

    /// Her geliş sırası aynı sürümde biter, tekrar gelen sürüm hiçbir şeyi değiştirmez.
    #[test]
    fn every_order_ends_in_the_same_version(
        (versions, shuffled) in prop::collection::vec(arb_version(), 1..7)
            .prop_flat_map(|v| (Just(v.clone()), Just(v).prop_shuffle())),
    ) {
        let first = versions.iter().fold(None, arrive).unwrap();
        let second = shuffled.iter().fold(None, arrive).unwrap();
        prop_assert!(same(&first, &second));
        let erased = versions.iter().any(|v| v.state == VersionState::Erased);
        prop_assert_eq!(first.state == VersionState::Erased, erased);
        for v in &versions {
            prop_assert_eq!(arrive(Some(first.clone()), v), Some(first.clone()));
        }
    }
}
