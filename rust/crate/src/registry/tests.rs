//! Ortak vektör, şema uyumu ve özellik tabanlı testler.
// Test kodunda unwrap/expect/indexing/panic bilinçli: başarısızlık = test düşmesi.
#![allow(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::panic
)]

use std::collections::BTreeSet;
use std::sync::OnceLock;

use proptest::prelude::*;
use serde_json::{json, Map, Value};

use super::*;

const VECTORS_JSON: &str = include_str!("../../../../test/fixtures/registry/vectors.json");
const CAPTURE_JSON: &str = include_str!("../../../../test/fixtures/registry/capture_meaning.json");
const SCHEMA_JSON: &str = include_str!("../../../../assets/registry/kinds.schema.json");

const EXPECTED_VALID: usize = 47;
const EXPECTED_INVALID: usize = 115;
const EXPECTED_TRANSITIONS: usize = 11;

fn vectors() -> &'static Value {
    static V: OnceLock<Value> = OnceLock::new();
    V.get_or_init(|| serde_json::from_str(VECTORS_JSON).unwrap())
}

fn now_ms() -> i64 {
    vectors()["nowMs"].as_i64().unwrap()
}

fn list(key: &str) -> &'static Vec<Value> {
    vectors()[key].as_array().unwrap()
}

fn code_set(vs: &[Violation]) -> BTreeSet<&'static str> {
    vs.iter().map(|v| v.as_str()).collect()
}

fn expected_set(v: &Value) -> BTreeSet<&str> {
    v["expected"]
        .as_array()
        .unwrap()
        .iter()
        .map(|c| c.as_str().unwrap())
        .collect()
}

fn parse(v: &Value) -> Envelope {
    Envelope::from_json(v.as_object().unwrap()).unwrap()
}

#[test]
fn vector_counts() {
    eprintln!(
        "vektör sayıları: valid={} invalid={} transitions={}",
        list("valid").len(),
        list("invalid").len(),
        list("transitions").len()
    );
    assert_eq!(list("valid").len(), EXPECTED_VALID);
    assert_eq!(list("invalid").len(), EXPECTED_INVALID);
    assert_eq!(list("transitions").len(), EXPECTED_TRANSITIONS);
}

#[test]
fn vector_names_are_unique_and_invalid_have_single_code() {
    let mut names = BTreeSet::new();
    let mut total = 0;
    for key in ["valid", "invalid", "transitions"] {
        for item in list(key) {
            total += 1;
            assert!(
                names.insert(item["name"].as_str().unwrap()),
                "yinelenen ad: {}",
                item["name"]
            );
        }
    }
    assert_eq!(names.len(), total);
    for item in list("invalid") {
        assert_eq!(
            item["expected"].as_array().unwrap().len(),
            1,
            "{}",
            item["name"]
        );
    }
}

#[test]
fn metrics_match_shared_fixture() {
    let shared = list("metrics");
    assert_eq!(shared.len(), METRICS.len());
    for m in shared {
        let name = m["metric"].as_str().unwrap();
        let got = lookup_metric(name).unwrap_or_else(|| panic!("Rust'ta metrik yok: {name}"));
        assert_eq!(m["unit"], got.unit, "{name}");
        assert_eq!(m["min"].as_f64(), Some(got.min), "{name}");
        assert_eq!(m["max"].as_f64(), Some(got.max), "{name}");
        assert_eq!(m["integer"], got.integer, "{name}");
    }
}

#[test]
fn valid_vectors_have_no_violations() {
    for item in list("valid") {
        let got = validate_json(&item["envelope"], now_ms());
        assert!(got.is_empty(), "{}: {:?}", item["name"], got);
    }
}

#[test]
fn invalid_vectors_match_expected_set_exactly() {
    for item in list("invalid") {
        let got = validate_json(&item["envelope"], now_ms());
        let got = code_set(&got);
        let want = expected_set(item);
        assert_eq!(
            got.iter().copied().collect::<BTreeSet<_>>(),
            want,
            "{}",
            item["name"]
        );
    }
}

