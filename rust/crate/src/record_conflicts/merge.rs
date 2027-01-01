//! Two living versions of one record, by the rule of its form (L2-230): what stands and what is kept
//! to be looked at.
//!
//! Dart twin: `lib/domain/write_gate/record_merge.dart`.

use super::*;

/// One candidate of a value: `key` is what is weighed, `text` all it says.
#[derive(Debug, Clone)]
struct Side {
    key: String,
    text: String,
    at: i64,
    device: String,
    map: Object,
}

impl Side {
    fn order(&self, o: &Side) -> Ordering {
        self.at
            .cmp(&o.at)
            .then_with(|| compare_text(&self.device, &o.device))
            .then_with(|| compare_text(&self.text, &o.text))
    }

    /// This one, made of `writings`.
    fn under(&self, writings: &Writings) -> Side {
        let mut side = self.clone();
        side.map.insert("writings".to_owned(), json!(writings));
        side
    }

    /// Said on both sides: made of the writings of both.
    fn and(&self, o: &Side) -> Side {
        self.under(&together(&names_in(&self.map), &names_in(&o.map)))
    }

    /// The very same writing. A value chosen again is a new one.
    fn is_writing_of(&self, o: &Side) -> bool {
        self.at == o.at && self.device == o.device && self.text == o.text
    }
}

fn with_key<'a>(list: &'a [Side], key: &str) -> Option<&'a Side> {
    list.iter().find(|s| s.key == key)
}

/// What each side offers of one value: `left` had the other side not behind it, `all` is what was
/// offered. A value that only the other side settled was taken away by nobody.
struct Offer {
    left: Vec<Side>,
    all: Vec<Side>,
}

/// The server's candidates without those this phone took away, and those this phone added, both
/// measured from `base`; then those that lost. `before` is all `base` has behind it: what began
/// since and loses is kept, changed or not.
fn weigh(base: &[Side], before: &Writings, mine: &Offer, theirs: &Offer) -> (Vec<Side>, Vec<Side>) {
    let begun = |s: &Side| !has_all(before, &beginnings_in(&names_in(&s.map)));
    let known = |s: &Side| base.iter().any(|x| x.key == s.key && x.text == s.text);
    let stays = |s: &Side, other: &Offer| {
        with_key(base, &s.key).is_none() || with_key(&other.all, &s.key).is_some()
    };
    let (all_mine, all_theirs) = (mine, theirs);
    let (mine, theirs) = (&mine.left, &theirs.left);
    let mut result: Vec<Side> = Vec::new();
    for t in theirs.iter().filter(|t| stays(t, all_mine)) {
        let later = |m: &Side| m.order(t) == Ordering::Greater;
        result.push(match with_key(mine, &t.key) {
            None => t.clone(),
            Some(m) if m.text == t.text && later(m) => m.and(t),
            Some(m) if m.text == t.text => t.and(m),
            Some(m) if known(t) || !known(m) && later(m) => m.clone(),
            Some(_) => t.clone(),
        });
    }
    let added = mine
        .iter()
        .filter(|m| with_key(theirs, &m.key).is_none() && stays(m, all_theirs));
    result.extend(added.cloned());
    // Both settled the same choice differently: the one stored first counts.
    if result.is_empty() {
        result.clone_from(theirs);
    }
    result.truncate(OPEN_SIDES_LIMIT);
    let mut standing: HashSet<&str> = result.iter().map(|r| r.text.as_str()).collect();
    let mut lost: Vec<Side> = Vec::new();
    for s in mine.iter().chain(theirs) {
        if (begun(s) || !base.iter().any(|b| b.is_writing_of(s)))
            && standing.insert(s.text.as_str())
        {
            lost.push(s.clone());
        }
    }
    // Every phone writes the sides in one order.
    result.sort_by(|a, b| compare_text(&a.key, &b.key).then_with(|| a.order(b)));
    (result, lost)
}

pub(super) type Merged = (RecordVersion, Vec<KeptVersion>);

