//! Every shared example of L2-230 has the answer of Dart. The calls are those of
//! `test/domain/write_gate/record_examples.dart`; the seal and the formats are asked here too,
//! because they share the way a state is written down.
// In a test unwrap, indexing and panic are meant: they fail the test.
#![allow(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::panic
)]

use serde_json::{json, Map, Value};

use super::*;
use crate::record_rules::RECORD_SYNC_FORMS;
use crate::record_seal::{self, RowColumns};
use crate::record_version::{content_tag_of, version_for_totals};
use crate::registry::{is_local_field, KINDS, RECORD_FORMS};
use crate::sync_format::{classify, classify_with_records, deletion_format, write_format, Refusal};

const FORMS: &str = include_str!("../../../../test/fixtures/record_sync/forms.json");
const DECISIONS: &str = include_str!("../../../../test/fixtures/record_sync/decisions.json");
const SEALS: &str = include_str!("../../../../test/fixtures/record_sync/seals.json");

fn list(file: &str, name: &str) -> Vec<Value> {
    let all: Value = serde_json::from_str(file).unwrap();
    all[name].as_array().unwrap().clone()
}

fn object(v: &Value) -> Object {
    v.as_object().unwrap().clone()
}

fn state_json(s: Option<&RecordState>) -> Value {
    match s {
        None => Value::Null,
        Some(RecordState::Living(v)) => json!({ "record": v.to_map() }),
        Some(RecordState::Deleted(d)) => deleted_json(d),
        Some(RecordState::Erased(id)) => json!({ "erased": id }),
    }
}

/// A deletion, and beside its sealed content what stays on this phone.
fn deleted_json(d: &DeletedRecord) -> Value {
    let mut json = json!({ "deleted": record_seal::deletion(d) });
    if !d.local_fields.is_empty() {
        json["local"] = d.local_fields.clone().into();
    }
    json
}

fn deleted(json: &Value) -> DeletedRecord {
    let mut d = record_seal::deletion_from(&object(&json["deleted"])).unwrap();
    d.local_fields = json.get("local").map(object).unwrap_or_default();
    d
}

fn state_of(json: &Value) -> Option<RecordState> {
    if json.is_null() {
        return None;
    }
    if json.get("deleted").is_some() {
        return Some(RecordState::Deleted(deleted(json)));
    }
    let (name, v) = json.as_object().unwrap().iter().next().unwrap();
    Some(match name.as_str() {
        "record" => version(v).into(),
        "erased" => RecordState::Erased(v.as_str().unwrap().to_owned()),
        other => panic!("{other}"),
    })
}

fn version(v: &Value) -> RecordVersion {
    RecordVersion::from_map(&object(v)).unwrap()
}

fn kept_json(kept: &[KeptVersion]) -> Value {
    kept.iter()
        .map(|k| json!({"part": k.part, "version": k.version}))
        .collect()
}

fn answer(c: &Value) -> Value {
    let text = |name: &str| c[name].as_str().unwrap();
    let int = |name: &str| c[name].as_i64().unwrap();
    let flag = |name: &str| c[name].as_bool().unwrap();
    let ids = |name: &str| -> MergedInto {
        object(&c[name])
            .into_iter()
            .map(|(k, v)| (k, v.as_str().unwrap().to_owned()))
            .collect()
    };
    let refusal = |r: Option<Refusal>| json!(r.map(Refusal::name));
    let stamp = || RecordStamp {
        now_ms: int("now"),
        device_id: text("device"),
    };
    match text("call") {
        "decide" => {
            let (local, base, remote) = (&c["local"], state_of(&c["base"]), &c["remote"]);
            let sent: Vec<RecordState> = c["sent"]
                .as_array()
                .into_iter()
                .flatten()
                .filter_map(state_of)
                .collect();
            let state = |v: &Value| if v.is_string() { None } else { state_of(v) };
            let (here, there) = (state(local), state(remote));
            let q = RecordQuestion {
                local: lookup(local, here.as_ref()),
                unsent: flag("unsent"),
                base: base.as_ref(),
                sent: &sent,
                remote: lookup(remote, there.as_ref()),
                remote_moved: flag("moved"),
            };
            decision_json(decide_record(&q, &stamp()))
        }
        "carried" => {
            let held: Vec<RecordState> = c["held"]
                .as_array()
                .unwrap()
                .iter()
                .map(|s| state_of(s).unwrap())
                .collect();
            let base = c["base"].get("record").map(version);
            let d = decide_carried(
                &version(&c["carry"]),
                &deleted(&c["from"]),
                base.as_ref(),
                |id| held.iter().find(|s| s.id() == id),
                &stamp(),
            );
            json!({
                "id": d.id,
                "base": state_json(d.base.as_ref()),
                "decision": decision_json(d.decision),
            })
        }
        "twins" => {
            let (a, b) = (state_of(&c["a"]).unwrap(), state_of(&c["b"]).unwrap());
            let d = decide_twins(&a, &b, &stamp());
            twins_json(same_thing(&a, &b), d)
        }
        "handOver" => twins_json(true, hand_over(&deleted(&c["from"]), &version(&c["to"]))),
        "restore" => restored_version(&deleted(&c["was"]), &version(&c["record"]), &stamp())
            .to_map()
            .into(),
        "choose" => {
            let v = version(&c["record"]);
            let side = &v.open[text("part")].sides[usize::try_from(int("side")).unwrap()];
            let chosen = choose_side(&v, text("part"), side, &stamp()).unwrap();
            chosen.to_map().into()
        }
        "edit" => {
            let settles: Vec<&str> = c["settles"]
                .as_array()
                .unwrap()
                .iter()
                .map(|x| x.as_str().unwrap())
                .collect();
            let (was, next) = (version(&c["record"]), version(&c["next"]));
            edited_version(&was, &next, &stamp(), &settles)
                .to_map()
                .into()
        }
        "delete" => {
            let v = version(&c["record"]);
            deleted_json(&deletion_of(&v, int("now"), text("device")))
        }
        "follow" => follow_references(&version(&c["record"]), &ids("ids"))
            .to_map()
            .into(),
        "ids" => {
            let merged = ids("mergedInto");
            json!({
                "final": final_id_of(text("id"), &merged),
                "erased": ids_erased_with(text("id"), &merged),
            })
        }
        "content" => {
            let v = version(&c["record"]);
            json!({
                "text": content_text_of(&v, true),
                "key": content_key_of(&v),
                "tag": content_tag_of(&v),
                "counted": version_for_totals(&v).is_some(),
            })
        }
        "naturalKey" => json!(natural_key_of(
            record_form_named(text("form")).unwrap(),
            text("localDay"),
            &object(&c["payload"]),
        )),
        "write" => record_seal::write(&state_of(&c["state"]).unwrap())
            .unwrap()
            .into(),
        "read" => {
            let row = RowColumns {
                record_type: text("recordType"),
                id: text("id"),
                updated_at_ms: int("updatedAt"),
                deleted_at_ms: c["deletedAt"].as_i64(),
                device_id: text("deviceId"),
            };
            match record_seal::read(&row, &object(&c["sealed"])) {
                Ok(s) => json!({"state": state_json(Some(&s)), "refusal": null}),
                Err(r) => json!({"state": null, "refusal": r.name()}),
            }
        }
        "classify" if flag("records") => {
            refusal(classify_with_records(text("recordType"), int("format")))
        }
        "classify" => refusal(classify(text("recordType"), int("format"))),
        "writeFormat" => json!(write_format(
            text("form"),
            int("kindVersion"),
            c["onServer"].as_i64(),
        )),
        "deletionFormat" => json!(deletion_format(text("recordType"), int("format"))),
        other => panic!("{other}"),
    }
}

