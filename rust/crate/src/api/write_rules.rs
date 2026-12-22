//! Yazma ve geri alma kararı köprüsü (LIFE-206; `crate::write_rules` modülünün ince sarmalı).
//! Türler `write_rules.rs` içindekilerle aynıdır; örnekler `test/fixtures/write_rules/vectors.json`.

use crate::write_rules::{
    decide_undo, decide_write, ActiveSession, OperationLookup, RowLookup, UndoAsk, WriteAsk,
    WriteDecision,
};

/// Dart `decideWrite` ile aynı karar.
#[flutter_rust_bridge::frb(sync)]
pub fn write_decide(
    ask: WriteAsk,
    active: ActiveSession,
    operation: OperationLookup,
    row: RowLookup,
) -> WriteDecision {
    decide_write(&ask, &active, &operation, &row)
}

/// Dart `decideUndo` ile aynı karar.
#[flutter_rust_bridge::frb(sync)]
pub fn undo_decide(
    ask: UndoAsk,
    active: ActiveSession,
    operation: OperationLookup,
    target: OperationLookup,
    row: RowLookup,
    now_ms: i64,
) -> WriteDecision {
    decide_undo(&ask, &active, &operation, &target, &row, now_ms)
}
