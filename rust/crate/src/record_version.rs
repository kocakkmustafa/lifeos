//! A version of a record as it travels between two phones, and what counts as its content (L2-230).
//! Pure: no storage, clock or network.
//!
//! Dart twin: `lib/domain/write_gate/record_version.dart`. Shared examples:
//! `test/fixtures/record_sync/decisions.json`.

use std::collections::BTreeMap;

use serde_json::{json, Map, Value};

use crate::conflict_rules::compare_text;
use crate::human_code::sha256::sha256;
use crate::registry::is_local_field;

pub type Object = Map<String, Value>;

/// Writings by their names: who wrote ([`RecordVersion::written_now`]) and the number of their last
/// one. Whoever has that one in view has every earlier one of the same writer behind it, so one
/// entry for each is enough.
///
/// Number 0 is a beginning: a record that was made or brought back. Nothing else is ever named so,
/// and each beginning has a name of its own.
pub type Writings = BTreeMap<String, i64>;

/// Whether every one of `all` is in `known`.
pub(crate) fn has_all(known: &Writings, all: &Writings) -> bool {
    all.iter()
        .all(|(k, n)| known.get(k).is_some_and(|x| x >= n))
}

/// `a` and `b` together.
pub(crate) fn together(a: &Writings, b: &Writings) -> Writings {
    let mut all = a.clone();
    for (k, n) in b {
        let last = all.entry(k.clone()).or_insert(*n);
        *last = (*last).max(*n);
    }
    all
}

/// `all` without what is in `known`.
pub(crate) fn beyond(all: &Writings, known: &Writings) -> Writings {
    all.iter()
        .filter(|(k, n)| known.get(*k).is_none_or(|x| x < *n))
        .map(|(k, n)| (k.clone(), *n))
        .collect()
}

/// The beginnings among `all`.
pub(crate) fn beginnings_in(all: &Writings) -> Writings {
    all.iter()
        .filter(|(_, n)| **n == 0)
        .map(|(k, _)| (k.clone(), 0))
        .collect()
}

/// The whole record, for forms whose values are not weighed one by one.
pub const WHOLE_RECORD: &str = "*";

/// Prefix of the source of a record born in the record store: it names no other record.
pub const NEW_SOURCE_PREFIX: &str = "new/";

/// What this phone, or the server, holds of one record id.
#[derive(Debug, Clone, PartialEq)]
pub enum RecordState {
    /// Erased for good: only the id is left.
    Erased(String),
    /// A deletion that can be taken back.
    Deleted(DeletedRecord),
    Living(Box<RecordVersion>),
}

impl RecordState {
    pub fn id(&self) -> &str {
        match self {
            RecordState::Erased(id) => id,
            RecordState::Deleted(d) => &d.id,
            RecordState::Living(v) => &v.id,
        }
    }

    /// UTC epoch ms at which this state was written.
    pub fn at(&self) -> i64 {
        match self {
            RecordState::Erased(_) => 0,
            RecordState::Deleted(d) => d.deleted_at,
            RecordState::Living(v) => v.updated_at,
        }
    }

    /// The writings of this thing that a person who saw them deleted, with all that stood before
    /// them.
    pub fn gone(&self) -> Writings {
        match self {
            RecordState::Erased(_) => Writings::new(),
            RecordState::Deleted(d) => d.gone.clone(),
            RecordState::Living(v) => v.gone.clone(),
        }
    }

    /// All that this state has behind it, itself included.
    ///
    /// That is `gone`, `over` (what something else took the place of: a person wrote over it, or
    /// the rule of the form settled it and kept it to be looked at) and what it is made of. They
    /// only grow, on every phone, so it does not matter what is heard first, late or more than once.
    pub(crate) fn known(&self) -> Writings {
        match self {
            RecordState::Erased(_) => Writings::new(),
            RecordState::Deleted(d) => d.known(),
            RecordState::Living(v) => v.known(),
        }
    }
}

impl From<RecordVersion> for RecordState {
    fn from(v: RecordVersion) -> Self {
        RecordState::Living(Box::new(v))
    }
}

