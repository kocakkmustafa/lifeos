//! Decides what happens to a record that two phones changed, and to two records that are the same
//! thing (L2-230). Pure: no storage, clock or network; the time of a new version comes in as
//! [`RecordStamp`].
//!
//! A rival is recognised by the version both sides started from (the base), never by a clock. Two
//! different values are never added, averaged or picked by time: both stay as an open choice until
//! the person picks one. What loses otherwise is handed back as `kept`.
//!
//! Dart twin: `lib/domain/write_gate/record_conflicts.dart`. Shared examples:
//! `test/fixtures/record_sync/decisions.json`.

use std::cmp::Ordering;
use std::collections::{BTreeMap, BTreeSet, HashSet};

use serde_json::{json, Value};

use crate::conflict_rules::{compare_text, compare_versions, VersionFact, VersionState};
use crate::record_rules::{record_sync_form_of, RecordRule, RecordSyncForm, UNKNOWN_FORM};
use crate::record_version::{
    canonical_text, content_key_of, content_text_of, deletion_of, named_source, present, without,
    DeletedRecord, Names, Object, OpenChoice, RecordState, RecordVersion, WHOLE_RECORD,
};
use crate::registry::{natural_key_of, record_form_named};

/// More sides than this are not asked at once; the next one is kept instead.
pub const OPEN_SIDES_LIMIT: usize = 5;

/// Who writes a new version, and when.
#[derive(Debug, Clone, Copy)]
pub struct RecordStamp<'a> {
    pub now_ms: i64,
    pub device_id: &'a str,
}

impl RecordStamp<'_> {
    /// Always later than the versions it replaces, also when this clock is behind.
    fn after(&self, a: i64, b: i64) -> i64 {
        self.now_ms.max(a.max(b).saturating_add(1))
    }
}

/// A version that lost and stays readable on this phone.
#[derive(Debug, Clone, PartialEq)]
pub struct KeptVersion {
    /// [`WHOLE_RECORD`] or the part.
    pub part: String,
    /// The whole version, or `value`, `updatedAt` and `deviceId` of the part.
    pub version: Object,
}

fn kept_whole(v: &RecordVersion) -> KeptVersion {
    KeptVersion {
        part: WHOLE_RECORD.to_owned(),
        version: v.to_map(),
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RecordAction {
    /// Nothing to write and nothing to send.
    Keep,
    /// Store `result`: the server's state, with what only this phone knows.
    Take,
    /// `result` stays here and goes to the server.
    Send,
    /// `result` is new: store it and send it.
    Merge,
    /// Erase the record, its base, its open choice and every kept version.
    Erase,
    /// Write nothing and send nothing; the server's row stays as it is.
    Hold,
    /// Never write this.
    Refuse,
}

impl RecordAction {
    pub fn name(self) -> &'static str {
        match self {
            RecordAction::Keep => "keep",
            RecordAction::Take => "take",
            RecordAction::Send => "send",
            RecordAction::Merge => "merge",
            RecordAction::Erase => "erase",
            RecordAction::Hold => "hold",
            RecordAction::Refuse => "refuse",
        }
    }
}

#[derive(Debug, Clone, PartialEq)]
pub struct RecordDecision {
    pub action: RecordAction,
    /// What this phone holds afterwards.
    pub result: Option<RecordState>,
    pub kept: Vec<KeptVersion>,
    /// The record is deleted because it became part of another one, and this version was changed
    /// since. [`decide_carried`] says where it goes; without that the change is lost.
    pub carry: Option<RecordVersion>,
    /// The version `carry` was changed from; `None` = there was none.
    pub carry_base: Option<RecordVersion>,
}

impl RecordDecision {
    fn new(action: RecordAction, result: Option<RecordState>) -> Self {
        RecordDecision {
            action,
            result,
            kept: Vec::new(),
            carry: None,
            carry_base: None,
        }
    }

    fn keeping(self, kept: Vec<KeptVersion>) -> Self {
        RecordDecision { kept, ..self }
    }

    fn carrying(self, carry: Option<RecordVersion>) -> Self {
        RecordDecision { carry, ..self }
    }

    fn with_local(self, fields: Object) -> Self {
        let result = self.result.map(|r| r.with_local_fields(fields));
        RecordDecision { result, ..self }
    }
}

/// What a side holds: read, not there, or not readable.
#[derive(Debug, Clone, Copy)]
pub enum StateLookup<'a> {
    Unreadable,
    Absent,
    Found(&'a RecordState),
}

/// What is asked about one id.
#[derive(Debug, Clone, Copy)]
pub struct RecordQuestion<'a> {
    pub local: StateLookup<'a>,
    /// This phone has a change the server does not have.
    pub unsent: bool,
    /// The state that change was made from.
    pub base: Option<&'a RecordState>,
    /// The last state this phone sent since then without hearing whether it was stored. Without it
    /// a change that is taken back after a lost answer looks like no change.
    pub sent: Option<&'a RecordState>,
    pub remote: StateLookup<'a>,
    /// The version of the server's row is another one than the base's.
    pub remote_moved: bool,
}

