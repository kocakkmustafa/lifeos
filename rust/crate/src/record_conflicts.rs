//! Decides what happens to a record that two phones changed, and to two records that are the same
//! thing (L2-230). Pure: no storage, clock or network; the time of a new version comes in as
//! [`RecordStamp`].
//!
//! Every version says what it has behind it (`RecordState::known`), so a phone sees whether the
//! other side knew its change, and never asks a clock: what the other had in view is settled,
//! however late or often it is sent. Only the order of two texts that did not know each other looks
//! at the times.
//!
//! Living or deleted follows from the same: a deletion counts for what the person saw and for the
//! changes of it nobody had shown them, never for another beginning (`Writings`), and it takes a
//! person to begin anew.
//!
//! Two different values are never added, averaged or picked by time: both stay as an open choice
//! until the person picks one. What loses otherwise is handed back as `kept`.
//!
//! Dart twin: `lib/domain/write_gate/record_conflicts.dart`. Shared examples:
//! `test/fixtures/record_sync/decisions.json`.

use std::cmp::Ordering;
use std::collections::{BTreeMap, BTreeSet, HashSet};

use serde_json::{json, Value};

use crate::conflict_rules::{compare_text, compare_versions, VersionFact, VersionState};
use crate::record_rules::{record_sync_form_of, RecordRule, RecordSyncForm, UNKNOWN_FORM};
use crate::record_version::{
    beginnings_in, beyond, canonical_text, content_key_of, content_text_of, deletion_of, has_all,
    named_source, present, together, without, writings_from, DeletedRecord, Object, OpenChoice,
    RecordState, RecordVersion, Writings, WHOLE_RECORD,
};
use crate::registry::{natural_key_of, record_form_named};

mod merge;
use merge::{entries_of, fact, field, merge, rest, Entry, Merged};

/// More sides than this are not asked at once; the next one is kept instead.
pub const OPEN_SIDES_LIMIT: usize = 5;

/// More versions than this are not put aside in one record. Nobody sees them; it only keeps a
/// record from growing without end.
pub const ASIDE_LIMIT: usize = 20;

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
    /// The state that change was made from, as the server had it.
    pub base: Option<&'a RecordState>,
    /// All that went out over that row and was not answered, in the order it went; a part of it may
    /// be stored.
    pub sent: &'a [RecordState],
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
    // What both sides started from: the last the server was given.
    let given = there.as_ref().and_then(|there| {
        let mut sent = q.sent.iter().rev();
        sent.find(|s| s.id() == there.id() && has(there, s))
    });
    let base = given.or(q.base);
    let remote = there.as_ref().map_or(q.remote, StateLookup::Found);
    // With more to send, and a row that is what this phone wrote, it is as if the phone had heard:
    // nobody wrote since.
    let heard = match (q.local, given, &there) {
        (StateLookup::Found(here), Some(s), Some(there)) => {
            is_row(s, there) && !is_row(here, there)
        }
        _ => false,
    };
    let question = RecordQuestion {
        base,
        remote,
        remote_moved: q.remote_moved && !heard,
        ..*q
    };
    let mut d = decide(&question, stamp);
    if let (Some(_), Some(RecordState::Living(b))) = (&d.carry, base) {
        d.carry_base = Some(b.as_ref().clone());
    }
    d.with_local(own)
}

/// Whether `state` has `earlier` behind it.
fn has(state: &RecordState, earlier: &RecordState) -> bool {
    match earlier {
        RecordState::Living(v) => has_all(&state.known(), &v.written_as()),
        _ => has_all(&state.gone(), &earlier.gone()),
    }
}

