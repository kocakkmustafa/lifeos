//! Ortak örnekler ve model testi.
// Test kodunda unwrap/expect/indexing/panic bilinçli: başarısızlık = test düşmesi.
#![allow(
    clippy::unwrap_used,
    clippy::expect_used,
    clippy::indexing_slicing,
    clippy::panic
)]

use std::collections::BTreeMap;

use proptest::prelude::*;
use serde_json::{json, Value};

use super::*;

const VECTORS_JSON: &str = include_str!("../../../../test/fixtures/write_rules/vectors.json");
const NOW: i64 = 1_700_000_000_000;

fn text(v: &Value) -> String {
    v.as_str().unwrap().to_owned()
}

fn op(v: &Value) -> RecordOp {
    match v.as_str().unwrap() {
        "create" => RecordOp::Create,
        "update" => RecordOp::Update,
        "delete" => RecordOp::Delete,
        other => panic!("{other}"),
    }
}

fn status(v: &Value) -> OperationStatus {
    match v.as_str().unwrap() {
        "intent" => OperationStatus::Intent,
        "compensating" => OperationStatus::Compensating,
        "applied" => OperationStatus::Applied,
        "rolledBack" => OperationStatus::RolledBack,
        "failed" => OperationStatus::Failed,
        other => panic!("{other}"),
    }
}

fn active(v: &Value) -> ActiveSession {
    ActiveSession {
        owner: text(&v["active"]["owner"]),
        session: v["active"]["session"].as_i64().unwrap(),
    }
}

fn operation(v: &Value) -> OperationLookup {
    OperationLookup {
        readable: v != "unreadable",
        found: v.is_object().then(|| OperationFact {
            owner: text(&v["owner"]),
            record_id: text(&v["recordId"]),
            op: op(&v["op"]),
            content_key: text(&v["contentKey"]),
            status: status(&v["status"]),
            revision: v["revision"].as_i64().unwrap(),
            finished_at_ms: v["finishedAtMs"].as_i64().unwrap(),
            has_previous: v["hasPrevious"].as_bool().unwrap(),
            undone: v["undone"].as_bool().unwrap(),
        }),
    }
}

fn row(v: &Value) -> RowLookup {
    RowLookup {
        readable: v != "unreadable",
        found: v.is_object().then(|| RowFact {
            owner: text(&v["owner"]),
            revision: v["revision"].as_i64().unwrap(),
            deleted: v["deleted"].as_bool().unwrap(),
        }),
    }
}

/// Dart enum adları: Rust adının ilk harfi küçük.
fn name(v: impl std::fmt::Debug) -> String {
    let s = format!("{v:?}");
    s[..1].to_lowercase() + &s[1..]
}

fn as_json(d: WriteDecision) -> Value {
    json!({
        "verdict": name(d.verdict),
        "action": name(d.action),
        "revision": d.revision,
        "reason": name(d.reason),
    })
}

#[test]
fn shared_examples() {
    let doc: Value = serde_json::from_str(VECTORS_JSON).unwrap();
    let writes = doc["writes"].as_array().unwrap();
    let undos = doc["undos"].as_array().unwrap();
    assert_eq!((writes.len(), undos.len()), (45, 52));
    for v in writes {
        let a = &v["ask"];
        let ask = WriteAsk {
            operation_id: text(&a["operationId"]),
            content_key: text(&a["contentKey"]),
            op: op(&a["op"]),
            record_id: text(&a["recordId"]),
            owner: text(&a["owner"]),
            session: a["session"].as_i64().unwrap(),
            expected_revision: a["expectedRevision"].as_i64(),
        };
        let got = decide_write(
            &ask,
            &active(v),
            &operation(&v["operation"]),
            &row(&v["row"]),
        );
        assert_eq!(as_json(got), v["expected"], "write {}", v["name"]);
    }
    for v in undos {
        let a = &v["ask"];
        let ask = UndoAsk {
            operation_id: text(&a["operationId"]),
            target_operation_id: text(&a["targetOperationId"]),
            owner: text(&a["owner"]),
            session: a["session"].as_i64().unwrap(),
        };
        let got = decide_undo(
            &ask,
            &active(v),
            &operation(&v["operation"]),
            &operation(&v["target"]),
            &row(&v["row"]),
            v["nowMs"].as_i64().unwrap(),
        );
        assert_eq!(as_json(got), v["expected"], "undo {}", v["name"]);
    }
}