#[test]
fn transition_vectors_match_expected_set_exactly() {
    for item in list("transitions") {
        let prev_name = item["previous"].as_str().unwrap();
        let base = list("valid")
            .iter()
            .find(|v| v["name"] == prev_name)
            .unwrap_or_else(|| panic!("previous yok: {prev_name}"));
        let mut next = base["envelope"].as_object().unwrap().clone();
        for (k, v) in item["next"].as_object().unwrap() {
            next.insert(k.clone(), v.clone());
        }
        let prev = parse(&base["envelope"]);
        let next = Envelope::from_json(&next).unwrap();
        let got = validate_transition(&prev, &next);
        assert_eq!(
            code_set(&got).into_iter().collect::<BTreeSet<_>>(),
            expected_set(item),
            "{}",
            item["name"]
        );
    }
}

#[test]
fn vectors_cover_every_violation_code() {
    let mut seen: BTreeSet<&str> = BTreeSet::new();
    for key in ["invalid", "transitions"] {
        for item in list(key) {
            seen.extend(expected_set(item));
        }
    }
    let format = vectors()["format"].as_str().unwrap();
    for v in Violation::ALL {
        assert!(seen.contains(v.as_str()), "vektörsüz kod: {}", v.as_str());
        assert!(
            format.contains(v.as_str()),
            "format açıklamasında yok: {}",
            v.as_str()
        );
    }
}

// ---- kayıt kararı (LIFE-205) ----

#[test]
fn decisions_match_shared_vectors_and_records_come_back_unchanged() {
    assert_eq!(list("decisions").len(), 38);
    for item in list("decisions") {
        let name = &item["name"];
        let text = item["text"].as_str().unwrap();
        let got = decide_record(text, now_ms());
        assert_eq!(got.access.as_str(), item["access"], "{name}");
        let codes: Vec<&str> = got.violations.iter().map(|v| v.as_str()).collect();
        assert_eq!(json!(codes), item["violations"], "{name}");
        if got.access != RecordAccess::Rejected && item["onlyText"] != true {
            let record: Value = serde_json::from_str(text).unwrap();
            assert_eq!(Value::Object(parse(&record).to_json()), record, "{name}");
        }
    }
}

/// L2-036: Dart (`capture_meaning_test.dart`) builds these records from captured sentences;
/// this core has to judge the same texts the same way. It does not read the sentences.
#[test]
fn records_of_captured_sentences_are_judged_as_in_dart() {
    let doc: Value = serde_json::from_str(CAPTURE_JSON).unwrap();
    let now = doc["nowMs"].as_i64().unwrap();
    for (key, count, access) in [
        ("said", 43, RecordAccess::Editable),
        ("wrong", 8, RecordAccess::Rejected),
        // Wrong, but nothing in the record shows it: the writer has to prevent it.
        ("unseen", 3, RecordAccess::Editable),
    ] {
        let rows = doc[key].as_array().unwrap();
        assert_eq!(rows.len(), count, "{key}");
        for row in rows {
            let name = &row["name"];
            let text = row["record"].as_str().unwrap();
            let got = decide_record(text, now);
            assert_eq!(got.access, access, "{name}");
            let codes: Vec<&str> = got.violations.iter().map(|v| v.as_str()).collect();
            let want = row.get("violations").cloned().unwrap_or(json!([]));
            assert_eq!(json!(codes), want, "{name}");
            if access == RecordAccess::Editable {
                let record: Value = serde_json::from_str(text).unwrap();
                assert_eq!(Value::Object(parse(&record).to_json()), record, "{name}");
            }
        }
    }
}

// ---- şema uyumu ----

fn schema() -> Value {
    serde_json::from_str(SCHEMA_JSON).unwrap()
}

const UUID_PATTERN: &str =
    "^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$";