/// Whether the row `there` is `sent`, stored.
fn is_row(sent: &RecordState, there: &RecordState) -> bool {
    same(sent, there)
        && sent.at() == there.at()
        && sent.gone() == there.gone()
        && sent.known() == there.known()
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
    let Some(here) = at(&id) else {
        return CarriedChange {
            base: before,
            id,
            decision: RecordDecision::new(RecordAction::Send, Some(change)),
        };
    };
    // Both are held here.
    let mut own = carry.local_fields();
    own.extend(here.local_fields());
    let decision = if matches!(&here, RecordState::Deleted(d) if d.merged_into.is_some()) {
        send(&change, &here, Vec::new())
    } else {
        let q = RecordQuestion {
            local: StateLookup::Found(&change),
            unsent: true,
            base: before.as_ref(),
            sent: &[],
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
            RecordDecision::new(A::Take, Some(knowing(there, here)))
        };
    }
    // What became part of another record is changed there, never here.
    let joined = matches!((here, there), (S::Living(_), S::Deleted(d)) if d.merged_into.is_some());
    if !q.remote_moved && !joined && has(here, there) {
        return send(here, there, Vec::new());
    }
    match (here, there) {
        (S::Deleted(mine), S::Deleted(theirs)) => {
            if mine.merged_into.is_some() && theirs.merged_into.is_none() {
                send(here, there, Vec::new())
            } else {
                take(there, here, stamp, Vec::new())
            }
        }
        (S::Living(mine), S::Deleted(theirs)) => match &theirs.merged_into {
            Some(target) => {
                take(there, here, stamp, Vec::new()).carrying(carried(mine, theirs, target))
            }
            None if ended_by(there, mine) => take(there, here, stamp, unseen(mine, there)),
            None => send(here, there, Vec::new()),
        },
        (S::Deleted(mine), S::Living(theirs)) => match &mine.merged_into {
            Some(target) => send(here, there, Vec::new()).carrying(carried(theirs, mine, target)),
            None if ended_by(here, theirs) => send(here, there, unseen(theirs, here)),
            None => take(there, here, stamp, Vec::new()),
        },
        (S::Living(mine), S::Living(theirs)) => {
            decide_living(q.base, (here, mine), (there, theirs), stamp)
        }
        // Erased records were answered above.
        _ => RecordDecision::new(A::Refuse, None),
    }
}