/// `twins`: two ids of one thing, so the moments they were made at are no difference. `all`: both as
/// they were before [`cut`].
pub(super) fn merge(
    base: Option<&RecordVersion>,
    mine: &RecordVersion,
    theirs: &RecordVersion,
    all: (&RecordVersion, &RecordVersion),
    twins: bool,
) -> Merged {
    let form = record_sync_form_of(&mine.form).unwrap_or(&UNKNOWN_FORM);
    match form.rule_for(&mine.payload) {
        RecordRule::Value => merge_values(form, base, (mine, all.0), (theirs, all.1), twins),
        RecordRule::Parts => merge_parts(form, base, (mine, all.0), (theirs, all.1), twins),
        RecordRule::Set => merge_set(form, base, mine, theirs, twins),
        RecordRule::Text => later(form, base, mine, theirs, twins),
        RecordRule::Later => (later(form, base, mine, theirs, twins).0, Vec::new()),
    }
}

/// The changed one; of two changed ones the later. The other is kept.
fn later(
    form: &RecordSyncForm,
    base: Option<&RecordVersion>,
    mine: &RecordVersion,
    theirs: &RecordVersion,
    twins: bool,
) -> Merged {
    later_of(form, base, mine, theirs, twins, RecordVersion::clone)
}

/// [`later`], looking only at what `of` leaves of a version.
fn later_of(
    form: &RecordSyncForm,
    base: Option<&RecordVersion>,
    mine: &RecordVersion,
    theirs: &RecordVersion,
    twins: bool,
    of: impl Fn(&RecordVersion) -> RecordVersion,
) -> Merged {
    let says = |v: &RecordVersion| content_text_of(&of(v), !twins);
    let (m, t) = (says(mine), says(theirs));
    if let Some(base) = base {
        let b = says(base);
        // Deleted and brought back since: no change, but somebody meant it.
        let lost = |v: &RecordVersion| {
            let begun = beginnings_in(&v.written_as());
            if m == t || has_all(&base.gone, &v.gone) && has_all(&base.known(), &begun) {
                Vec::new()
            } else {
                vec![kept_whole(v)]
            }
        };
        if m == b {
            return (theirs.clone(), lost(mine));
        }
        if t == b {
            return (mine.clone(), lost(theirs));
        }
    }
    let marked = |v: &RecordVersion| {
        form.beats
            .is_some_and(|f| v.payload.get(f) == Some(&Value::Bool(true)))
    };
    let takes_mine = if marked(mine) != marked(theirs) {
        marked(mine)
    } else {
        compare_versions(&fact(mine), &fact(theirs)) == Ordering::Greater
    };
    let (stays, goes) = if takes_mine {
        (mine, theirs)
    } else {
        (theirs, mine)
    };
    let kept = if m == t {
        Vec::new()
    } else {
        vec![kept_whole(goes)]
    };
    (stays.clone(), kept)
}

pub(super) fn fact(v: &RecordVersion) -> VersionFact {
    VersionFact {
        owner: String::new(),
        record_id: v.id.clone(),
        state: VersionState::Live,
        updated_at_ms: v.updated_at,
        device_id: v.device_id.clone(),
        content_key: content_key_of(v),
        changed: true,
    }
}

pub(super) fn field(v: &RecordVersion, name: &str) -> Value {
    if name == "localDay" {
        v.local_day.as_str().into()
    } else {
        v.payload.get(name).cloned().unwrap_or(Value::Null)
    }
}

fn merge_values(
    form: &RecordSyncForm,
    base: Option<&RecordVersion>,
    (mine, all_mine): (&RecordVersion, &RecordVersion),
    (theirs, all_theirs): (&RecordVersion, &RecordVersion),
    twins: bool,
) -> Merged {
    let sides = |v: &RecordVersion| -> Vec<Side> {
        v.candidates()
            .iter()
            .map(|c| Side {
                key: canonical_text(&form.fields.iter().map(|f| field(c, f)).collect()),
                text: content_text_of(c, !twins),
                at: c.updated_at,
                device: c.device_id.clone(),
                map: {
                    let own = if c.writings.is_empty() { v } else { c };
                    let mut side = c.as_side();
                    side.insert("writings".to_owned(), json!(own.writings));
                    side
                },
            })
            .collect()
    };
    let offer = |left, all| Offer {
        left: sides(left),
        all: sides(all),
    };
    // A value picked again counts as written again: it is kept when it loses.
    let (result, lost) = weigh(
        &base.map(sides).unwrap_or_default(),
        &base.map(RecordVersion::known).unwrap_or_default(),
        &offer(mine, all_mine),
        &offer(theirs, all_theirs),
    );
    // The record around the sides is the same on both, but for its start.
    let frame = theirs.settled();
    let whole = |s: &Side| frame.of_side(&s.map).unwrap_or_else(|| frame.clone());
    let kept = lost.iter().map(|s| kept_whole(&whole(s))).collect();
    let first = result.first().map_or_else(|| frame.clone(), &whole);
    if result.len() < 2 {
        return (first, kept);
    }
    let common = if twins { None } else { common_of(base, theirs) };
    let choice = OpenChoice {
        base: common.as_ref().map_or(Value::Null, |c| {
            let values = form.fields.iter().map(|f| ((*f).to_owned(), field(c, f)));
            Value::Object(values.filter(|(_, v)| !v.is_null()).collect())
        }),
        sides: result.into_iter().map(|s| s.map).collect(),
    };
    let open = BTreeMap::from([(WHOLE_RECORD.to_owned(), choice)]);
    (
        RecordVersion {
            open,
            ..common.unwrap_or(first)
        },
        kept,
    )
}