/// Şema özelliğini Rust alan türüne çevirir.
fn schema_field_type(prop: &Value) -> FieldType {
    let Some(ty) = prop.get("type") else {
        assert_eq!(prop, &json!({}));
        return FieldType::Any;
    };
    match ty.as_str().unwrap() {
        "string" if prop["pattern"] == "\\S" => FieldType::Str,
        "string" => FieldType::Text,
        "integer" => FieldType::Integer,
        "number" => FieldType::Number,
        "boolean" => FieldType::Boolean,
        "array" => {
            assert_eq!(prop["items"]["type"], "string");
            if prop["items"]["pattern"] == UUID_PATTERN {
                FieldType::UuidList
            } else {
                FieldType::StringList
            }
        }
        other => panic!("bilinmeyen şema türü {other}"),
    }
}

#[test]
fn schema_matches_kind_table() {
    let s = schema();
    let defs = s["$defs"].as_object().unwrap();
    let one_of = s["oneOf"].as_array().unwrap();
    assert_eq!(one_of.len(), KINDS.len());
    let kind_defs: Vec<&str> = defs
        .keys()
        .map(String::as_str)
        .filter(|k| *k != "envelope")
        .collect();
    assert_eq!(kind_defs.len(), KINDS.len());

    for spec in KINDS {
        let def = &defs[&format!("{}_v{}", spec.kind, spec.version)];
        assert_eq!(def["properties"]["kind"]["const"], spec.kind);
        assert_eq!(def["properties"]["kindVersion"]["const"], spec.version);
        let payload = &def["properties"]["payload"];
        assert_eq!(payload["additionalProperties"], false, "{}", spec.kind);
        let props = payload["properties"].as_object().unwrap();
        assert_eq!(props.len(), spec.fields.len(), "{}", spec.kind);
        let required: BTreeSet<&str> = payload["required"]
            .as_array()
            .unwrap()
            .iter()
            .map(|r| r.as_str().unwrap())
            .collect();
        for f in spec.fields {
            let prop = props
                .get(f.name)
                .unwrap_or_else(|| panic!("{}.{} şemada yok", spec.kind, f.name));
            assert_eq!(schema_field_type(prop), f.ty, "{}.{}", spec.kind, f.name);
            assert_eq!(
                required.contains(f.name),
                f.required,
                "{}.{}",
                spec.kind,
                f.name
            );
            assert_eq!(
                prop.get("x-local").is_some_and(|l| l == true),
                f.local,
                "{}.{}",
                spec.kind,
                f.name
            );
            if f.ty == FieldType::Str {
                assert_eq!(prop["pattern"], "\\S", "{}.{}", spec.kind, f.name);
            }
        }
    }
}

/// LIFE-133b (D10): etkin görünürlük/grup ortak vektörleri (Dart ile aynı sonuç).
#[test]
fn effective_visibility_matches_shared_vectors() {
    let items = list("effective");
    assert_eq!(items.len(), 9);
    let base = list("valid")
        .iter()
        .find(|v| v["name"] == "valid_event")
        .unwrap()["envelope"]
        .as_object()
        .unwrap()
        .clone();
    for item in items {
        let mut env = base.clone();
        env.insert("kind".into(), item["kind"].clone());
        env.insert("visible".into(), item["visible"].clone());
        env.insert("group".into(), item["group"].clone());
        let e = Envelope::from_json(&env).unwrap();
        let got = effective_visibility(&e).unwrap();
        assert_eq!(
            got.visible,
            item["expectedVisible"].as_bool().unwrap(),
            "{}",
            item["name"]
        );
        assert_eq!(
            got.group,
            item["expectedGroup"].as_str().unwrap(),
            "{}",
            item["name"]
        );
    }
}

/// Bilinmeyen tür için karar yok; küme dışı grup tür grubuna düşer.
#[test]
fn effective_visibility_unknown_kind_is_none() {
    let mut env = list("valid")[0]["envelope"].as_object().unwrap().clone();
    env.insert("kind".into(), json!("nope"));
    let e = Envelope::from_json(&env).unwrap();
    assert!(effective_visibility(&e).is_none());
}