fn decision_json(d: RecordDecision) -> Value {
    json!({
        "action": d.action.name(),
        "result": state_json(d.result.as_ref()),
        "kept": kept_json(&d.kept),
        "carry": d.carry.map(|v| v.to_map()),
        "carryBase": d.carry_base.map(|v| v.to_map()),
    })
}

fn twins_json(same: bool, d: TwinDecision) -> Value {
    json!({
        "same": same,
        "record": d.record.map(|v| v.to_map()),
        "deletions": d.deletions.iter().map(deleted_json).collect::<Vec<_>>(),
        "kept": kept_json(&d.kept),
    })
}

fn lookup<'a>(json: &Value, state: Option<&'a RecordState>) -> StateLookup<'a> {
    match state {
        Some(s) => StateLookup::Found(s),
        None if json.is_null() => StateLookup::Absent,
        None => StateLookup::Unreadable,
    }
}

/// Counts the examples and names every one with another answer.
fn check(file: &str) -> usize {
    let all = list(file, "examples");
    let mut wrong = Vec::new();
    for e in &all {
        let got = answer(e);
        if got != e["answer"] {
            wrong.push(format!(
                "{}\n  here {got}\n  dart {}",
                e["name"], e["answer"]
            ));
        }
    }
    assert!(wrong.is_empty(), "{}", wrong.join("\n"));
    all.len()
}

#[test]
fn every_decision_is_the_one_of_dart() {
    assert_eq!(check(DECISIONS), 234);
}

#[test]
fn every_seal_and_format_is_the_one_of_dart() {
    assert_eq!(check(SEALS), 73);
}

#[test]
fn the_table_of_forms_is_the_one_of_dart() {
    let mine: Vec<Value> = RECORD_FORMS
        .iter()
        .zip(RECORD_SYNC_FORMS)
        .map(|(f, s)| {
            assert_eq!(f.form, s.form);
            let formats: Map<String, Value> = s
                .formats
                .iter()
                .map(|(v, format)| (v.to_string(), json!(format)))
                .collect();
            let other: Vec<Value> = f
                .other_keys
                .iter()
                .map(|k| json!({"fields": k.fields, "onlyWith": k.only_with}))
                .collect();
            json!({
                "form": f.form,
                "kind": f.kind,
                "kindVersion": f.kind_version,
                "naturalKey": f.natural_key,
                "otherKeys": other,
                "rule": s.rule.name(),
                "formats": formats,
                "fields": s.fields,
                "references": s.references,
                "zeroIsUnsaid": s.zero_is_unsaid,
                "beats": s.beats,
            })
        })
        .collect();
    assert_eq!(RECORD_FORMS.len(), RECORD_SYNC_FORMS.len());
    assert_eq!(mine, list(FORMS, "forms"));
    let local: BTreeSet<&str> = KINDS
        .iter()
        .flat_map(|k| k.fields)
        .filter(|f| f.local)
        .map(|f| f.name)
        .collect();
    assert!(local.iter().all(|f| is_local_field(f)));
    assert_eq!(json!(local), json!(list(FORMS, "localFields")));
}