#[derive(Debug, Clone, PartialEq, Default)]
pub struct DeletedRecord {
    pub id: String,
    pub deleted_at: i64,
    pub device_id: String,
    /// Source of the deleted record; `None` when it was born in the record store.
    pub source_ref: Option<String>,
    /// See [`RecordState::gone`].
    pub gone: Writings,
    /// See [`RecordState::known`].
    pub over: Writings,
    /// The record this one became part of.
    pub merged_into: Option<String>,
    /// Fields a newer app wrote.
    pub unknown: Object,
    /// The local fields ([`is_local_field`]) of the deleted version, for the day it comes back. They
    /// have to be stored with the deletion and are never sealed.
    pub local_fields: Object,
}

/// Two or more values of one part that wait for the person.
#[derive(Debug, Clone, PartialEq)]
pub struct OpenChoice {
    /// The last value both sides knew; null = there was none. Of a whole record its value fields.
    pub base: Value,
    /// Of a whole record: each version without what all share. Of a part: `value`, `updatedAt`,
    /// `deviceId`. Each with its own `writings`; without, it is said by all the record is made of.
    pub sides: Vec<Object>,
}

/// A living version.
///
/// With an open choice of the whole record its own fields are those of the last common version;
/// without one, those of one side, and the record is no part of any total ([`version_for_totals`]).
#[derive(Debug, Clone, PartialEq)]
pub struct RecordVersion {
    pub id: String,
    pub form: String,
    pub kind: String,
    pub kind_version: i64,
    pub source_ref: String,
    pub natural_key: Option<String>,
    pub occurred_at: i64,
    pub recorded_at: i64,
    /// The day the person wrote it for; never computed again.
    pub local_day: String,
    pub utc_offset_minutes: i64,
    pub source: String,
    pub updated_at: i64,
    /// The device that wrote this version.
    pub device_id: String,
    pub payload: Object,
    /// Part, or [`WHOLE_RECORD`], and what waits for the person.
    pub open: BTreeMap<String, OpenChoice>,
    /// What gave way when two beginnings ([`Writings`]) became one record and the form does not ask:
    /// each a version without what all share, under its own `writings`. Nobody sees it here. It is
    /// for the case that somebody deletes what stands who never saw the two together: then it stands
    /// again. The next person who writes or deletes this record settles it.
    pub aside: Vec<Object>,
    /// See [`RecordVersion::written_as`], which is to be asked.
    pub writings: Writings,
    /// See [`RecordState::gone`].
    pub gone: Writings,
    /// See [`RecordState::known`].
    pub over: Writings,
    /// Top-level fields a newer app wrote. Unknown payload fields stay in `payload`.
    pub unknown: Object,
}

/// The fields of [`RecordVersion::to_map`]; every other one is unknown.
const FIELD_NAMES: &[&str] = &[
    "id",
    "form",
    "kind",
    "kindVersion",
    "sourceRef",
    "naturalKey",
    "occurredAt",
    "recordedAt",
    "localDay",
    "utcOffsetMinutes",
    "source",
    "updatedAt",
    "deviceId",
    "payload",
    "open",
    "aside",
    "writings",
    "gone",
    "over",
];

/// What stands once for the whole record, so a side leaves it out.
const SHARED: &[&str] = &[
    "id",
    "form",
    "kind",
    "sourceRef",
    "recordedAt",
    "open",
    "aside",
    "writings",
    "gone",
    "over",
];

/// Writings as they stand in a map; `None`: there are none.
pub(crate) fn writings_value(w: &Writings) -> Option<Value> {
    (!w.is_empty()).then(|| json!(w))
}

/// Those that stand in `map`, empty when none are there. `None`: damaged.
pub(crate) fn writings_from(map: &Object, name: &str) -> Option<Writings> {
    match present(map, name) {
        None => Some(Writings::new()),
        Some(w) => w
            .as_object()?
            .iter()
            .map(|(k, n)| Some((k.clone(), n.as_i64().filter(|n| *n >= 0)?)))
            .collect(),
    }
}