/// The local fields of the result are those of `local`, whatever side counts.
pub fn decide_record(q: &RecordQuestion<'_>, stamp: &RecordStamp<'_>) -> RecordDecision {
    let own = match q.local {
        StateLookup::Found(here) => here.local_fields(),
        _ => Object::new(),
    };
    let there = match q.remote {
        StateLookup::Found(there) => Some(there.with_local_fields(Object::new())),
        _ => None,
    };
    let remote = there.as_ref().map_or(q.remote, StateLookup::Found);
    let from = match q.local {
        StateLookup::Found(here) => there
            .as_ref()
            .and_then(|there| started_from(q.base, q.sent, here, there)),
        _ => None,
    };
    let base = if from.is_some() {
        from.as_ref()
    } else {
        q.base
    };
    let mut d = decide(&RecordQuestion { base, remote, ..*q }, stamp);
    if let (Some(_), Some(RecordState::Living(b))) = (&d.carry, base) {
        d.carry_base = Some(b.as_ref().clone());
    }
    // Nobody knows whether they wrote over `base` or over `sent`, so what looks unchanged may be
    // typed; it stays readable.
    if let (true, Some(sent), Some(there)) = (q.unsent && q.remote_moved, q.sent, &there) {
        let known = same_writing(there, sent) || q.base.is_some_and(|b| same_writing(there, b));
        match there {
            RecordState::Living(v)
                if !known && rule_of(v) != RecordRule::Later && !stands(v, &d) =>
            {
                d.kept.push(kept_whole(v));
            }
            _ => {}
        }
    }
    d.with_local(own)
}

/// Whether all `v` offers is in the result of `d` or was kept.
fn stands(v: &RecordVersion, d: &RecordDecision) -> bool {
    let mut held: Vec<RecordVersion> = Vec::new();
    if let Some(RecordState::Living(r)) = &d.result {
        held.extend(r.candidates());
    }
    held.extend(d.carry.clone());
    for k in d.kept.iter().filter(|k| k.part == WHOLE_RECORD) {
        held.extend(
            RecordVersion::from_map(&k.version)
                .map(|v| v.candidates())
                .unwrap_or_default(),
        );
    }
    let texts: HashSet<String> = held.iter().map(|c| content_text_of(c, true)).collect();
    v.candidates()
        .iter()
        .all(|c| texts.contains(&content_text_of(c, true)))
}

fn rule_of(v: &RecordVersion) -> RecordRule {
    record_sync_form_of(&v.form).map_or(RecordRule::Text, |f| f.rule_for(&v.payload))
}

/// The very same writing, not only the same content.
fn same_writing(a: &RecordState, b: &RecordState) -> bool {
    let writer = |s: &RecordState| match s {
        RecordState::Living(v) => Some(v.device_id.clone()),
        RecordState::Deleted(d) => Some(d.device_id.clone()),
        RecordState::Erased(_) => None,
    };
    a.at() == b.at() && writer(a) == writer(b) && same(a, b)
}

/// The state `mine` is measured from. `sent` may have been stored or not: it was when the server
/// shows it. Else whatever `mine` says again as `base` did, and `sent` did not, was taken back by
/// the person: a change like any other, measured from `sent`.
fn started_from(
    base: Option<&RecordState>,
    sent: Option<&RecordState>,
    mine: &RecordState,
    theirs: &RecordState,
) -> Option<RecordState> {
    let Some(sent) = sent.filter(|s| s.id() == mine.id()) else {
        return base.cloned();
    };
    // Or brought back since: all of it was said after that deletion.
    let back = matches!(
        (sent, mine),
        (RecordState::Deleted(_), RecordState::Living(_))
    );
    if back || same_writing(theirs, sent) {
        return Some(sent.clone());
    }
    let base = base?;
    if let (RecordState::Living(b), RecordState::Living(s), RecordState::Living(m)) =
        (base, sent, mine)
    {
        if b.form == m.form && s.form == m.form {
            return Some(mixed_base(b, s, m).into());
        }
    }
    // A join takes nothing back.
    let joined = matches!(mine, RecordState::Deleted(d) if d.merged_into.is_some());
    let taken_back = !joined && same(mine, base) && !same(mine, sent);
    Some(if taken_back { sent } else { base }.clone())
}

fn mixed_base(base: &RecordVersion, sent: &RecordVersion, mine: &RecordVersion) -> RecordVersion {
    fn of(
        [base, sent, mine]: [&RecordVersion; 3],
        said: impl Fn(&RecordVersion) -> String,
    ) -> (&RecordVersion, bool) {
        let m = said(mine);
        if m == said(base) && m != said(sent) {
            (sent, true)
        } else {
            (base, false)
        }
    }
    let all = [base, sent, mine];
    let content = |v: &RecordVersion| content_text_of(v, true);
    let Some(form) = record_sync_form_of(&mine.form) else {
        return of(all, content).0.clone();
    };
    match form.rule_for(&mine.payload) {
        RecordRule::Text | RecordRule::Later => of(all, content).0.clone(),
        RecordRule::Value => {
            let values = |v: &RecordVersion| {
                let sides: Vec<Value> = v
                    .candidates()
                    .iter()
                    .map(|c| form.fields.iter().map(|f| field(c, f)).collect())
                    .collect();
                canonical_text(&Value::Array(sides))
            };
            match of(all, values) {
                (v, true) => v.clone(),
                _ => of(all, content).0.clone(),
            }
        }
        RecordRule::Parts | RecordRule::Set => {
            let frame = |v: &RecordVersion| rest(form, &v.settled());
            let mut mixed = frame(of(all, |v| content(&frame(v))).0);
            for f in form.fields {
                let part = |v: &RecordVersion| {
                    let mut told = vec![v.payload.get(*f).cloned().unwrap_or(Value::Null)];
                    if let Some(choice) = v.open.get(*f) {
                        let value =
                            |side: &Object| side.get("value").cloned().unwrap_or(Value::Null);
                        told.extend(choice.sides.iter().map(value));
                    }
                    canonical_text(&Value::Array(told))
                };
                let from = of(all, part).0;
                if let Some(value) = present(&from.payload, f) {
                    mixed.payload.insert((*f).to_owned(), value.clone());
                }
                if let Some(choice) = from.open.get(*f) {
                    mixed.open.insert((*f).to_owned(), choice.clone());
                }
            }
            mixed
        }
    }
}

