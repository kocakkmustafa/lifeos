//! How two versions of one record meet, per form (L2-230): the format a version needs, the rule that
//! decides and the fields it looks at. Pure data; a form without an entry is not synced.
//!
//! Dart twin: `lib/domain/write_gate/record_rules.dart`. Both are compared with
//! `test/fixtures/record_sync/forms.json`.

use serde_json::{Map, Value};

/// What happens when both sides changed a record since the version both know.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RecordRule {
    /// The value fields are a candidate each side offers. Two different ones stay side by side until
    /// the person picks one; texts follow [`RecordRule::Text`].
    Value,
    /// The later version counts whole, the other stays readable.
    Text,
    /// Independent facts of one record: each field is weighed alone, as a value.
    Parts,
    /// Additions and removals of both sides are joined; the rest follows [`RecordRule::Text`].
    Set,
    /// The later version counts and nothing is kept: no one typed it.
    Later,
}

impl RecordRule {
    pub fn name(self) -> &'static str {
        match self {
            RecordRule::Value => "value",
            RecordRule::Text => "text",
            RecordRule::Parts => "parts",
            RecordRule::Set => "set",
            RecordRule::Later => "later",
        }
    }
}

#[derive(Debug, Clone, Copy)]
pub struct RecordSyncForm {
    pub form: &'static str,
    pub rule: RecordRule,
    /// Kind version and the lowest format that carries it.
    pub formats: &'static [(i64, i64)],
    /// Value fields, parts or sets, as [`RecordSyncForm::rule`] says. `localDay` is the day of the
    /// record, every other name a payload field.
    pub fields: &'static [&'static str],
    /// Payload fields that hold the id of another record.
    pub references: &'static [&'static str],
    /// Payload fields that never leave this phone.
    pub local_only: &'static [&'static str],
    /// A part stores "not said" as 0 or false.
    pub zero_is_unsaid: bool,
    /// A version with this field true counts, whatever the times say.
    pub beats: Option<&'static str>,
}

impl RecordSyncForm {
    pub fn format_of(&self, kind_version: i64) -> Option<i64> {
        self.formats
            .iter()
            .find(|(v, _)| *v == kind_version)
            .map(|(_, format)| *format)
    }

    /// The rule for a record of this form with `payload`.
    pub fn rule_for(&self, payload: &Map<String, Value>) -> RecordRule {
        let amounts = || {
            payload
                .get("key")
                .and_then(Value::as_str)
                .is_some_and(|k| MONEY_CHOICES.contains(&k))
        };
        if self.form == "choice" && !amounts() {
            RecordRule::Text
        } else {
            self.rule
        }
    }
}

/// Choices that hold amounts; every other choice follows [`RecordRule::Text`].
pub const MONEY_CHOICES: &[&str] = &["FinanceProfiles", "finance_rules"];

const fn form(
    form: &'static str,
    rule: RecordRule,
    formats: &'static [(i64, i64)],
    fields: &'static [&'static str],
    references: &'static [&'static str],
) -> RecordSyncForm {
    RecordSyncForm {
        form,
        rule,
        formats,
        fields,
        references,
        local_only: &[],
        zero_is_unsaid: false,
        beats: None,
    }
}

/// The rule of a form this app does not know.
pub(crate) const UNKNOWN_FORM: RecordSyncForm = form("", RecordRule::Text, &[], &[], &[]);