/// `map` without the fields of `names`.
pub(crate) fn without(map: &Object, names: &[&str]) -> Object {
    map.iter()
        .filter(|(k, _)| !names.contains(&k.as_str()))
        .map(|(k, v)| (k.clone(), v.clone()))
        .collect()
}

/// The value of `name`; a null is like a field that is not there.
pub(crate) fn present<'a>(map: &'a Object, name: &str) -> Option<&'a Value> {
    map.get(name).filter(|v| !v.is_null())
}

impl RecordVersion {
    pub fn to_map(&self) -> Object {
        let mut map = without(&self.unknown, FIELD_NAMES);
        let known = [
            ("id", self.id.as_str().into()),
            ("form", self.form.as_str().into()),
            ("kind", self.kind.as_str().into()),
            ("kindVersion", self.kind_version.into()),
            ("sourceRef", self.source_ref.as_str().into()),
            ("occurredAt", self.occurred_at.into()),
            ("recordedAt", self.recorded_at.into()),
            ("localDay", self.local_day.as_str().into()),
            ("utcOffsetMinutes", self.utc_offset_minutes.into()),
            ("source", self.source.as_str().into()),
            ("updatedAt", self.updated_at.into()),
            ("deviceId", self.device_id.as_str().into()),
            ("payload", Value::Object(self.payload.clone())),
        ];
        map.extend(known.map(|(k, v): (&str, Value)| (k.to_owned(), v)));
        if let Some(key) = &self.natural_key {
            map.insert("naturalKey".to_owned(), key.as_str().into());
        }
        if !self.open.is_empty() {
            let open = self
                .open
                .iter()
                .map(|(part, c)| (part.clone(), json!({"base": c.base, "sides": c.sides})));
            map.insert("open".to_owned(), Value::Object(open.collect()));
        }
        if !self.aside.is_empty() {
            map.insert("aside".to_owned(), json!(self.aside));
        }
        let all = [
            ("writings", &self.writings),
            ("gone", &self.gone),
            ("over", &self.over),
        ];
        for (name, writings) in all {
            if let Some(w) = writings_value(writings) {
                map.insert(name.to_owned(), w);
            }
        }
        map
    }

    /// `None` for a missing or wrong-typed field.
    pub fn from_map(map: &Object) -> Option<RecordVersion> {
        let text = |name: &str| map.get(name)?.as_str().map(str::to_owned);
        let int = |name: &str| map.get(name)?.as_i64();
        let open = match present(map, "open") {
            None => BTreeMap::new(),
            Some(open) => open
                .as_object()?
                .iter()
                .map(|(part, c)| Some((part.clone(), open_of(c)?)))
                .collect::<Option<_>>()?,
        };
        Some(RecordVersion {
            id: text("id")?,
            form: text("form")?,
            kind: text("kind")?,
            kind_version: int("kindVersion")?,
            source_ref: text("sourceRef")?,
            natural_key: match present(map, "naturalKey") {
                None => None,
                Some(key) => Some(key.as_str()?.to_owned()),
            },
            occurred_at: int("occurredAt")?,
            recorded_at: int("recordedAt")?,
            local_day: text("localDay")?,
            utc_offset_minutes: int("utcOffsetMinutes")?,
            source: text("source")?,
            updated_at: int("updatedAt")?,
            device_id: text("deviceId")?,
            payload: map.get("payload")?.as_object()?.clone(),
            open,
            aside: match present(map, "aside") {
                None => Vec::new(),
                Some(list) => list
                    .as_array()?
                    .iter()
                    .map(|a| a.as_object().cloned())
                    .collect::<Option<_>>()?,
            },
            writings: writings_from(map, "writings")?,
            gone: writings_from(map, "gone")?,
            over: writings_from(map, "over")?,
            unknown: without(map, FIELD_NAMES),
        })
    }

    /// This version as one side of an open choice.
    pub fn as_side(&self) -> Object {
        without(&self.to_map(), SHARED)
    }