/// What this phone holds of the id a carried change belongs to.
#[derive(Debug, Clone, PartialEq)]
pub struct CarriedChange {
    /// The one place the ids lead to.
    pub id: String,
    /// What becomes of that id. Never with a `carry`.
    pub decision: RecordDecision,
    /// The base of the change, when nothing was held of `id` yet.
    pub base: Option<RecordState>,
}

/// Puts a [`RecordDecision::carry`] where it belongs, in one step. `from` is the deletion that led
/// to it, `base` the [`RecordDecision::carry_base`], and `held` says what this phone holds of an id.
///
/// The ids lead to one place, whatever was read first ([`final_id_of`]). These rules lead every id
/// to a smaller one; rows that lead in a circle all the same end at its smallest id. Nobody deleted
/// the thing then, so the change brings it back there.
pub fn decide_carried<'a>(
    carry: &RecordVersion,
    from: &DeletedRecord,
    base: Option<&RecordVersion>,
    held: impl Fn(&str) -> Option<&'a RecordState>,
    stamp: &RecordStamp<'_>,
) -> CarriedChange {
    let source = RecordState::Deleted(from.clone());
    let at = |id: &str| {
        if id == from.id {
            Some(source.clone())
        } else {
            held(id).cloned()
        }
    };
    let id = end_of(&from.id, |id| match at(id) {
        Some(RecordState::Deleted(d)) => d.merged_into,
        _ => None,
    });
    let moved = |v: &RecordVersion| {
        RecordState::from(RecordVersion {
            id: id.clone(),
            ..v.clone()
        })
    };
    let change = moved(carry);
    let before = base.map(moved);
    // The person said the same again: it may have been deleted here, and it may not have been here
    // at all. Nothing but its name tells.
    let again = before.as_ref().is_some_and(|b| same(b, &change));
    let unless_again = before.as_ref().filter(|_| !again);
    let Some(here) = at(&id) else {
        return CarriedChange {
            base: unless_again.cloned(),
            id,
            decision: RecordDecision::new(RecordAction::Send, Some(change)),
        };
    };
    let base = match (&here, &before) {
        (RecordState::Living(v), Some(RecordState::Living(b)))
            if !v.written_as().is_disjoint(&b.written_as()) =>
        {
            before.as_ref()
        }
        _ => unless_again,
    };
    // Both are held here.
    let mut own = carry.local_fields();
    own.extend(here.local_fields());
    let decision = if matches!(&here, RecordState::Deleted(d) if d.merged_into.is_some()) {
        send(&change, &here)
    } else {
        let q = RecordQuestion {
            local: StateLookup::Found(&change),
            unsent: true,
            base,
            sent: None,
            remote: StateLookup::Found(&here),
            remote_moved: true,
        };
        decide_record(&q, stamp)
    };
    // Ids of two forms never became one; the change is kept all the same.
    let decision = match decision.action {
        RecordAction::Refuse => decision.keeping(vec![kept_whole(carry)]),
        _ => decision.with_local(own),
    };
    CarriedChange {
        id,
        decision,
        base: None,
    }
}