// ---- model: kararı uygulayan küçük depo ----

/// Tek kayıtlı depo; silinen satır silindi işaretiyle kalır.
#[derive(Debug, Clone, Default, PartialEq)]
struct Store {
    row: Option<(RowFact, u8)>,
    journal: BTreeMap<String, (OperationFact, Option<u8>)>,
    order: Vec<String>,
}

#[derive(Debug, Clone, Copy)]
enum Step {
    Create(u8),
    /// Kullanıcının eskiden gördüğü kayıtlardan biriyle; `None` = şimdiki.
    Update(u8, Option<usize>),
    Delete(Option<usize>),
    /// Uygulanan işlemlerden biri.
    Undo(usize),
}

fn me() -> ActiveSession {
    ActiveSession {
        owner: "u".into(),
        session: 1,
    }
}

impl Store {
    fn operation(&self, id: &str) -> OperationLookup {
        OperationLookup {
            readable: true,
            found: self.journal.get(id).map(|(f, _)| f.clone()),
        }
    }

    fn row(&self) -> RowLookup {
        RowLookup {
            readable: true,
            found: self.row.clone().map(|(r, _)| r),
        }
    }

    fn live(&self) -> Option<u8> {
        self.row
            .as_ref()
            .filter(|(r, _)| !r.deleted)
            .map(|(_, v)| *v)
    }

    /// Kararı tek depo işleminde uygular.
    fn commit(
        &mut self,
        id: &str,
        key: String,
        d: WriteDecision,
        value: Option<u8>,
        undoes: Option<&str>,
    ) {
        if d.verdict != WriteVerdict::Apply {
            assert_eq!(d.action, WriteAction::Nothing);
            return;
        }
        let before = self.live();
        let revision = d.revision.unwrap();
        if let Some(t) = undoes {
            self.journal.get_mut(t).unwrap().0.undone = true;
        }
        let fact = |deleted| RowFact {
            owner: "u".into(),
            revision,
            deleted,
        };
        let op = match (d.action, before) {
            (WriteAction::Remove, Some(old)) => {
                self.row = Some((fact(true), old));
                RecordOp::Delete
            }
            (WriteAction::Put | WriteAction::Restore, _) => {
                self.row = Some((fact(false), value.unwrap()));
                if before.is_some() {
                    RecordOp::Update
                } else {
                    RecordOp::Create
                }
            }
            other => panic!("{other:?}"),
        };
        let done = OperationFact {
            owner: "u".into(),
            record_id: "r".into(),
            op,
            content_key: key,
            status: OperationStatus::Applied,
            revision,
            finished_at_ms: NOW,
            has_previous: before.is_some(),
            undone: false,
        };
        assert!(
            self.journal.insert(id.into(), (done, before)).is_none(),
            "bir işlem iki kez uygulandı"
        );
        self.order.push(id.into());
    }

    fn write(&mut self, id: &str, op: RecordOp, value: u8, expected: Option<i64>) -> WriteDecision {
        let ask = WriteAsk {
            operation_id: id.into(),
            content_key: format!("c{value}"),
            op,
            record_id: "r".into(),
            owner: "u".into(),
            session: 1,
            expected_revision: expected,
        };
        let d = decide_write(&ask, &me(), &self.operation(id), &self.row());
        self.commit(id, ask.content_key, d, Some(value), None);
        d
    }

    fn undo(&mut self, id: &str, target: &str) -> WriteDecision {
        let ask = UndoAsk {
            operation_id: id.into(),
            target_operation_id: target.into(),
            owner: "u".into(),
            session: 1,
        };
        let d = decide_undo(
            &ask,
            &me(),
            &self.operation(id),
            &self.operation(target),
            &self.row(),
            NOW,
        );
        let previous = self.journal.get(target).and_then(|(_, p)| *p);
        self.commit(id, undo_content_key(target), d, previous, Some(target));
        d
    }
}