    /// The version that `side` of this record stands for, settled. `None`: the side is damaged.
    pub fn of_side(&self, side: &Object) -> Option<RecordVersion> {
        let mut map = side.clone();
        let shared: [(&str, Value); 5] = [
            ("id", self.id.as_str().into()),
            ("form", self.form.as_str().into()),
            ("kind", self.kind.as_str().into()),
            ("sourceRef", self.source_ref.as_str().into()),
            ("recordedAt", self.recorded_at.into()),
        ];
        map.extend(shared.map(|(k, v)| (k.to_owned(), v)));
        RecordVersion::from_map(&map)
    }

    /// The versions this record offers: its open sides, or itself.
    pub fn candidates(&self) -> Vec<RecordVersion> {
        match self.open.get(WHOLE_RECORD) {
            None => vec![self.clone()],
            Some(choice) => choice
                .sides
                .iter()
                .filter_map(|side| self.of_side(side))
                .collect(),
        }
    }

    /// The versions `aside` stands for.
    pub(crate) fn asides(&self) -> Vec<RecordVersion> {
        self.aside.iter().filter_map(|a| self.of_side(a)).collect()
    }

    /// This version without its open choices.
    pub(crate) fn settled(&self) -> RecordVersion {
        RecordVersion {
            open: BTreeMap::new(),
            ..self.clone()
        }
    }
}

fn open_of(v: &Value) -> Option<OpenChoice> {
    let sides: Vec<Object> = v
        .get("sides")?
        .as_array()?
        .iter()
        .map(|side| {
            side.get("updatedAt")?.as_i64()?;
            side.get("deviceId")?.as_str()?;
            let side = side.as_object()?;
            writings_from(side, "writings")?;
            Some(side.clone())
        })
        .collect::<Option<_>>()?;
    (sides.len() >= 2).then(|| OpenChoice {
        base: v.get("base").cloned().unwrap_or(Value::Null),
        sides,
    })
}

/// One text for one JSON value: keys sorted by UTF-16 unit, a null field left out, 5 and 5.0 the
/// same number. Dart and Rust write the same text.
pub fn canonical_text(value: &Value) -> String {
    let mut out = String::new();
    canonical(value, &mut out);
    out
}

fn canonical(value: &Value, out: &mut String) {
    match value {
        Value::Object(map) => {
            let mut fields: Vec<_> = map.iter().filter(|(_, v)| !v.is_null()).collect();
            fields.sort_by(|a, b| compare_text(a.0, b.0));
            out.push('{');
            for (i, (k, v)) in fields.into_iter().enumerate() {
                if i > 0 {
                    out.push(',');
                }
                out.push_str(&Value::from(k.as_str()).to_string());
                out.push(':');
                canonical(v, out);
            }
            out.push('}');
        }
        Value::Array(list) => {
            out.push('[');
            for (i, v) in list.iter().enumerate() {
                if i > 0 {
                    out.push(',');
                }
                canonical(v, out);
            }
            out.push(']');
        }
        Value::Number(n) => out.push_str(&match (n.as_i64(), n.as_f64()) {
            (Some(whole), _) => whole.to_string(),
            (None, Some(d)) => double_text(d),
            (None, None) => n.to_string(),
        }),
        _ => out.push_str(&value.to_string()),
    }
}

/// A double as Dart prints it, a whole one below 2^53 without a decimal point.
fn double_text(d: f64) -> String {
    const WHOLE_BELOW: f64 = 9_007_199_254_740_992.0;
    if d == d.trunc() && d.abs() < WHOLE_BELOW {
        return format!("{}", d.trunc() as i64);
    }
    if (1e-6..1e21).contains(&d.abs()) {
        let text = d.to_string();
        return if text.contains('.') {
            text
        } else {
            text + ".0"
        };
    }
    let text = format!("{d:e}");
    match text.split_once('e') {
        Some((digits, power)) if !power.starts_with('-') => format!("{digits}e+{power}"),
        _ => text,
    }
}

/// The payload without what is no content: its own time of change and what stays on this phone.
fn said(payload: &Object) -> Object {
    payload
        .iter()
        .filter(|(k, v)| *k != "updatedAt" && !v.is_null() && !is_local_field(k))
        .map(|(k, v)| (k.clone(), v.clone()))
        .collect()
}

