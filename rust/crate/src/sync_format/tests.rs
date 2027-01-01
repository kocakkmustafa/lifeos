//! Dart ile aynı sabit örnekler (L2-127).
// Test kodunda unwrap/expect/indexing/panic bilinçli: başarısızlık = test düşmesi.
#![allow(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::panic
)]

use serde_json::{Map, Value};

use super::*;

const EXAMPLES_JSON: &str = include_str!("../../../../test/fixtures/sync_envelopes/v1.json");

fn examples() -> Vec<Value> {
    let all: Value = serde_json::from_str(EXAMPLES_JSON).unwrap();
    all["examples"].as_array().unwrap().clone()
}

fn object(v: &Value) -> Map<String, Value> {
    v.as_object().unwrap().clone()
}

#[test]
fn every_example_has_the_aad_text_of_dart() {
    let all = examples();
    assert!(all.len() >= 7);
    for example in &all {
        let row = object(&example["row"]);
        assert_eq!(
            aad(&row).as_deref(),
            example["aad"].as_str(),
            "{}",
            example["name"]
        );
    }
}

#[test]
fn every_example_has_the_refusal_class_of_dart() {
    for example in &examples() {
        let row = object(&example["row"]);
        let kind = row["record_type"].as_str().unwrap();
        let version = row["schema_version"].as_i64().unwrap();
        let expected = example["refusal"].as_str();
        assert_eq!(
            classify(kind, version).map(Refusal::name),
            expected,
            "{}",
            example["name"]
        );
    }
}

#[test]
fn every_readable_example_has_the_unknown_fields_of_dart() {
    let mut with_unknown = 0;
    for example in &examples() {
        if !example["refusal"].is_null() {
            continue;
        }
        let row = object(&example["row"]);
        let kind = row["record_type"].as_str().unwrap();
        let unknown = unknown_fields(kind, &object(&example["payload"]));
        assert_eq!(
            Value::Object(unknown.clone()),
            example["unknown"],
            "{}",
            example["name"]
        );
        if !unknown.is_empty() {
            with_unknown += 1;
        }
    }
    assert!(with_unknown >= 1);
}

#[test]
fn a_changed_column_changes_the_aad_and_a_missing_one_has_none() {
    let row = object(&examples()[1]["row"]);
    let good = aad(&row).unwrap();
    for (column, value) in [
        ("user_id", Value::from("user-b")),
        ("record_type", Value::from("plan")),
        ("id", Value::from("entry-other")),
        ("schema_version", Value::from(2)),
        ("key_version", Value::from(2)),
        ("updated_at", Value::from("2026-09-13T08:30:00.001Z")),
    ] {
        let mut changed = row.clone();
        changed.insert(column.to_owned(), value);
        assert_ne!(aad(&changed).unwrap(), good, "{column}");
        let mut cut = row.clone();
        cut.remove(column);
        assert_eq!(aad(&cut), None, "{column}");
    }
}

#[test]
fn versions_and_kinds() {
    assert_eq!(classify("entry", 1), None);
    assert_eq!(classify("entry", 2), Some(Refusal::UpdateApp));
    assert_eq!(classify("entry", 0), Some(Refusal::TryAgain));
    assert_eq!(classify("journal", 1), Some(Refusal::UpdateApp));
    assert_eq!(Refusal::NotYours.name(), "notYours");
    let mut payload = Map::new();
    payload.insert("id".to_owned(), Value::from("x"));
    payload.insert(UNKNOWN_KEY.to_owned(), Value::from("kept"));
    payload.insert("mood".to_owned(), Value::from("calm"));
    let unknown = unknown_fields("entry", &payload);
    assert_eq!(unknown.len(), 1);
    assert_eq!(unknown["mood"], Value::from("calm"));
    assert_eq!(unknown_fields("journal", &payload).len(), 2);
}

/// Rows of the record store (L2-230): format 2 is read, format 3 is left alone.
#[test]
fn every_record_row_has_the_answer_of_dart() {
    use crate::record_seal::{read, write, RowColumns};
    let all: Value = serde_json::from_str(include_str!(
        "../../../../test/fixtures/sync_envelopes/v2.json"
    ))
    .unwrap();
    let all = all["examples"].as_array().unwrap();
    assert_eq!(all.len(), 7);
    for example in all {
        let name = &example["name"];
        let row = object(&example["row"]);
        assert_eq!(aad(&row).as_deref(), example["aad"].as_str(), "{name}");
        let kind = row["record_type"].as_str().unwrap();
        let version = row["schema_version"].as_i64().unwrap();
        // The sync of today reads none of them.
        assert_eq!(classify(kind, version), Some(Refusal::UpdateApp), "{name}");
        let refusal = classify_with_records(kind, version);
        assert_eq!(
            refusal.map(Refusal::name),
            example["refusal"].as_str(),
            "{name}"
        );
        if refusal.is_some() {
            assert_eq!(deletion_format(kind, version), None, "{name}");
            continue;
        }
        let sealed = object(&example["sealed"]);
        let time = |field: &str| sealed.get(field).and_then(Value::as_i64);
        let deleted_at_ms = time("deletedAtEpochMs");
        let columns = RowColumns {
            record_type: kind,
            id: row["id"].as_str().unwrap(),
            updated_at_ms: time("updatedAt").or(deleted_at_ms).unwrap(),
            deleted_at_ms,
            device_id: row["device_id"].as_str().unwrap(),
        };
        let state = read(&columns, &sealed).unwrap();
        assert_eq!(write(&state), Some(sealed.clone()), "{name}");
    }
}