fn decide(q: &RecordQuestion<'_>, stamp: &RecordStamp<'_>) -> RecordDecision {
    use RecordAction as A;
    use RecordState as S;

    let found = |l: StateLookup<'_>| match l {
        StateLookup::Found(S::Erased(id)) => Some(id.clone()),
        _ => None,
    };
    if let Some(id) = found(q.local).or_else(|| found(q.remote)) {
        return RecordDecision::new(A::Erase, Some(S::Erased(id)));
    }
    let (here, there) = match (q.local, q.remote) {
        (StateLookup::Unreadable, _) | (_, StateLookup::Unreadable) => {
            return RecordDecision::new(A::Hold, None);
        }
        (StateLookup::Absent, StateLookup::Absent) => return RecordDecision::new(A::Keep, None),
        (StateLookup::Absent, StateLookup::Found(there)) => {
            return RecordDecision::new(A::Take, Some(there.clone()));
        }
        (StateLookup::Found(here), StateLookup::Absent) => {
            let action = if q.unsent { A::Send } else { A::Keep };
            return RecordDecision::new(action, Some(here.clone()));
        }
        (StateLookup::Found(here), StateLookup::Found(there)) => (here, there),
    };
    let other_form = matches!((here, there), (S::Living(a), S::Living(b)) if a.form != b.form);
    if here.id() != there.id() || q.base.is_some_and(|b| b.id() != here.id()) || other_form {
        return RecordDecision::new(A::Refuse, None);
    }
    if !q.unsent {
        return if same(here, there) && here.at() == there.at() {
            RecordDecision::new(A::Keep, Some(here.clone()))
        } else {
            RecordDecision::new(A::Take, Some(there.clone()))
        };
    }
    if !q.remote_moved {
        return send(here, there);
    }
    let take = || take_adding(there, here, stamp);
    match (here, there) {
        (S::Deleted(mine), S::Deleted(theirs)) => {
            if mine.merged_into.is_some() && theirs.merged_into.is_none() {
                send(here, there)
            } else {
                take()
            }
        }
        (S::Living(mine), S::Deleted(theirs)) => match &theirs.merged_into {
            Some(target) => take().carrying(carried(q.base, mine, theirs, target)),
            // The deletion was there before: bringing the record back is the change, unless this
            // very writing was deleted meanwhile.
            None if is_back(mine, q.base) && !is_gone(mine, &theirs.gone) => send(here, there),
            None => take().keeping(changed_since(q.base, mine)),
        },
        (S::Deleted(mine), S::Living(theirs)) => match &mine.merged_into {
            Some(target) => send(here, there).carrying(carried(q.base, theirs, mine, target)),
            None if is_back(theirs, q.base) && !is_gone(theirs, &mine.gone) => take(),
            None => send(here, there).keeping(changed_since(q.base, theirs)),
        },
        (S::Living(mine), S::Living(theirs)) => {
            let base = match q.base {
                Some(S::Living(b)) => Some(b.as_ref()),
                _ => None,
            };
            let (said, mut kept) = merge(base, mine, theirs, false);
            if let Some(b) = base.filter(|_| rule_of(&said) != RecordRule::Later) {
                let standing =
                    RecordDecision::new(A::Keep, Some(S::Living(Box::new(said.clone()))));
                for v in [mine, theirs] {
                    // Said again as it was: no change, but somebody meant it.
                    let again = content_text_of(v, true) == content_text_of(b, true)
                        && v.written_as() != b.written_as();
                    if again && !stands(v, &standing) {
                        kept.push(kept_whole(v));
                    }
                }
            }
            let merged = named(said, base, mine, theirs, false);
            let at = stamp.after(mine.updated_at, theirs.updated_at);
            if is_gone(&merged, &Names::new()) {
                let d = S::Deleted(deletion_of(&merged, at, stamp.device_id));
                return RecordDecision::new(A::Merge, Some(d)).keeping(kept);
            }
            if same_named(&merged, theirs) {
                return RecordDecision::new(A::Take, Some(there.clone())).keeping(kept);
            }
            if same_named(&merged, mine) {
                return send(here, there).keeping(kept);
            }
            let result = RecordVersion {
                updated_at: at,
                device_id: stamp.device_id.to_owned(),
                ..merged
            };
            RecordDecision::new(A::Merge, Some(result.into())).keeping(kept)
        }
        // Erased records were answered above.
        _ => RecordDecision::new(A::Refuse, None),
    }
}

fn same(a: &RecordState, b: &RecordState) -> bool {
    match (a, b) {
        (RecordState::Living(x), RecordState::Living(y)) => {
            content_text_of(x, true) == content_text_of(y, true)
        }
        (RecordState::Deleted(x), RecordState::Deleted(y)) => x.merged_into == y.merged_into,
        _ => false,
    }
}

/// Whether somebody who saw it deleted all `v` was made of. A join is nobody's decision, so it
/// brings nothing back.
fn is_gone(v: &RecordVersion, gone: &Names) -> bool {
    v.written_as()
        .iter()
        .all(|w| gone.contains(w) || v.gone.contains(w))
}

fn same_named(a: &RecordVersion, b: &RecordVersion) -> bool {
    content_text_of(a, true) == content_text_of(b, true)
        && a.written_as() == b.written_as()
        && a.gone == b.gone
}

/// Whether `v` was brought back after `base`: that was a deletion, or `v` knows that all of it was
/// deleted.
fn is_back(v: &RecordVersion, base: Option<&RecordState>) -> bool {
    match base {
        Some(RecordState::Deleted(_)) => true,
        Some(RecordState::Living(b)) => b.written_as().is_subset(&v.gone),
        _ => false,
    }
}

/// `merged`, what two living versions became, with the names it goes by: of each side that
/// something in it comes from.
fn named(
    merged: RecordVersion,
    base: Option<&RecordVersion>,
    mine: &RecordVersion,
    theirs: &RecordVersion,
    twins: bool,
) -> RecordVersion {
    let said = |v: &RecordVersion| pieces_of(v, !twins);
    let (m, t) = (mine.written_as(), theirs.written_as());
    let b = base.map(RecordVersion::written_as).unwrap_or_default();
    let (all, in_mine, in_theirs) = (said(&merged), said(mine), said(theirs));
    let before = base.map(said).unwrap_or_default();
    // What both say counts for each side that said it since `base`, also when it said the same
    // again: under the name of the other it may be deleted.
    let counts = |own: &BTreeSet<String>, other: &BTreeSet<String>, a: &Names, o: &Names| {
        let again = o.iter().any(|w| b.contains(w) && !a.contains(w));
        own.intersection(&all)
            .any(|p| !other.contains(p) || !before.contains(p) || again)
    };
    // Without the names the other side wrote over since `base`.
    let left = |own: &Names, other: &Names| -> Names {
        own.iter()
            .filter(|w| !b.contains(*w) || other.contains(*w))
            .cloned()
            .collect()
    };
    let mut writings = match (
        counts(&in_mine, &in_theirs, &m, &t),
        counts(&in_theirs, &in_mine, &t, &m),
    ) {
        (true, false) => left(&m, &t),
        (false, true) => left(&t, &m),
        _ => &left(&m, &t) | &left(&t, &m),
    };
    if writings.is_empty() {
        // Each wrote over all the other still holds.
        writings = &m | &t;
    }
    RecordVersion {
        writings,
        gone: &mine.gone | &theirs.gone,
        ..merged
    }
}