/// `payload` without what stays on this phone.
pub(crate) fn without_local(payload: &Object) -> Object {
    payload
        .iter()
        .filter(|(k, _)| !is_local_field(k))
        .map(|(k, v)| (k.clone(), v.clone()))
        .collect()
}

impl DeletedRecord {
    pub(crate) fn with_local_fields(&self, fields: Object) -> DeletedRecord {
        DeletedRecord {
            local_fields: fields,
            ..self.clone()
        }
    }
}

impl RecordVersion {
    /// What only this phone knows of this version.
    pub fn local_fields(&self) -> Object {
        self.payload
            .iter()
            .filter(|(k, v)| !v.is_null() && is_local_field(k))
            .map(|(k, v)| (k.clone(), v.clone()))
            .collect()
    }

    /// This version with `fields` as all that only this phone knows. The sides of an open choice,
    /// and what was put aside, have none of their own: they are versions of one record, and this
    /// phone holds one file of it.
    pub fn with_local_fields(&self, fields: Object) -> RecordVersion {
        let mut v = self.clone();
        v.payload = without_local(&v.payload);
        v.payload.extend(fields);
        let open = v.open.get_mut(WHOLE_RECORD).map(|c| c.sides.iter_mut());
        for side in open.into_iter().flatten().chain(&mut v.aside) {
            if let Some(Value::Object(payload)) = side.get_mut("payload") {
                *payload = without_local(payload);
            }
        }
        v
    }
}

impl RecordState {
    /// What only this phone knows of this state.
    pub fn local_fields(&self) -> Object {
        match self {
            RecordState::Living(v) => v.local_fields(),
            RecordState::Deleted(d) => d.local_fields.clone(),
            RecordState::Erased(_) => Object::new(),
        }
    }

    pub fn with_local_fields(&self, fields: Object) -> RecordState {
        match self {
            RecordState::Living(v) => v.with_local_fields(fields).into(),
            RecordState::Deleted(d) => RecordState::Deleted(d.with_local_fields(fields)),
            RecordState::Erased(_) => self.clone(),
        }
    }
}

const BOOKKEEPING: &[&str] = &[
    "id",
    "updatedAt",
    "deviceId",
    "recordedAt",
    "sourceRef",
    "naturalKey",
    "kindVersion",
    "source",
    "aside",
    "writings",
    "gone",
    "over",
];

const TIMES: &[&str] = &["occurredAt", "utcOffsetMinutes"];

fn content(v: &RecordVersion, times: bool) -> Value {
    let mut map = without(&v.to_map(), BOOKKEEPING);
    if !times {
        map = without(&map, TIMES);
    }
    map.insert("payload".to_owned(), Value::Object(said(&v.payload)));
    if !v.open.is_empty() {
        let open = v.open.iter().map(|(part, choice)| {
            let mut sides: Vec<String> = choice
                .sides
                .iter()
                .map(|side| {
                    if part == WHOLE_RECORD {
                        v.of_side(side)
                            .map_or_else(String::new, |s| canonical_text(&content(&s, times)))
                    } else {
                        canonical_text(side.get("value").unwrap_or(&Value::Null))
                    }
                })
                .collect();
            sides.sort_by(|a, b| compare_text(a, b));
            (part.clone(), json!({"base": choice.base, "sides": sides}))
        });
        map.insert("open".to_owned(), Value::Object(open.collect()));
    }
    Value::Object(map)
}

/// What the person sees of `v`. Equal texts are the same content. Without `times` also of two
/// records that were made at different moments.
pub fn content_text_of(v: &RecordVersion, times: bool) -> String {
    canonical_text(&content(v, times))
}

/// The last step of the order of two versions: the one with more filled fields is the later one,
/// then the text decides.
pub fn content_key_of(v: &RecordVersion) -> String {
    let filled =
        said(&v.payload).len() + v.unknown.values().filter(|x| !x.is_null()).count() + v.open.len();
    format!("{filled:04}:{}", content_text_of(v, true))
}

