//! What stands inside the seal of a `record` (format 2) and of the deletion of one (L2-230). No
//! cipher; Dart opens the envelope.
//!
//! Dart twin: `lib/core/sync/record_seal.dart`. Shared examples:
//! `test/fixtures/record_sync/seals.json`.

use serde_json::Value;

use crate::record_rules::{record_sync_form_of, RecordRule};
use crate::record_version::{
    present, without, without_local, writings_from, writings_value, DeletedRecord, Object,
    RecordState, RecordVersion, WHOLE_RECORD,
};
use crate::registry::{is_local_day, is_utc_offset, lookup_kind, record_form_named, FieldType};
use crate::sync_format::Refusal;

/// `entityType` of the deletion of a record.
pub const DELETED_TYPE: &str = "record";

const DELETION_FIELDS: &[&str] = &[
    "id",
    "entityType",
    "deletedAtEpochMs",
    "deviceId",
    "sourceRef",
    "gone",
    "over",
    "mergedInto",
];

/// The content to seal. Number fields are written with a decimal point, so 5 and 5.0 are one
/// content; what stays on this phone is left out. `None`: an erased record has none.
pub fn write(state: &RecordState) -> Option<Object> {
    match state {
        RecordState::Living(v) => Some(sealed(v)),
        RecordState::Deleted(d) => Some(deletion(d)),
        RecordState::Erased(_) => None,
    }
}

pub fn deletion(d: &DeletedRecord) -> Object {
    let mut map = without(&d.unknown, DELETION_FIELDS);
    let fields: [(&str, Option<Value>); 8] = [
        ("id", Some(d.id.as_str().into())),
        ("entityType", Some(DELETED_TYPE.into())),
        ("deletedAtEpochMs", Some(d.deleted_at.into())),
        ("deviceId", Some(d.device_id.as_str().into())),
        ("sourceRef", d.source_ref.as_deref().map(Value::from)),
        ("gone", writings_value(&d.gone)),
        ("over", writings_value(&d.over)),
        ("mergedInto", d.merged_into.as_deref().map(Value::from)),
    ];
    map.extend(
        fields
            .into_iter()
            .filter_map(|(k, v)| Some((k.to_owned(), v?))),
    );
    map
}

/// What [`RecordVersion::of_side`] gives to one that was put aside.
const NOT_ASIDE: &[&str] = &["id", "form", "kind", "sourceRef", "recordedAt"];

fn sealed(v: &RecordVersion) -> Object {
    let numbers = |map: &Object, version: i64| -> Object {
        map.iter()
            .map(|(k, x)| (k.clone(), number(&v.kind, version, k, x)))
            .collect()
    };
    let field = |name: &str, x: &Value| number(&v.kind, v.kind_version, name, x);
    let mut out = v.clone();
    out.payload = numbers(&without_local(&v.payload), v.kind_version);
    let asides = v.asides();
    out.aside = asides
        .iter()
        .map(|a| without(&sealed(a), NOT_ASIDE))
        .collect();
    for (part, choice) in &mut out.open {
        let whole = part == WHOLE_RECORD;
        choice.base = match &choice.base {
            Value::Object(base) if whole => Value::Object(numbers(base, v.kind_version)),
            other => field(part, other),
        };
        for side in &mut choice.sides {
            let version = side.get("kindVersion").and_then(Value::as_i64);
            if !whole {
                let value = field(part, side.get("value").unwrap_or(&Value::Null));
                side.insert("value".to_owned(), value);
            } else if let (Some(Value::Object(payload)), Some(version)) =
                (side.get_mut("payload"), version)
            {
                *payload = numbers(&without_local(payload), version);
            }
        }
    }
    out.to_map()
}

fn number(kind: &str, version: i64, name: &str, v: &Value) -> Value {
    let is_number = || {
        lookup_kind(kind, version)
            .and_then(|k| k.field(name))
            .is_some_and(|f| f.ty == FieldType::Number)
    };
    match v.as_i64() {
        Some(whole) if is_number() => Value::from(whole as f64),
        _ => v.clone(),
    }
}