fn arb_step() -> impl Strategy<Value = Step> {
    prop_oneof![
        any::<u8>().prop_map(Step::Create),
        (any::<u8>(), any::<Option<usize>>()).prop_map(|(v, seen)| Step::Update(v, seen)),
        any::<Option<usize>>().prop_map(Step::Delete),
        any::<usize>().prop_map(Step::Undo),
    ]
}

proptest! {
    #![proptest_config(ProptestConfig::with_cases(512))]

    /// Her istek 1-3 kez, en sonda bir kez daha sorulur (yanıt kaybolmuş gibi). Tekrar hiçbir şeyi
    /// değiştirmez; yalnız şimdiki kaydı gören istek yazar; geri alma tam önceki değere döner.
    #[test]
    fn repeats_timeouts_and_changes_are_safe(
        steps in prop::collection::vec((arb_step(), 0usize..3), 1..25),
    ) {
        let mut s = Store::default();
        let mut seen: Vec<(i64, Option<u8>)> = Vec::new();
        let mut asked = Vec::new();
        for (i, (step, repeats)) in steps.into_iter().enumerate() {
            let id = format!("op{i}");
            if let Some((r, v)) = &s.row {
                seen.push((r.revision, (!r.deleted).then_some(*v)));
            }
            let looked_at = match step {
                Step::Update(_, Some(n)) | Step::Delete(Some(n)) if !seen.is_empty() => {
                    seen[n % seen.len()]
                }
                _ => seen.last().copied().unwrap_or((1, None)),
            };
            let before = s.clone();
            let target = match step {
                Step::Undo(n) if !s.order.is_empty() => Some(s.order[n % s.order.len()].clone()),
                Step::Undo(_) => Some("none".to_owned()),
                _ => None,
            };
            let undoes = target.clone();
            let ask = move |s: &mut Store| match step {
                Step::Create(v) => s.write(&id, RecordOp::Create, v, None),
                Step::Update(v, _) => s.write(&id, RecordOp::Update, v, Some(looked_at.0)),
                Step::Delete(_) => s.write(&id, RecordOp::Delete, 0, Some(looked_at.0)),
                Step::Undo(_) => s.undo(&id, target.as_ref().unwrap()),
            };
            // Yazması gereken istek yazar, başkası yazmaz.
            let now = before.row.as_ref().map(|(r, _)| r);
            let expected = match step {
                Step::Create(_) => now.is_none(),
                Step::Update(..) | Step::Delete(_) => {
                    now.is_some_and(|r| !r.deleted && r.revision == looked_at.0)
                }
                Step::Undo(_) => before.journal.get(undoes.as_ref().unwrap()).is_some_and(|(f, _)| {
                    !f.undone
                        && !f.content_key.starts_with("undo:")
                        && now.is_some_and(|r| r.revision == f.revision)
                }),
            };
            let first = ask(&mut s);
            prop_assert_eq!(first.verdict == WriteVerdict::Apply, expected);
            let after = s.clone();
            match first.verdict {
                WriteVerdict::Apply => {
                    if let Step::Update(..) | Step::Delete(_) = step {
                        prop_assert_eq!(looked_at.1, before.live(), "görülmeyen kayda yazıldı");
                    }
                    if let Some(t) = &undoes {
                        prop_assert_eq!(s.live(), before.journal[t].1);
                    }
                    if let (Some((old, _)), Some((new, _))) = (&before.row, &s.row) {
                        prop_assert_eq!(new.revision, old.revision + 1);
                    }
                }
                _ => prop_assert_eq!(&after, &before),
            }
            for _ in 0..repeats {
                let again = ask(&mut s);
                prop_assert_eq!(&s, &after);
                if first.verdict == WriteVerdict::Apply {
                    prop_assert_eq!(again.reason, WriteReason::AlreadyApplied);
                    prop_assert_eq!(again.revision, first.revision);
                } else {
                    prop_assert_eq!(again, first);
                }
            }
            asked.push((ask, first));
        }
        let end = s.clone();
        for (ask, first) in &asked {
            if first.verdict == WriteVerdict::Apply {
                let again = ask(&mut s);
                prop_assert_eq!(&s, &end);
                prop_assert_eq!(again.reason, WriteReason::AlreadyApplied);
                prop_assert_eq!(again.revision, first.revision);
            }
        }
    }
}