/// Two living versions of one id.
fn decide_living(
    base: Option<&RecordState>,
    (here, mine): (&RecordState, &RecordVersion),
    (there, theirs): (&RecordState, &RecordVersion),
    stamp: &RecordStamp<'_>,
) -> RecordDecision {
    use RecordAction as A;

    // One knew the other, or began after the other was deleted.
    match (ended_by(there, mine), ended_by(here, theirs)) {
        (true, false) => return take(there, here, stamp, unseen(mine, there)),
        (false, true) => return send(here, there, unseen(theirs, here)),
        _ => {}
    }
    // With the same behind both, what is stored counts.
    let equal = is_behind(mine, theirs) && is_behind(theirs, mine);
    match (is_over(mine, theirs), is_over(theirs, mine)) {
        _ if equal => return take(there, here, stamp, Vec::new()),
        (true, false) => return take(there, here, stamp, Vec::new()),
        (false, true) => return send(here, there, Vec::new()),
        _ => {}
    }
    // A common start is what both have behind them, and not what one of them deleted since.
    let from = match base {
        Some(state @ RecordState::Living(b)) => Some((state, b.as_ref())),
        _ => None,
    };
    let from = from
        .filter(|(state, b)| {
            has(here, state)
                && has(there, state)
                && !has_all(&together(&mine.gone, &theirs.gone), &b.written_as())
        })
        .map(|(_, b)| b);
    let (merged, mut kept) = unite(from, mine, theirs, false);
    if let Some(b) = from.filter(|_| rule_of(&merged) != RecordRule::Later) {
        let standing =
            RecordDecision::new(A::Keep, Some(merged.clone().into())).keeping(kept.clone());
        for v in [mine, theirs] {
            // Said again as it was: no change, but somebody meant it.
            let again = content_text_of(v, true) == content_text_of(b, true)
                && v.written_as() != b.written_as();
            if again && !stands(v, &standing) {
                kept.push(kept_whole(v));
            }
        }
    }
    let at = stamp.after(mine.updated_at, theirs.updated_at);
    if has_all(&merged.gone, &merged.written_as()) {
        let d = RecordState::Deleted(deletion_of(&merged, at, stamp.device_id));
        return RecordDecision::new(A::Merge, Some(d)).keeping(kept);
    }
    if same_named(&merged, theirs) {
        return RecordDecision::new(A::Take, Some(knowing(there, here))).keeping(kept);
    }
    if same_named(&merged, mine) {
        return send(here, there, kept);
    }
    let result = RecordVersion {
        updated_at: at,
        device_id: stamp.device_id.to_owned(),
        ..merged
    };
    RecordDecision::new(A::Merge, Some(result.into())).keeping(kept)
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

/// Whether `other` came after `v`: something else took the place of all `v` is made of, or it has
/// all behind it that `v` has, and more.
fn is_over(v: &RecordVersion, other: &RecordVersion) -> bool {
    still_in(v, other).is_empty() || is_behind(v, other) && !is_behind(other, v)
}

fn is_behind(v: &RecordVersion, other: &RecordVersion) -> bool {
    has_all(&other.known(), &v.known()) && has_all(&other.gone, &v.gone)
}

/// The writings of `v` that `other` is made of too or has not behind it.
fn still_in(v: &RecordVersion, other: &RecordVersion) -> Writings {
    let (there, known) = (other.written_as(), other.known());
    let mut left = v.written_as();
    left.retain(|k, n| there.get(k) == Some(n) || known.get(k).is_none_or(|x| x < n));
    left
}

/// Whether a deletion that `other` is, or has behind it, ends `v` under the same id: whoever made
/// it saw `v`, or saw every beginning of `v` and `v` did not hear of it. It ends no beginning it has
/// not seen.
fn ended_by(other: &RecordState, v: &RecordVersion) -> bool {
    let gone = other.gone();
    if gone.is_empty() {
        return matches!(other, RecordState::Deleted(_));
    }
    has_all(&together(&gone, &v.gone), &v.written_as())
        || !has_all(&v.gone, &gone) && has_all(&gone, &beginnings_of(v))
}

/// `v` is kept when `other` has not got it behind it.
fn unseen(v: &RecordVersion, other: &RecordState) -> Vec<KeptVersion> {
    if has_all(&other.known(), &v.written_as()) {
        Vec::new()
    } else {
        vec![kept_whole(v)]
    }
}

fn beginnings_of(v: &RecordVersion) -> Writings {
    beginnings_in(&v.known())
}

/// Whether a beginning of `v` is news to `rest`: one may be deleted by somebody who has not seen it,
/// and it must stand again then.
fn has_news(v: &RecordVersion, rest: &RecordVersion) -> bool {
    !has_all(&rest.known(), &beginnings_of(v))
}

/// Those of `all` that are in `some`.
fn among(all: &Writings, some: &Writings) -> Writings {
    beyond(all, &beyond(all, some))
}

fn names_of(all: &[RecordVersion]) -> Writings {
    all.iter()
        .fold(Writings::new(), |names, v| together(&names, &v.writings))
}

/// The writings of what stands in `v`, without those put aside.
fn standing_of(v: &RecordVersion) -> Writings {
    beyond(&v.written_as(), &names_of(&v.asides()))
}

/// The writings a side of an open choice is made of.
fn names_in(side: &Object) -> Writings {
    writings_from(side, "writings").unwrap_or_default()
}

/// In one order on every phone.
fn latest_first(mut all: Vec<RecordVersion>) -> Vec<RecordVersion> {
    let names = |v: &RecordVersion| canonical_text(&json!(v.writings));
    all.sort_by(|a, b| {
        compare_versions(&fact(b), &fact(a)).then_with(|| compare_text(&names(a), &names(b)))
    });
    all
}

/// `v` as it stands in [`RecordVersion::aside`].
fn put_aside(v: &RecordVersion) -> Object {
    const SHARED: &[&str] = &[
        "id",
        "form",
        "kind",
        "sourceRef",
        "recordedAt",
        "aside",
        "gone",
        "over",
    ];
    without(&v.with_local_fields(Object::new()).to_map(), SHARED)
}

/// `v` without the sides and what was put aside of which nothing is in `left`. Its writings are
/// those of what stands, and may be none.
fn cut(v: &RecordVersion, left: &Writings) -> RecordVersion {
    let mut settled = v.clone();
    let mut payload = v.payload.clone();
    let mut open = BTreeMap::new();
    for (part, choice) in &v.open {
        let mut sides: Vec<Object> = Vec::new();
        for side in &choice.sides {
            let names = names_in(side);
            let stays = among(&names, left);
            if names.is_empty() {
                sides.push(side.clone());
            } else if !stays.is_empty() {
                let mut side = side.clone();
                side.insert("writings".to_owned(), json!(stays));
                sides.push(side);
            }
        }
        match sides.as_slice() {
            [] => {
                open.insert(part.clone(), choice.clone());
            }
            [one] if part == WHOLE_RECORD => {
                settled = v.of_side(one).unwrap_or(settled);
                payload.clone_from(&settled.payload);
            }
            [one] => {
                payload.remove(part);
                if let Some(value) = present(one, "value") {
                    payload.insert(part.clone(), value.clone());
                }
            }
            _ => {
                let base = choice.base.clone();
                open.insert(part.clone(), OpenChoice { base, sides });
            }
        }
    }
    let mut aside = Vec::new();
    for a in v.asides() {
        let writings = among(&a.writings, left);
        if !writings.is_empty() {
            aside.push(put_aside(&RecordVersion { writings, ..a }));
        }
    }
    RecordVersion {
        payload,
        open,
        updated_at: v.updated_at,
        device_id: v.device_id.clone(),
        writings: among(&standing_of(v), left),
        gone: v.gone.clone(),
        over: v.over.clone(),
        aside,
        ..settled
    }
}

/// `v` made of no more than `left`: when nothing of what stands is among it, what was put aside
/// stands again. With nothing left it stays as it is.
fn made_of(v: &RecordVersion, left: &Writings) -> RecordVersion {
    if left.is_empty() || *left == v.written_as() {
        return v.clone();
    }
    let less = cut(v, left);
    let asides = less.asides();
    let made = if less.writings.is_empty() {
        let mut rest = latest_first(asides).into_iter();
        let Some(next) = rest.next() else {
            return v.clone();
        };
        RecordVersion {
            updated_at: v.updated_at,
            device_id: v.device_id.clone(),
            writings: left.clone(),
            gone: v.gone.clone(),
            over: v.over.clone(),
            aside: rest.map(|a| put_aside(&a)).collect(),
            ..next
        }
    } else {
        RecordVersion {
            writings: together(&less.writings, &names_of(&asides)),
            ..less
        }
    };
    made.with_local_fields(v.local_fields())
}

/// Whether the id became part of another record.
fn is_moved(s: &RecordState) -> bool {
    matches!(s, RecordState::Deleted(d) if d.merged_into.is_some())
}

/// `state` with all behind it that `other` has. Of an id that became part of another record it
/// learns only what was deleted: the rest lives there.
fn knowing(state: &RecordState, other: &RecordState) -> RecordState {
    let gone = together(&state.gone(), &other.gone());
    let heard = if is_moved(other) && !is_moved(state) {
        other.gone()
    } else {
        other.known()
    };
    let known = together(&state.known(), &heard);
    match state {
        RecordState::Living(v) => {
            let mut made = made_of(v, &beyond(&v.written_as(), &gone));
            made.over = beyond(&beyond(&known, &gone), &made.written_as());
            made.gone = gone;
            made.into()
        }
        RecordState::Deleted(d) => RecordState::Deleted(DeletedRecord {
            over: beyond(&known, &gone),
            gone,
            ..d.clone()
        }),
        RecordState::Erased(_) => state.clone(),
    }
}

/// What was put aside in `v`, of which nothing stands any more: it does not stand again, something
/// else does.
fn fallen_with(v: &RecordVersion) -> Vec<KeptVersion> {
    v.asides().iter().map(kept_whole).collect()
}

/// What else was put aside in `v`, when what stood in it does no more in `next`: something of it
/// may have been seen there.
fn risen_beside(v: &RecordState, next: &RecordState) -> Vec<KeptVersion> {
    match (v, next) {
        (RecordState::Living(v), RecordState::Living(next))
            if !v.aside.is_empty() && among(&standing_of(v), &next.written_as()).is_empty() =>
        {
            fallen_with(next)
        }
        _ => Vec::new(),
    }
}

fn same_named(a: &RecordVersion, b: &RecordVersion) -> bool {
    content_text_of(a, true) == content_text_of(b, true)
        && a.written_as() == b.written_as()
        && a.gone == b.gone
}

/// What two living versions of one record become, and what is kept of them. It is made of the
/// writings of each side that something in it comes from. `twins`: of two ids.
fn unite(
    base: Option<&RecordVersion>,
    one: &RecordVersion,
    other: &RecordVersion,
    twins: bool,
) -> Merged {
    let gone = together(&one.gone, &other.gone);
    // More than one beginning is left: one may be deleted without the other.
    let begun = together(&beginnings_of(one), &beginnings_of(other));
    let several = beyond(&begun, &gone).len() > 1;
    // Without what the other side has behind it.
    let mut mine = cut(one, &beyond(&still_in(one, other), &gone));
    let mut theirs = cut(other, &beyond(&still_in(other, one), &gone));
    let mut aside = latest_first([mine.asides(), theirs.asides()].concat());
    let (merged, kept, mut names) = match (mine.writings.is_empty(), theirs.writings.is_empty()) {
        (false, true) => (mine.clone(), fallen_with(&theirs), mine.writings.clone()),
        (true, false) => (theirs.clone(), fallen_with(&mine), theirs.writings.clone()),
        (true, true) if !aside.is_empty() => {
            let merged = aside.remove(0);
            let names = merged.writings.clone();
            (merged, aside.iter().map(kept_whole).collect(), names)
        }
        (fallen, _) => {
            if fallen {
                // Each has the other behind it: the rule of the form settled it twice.
                mine.writings = standing_of(one);
                theirs.writings = standing_of(other);
            }
            let (merged, kept) = merge(base, &mine, &theirs, (one, other), twins);
            let names = if rule_of(&merged) == RecordRule::Value {
                for (v, rest) in [(&mine, &theirs), (&theirs, &mine)] {
                    if several || has_news(v, rest) {
                        aside.extend(v.candidates().into_iter().map(|mut c| {
                            if c.writings.is_empty() {
                                c.writings.clone_from(&v.writings);
                            }
                            c
                        }));
                    }
                }
                names_of(&merged.candidates())
            } else {
                let (names, more) = said_by(&merged, base, (&mine, &theirs), several, twins);
                aside.extend(more);
                names
            };
            (merged, kept, names)
        }
    };
    let mut stays = Vec::new();
    for a in aside {
        let own = beyond(&a.writings, &names);
        if own.is_empty() {
            continue;
        }
        names = together(&names, &own);
        // One more than that counts as a part of what stands.
        if stays.len() == ASIDE_LIMIT {
            continue;
        }
        stays.push(put_aside(&RecordVersion { writings: own, ..a }));
    }
    let known = together(&one.known(), &other.known());
    let united = RecordVersion {
        over: beyond(&beyond(&known, &gone), &names),
        writings: names,
        gone,
        aside: stays,
        ..merged
    };
    (united, kept)
}

/// The writings `merged` is made of: of each of the two sides that something in it comes from. And
/// the side that is put aside.
fn said_by(
    merged: &RecordVersion,
    base: Option<&RecordVersion>,
    (mine, theirs): (&RecordVersion, &RecordVersion),
    several: bool,
    twins: bool,
) -> (Writings, Vec<RecordVersion>) {
    let said = |v: &RecordVersion| pieces_of(v, !twins);
    let (all, in_mine, in_theirs) = (said(merged), said(mine), said(theirs));
    let before = base.map(said).unwrap_or_default();
    // What both say counts for each that said it since `base`, also when it said the same again:
    // under the name of the other it may be deleted.
    let something = |v: &RecordVersion, own: &BTreeSet<String>, rest: &BTreeSet<String>| {
        let since = base.is_some_and(|b| !has_all(&b.written_as(), &v.written_as()));
        own.intersection(&all)
            .any(|p| !rest.contains(p) || !before.contains(p) || since)
    };
    let (of_mine, of_theirs) = (
        something(mine, &in_mine, &in_theirs),
        something(theirs, &in_theirs, &in_mine),
    );
    let (all_mine, all_theirs) = (in_mine.is_subset(&all), in_theirs.is_subset(&all));
    let mut names = Writings::new();
    let mut aside = Vec::new();
    // Of two beginnings the one that lost something is put aside whole: without the other it has to
    // stand as it was.
    let sides = [
        (mine, theirs, of_mine, of_theirs, all_mine),
        (theirs, mine, of_theirs, of_mine, all_theirs || !all_mine),
    ];
    for (v, rest, says, rest_says, whole) in sides {
        if says && (!several || whole) || !rest_says {
            names = together(&names, &v.writings);
        } else if several || has_news(v, rest) {
            aside.push(v.clone());
        }
    }
    (names, aside)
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

/// The server's state counts, with what this phone knows besides. A deletion that only this phone
/// knew of goes out with it.
fn take(
    theirs: &RecordState,
    mine: &RecordState,
    stamp: &RecordStamp<'_>,
    mut kept: Vec<KeptVersion>,
) -> RecordDecision {
    let mut result = knowing(theirs, mine);
    kept.extend(risen_beside(theirs, &result));
    if has_all(&theirs.gone(), &mine.gone()) {
        return RecordDecision::new(RecordAction::Take, Some(result)).keeping(kept);
    }
    let at = stamp.after(mine.at(), theirs.at());
    match &mut result {
        RecordState::Living(v) => {
            v.updated_at = at;
            v.device_id = stamp.device_id.to_owned();
        }
        RecordState::Deleted(d) => {
            d.deleted_at = at;
            d.device_id = stamp.device_id.to_owned();
        }
        RecordState::Erased(_) => {}
    }
    RecordDecision::new(RecordAction::Merge, Some(result)).keeping(kept)
}

/// This phone's state goes out, stamped later than the row it replaces.
fn send(mine: &RecordState, theirs: &RecordState, mut kept: Vec<KeptVersion>) -> RecordDecision {
    let at = if mine.at() > theirs.at() {
        mine.at()
    } else {
        theirs.at().saturating_add(1)
    };
    let mut result = knowing(mine, theirs);
    kept.extend(risen_beside(mine, &result));
    match &mut result {
        RecordState::Living(v) => v.updated_at = at,
        RecordState::Deleted(d) => d.deleted_at = at,
        RecordState::Erased(_) => {}
    }
    RecordDecision::new(RecordAction::Send, Some(result)).keeping(kept)
}

/// Goes with the record unless that had it behind it already.
fn carried(v: &RecordVersion, into: &DeletedRecord, target: &str) -> Option<RecordVersion> {
    (!has_all(&into.known(), &v.written_as())).then(|| RecordVersion {
        id: target.to_owned(),
        ..v.clone()
    })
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
    Some(
        settled
            .written_now(&v.known())
            .with_local_fields(v.local_fields()),
    )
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
    .written_now(&was.known())
}

/// The person brought the deleted record back, with the content of `v`.
///
/// `was` is the deletion at the end of the way ([`final_id_of`]), also when `v` is a version of an
/// id that became part of it. It is a new beginning, so no deletion made by somebody who has not
/// seen it counts for it.
pub fn restored_version(
    was: &DeletedRecord,
    v: &RecordVersion,
    stamp: &RecordStamp<'_>,
) -> RecordVersion {
    let mut payload = was.local_fields.clone();
    payload.extend(v.payload.clone());
    // What went from `was` into another record lives there, seen or not.
    let before = if was.merged_into.is_none() {
        was.known()
    } else {
        was.gone.clone()
    };
    RecordVersion {
        id: was.id.clone(),
        updated_at: stamp.after(was.deleted_at, v.updated_at),
        device_id: stamp.device_id.to_owned(),
        payload,
        gone: together(&was.gone, &v.gone),
        ..v.clone()
    }
    .begun_now(was, &together(&before, &v.known()))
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
    let gone = together(&stays.gone, &goes.gone);
    let ended = |v: &RecordVersion| has_all(&gone, &v.written_as());
    match (ended(stays), ended(goes)) {
        (true, true) => return deleting(vec![deleted(stays), deleted(goes)]),
        (true, false) => return settle(&deleted(stays), goes, stamp, true),
        (false, true) => return settle(&deleted(goes), stays, stamp, true),
        (false, false) => {}
    }
    let after = |v: &RecordVersion, before: &RecordVersion| {
        let knows = knowing(&v.clone().into(), &before.clone().into());
        let RecordState::Living(made) = knows else {
            return (v.clone(), Vec::new());
        };
        (*made, Vec::new())
    };
    let (merged, kept) = match (is_over(stays, goes), is_over(goes, stays)) {
        (true, false) => after(goes, stays),
        (false, true) => after(stays, goes),
        _ => unite(None, goes, stays, true),
    };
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
        over: beyond(&goes.known(), &goes.gone),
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
    let own = v.written_as();
    let left = beyond(&own, &together(&d.gone, &v.gone));
    if left.is_empty() {
        return deleting(vec![deletion_of(v, at, stamp.device_id)]);
    }
    let was = RecordState::from(v.clone());
    let news = beyond(&own, &left);
    let record = (!news.is_empty()).then(|| RecordVersion {
        gone: together(&v.gone, &news),
        updated_at: at,
        device_id: stamp.device_id.to_owned(),
        ..made_of(v, &left)
    });
    let risen = |next: &RecordVersion| risen_beside(&was, &next.clone().into());
    let kept = record.as_ref().map(risen).unwrap_or_default();
    // Joined before, two things, or nobody knows what was deleted.
    if !twins || d.gone.is_empty() {
        return TwinDecision {
            record,
            kept,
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
            kept,
            ..deleting(vec![joined])
        };
    }
    let mut next = v.clone();
    if let RecordState::Living(knows) = knowing(&was, &RecordState::Deleted(d.clone())) {
        next = *knows;
    }
    next.id.clone_from(&d.id);
    next.updated_at = at;
    next.device_id = stamp.device_id.to_owned();
    let mut moved = hand_over(d, &next);
    moved.kept.extend(risen(&next));
    TwinDecision {
        deletions: vec![DeletedRecord {
            id: v.id.clone(),
            deleted_at: at,
            device_id: stamp.device_id.to_owned(),
            source_ref: named_source(&v.source_ref),
            gone: v.gone.clone(),
            over: beyond(&v.known(), &v.gone),
            merged_into: Some(d.id.clone()),
            ..DeletedRecord::default()
        }],
        ..moved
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
    let all = [vec![v.clone()], v.candidates(), v.asides()].concat();
    if !all.iter().any(moves) {
        return v.clone();
    }
    let form = record_form_named(&v.form);
    let follow = |payload: &mut Object, day: &str| {
        for r in references {
            if let Some(Value::String(id)) = payload.get_mut(*r) {
                *id = final_id_of(id, ids);
            }
        }
        form.and_then(|f| natural_key_of(f, day, payload))
    };
    let mut moved = v.clone();
    // Nobody wrote anything new.
    moved.writings = v.written_as();
    moved.natural_key = follow(&mut moved.payload, &v.local_day);
    let open = moved.open.get_mut(WHOLE_RECORD);
    let sides = open.into_iter().flat_map(|c| &mut c.sides);
    for side in sides.chain(&mut moved.aside) {
        let day = side.get("localDay").and_then(Value::as_str);
        let day = day.unwrap_or_default().to_owned();
        let Some(Value::Object(payload)) = side.get_mut("payload") else {
            continue;
        };
        match follow(payload, &day) {
            Some(key) => side.insert("naturalKey".to_owned(), key.into()),
            None => side.remove("naturalKey"),
        };
    }
    moved
}

#[cfg(test)]
mod tests;