/// The last version both sides knew, settled; `None` = there was none.
fn common_of(base: Option<&RecordVersion>, theirs: &RecordVersion) -> Option<RecordVersion> {
    for v in [Some(theirs), base].into_iter().flatten() {
        if let Some(open) = v.open.get(WHOLE_RECORD) {
            return (!open.base.is_null()).then(|| v.settled());
        }
    }
    base.cloned()
}

/// `v` without the fields the rule of `form` weighs for themselves.
pub(super) fn rest(form: &RecordSyncForm, v: &RecordVersion) -> RecordVersion {
    RecordVersion {
        payload: without(&v.payload, form.fields),
        ..v.clone()
    }
}

fn part_sides(v: &RecordVersion, part: &str) -> Vec<Side> {
    let side = |mut map: Object| {
        map.entry("writings").or_insert_with(|| json!(v.writings));
        let text = canonical_text(map.get("value").unwrap_or(&Value::Null));
        Side {
            key: text.clone(),
            text,
            at: map
                .get("updatedAt")
                .and_then(Value::as_i64)
                .unwrap_or_default(),
            device: map
                .get("deviceId")
                .and_then(Value::as_str)
                .unwrap_or_default()
                .to_owned(),
            map,
        }
    };
    match v.open.get(part) {
        Some(choice) => choice.sides.iter().cloned().map(side).collect(),
        None => {
            let own = json!({
                "value": field(v, part),
                "updatedAt": v.updated_at,
                "deviceId": v.device_id,
            });
            own.as_object().cloned().map(side).into_iter().collect()
        }
    }
}

/// The value of a part that is not open.
fn only_value(sides: &[Side]) -> Option<&Value> {
    match sides {
        [one] => Some(one.map.get("value").unwrap_or(&Value::Null)),
        _ => None,
    }
}