/// LIFE-133a (D10): tür başına `user_visible` + `visible_group` Rust tablosu,
/// ortak vektör (`kindUi`) ve şema (`x-userVisible`/`x-visibleGroup`) ile aynı.
#[test]
fn visible_group_matches_fixture_and_schema() {
    let groups: Vec<&str> = list("visibleGroups")
        .iter()
        .map(|g| g.as_str().unwrap())
        .collect();
    assert_eq!(groups, VISIBLE_GROUPS);
    let s = schema();
    let schema_groups: Vec<&str> = s["x-visibleGroups"]
        .as_array()
        .unwrap()
        .iter()
        .map(|g| g.as_str().unwrap())
        .collect();
    assert_eq!(schema_groups, VISIBLE_GROUPS);

    let ui = list("kindUi");
    let kinds: BTreeSet<&str> = KINDS.iter().map(|k| k.kind).collect();
    assert_eq!(ui.len(), kinds.len());
    for spec in KINDS {
        let row = ui
            .iter()
            .find(|r| r["kind"] == spec.kind)
            .unwrap_or_else(|| panic!("{} kindUi'de yok", spec.kind));
        assert_eq!(row["userVisible"], spec.user_visible, "{}", spec.kind);
        assert_eq!(row["visibleGroup"], spec.visible_group, "{}", spec.kind);
        let def = &s["$defs"][format!("{}_v{}", spec.kind, spec.version)];
        assert_eq!(def["x-userVisible"], spec.user_visible, "{}", spec.kind);
        assert_eq!(def["x-visibleGroup"], spec.visible_group, "{}", spec.kind);
        assert!(
            VISIBLE_GROUPS.contains(&spec.visible_group),
            "{}",
            spec.kind
        );
        // `system` grubu yalnız görünmeyen türlerindir (ve tersi).
        assert_eq!(
            spec.visible_group == "system",
            !spec.user_visible,
            "{}",
            spec.kind
        );
    }
}

#[test]
fn schema_matches_envelope_and_sources() {
    let s = schema();
    let env = &s["$defs"]["envelope"];
    let props: BTreeSet<&str> = env["properties"]
        .as_object()
        .unwrap()
        .keys()
        .map(String::as_str)
        .collect();
    assert_eq!(
        props,
        ENVELOPE_KEYS.iter().copied().collect::<BTreeSet<_>>()
    );
    let required: BTreeSet<&str> = env["required"]
        .as_array()
        .unwrap()
        .iter()
        .map(|r| r.as_str().unwrap())
        .collect();
    // LIFE-133b: kayıt group enum'u VISIBLE_GROUPS ile aynı.
    let group_enum: Vec<&str> = env["properties"]["group"]["enum"]
        .as_array()
        .unwrap()
        .iter()
        .map(|g| g.as_str().unwrap())
        .collect();
    assert_eq!(group_enum, VISIBLE_GROUPS);
    let optional = ["deletedAt", "visible", "group"];
    for k in ENVELOPE_KEYS {
        assert_eq!(required.contains(k), !optional.contains(k), "{k}");
    }
    assert_eq!(env["properties"]["id"]["pattern"], UUID_PATTERN);
    assert_eq!(env["properties"]["occurredAt"]["maximum"], MAX_TIMESTAMP_MS);
    assert_eq!(env["properties"]["utcOffsetMinutes"]["minimum"], -720);
    assert_eq!(env["properties"]["utcOffsetMinutes"]["maximum"], 840);
    for name in env["properties"]["source"]["enum"].as_array().unwrap() {
        assert!(Source::parse(name.as_str().unwrap()).is_some(), "{name}");
    }
    assert_eq!(
        env["properties"]["source"]["enum"]
            .as_array()
            .unwrap()
            .len(),
        5
    );
    // inference.confidence aralığı kodla şemada aynı.
    let conf = &s["$defs"]["inference_v1"]["properties"]["payload"]["properties"]["confidence"];
    assert_eq!(
        (conf["minimum"].as_f64(), conf["maximum"].as_f64()),
        (Some(0.0), Some(1.0))
    );
}

#[test]
fn metric_table_sanity() {
    assert_eq!(METRICS.len(), 9);
    assert!(lookup_metric("expense").is_none());
    assert!(lookup_metric("free_note").is_none());
    assert_eq!(lookup_metric("steps").map(|m| m.integer), Some(true));
}