/// All `v` says, as the rule of its form takes it apart.
fn pieces_of(v: &RecordVersion, times: bool) -> BTreeSet<String> {
    let rule = rule_of(v);
    let form = record_sync_form_of(&v.form)
        .filter(|_| matches!(rule, RecordRule::Parts | RecordRule::Set));
    let Some(form) = form else {
        return v
            .candidates()
            .iter()
            .map(|c| content_text_of(c, times))
            .collect();
    };
    let mut pieces = BTreeSet::from([content_text_of(&rest(form, &v.settled()), times)]);
    for f in form.fields {
        let stored = v.payload.get(*f).cloned().unwrap_or(Value::Null);
        let values: Vec<Value> = if rule == RecordRule::Set {
            match entries_of(&stored) {
                Some(entries) => entries.iter().map(Entry::value).collect(),
                None => vec![stored],
            }
        } else if let Some(choice) = v.open.get(*f) {
            choice
                .sides
                .iter()
                .filter_map(|side| side.get("value").cloned())
                .collect()
        } else {
            vec![stored]
        };
        let texts = values.iter().filter(|x| !x.is_null()).map(canonical_text);
        pieces.extend(texts.map(|text| format!("{f}:{text}")));
    }
    pieces
}

/// The server's state counts. What this phone alone knows to be deleted is added to it, and that
/// goes out.
fn take_adding(
    theirs: &RecordState,
    mine: &RecordState,
    stamp: &RecordStamp<'_>,
) -> RecordDecision {
    let gone = &theirs.gone() | &mine.gone();
    if gone == theirs.gone() {
        return RecordDecision::new(RecordAction::Take, Some(theirs.clone()));
    }
    let at = stamp.after(mine.at(), theirs.at());
    let mut result = theirs.clone();
    match &mut result {
        RecordState::Living(v) => {
            v.gone = gone;
            v.updated_at = at;
            v.device_id = stamp.device_id.to_owned();
        }
        RecordState::Deleted(d) => {
            d.gone = gone;
            d.deleted_at = at;
            d.device_id = stamp.device_id.to_owned();
        }
        RecordState::Erased(_) => {}
    }
    RecordDecision::new(RecordAction::Merge, Some(result))
}

/// This phone's state goes out, stamped later than the row it replaces.
fn send(mine: &RecordState, theirs: &RecordState) -> RecordDecision {
    let at = if mine.at() > theirs.at() {
        mine.at()
    } else {
        theirs.at().saturating_add(1)
    };
    let gone = &mine.gone() | &theirs.gone();
    let mut result = mine.clone();
    match &mut result {
        RecordState::Living(v) => {
            v.gone = gone;
            v.updated_at = at;
        }
        RecordState::Deleted(d) => {
            d.gone = gone;
            d.deleted_at = at;
        }
        RecordState::Erased(_) => {}
    }
    RecordDecision::new(RecordAction::Send, Some(result))
}

/// `v` is kept when it says something `base` did not.
fn changed_since(base: Option<&RecordState>, v: &RecordVersion) -> Vec<KeptVersion> {
    match base {
        Some(RecordState::Living(b)) if content_text_of(b, true) == content_text_of(v, true) => {
            Vec::new()
        }
        _ => vec![kept_whole(v)],
    }
}

/// Goes with the record when somebody wrote it since `base`, also when it says the same again: it
/// may have been deleted in between.
fn carried(
    base: Option<&RecordState>,
    v: &RecordVersion,
    into: &DeletedRecord,
    target: &str,
) -> Option<RecordVersion> {
    let unchanged = matches!(base, Some(RecordState::Living(b))
        if content_text_of(b, true) == content_text_of(v, true) && b.written_as() == v.written_as());
    (!unchanged && !is_gone(v, &into.gone)).then(|| RecordVersion {
        id: target.to_owned(),
        ..v.clone()
    })
}

// ------------------------------------------------------------------------------------------------
// Two living versions.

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

    /// The very same writing. A value chosen again is a new one.
    fn is_writing_of(&self, o: &Side) -> bool {
        self.at == o.at && self.device == o.device && self.text == o.text
    }
}

fn with_key<'a>(list: &'a [Side], key: &str) -> Option<&'a Side> {
    list.iter().find(|s| s.key == key)
}

/// The server's candidates without those this phone took away, and those this phone added, both
/// measured from `base`; then those that lost.
fn weigh(base: &[Side], mine: &[Side], theirs: &[Side]) -> (Vec<Side>, Vec<Side>) {
    let known = |s: &Side| base.iter().any(|x| x.key == s.key && x.text == s.text);
    let mut result: Vec<Side> = Vec::new();
    for t in theirs {
        match with_key(mine, &t.key) {
            None if with_key(base, &t.key).is_some() => {}
            None => result.push(t.clone()),
            Some(m) => {
                let takes_mine = if m.text != t.text && known(t) {
                    true
                } else if m.text != t.text && known(m) {
                    false
                } else {
                    m.order(t) == Ordering::Greater
                };
                result.push(if takes_mine { m.clone() } else { t.clone() });
            }
        }
    }
    let added = mine
        .iter()
        .filter(|m| with_key(base, &m.key).is_none() && with_key(theirs, &m.key).is_none());
    result.extend(added.cloned());
    // Both settled the same choice differently: the one stored first counts.
    if result.is_empty() {
        result = theirs.to_vec();
    }
    result.truncate(OPEN_SIDES_LIMIT);
    let mut standing: HashSet<&str> = result.iter().map(|r| r.text.as_str()).collect();
    let mut lost: Vec<Side> = Vec::new();
    for s in mine.iter().chain(theirs) {
        if !base.iter().any(|b| b.is_writing_of(s)) && standing.insert(s.text.as_str()) {
            lost.push(s.clone());
        }
    }
    // Every phone writes the sides in one order.
    result.sort_by(|a, b| compare_text(&a.key, &b.key).then_with(|| a.order(b)));
    (result, lost)
}

