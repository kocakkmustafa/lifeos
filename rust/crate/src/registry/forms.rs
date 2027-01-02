//! The forms a synced record can have (L2-229, L2-230): kind, kind version and natural key.
//!
//! Dart twin: `lib/domain/registry/record_forms.dart`. Both are compared with
//! `test/fixtures/record_sync/forms.json`.

use serde_json::{Map, Value};

/// Another natural key, tried when [`RecordForm::natural_key`] gives none.
#[derive(Debug, Clone, Copy)]
pub struct OtherKey {
    pub fields: &'static [&'static str],
    /// Payload field that must be there; its value is no part of the key.
    pub only_with: Option<&'static str>,
}

#[derive(Debug, Clone, Copy)]
pub struct RecordForm {
    pub form: &'static str,
    pub kind: &'static str,
    pub kind_version: i64,
    /// Fields that together make two records the same thing on two phones (`localDay` or a payload
    /// field); empty = never matched by content.
    pub natural_key: &'static [&'static str],
    pub other_keys: &'static [OtherKey],
}

const fn form(
    form: &'static str,
    kind: &'static str,
    kind_version: i64,
    natural_key: &'static [&'static str],
    other_keys: &'static [OtherKey],
) -> RecordForm {
    RecordForm {
        form,
        kind,
        kind_version,
        natural_key,
        other_keys,
    }
}

const fn key(fields: &'static [&'static str], only_with: Option<&'static str>) -> OtherKey {
    OtherKey { fields, only_with }
}

pub const RECORD_FORMS: &[RecordForm] = &[
    form("task", "task", 1, &[], &[]),
    form("health_day", "measurement", 2, &["localDay"], &[]),
    form("study_session", "event", 2, &[], &[]),
    form("finance_holding", "asset", 2, &[], &[]),
    form(
        "finance_entry",
        "movement",
        3,
        &[],
        &[
            key(&["source", "sourceRowKey"], None),
            key(&["subscriptionId", "dueDay"], None),
        ],
    ),
    form("portfolio_day", "asset", 2, &["localDay"], &[]),
    form(
        "finance_budget",
        "intent",
        2,
        &["category", "currency"],
        &[],
    ),
    form("finance_goal", "intent", 2, &[], &[]),
    form("recurring_payment", "intent", 2, &[], &[]),
    form("thing", "asset", 2, &[], &[]),
    form("thing_service", "event", 2, &[], &[]),
    form("thing_reminder", "intent", 2, &[], &[]),
    form("life_goal", "intent", 2, &[], &[]),
    form(
        "goal_progress",
        "measurement",
        2,
        &["goalId", "localDay"],
        &[],
    ),
    form("routine", "intent", 2, &[], &[]),
    form("routine_day", "event", 2, &["routineId", "localDay"], &[]),
    form("programme_run", "intent", 2, &[], &[]),
    form("course", "intent", 3, &[], &[]),
    form(
        "study_plan",
        "intent",
        3,
        &["courseId", "scheduledDay"],
        &[],
    ),
    form("study_task", "intent", 3, &[], &[]),
    form("study_tracker", "intent", 3, &[], &[]),
    form("study_day_plan", "intent", 3, &["date"], &[]),
    form("okr_cycle", "intent", 3, &[], &[]),
    form("okr_goal", "intent", 3, &[], &[]),
    form("okr_result", "intent", 3, &[], &[]),
    form("quarter_plan", "intent", 3, &[], &[]),
    form("habit", "intent", 3, &[], &[]),
    form("habit_day", "event", 3, &["habitId", "localDay"], &[]),
    form("pause", "event", 3, &["localDay"], &[]),
    form("workout", "event", 3, &[], &[]),
    form("cardio", "event", 3, &[], &[]),
    form("meal", "event", 3, &[], &[]),
    form(
        "medicine_dose",
        "event",
        3,
        &["medicineId", "scheduledTime"],
        &[key(&["name", "scheduledTime"], None)],
    ),
    form(
        "reading",
        "measurement",
        3,
        &["metricKey", "timestamp"],
        &[],
    ),
    form("body_size", "measurement", 3, &[], &[]),
    form("blood_test", "measurement", 3, &[], &[]),
    form("mood", "measurement", 3, &[], &[]),
    form("questionnaire", "measurement", 3, &[], &[]),
    form("medicine_plan", "intent", 3, &[], &[]),
    form("health_document", "memory", 2, &[], &[]),
    form("journal_entry", "memory", 2, &[], &[]),
    form("gratitude_line", "memory", 2, &["localDay", "line"], &[]),
    form("person", "memory", 2, &[], &[]),
    form("memory_fact", "memory", 2, &["derivedKey"], &[]),
    form("stated_fact", "memory", 2, &[], &[]),
    form("reminder", "intent", 3, &[], &[]),
    form(
        "day_note",
        "measurement",
        3,
        &[],
        &[
            key(&["localDay"], Some("alignmentScore")),
            key(&["localDay"], Some("score")),
        ],
    ),
    form("choice", "setting", 1, &["key"], &[]),
];

pub fn record_form_named(name: &str) -> Option<&'static RecordForm> {
    RECORD_FORMS.iter().find(|f| f.form == name)
}

/// The natural key of a record, or `None` when the form has none or a part of it is missing. Each
/// part stands with its length in UTF-16 units; a key of [`RecordForm::other_keys`] starts with its
/// number.
pub fn natural_key_of(
    form: &RecordForm,
    local_day: &str,
    payload: &Map<String, Value>,
) -> Option<String> {
    key_of(form.natural_key, local_day, payload).or_else(|| {
        form.other_keys
            .iter()
            .enumerate()
            .filter(|(_, k)| {
                k.only_with
                    .is_none_or(|f| payload.get(f).is_some_and(|v| !v.is_null()))
            })
            .find_map(|(i, k)| {
                key_of(k.fields, local_day, payload).map(|key| format!("{}|{key}", i + 1))
            })
    })
}

fn key_of(fields: &[&str], local_day: &str, payload: &Map<String, Value>) -> Option<String> {
    let mut out = String::new();
    for field in fields {
        let text = if *field == "localDay" {
            local_day.to_owned()
        } else {
            match payload.get(*field)? {
                Value::String(s) => s.clone(),
                Value::Number(n) => n.as_i64()?.to_string(),
                _ => return None,
            }
        };
        if text.is_empty() {
            return None;
        }
        out.push_str(&format!("{}:{text};", text.encode_utf16().count()));
    }
    (!out.is_empty()).then_some(out)
}