// ---- özellik tabanlı ----

fn valid_envelopes() -> &'static Vec<Map<String, Value>> {
    static V: OnceLock<Vec<Map<String, Value>>> = OnceLock::new();
    V.get_or_init(|| {
        list("valid")
            .iter()
            .map(|v| v["envelope"].as_object().unwrap().clone())
            .collect()
    })
}

const REQUIRED_KEYS: [&str; 11] = [
    "id",
    "ownerRef",
    "kind",
    "kindVersion",
    "occurredAt",
    "recordedAt",
    "localDay",
    "utcOffsetMinutes",
    "source",
    "revision",
    "payload",
];

/// The newest version the registry knows for a kind; it differs from kind to kind.
fn newest_version(kind: &str) -> i64 {
    KINDS
        .iter()
        .filter(|k| k.kind == kind)
        .map(|k| k.version)
        .max()
        .unwrap()
}

/// Geçerli zarfa TEK alan bozulması uygular; beklenen tek ihlali döner.
fn mutate(env: &mut Map<String, Value>, which: u8, n: i64, s: &str, ws: &str) -> Violation {
    let small = n.rem_euclid(1000);
    match which % 13 {
        0 => {
            env.insert("id".into(), json!(s));
            Violation::InvalidId
        }
        1 => {
            env.insert("ownerRef".into(), json!(ws));
            Violation::EmptyOwnerRef
        }
        2 => {
            env.insert("revision".into(), json!(-small));
            Violation::InvalidRevision
        }
        3 => {
            env.insert("occurredAt".into(), json!(-1 - small));
            Violation::InvalidTimestamp
        }
        4 => {
            env.insert("recordedAt".into(), json!(now_ms() + 1 + small));
            Violation::RecordedInFuture
        }
        5 => {
            let off = if n % 2 == 0 {
                841 + small
            } else {
                -721 - small
            };
            env.insert("utcOffsetMinutes".into(), json!(off));
            Violation::InvalidUtcOffset
        }
        6 => {
            env.insert("localDay".into(), json!(s));
            Violation::InvalidLocalDay
        }
        7 => {
            env.insert(format!("x_{s}"), json!(n));
            Violation::UnknownEnvelopeField
        }
        8 => {
            let key = REQUIRED_KEYS[(small as usize) % REQUIRED_KEYS.len()];
            env.remove(key);
            Violation::MalformedEnvelope
        }
        9 => {
            let p = env
                .get_mut("payload")
                .and_then(Value::as_object_mut)
                .unwrap();
            p.insert(format!("x_{s}"), json!(n));
            Violation::InvalidPayload
        }
        10 => {
            let newest = newest_version(env["kind"].as_str().unwrap());
            env.insert("kindVersion".into(), json!(newest + 1 + small));
            Violation::UnknownKindVersion
        }
        11 => {
            env.insert("group".into(), json!(format!("x_{s}")));
            Violation::InvalidGroup
        }
        _ => {
            env.insert("kind".into(), json!(format!("x_{s}")));
            Violation::UnknownKind
        }
    }
}

fn assert_corruption_is_seen(idx: usize, which: u8, n: i64, s: &str, ws: &str) {
    let mut env = valid_envelopes()[idx].clone();
    let want = mutate(&mut env, which, n, s, ws);
    let got = validate_json(&Value::Object(env), now_ms());
    assert_eq!(
        code_set(&got),
        BTreeSet::from([want.as_str()]),
        "idx={idx} which={which} n={n}"
    );
}

/// The input that once failed: a steps reading moved to the version after 2,
/// which `measurement` has known since version 3 was added.
#[test]
fn the_version_after_the_newest_is_unknown_for_a_steps_reading() {
    assert_corruption_is_seen(15, 62, -96_825_358_771_371_000, "a", "");
}

/// Every envelope with every corruption, so a stale assumption in `mutate`
/// fails on each run and not only when the random draw meets it.
#[test]
fn every_corruption_is_seen_on_every_envelope() {
    for idx in 0..EXPECTED_VALID {
        for which in 0..13 {
            for n in 0..(2 * REQUIRED_KEYS.len() as i64) {
                assert_corruption_is_seen(idx, which, n, "a", "");
            }
        }
    }
}