type Merged = (RecordVersion, Vec<KeptVersion>);

/// `twins`: two ids of one thing, so the moments they were made at are no difference.
fn merge(
    base: Option<&RecordVersion>,
    mine: &RecordVersion,
    theirs: &RecordVersion,
    twins: bool,
) -> Merged {
    let form = record_sync_form_of(&mine.form).unwrap_or(&UNKNOWN_FORM);
    match form.rule_for(&mine.payload) {
        RecordRule::Value => merge_values(form, base, mine, theirs, twins),
        RecordRule::Parts => merge_parts(form, base, mine, theirs, twins),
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
    if let Some(b) = base.map(says) {
        if m == b {
            return (theirs.clone(), Vec::new());
        }
        if t == b {
            return (mine.clone(), Vec::new());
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

fn fact(v: &RecordVersion) -> VersionFact {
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

fn field(v: &RecordVersion, name: &str) -> Value {
    if name == "localDay" {
        v.local_day.as_str().into()
    } else {
        v.payload.get(name).cloned().unwrap_or(Value::Null)
    }
}

fn merge_values(
    form: &RecordSyncForm,
    base: Option<&RecordVersion>,
    mine: &RecordVersion,
    theirs: &RecordVersion,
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
                map: c.as_side(),
            })
            .collect()
    };
    // A value picked again counts as written again: it is kept when it loses.
    let (result, lost) = weigh(
        &base.map(sides).unwrap_or_default(),
        &sides(mine),
        &sides(theirs),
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
fn rest(form: &RecordSyncForm, v: &RecordVersion) -> RecordVersion {
    RecordVersion {
        payload: without(&v.payload, form.fields),
        ..v.clone()
    }
}

fn part_sides(v: &RecordVersion, part: &str) -> Vec<Side> {
    let side = |map: Object| {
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
    mine: &RecordVersion,
    theirs: &RecordVersion,
    twins: bool,
) -> Merged {
    let settled_rest = |v: &RecordVersion| rest(form, &v.settled());
    let (frame, mut kept) = later_of(form, base, mine, theirs, twins, settled_rest);
    let mut payload = without(&frame.payload, form.fields);
    let mut open = BTreeMap::new();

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
        // it.
        let of = |v: &RecordVersion| {
            let list = part_sides(v, part);
            match (known.as_slice(), list.as_slice()) {
                ([k], [l]) if k.key == l.key => known.clone(),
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
        let (result, lost) = weigh(&known, &m, &t);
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
enum Entry {
    Number(i64),
    Word(Vec<u16>, String),
}

impl Entry {
    fn value(&self) -> Value {
        match self {
            Entry::Number(n) => (*n).into(),
            Entry::Word(_, s) => s.as_str().into(),
        }
    }
}

/// The list of numbers or words a set field holds as JSON text; `None` = not readable as one.
fn entries_of(stored: &Value) -> Option<Vec<Entry>> {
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

// ------------------------------------------------------------------------------------------------
// What the person does.

/// The person picked `side` of `part`. A new version, so another choice made at the same time is
/// noticed. `None`: the side is damaged.
pub fn choose_side(
    v: &RecordVersion,
    part: &str,
    side: &Object,
    stamp: &RecordStamp<'_>,
) -> Option<RecordVersion> {
    let mut settled = if part == WHOLE_RECORD {
        v.of_side(side)?
    } else {
        let mut next = v.clone();
        next.open.remove(part);
        next.payload.remove(part);
        if let Some(value) = present(side, "value") {
            next.payload.insert(part.to_owned(), value.clone());
        }
        next
    };
    settled.updated_at = stamp.after(v.updated_at, 0);
    settled.device_id = stamp.device_id.to_owned();
    settled.gone.clone_from(&v.gone);
    Some(settled.written_now().with_local_fields(v.local_fields()))
}

/// The person wrote `next` over `was`: that settles an open choice of the whole record, and of each
/// part whose value is another now or that `settles` names. The other parts stay open.
///
/// A local field that `next` does not name stays; with null in it, it is taken away.
pub fn edited_version(
    was: &RecordVersion,
    next: &RecordVersion,
    stamp: &RecordStamp<'_>,
    settles: &[&str],
) -> RecordVersion {
    let mut open = was.open.clone();
    open.retain(|part, _| {
        part != WHOLE_RECORD
            && !settles.contains(&part.as_str())
            && canonical_text(&field(was, part)) == canonical_text(&field(next, part))
    });
    let mut payload = was.local_fields();
    payload.extend(next.payload.clone());
    RecordVersion {
        updated_at: stamp.after(was.updated_at, 0),
        device_id: stamp.device_id.to_owned(),
        payload,
        open,
        gone: was.gone.clone(),
        ..next.clone()
    }
    .written_now()
}

/// The person brought the deleted record back, with the content of `v`.
///
/// `was` is the deletion at the end of the way ([`final_id_of`]), also when `v` is a version of an
/// id that became part of it. It is a writing of its own, so no deletion made before counts for it.
pub fn restored_version(
    was: &DeletedRecord,
    v: &RecordVersion,
    stamp: &RecordStamp<'_>,
) -> RecordVersion {
    let mut payload = was.local_fields.clone();
    payload.extend(v.payload.clone());
    RecordVersion {
        id: was.id.clone(),
        updated_at: stamp.after(was.deleted_at, v.updated_at),
        device_id: stamp.device_id.to_owned(),
        payload,
        gone: &was.gone | &v.gone,
        ..v.clone()
    }
    .written_now()
}

// ------------------------------------------------------------------------------------------------
// Two ids of one thing.

/// What becomes of two records that are the same thing.
#[derive(Debug, Clone, PartialEq, Default)]
pub struct TwinDecision {
    /// The record both became; `None`: neither changed its content.
    pub record: Option<RecordVersion>,
    /// Deletions to write, each over the row of its own id.
    pub deletions: Vec<DeletedRecord>,
    pub kept: Vec<KeptVersion>,
}

/// Whether `a` and `b`, of two ids, are the same thing: made from the same old record, or two living
/// ones with one natural key.
pub fn same_thing(a: &RecordState, b: &RecordState) -> bool {
    if a.id() == b.id() {
        return false;
    }
    let forms = match (a, b) {
        (RecordState::Living(x), RecordState::Living(y)) => Some((x, y)),
        _ => None,
    };
    if forms.is_some_and(|(x, y)| x.form != y.form) {
        return false;
    }
    let source = source_of(a);
    (source.is_some() && source == source_of(b))
        || forms.is_some_and(|(x, y)| x.natural_key.is_some() && x.natural_key == y.natural_key)
}

fn source_of(s: &RecordState) -> Option<String> {
    match s {
        RecordState::Living(v) => named_source(&v.source_ref),
        RecordState::Deleted(d) => d.source_ref.clone(),
        RecordState::Erased(_) => None,
    }
}

/// The answer does not depend on the order of `a` and `b`, so every phone that holds both gives the
/// same one.
///
/// Ask it whenever one of the two is new here, for every two states that are the [`same_thing`], and
/// for a deletion whose `gone` names a writing of a living record. So a deletion finds what it was
/// made for under whatever id it lives by then.
pub fn decide_twins(a: &RecordState, b: &RecordState, stamp: &RecordStamp<'_>) -> TwinDecision {
    use RecordState as S;
    if a.id() == b.id() {
        return TwinDecision::default();
    }
    let same = same_thing(a, b);
    match (a, b) {
        (S::Living(x), S::Living(y)) if same => join(x, y, stamp),
        (S::Deleted(d), S::Living(v)) | (S::Living(v), S::Deleted(d)) => {
            settle(d, v, stamp, same && d.merged_into.is_none())
        }
        _ => TwinDecision::default(),
    }
}

fn deleting(deletions: Vec<DeletedRecord>) -> TwinDecision {
    TwinDecision {
        deletions,
        ..TwinDecision::default()
    }
}

fn join(x: &RecordVersion, y: &RecordVersion, stamp: &RecordStamp<'_>) -> TwinDecision {
    let x_stays = compare_ids(&x.id, &y.id) == Ordering::Less;
    let (stays, goes) = if x_stays { (x, y) } else { (y, x) };
    let at = stamp.after(x.updated_at, y.updated_at);
    let deleted = |v: &RecordVersion| deletion_of(v, at, stamp.device_id);
    match (is_gone(stays, &goes.gone), is_gone(goes, &stays.gone)) {
        (true, true) => return deleting(vec![deleted(stays), deleted(goes)]),
        (true, false) => return settle(&deleted(stays), goes, stamp, true),
        (false, true) => return settle(&deleted(goes), stays, stamp, true),
        (false, false) => {}
    }
    let (said, kept) = merge(None, goes, stays, true);
    let merged = named(said, None, goes, stays, true);
    // A source that names an old record is worth more than one that does not: a third phone may
    // still bring it.
    let source_ref = named_source(&stays.source_ref)
        .or_else(|| named_source(&goes.source_ref))
        .unwrap_or_else(|| stays.source_ref.clone());
    let record = RecordVersion {
        id: stays.id.clone(),
        source_ref,
        recorded_at: stays.recorded_at.min(goes.recorded_at),
        updated_at: at,
        device_id: stamp.device_id.to_owned(),
        ..merged
    };
    let gone = DeletedRecord {
        id: goes.id.clone(),
        deleted_at: at,
        device_id: stamp.device_id.to_owned(),
        source_ref: named_source(&goes.source_ref),
        gone: goes.gone.clone(),
        merged_into: Some(stays.id.clone()),
        local_fields: goes.local_fields(),
        ..DeletedRecord::default()
    };
    let mut d = hand_over(&gone, &record.with_local_fields(stays.local_fields()));
    d.kept.splice(0..0, kept);
    d
}

/// Gives what only this phone knows of a deleted record to `to`, the record it became part of
/// ([`final_id_of`]). To be asked for every deletion whose local fields are not empty, once `to` is
/// there; both states are to be stored and neither to be sent. What `to` has already counts, the
/// other is kept.
pub fn hand_over(from: &DeletedRecord, to: &RecordVersion) -> TwinDecision {
    let has = to.local_fields();
    let kept = from
        .local_fields
        .iter()
        .filter(|(k, v)| has.get(*k).is_some_and(|other| other != *v))
        .map(|(k, v)| KeptVersion {
            part: k.clone(),
            version: [
                ("value".to_owned(), v.clone()),
                ("updatedAt".to_owned(), from.deleted_at.into()),
                ("deviceId".to_owned(), from.device_id.as_str().into()),
            ]
            .into_iter()
            .collect(),
        })
        .collect();
    let mut fields = from.local_fields.clone();
    fields.extend(has);
    TwinDecision {
        record: Some(to.with_local_fields(fields)),
        deletions: vec![from.with_local_fields(Object::new())],
        kept,
    }
}

/// The person deleted one and the other lives. If all it was made of was deleted, it goes too,
/// whoever joined the two in between and in whatever order that is read. Else it lives on, and
/// knows what was deleted of it.
///
/// It lives on under the smaller id, as in [`join`]: every id then leads to a smaller one, so no
/// two phones can lead ids in a circle, whatever they did at the same time.
fn settle(
    d: &DeletedRecord,
    v: &RecordVersion,
    stamp: &RecordStamp<'_>,
    twins: bool,
) -> TwinDecision {
    let at = stamp.after(d.deleted_at, v.updated_at);
    if is_gone(v, &d.gone) {
        return deleting(vec![deletion_of(v, at, stamp.device_id)]);
    }
    let news = &v.written_as() & &d.gone;
    let knowing = RecordVersion {
        gone: &v.gone | &news,
        updated_at: at,
        device_id: stamp.device_id.to_owned(),
        ..v.clone()
    };
    let record = (!news.is_subset(&v.gone)).then(|| knowing.clone());
    // Joined before, two things, or nobody knows what was deleted.
    if !twins || d.gone.is_empty() {
        return TwinDecision {
            record,
            ..TwinDecision::default()
        };
    }
    if compare_ids(&v.id, &d.id) == Ordering::Less {
        let joined = DeletedRecord {
            deleted_at: at,
            device_id: stamp.device_id.to_owned(),
            merged_into: Some(v.id.clone()),
            ..d.clone()
        };
        return TwinDecision {
            record,
            ..deleting(vec![joined])
        };
    }
    let moved = RecordVersion {
        id: d.id.clone(),
        gone: &knowing.gone | &d.gone,
        ..knowing
    };
    TwinDecision {
        deletions: vec![DeletedRecord {
            id: v.id.clone(),
            deleted_at: at,
            device_id: stamp.device_id.to_owned(),
            source_ref: named_source(&v.source_ref),
            gone: v.gone.clone(),
            merged_into: Some(d.id.clone()),
            ..DeletedRecord::default()
        }],
        ..hand_over(d, &moved)
    }
}

/// Deleted id and the id it became part of.
pub type MergedInto = BTreeMap<String, String>;

/// The ids `next` leads to from `id`, `id` first, none twice; and from where on they are a circle,
/// if they are.
fn way_of(id: &str, next: impl Fn(&str) -> Option<String>) -> (Vec<String>, Option<usize>) {
    let mut way = Vec::new();
    let mut seen = BTreeMap::new();
    let mut at = Some(id.to_owned());
    while let Some(here) = at {
        if let Some(start) = seen.insert(here.clone(), way.len()) {
            return (way, Some(start));
        }
        at = next(&here);
        way.push(here);
    }
    (way, None)
}

/// The one place `next` leads to from `id`: the last id, or the smallest one of a circle. The same
/// from every id on the way.
fn end_of(id: &str, next: impl Fn(&str) -> Option<String>) -> String {
    let (way, circle) = way_of(id, next);
    let end = match circle {
        None => way.into_iter().last(),
        Some(start) => way.into_iter().skip(start).min_by(|a, b| compare_ids(a, b)),
    };
    end.unwrap_or_else(|| id.to_owned())
}

/// The order that says which of two ids stays.
fn compare_ids(a: &str, b: &str) -> Ordering {
    compare_text(&a.to_lowercase(), &b.to_lowercase()).then_with(|| compare_text(a, b))
}

/// The id `id` lives on under.
pub fn final_id_of(id: &str, merged_into: &MergedInto) -> String {
    end_of(id, |id| merged_into.get(id).cloned())
}

/// Every id an erasure of `id` removes: also those that became part of it.
pub fn ids_erased_with(id: &str, merged_into: &MergedInto) -> BTreeSet<String> {
    let others = merged_into.keys().filter(|other| {
        way_of(other, |id| merged_into.get(id).cloned())
            .0
            .iter()
            .any(|on_the_way| on_the_way == id)
    });
    std::iter::once(id.to_owned())
        .chain(others.cloned())
        .collect()
}

/// `v` with every reference to another record replaced as `ids` says, chains included, and its
/// natural key made again. The same record when nothing changed.
pub fn follow_references(v: &RecordVersion, ids: &MergedInto) -> RecordVersion {
    let references = record_sync_form_of(&v.form).map_or(&[][..], |f| f.references);
    let moves = |c: &RecordVersion| {
        references.iter().any(|r| {
            c.payload
                .get(*r)
                .and_then(Value::as_str)
                .is_some_and(|id| final_id_of(id, ids) != id)
        })
    };
    let candidates = v.candidates();
    if !candidates.iter().chain([v]).any(moves) {
        return v.clone();
    }
    let follow = |c: &RecordVersion| {
        let mut payload = c.payload.clone();
        for r in references {
            if let Some(Value::String(id)) = payload.get_mut(*r) {
                *id = final_id_of(id, ids);
            }
        }
        RecordVersion {
            natural_key: record_form_named(&c.form)
                .and_then(|f| natural_key_of(f, &c.local_day, &payload)),
            payload,
            ..c.clone()
        }
    };
    let mut moved = follow(v);
    // Nobody wrote anything new.
    moved.writings = v.written_as();
    if let Some(choice) = moved.open.get_mut(WHOLE_RECORD) {
        choice.sides = candidates.iter().map(|c| follow(c).as_side()).collect();
    }
    moved
}

#[cfg(test)]
mod tests;