/// Tag of the content of `v`, times left out. It stands only inside the seal.
pub fn content_tag_of(v: &RecordVersion) -> String {
    hash_of(&content_text_of(v, false))
}

fn hash_of(text: &str) -> String {
    sha256(text.as_bytes())
        .iter()
        .map(|b| format!("{b:02x}"))
        .collect()
}

impl RecordVersion {
    /// The writings this version is made of. One that was only made is a beginning named by its
    /// source and its content, so the same old record brought by two phones is one writing. What a
    /// phone joins is made of those of both.
    pub fn written_as(&self) -> Writings {
        if self.writings.is_empty() {
            let name = name_from(&json!([self.source_ref, content_tag_of(self)]));
            Writings::from([(name, 0)])
        } else {
            self.writings.clone()
        }
    }

    /// See [`RecordState::known`].
    pub(crate) fn known(&self) -> Writings {
        together(&together(&self.over, &self.gone), &self.written_as())
    }

    /// This version as one new writing of a person who had `known` in view. Its writer is this
    /// device on this id, on what began as this record did: so whoever writes again under the name
    /// has the earlier writing in view. The number is the time, and always a higher one than that of
    /// the writing before.
    pub(crate) fn written_now(self, known: &Writings) -> RecordVersion {
        let mut begun: Vec<String> = beginnings_in(known).into_keys().collect();
        begun.sort_by(|a, b| compare_text(a, b));
        let writer = name_from(&json!([self.id, self.device_id, begun]));
        let last = known.get(&writer).copied().unwrap_or_default();
        let number = self.updated_at.max(last.saturating_add(1));
        self.made_of(Writings::from([(writer, number)]), known)
    }

    /// This version as a new beginning on the deletion `was`, made by a person who had `known` in
    /// view.
    pub(crate) fn begun_now(self, was: &DeletedRecord, known: &Writings) -> RecordVersion {
        let tag = content_tag_of(&self);
        // With what stands behind `was` no two are named alike, whatever the clocks say.
        let origin = json!([self.id, self.device_id, self.updated_at, tag, was.known()]);
        self.made_of(Writings::from([(name_from(&origin), 0)]), known)
    }

    fn made_of(mut self, writings: Writings, known: &Writings) -> RecordVersion {
        // Whoever wrote had all of it in view and left open what is open.
        for side in self.open.values_mut().flat_map(|c| &mut c.sides) {
            side.remove("writings");
        }
        self.aside.clear();
        self.over = beyond(&beyond(known, &self.gone), &writings);
        self.writings = writings;
        self
    }
}

impl DeletedRecord {
    /// See [`RecordState::known`].
    pub(crate) fn known(&self) -> Writings {
        together(&self.over, &self.gone)
    }
}

fn name_from(origin: &Value) -> String {
    hash_of(&canonical_text(origin)).chars().take(16).collect()
}

/// The deletion of `v`, by somebody who saw it.
pub fn deletion_of(v: &RecordVersion, now_ms: i64, device_id: &str) -> DeletedRecord {
    DeletedRecord {
        id: v.id.clone(),
        deleted_at: now_ms.max(v.updated_at.saturating_add(1)),
        device_id: device_id.to_owned(),
        source_ref: named_source(&v.source_ref),
        gone: v.known(),
        over: Writings::new(),
        merged_into: None,
        unknown: Object::new(),
        local_fields: v.local_fields(),
    }
}

/// A source that names an old record.
pub(crate) fn named_source(source_ref: &str) -> Option<String> {
    (!source_ref.starts_with(NEW_SOURCE_PREFIX)).then(|| source_ref.to_owned())
}

/// The version totals, budgets, charts and scores read: the last value both sides knew. `None`:
/// there was none, the record is left out and the total says so.
pub fn version_for_totals(v: &RecordVersion) -> Option<&RecordVersion> {
    match v.open.get(WHOLE_RECORD) {
        Some(choice) if choice.base.is_null() => None,
        _ => Some(v),
    }
}