fn merge_parts(
    form: &RecordSyncForm,
    base: Option<&RecordVersion>,
    (mine, all_mine): (&RecordVersion, &RecordVersion),
    (theirs, all_theirs): (&RecordVersion, &RecordVersion),
    twins: bool,
) -> Merged {
    let settled_rest = |v: &RecordVersion| rest(form, &v.settled());
    let (frame, mut kept) = later_of(form, base, mine, theirs, twins, settled_rest);
    let mut payload = without(&frame.payload, form.fields);
    let mut open = BTreeMap::new();
    let before = base.map(RecordVersion::known).unwrap_or_default();

    let is_null = |s: &[Side]| only_value(s).is_some_and(Value::is_null);
    let unsaid = |s: &[Side]| {
        only_value(s).is_some_and(|v| match v {
            Value::Null => true,
            Value::Number(n) => form.zero_is_unsaid && n.as_f64() == Some(0.0),
            Value::Bool(b) => form.zero_is_unsaid && !b,
            _ => false,
        })
    };

    for part in form.fields {
        let known = base.map(|b| part_sides(b, part)).unwrap_or_default();
        // The time is that of the whole record: a part that still says the same was not written by
        // it. It says it all the same.
        let of = |v: &RecordVersion| {
            let list = part_sides(v, part);
            match (known.as_slice(), list.as_slice()) {
                ([k], [l]) if k.key == l.key => vec![k.under(&names_in(&l.map))],
                _ => list,
            }
        };
        let (mut m, mut t) = (of(mine), of(theirs));
        if base.is_none() {
            if unsaid(&m) != unsaid(&t) {
                // Nobody said it there: the number counts, the other is noted.
                let silent = if unsaid(&m) { &m } else { &t };
                if let ([s], false) = (silent.as_slice(), is_null(silent)) {
                    kept.push(kept_part(part, s));
                }
                if unsaid(&m) {
                    m.clone_from(&t);
                } else {
                    t.clone_from(&m);
                }
            } else if is_null(&m) {
                m.clone_from(&t);
            } else if is_null(&t) {
                t.clone_from(&m);
            }
        }
        let offer = |left, all| Offer {
            left,
            all: part_sides(all, part),
        };
        let (result, lost) = weigh(&known, &before, &offer(m, all_mine), &offer(t, all_theirs));
        kept.extend(lost.iter().map(|s| kept_part(part, s)));
        let value = match only_value(&result) {
            Some(v) => v.clone(),
            None => {
                let before = theirs
                    .open
                    .get(*part)
                    .or_else(|| base.and_then(|b| b.open.get(*part)));
                let value = match (twins, before) {
                    (true, _) => Value::Null,
                    (false, Some(choice)) => choice.base.clone(),
                    (false, None) => base.map_or(Value::Null, |b| field(b, part)),
                };
                open.insert(
                    (*part).to_owned(),
                    OpenChoice {
                        base: value.clone(),
                        sides: result.into_iter().map(|s| s.map).collect(),
                    },
                );
                value
            }
        };
        if !value.is_null() {
            payload.insert((*part).to_owned(), value);
        }
    }
    (
        RecordVersion {
            kind_version: mine.kind_version.max(theirs.kind_version),
            payload,
            open,
            ..frame
        },
        kept,
    )
}

fn kept_part(part: &str, side: &Side) -> KeptVersion {
    KeptVersion {
        part: part.to_owned(),
        version: side.map.clone(),
    }
}

fn merge_set(
    form: &RecordSyncForm,
    base: Option<&RecordVersion>,
    mine: &RecordVersion,
    theirs: &RecordVersion,
    twins: bool,
) -> Merged {
    let mut joined = Object::new();
    for name in form.fields {
        let list = |v: Option<&RecordVersion>| match v.and_then(|v| present(&v.payload, name)) {
            None => Some(Vec::new()),
            Some(stored) => entries_of(stored),
        };
        let (Some(known), Some(here), Some(there)) =
            (list(base), list(Some(mine)), list(Some(theirs)))
        else {
            return later(form, base, mine, theirs, twins);
        };
        let mut result: Vec<Entry> = there
            .iter()
            .filter(|x| !known.contains(x) || here.contains(x))
            .chain(here.iter().filter(|x| !known.contains(x)))
            .cloned()
            .collect();
        result.sort();
        result.dedup();
        if !(result.is_empty() && present(&theirs.payload, name).is_none()) {
            let list: Value = result.iter().map(Entry::value).collect();
            joined.insert((*name).to_owned(), list.to_string().into());
        }
    }
    let (frame, kept) = later_of(form, base, mine, theirs, twins, |v| rest(form, v));
    let mut payload = without(&frame.payload, form.fields);
    payload.extend(joined);
    (RecordVersion { payload, ..frame }, kept)
}

/// An entry of a set: numbers by size, then words by UTF-16 unit.
#[derive(Debug, Clone, PartialEq, Eq, PartialOrd, Ord)]
pub(super) enum Entry {
    Number(i64),
    Word(Vec<u16>, String),
}

impl Entry {
    pub(super) fn value(&self) -> Value {
        match self {
            Entry::Number(n) => (*n).into(),
            Entry::Word(_, s) => s.as_str().into(),
        }
    }
}

/// The list of numbers or words a set field holds as JSON text; `None` = not readable as one.
pub(super) fn entries_of(stored: &Value) -> Option<Vec<Entry>> {
    let list: Value = serde_json::from_str(stored.as_str()?).ok()?;
    list.as_array()?
        .iter()
        .map(|x| match (x.as_i64(), x.as_str()) {
            (Some(n), _) => Some(Entry::Number(n)),
            (_, Some(s)) => Some(Entry::Word(s.encode_utf16().collect(), s.to_owned())),
            _ => None,
        })
        .collect()
}