/// The columns of an opened row; they are authenticated already.
#[derive(Debug, Clone, Copy)]
pub struct RowColumns<'a> {
    pub record_type: &'a str,
    pub id: &'a str,
    pub updated_at_ms: i64,
    pub deleted_at_ms: Option<i64>,
    pub device_id: &'a str,
}

/// Reads the opened content of a row whose format was accepted by
/// [`crate::sync_format::classify_with_records`].
pub fn read(row: &RowColumns<'_>, sealed: &Object) -> Result<RecordState, Refusal> {
    let damaged = Err(Refusal::TryAgain);
    let text = |name: &str| sealed.get(name).and_then(Value::as_str);
    if text("id") != Some(row.id) || text("deviceId") != Some(row.device_id) {
        return damaged;
    }
    if row.record_type == "tombstone" {
        return match deletion_from(sealed) {
            Some(d) if d.deleted_at == row.updated_at_ms => {
                if row.deleted_at_ms == Some(d.deleted_at) {
                    Ok(RecordState::Deleted(d))
                } else {
                    damaged
                }
            }
            _ => damaged,
        };
    }
    if row.record_type != "record"
        || row.deleted_at_ms.is_some()
        || sealed.get("updatedAt").and_then(Value::as_i64) != Some(row.updated_at_ms)
    {
        return damaged;
    }
    let Some(v) = RecordVersion::from_map(sealed) else {
        return damaged;
    };
    let all = [v.candidates(), v.asides()].concat();
    let sides = v.open.get(WHOLE_RECORD).map_or(1, |c| c.sides.len());
    if all.len() != sides + v.aside.len() || !all.iter().all(plain) {
        return damaged;
    }
    // A form or version this app has no rule for: written by a newer one.
    let Some(form) = record_sync_form_of(&v.form) else {
        return Err(Refusal::UpdateApp);
    };
    if all
        .iter()
        .chain([&v])
        .any(|c| form.format_of(c.kind_version).is_none())
    {
        return Err(Refusal::UpdateApp);
    }
    let known_parts = |c: &RecordVersion| {
        let parts: &[&str] = match form.rule_for(&c.payload) {
            RecordRule::Value => &[WHOLE_RECORD],
            RecordRule::Parts => form.fields,
            _ => &[],
        };
        c.open.keys().all(|p| parts.contains(&p.as_str()))
    };
    if !plain(&v)
        || record_form_named(&v.form).is_none_or(|f| f.kind != v.kind)
        || !known_parts(&v)
        || !all.iter().all(known_parts)
    {
        return damaged;
    }
    // Another phone's path or handle means nothing here.
    Ok(v.with_local_fields(Object::new()).into())
}

fn plain(v: &RecordVersion) -> bool {
    is_local_day(&v.local_day) && is_utc_offset(v.utc_offset_minutes) && v.kind_version >= 1
}

pub(crate) fn deletion_from(map: &Object) -> Option<DeletedRecord> {
    let text = |name: &str| map.get(name)?.as_str().map(str::to_owned);
    // The outer option: damaged; the inner: not there.
    let optional = |name: &str| match present(map, name) {
        None => Some(None),
        Some(v) => v.as_str().map(|s| Some(s.to_owned())),
    };
    if text("entityType")? != DELETED_TYPE {
        return None;
    }
    Some(DeletedRecord {
        id: text("id")?,
        deleted_at: map.get("deletedAtEpochMs")?.as_i64()?,
        device_id: text("deviceId")?,
        source_ref: optional("sourceRef")?,
        gone: writings_from(map, "gone")?,
        over: writings_from(map, "over")?,
        merged_into: optional("mergedInto")?,
        unknown: without(map, DELETION_FIELDS),
        local_fields: Object::new(),
    })
}