pub const RECORD_SYNC_FORMS: &[RecordSyncForm] = &[
    form("task", RecordRule::Text, &[(1, 2)], &[], &[]),
    RecordSyncForm {
        zero_is_unsaid: true,
        ..form(
            "health_day",
            RecordRule::Parts,
            &[(2, 2)],
            &[
                "caloriesConsumed",
                "protein",
                "carbs",
                "fats",
                "waterMl",
                "sleepHours",
                "workoutCompleted",
                "cardioMinutes",
                "stretchCompleted",
            ],
            &[],
        )
    },
    form(
        "study_session",
        RecordRule::Value,
        &[(2, 2)],
        &["durationMinutes"],
        &["courseId"],
    ),
    form(
        "finance_holding",
        RecordRule::Value,
        &[(2, 2)],
        &[
            "name",
            "assetType",
            "quantity",
            "avgPrice",
            "currentValueOverride",
        ],
        &[],
    ),
    form(
        "finance_entry",
        RecordRule::Value,
        &[(2, 2), (3, 2)],
        &[
            "amount",
            "amountMinor",
            "currency",
            "direction",
            "txType",
            "localDay",
        ],
        &["targetAssetId", "subscriptionId"],
    ),
    form("portfolio_day", RecordRule::Later, &[(2, 2)], &[], &[]),
    form(
        "finance_budget",
        RecordRule::Value,
        &[(2, 2)],
        &["category", "monthlyLimit", "currency"],
        &[],
    ),
    form(
        "finance_goal",
        RecordRule::Value,
        &[(2, 2)],
        &[
            "targetAmount",
            "currentAmount",
            "monthlyContribution",
            "currency",
        ],
        &[],
    ),
    form(
        "recurring_payment",
        RecordRule::Value,
        &[(2, 2)],
        &["amount", "currency"],
        &[],
    ),
    form(
        "thing",
        RecordRule::Value,
        &[(2, 2)],
        &["purchaseCost", "currency", "mileageKm"],
        &[],
    ),
    form(
        "thing_service",
        RecordRule::Value,
        &[(2, 2)],
        &["amount", "odometerKm", "energyKwh"],
        &["assetId", "financeTxId"],
    ),
    form(
        "thing_reminder",
        RecordRule::Text,
        &[(2, 2)],
        &[],
        &["assetId"],
    ),
    form("life_goal", RecordRule::Text, &[(2, 2)], &[], &[]),
    form(
        "goal_progress",
        RecordRule::Value,
        &[(2, 2)],
        &["progressPercent", "localDay"],
        &["goalId"],
    ),
    form("routine", RecordRule::Text, &[(2, 2)], &[], &[]),
    form(
        "routine_day",
        RecordRule::Value,
        &[(2, 2)],
        &["value"],
        &["routineId"],
    ),
    form(
        "programme_run",
        RecordRule::Set,
        &[(2, 2)],
        &["completedDaysJson"],
        &[],
    ),
    form("course", RecordRule::Text, &[(3, 2)], &[], &[]),
    form(
        "study_plan",
        RecordRule::Text,
        &[(3, 2)],
        &[],
        &["courseId"],
    ),
    form(
        "study_task",
        RecordRule::Text,
        &[(3, 2)],
        &[],
        &["trackerId"],
    ),
    form("study_tracker", RecordRule::Text, &[(3, 2)], &[], &[]),
    form("study_day_plan", RecordRule::Text, &[(3, 2)], &[], &[]),
    form("okr_cycle", RecordRule::Text, &[(3, 2)], &[], &[]),
    form("okr_goal", RecordRule::Text, &[(3, 2)], &[], &["cycleId"]),
    form(
        "okr_result",
        RecordRule::Text,
        &[(3, 2)],
        &[],
        &["objectiveId"],
    ),
    form("quarter_plan", RecordRule::Text, &[(3, 2)], &[], &[]),
    form("habit", RecordRule::Text, &[(3, 2)], &[], &["stackedAfter"]),
    form(
        "habit_day",
        RecordRule::Value,
        &[(3, 2)],
        &["count"],
        &["habitId"],
    ),
    form("pause", RecordRule::Text, &[(3, 2)], &[], &[]),
    form(
        "workout",
        RecordRule::Value,
        &[(3, 2)],
        &[
            "durationMinutes",
            "sets",
            "avgHeartRate",
            "maxHeartRate",
            "hrZoneMinutes",
            "caloriesBurned",
        ],
        &[],
    ),
    form(
        "cardio",
        RecordRule::Value,
        &[(3, 2)],
        &[
            "durationMinutes",
            "distanceKm",
            "avgHeartRate",
            "maxHeartRate",
            "zoneMinutes",
            "caloriesBurned",
        ],
        &[],
    ),
    form(
        "meal",
        RecordRule::Value,
        &[(3, 2)],
        &[
            "calories",
            "proteinG",
            "carbsG",
            "fatG",
            "fiberG",
            "sodiumMg",
            "potassiumMg",
            "magnesiumMg",
            "omega3G",
            "ironMg",
            "vitB12Mcg",
            "vitDIu",
            "zincMg",
            "glycemicLoad",
            "waterMl",
            "portionGrams",
        ],
        &[],
    ),
    form(
        "medicine_dose",
        RecordRule::Value,
        &[(3, 2)],
        &["name", "dosage", "scheduledTime", "isTaken"],
        &["medicineId"],
    ),
    form(
        "reading",
        RecordRule::Value,
        &[(3, 2)],
        &["metricKey", "value", "unit", "timestamp"],
        &[],
    ),
    form(
        "body_size",
        RecordRule::Parts,
        &[(3, 2)],
        &[
            "chestCm",
            "waistCm",
            "hipsCm",
            "leftArmCm",
            "rightArmCm",
            "leftThighCm",
            "rightThighCm",
            "leftCalfCm",
            "rightCalfCm",
            "neckCm",
            "shouldersCm",
        ],
        &[],
    ),
    form(
        "blood_test",
        RecordRule::Value,
        &[(3, 2)],
        &["category", "labName", "markers", "localDay"],
        &[],
    ),
    form(
        "mood",
        RecordRule::Value,
        &[(3, 2)],
        &[
            "mood",
            "anxietyScore",
            "burnoutScore",
            "mentalClarity",
            "deepWorkHours",
            "screenTimeHours",
            "breathworkMinutes",
            "energy",
            "anxiety",
        ],
        &[],
    ),
    form("questionnaire", RecordRule::Text, &[(3, 2)], &[], &[]),
    form(
        "medicine_plan",
        RecordRule::Value,
        &[(3, 2)],
        &[
            "dosage",
            "dose",
            "frequency",
            "intakeTiming",
            "scheduledTimes",
            "isCyclic",
            "cycleDaysOn",
            "cycleDaysOff",
        ],
        &[],
    ),
    RecordSyncForm {
        local_only: &["encryptedFilePath"],
        ..form("health_document", RecordRule::Text, &[(2, 2)], &[], &[])
    },
    form("journal_entry", RecordRule::Text, &[(2, 2)], &[], &[]),
    form("gratitude_line", RecordRule::Text, &[(2, 2)], &[], &[]),
    form("person", RecordRule::Text, &[(2, 2)], &[], &[]),
    RecordSyncForm {
        beats: Some("rejectionMarker"),
        ..form("memory_fact", RecordRule::Text, &[(2, 2)], &[], &[])
    },
    form("stated_fact", RecordRule::Text, &[(2, 2)], &[], &[]),
    form("reminder", RecordRule::Text, &[(3, 2)], &[], &[]),
    form(
        "day_note",
        RecordRule::Value,
        &[(3, 2)],
        &["alignmentScore", "score"],
        &[],
    ),
    form("choice", RecordRule::Value, &[(1, 2)], &["value"], &[]),
];

pub fn record_sync_form_of(name: &str) -> Option<&'static RecordSyncForm> {
    RECORD_SYNC_FORMS.iter().find(|f| f.form == name)
}