fn arb_json() -> impl Strategy<Value = Value> {
    let leaf = prop_oneof![
        Just(Value::Null),
        any::<bool>().prop_map(Value::from),
        any::<i64>().prop_map(Value::from),
        any::<f64>().prop_filter_map("sonlu", |f| serde_json::Number::from_f64(f)
            .map(Value::Number)),
        ".{0,12}".prop_map(Value::from),
    ];
    leaf.prop_recursive(3, 24, 4, |inner| {
        prop_oneof![
            prop::collection::vec(inner.clone(), 0..4).prop_map(Value::Array),
            prop::collection::vec(("[a-zA-Z]{1,12}", inner), 0..4)
                .prop_map(|kv| Value::Object(kv.into_iter().collect())),
        ]
    })
}

proptest! {
    #![proptest_config(ProptestConfig::with_cases(512))]

    #[test]
    fn single_field_corruption_yields_that_violation(
        idx in 0usize..EXPECTED_VALID,
        which in any::<u8>(),
        n in any::<i64>(),
        s in "[a-z]{1,10}",
        ws in "[ \t\n]{0,5}",
    ) {
        let mut env = valid_envelopes()[idx].clone();
        let want = mutate(&mut env, which, n, &s, &ws);
        let got = validate_json(&Value::Object(env), now_ms());
        prop_assert_eq!(code_set(&got), BTreeSet::from([want.as_str()]));
    }

    #[test]
    fn valid_envelope_is_stable_and_valid(idx in 0usize..EXPECTED_VALID) {
        let v = Value::Object(valid_envelopes()[idx].clone());
        let a = validate_json(&v, now_ms());
        prop_assert!(a.is_empty());
        prop_assert_eq!(a, validate_json(&v, now_ms()));
    }

    #[test]
    fn arbitrary_field_replacement_never_panics_and_is_deterministic(
        idx in 0usize..EXPECTED_VALID,
        key in prop::sample::select(REQUIRED_KEYS.to_vec()),
        junk in arb_json(),
    ) {
        let mut env = valid_envelopes()[idx].clone();
        env.insert(key.to_owned(), junk);
        let v = Value::Object(env);
        let a = validate_json(&v, now_ms());
        prop_assert_eq!(a, validate_json(&v, now_ms()));
    }

    #[test]
    fn unknown_kind_is_kept_unchanged(
        idx in 0usize..EXPECTED_VALID,
        payload in prop::collection::btree_map(".{0,8}", arb_json(), 0..6),
    ) {
        let mut env = parse(&Value::Object(valid_envelopes()[idx].clone()));
        env.kind = "habit_plan".into();
        env.payload = payload.into_iter().collect();
        let text = serde_json::to_string(&env.to_json()).unwrap();
        prop_assert_eq!(decide_record(&text, now_ms()).access, RecordAccess::ReadOnly);
        let back: Value = serde_json::from_str(&text).unwrap();
        prop_assert_eq!(parse(&back), env);
    }

    #[test]
    fn arbitrary_text_never_panics(text in ".{0,60}") {
        prop_assert_eq!(decide_record(&text, now_ms()).access, RecordAccess::Rejected);
    }

    #[test]
    fn arbitrary_json_never_panics(junk in arb_json()) {
        let a = validate_json(&junk, now_ms());
        prop_assert_eq!(a, validate_json(&junk, now_ms()));
    }

    #[test]
    fn arbitrary_transition_never_panics(
        i in 0usize..EXPECTED_VALID,
        j in 0usize..EXPECTED_VALID,
        rev in any::<i64>(),
    ) {
        let a = parse(&Value::Object(valid_envelopes()[i].clone()));
        let mut bm = valid_envelopes()[j].clone();
        bm.insert("revision".into(), json!(rev));
        let b = Envelope::from_json(&bm).unwrap();
        prop_assert_eq!(validate_transition(&a, &b), validate_transition(&a, &b));
    }
}
