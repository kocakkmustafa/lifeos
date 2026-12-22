//! Yazma ve geri alma kararı (LIFE-206; saf). Depo, saat ve ağ yok.
//!
//! Çağıran, kayıt kilidi altında günlüğü ve satırı okur, gördüğünü buraya verir ve YALNIZ kararı
//! uygular. Satır, günlük ve (geri almada) hedef işlemin `undone` işareti tek depo işleminde
//! yazılır; yanıt gelmezse aynı istek aynı işlem kimliğiyle yeniden sorulur. Bu kurallarla tekrar,
//! zaman aşımı ve araya giren değişiklik aynı güvenli sonuca varır.
//!
//! Buradan görülemeyen, çağıranın sağladığı üç şey:
//! - Saklanan her değişiklik sürümü artırır; geri sarma, yedekten dönüş, içe aktarma ve eşitleme de.
//!   Eski bir sürüm numarası geri yazılmaz.
//! - Silinen kaydın satırı silindi işareti ve sürümüyle kalır. Yalnız kalıcı silme onu kaldırır; o
//!   kimliğin kullanıldığı bilinir ve onun için hiçbir istek, tekrarı bile, buraya sorulmaz.
//! - Yarım kalmış işlem, aynı kayda başka bir yazımdan önce kapatılır.
//!
//! Dart eşi: `lib/domain/write_gate/write_rules.dart`; ortak örnekler
//! `test/fixtures/write_rules/vectors.json`.

use crate::registry::is_blank;

/// Geri alma için önceki değer en çok bu kadar saklanır.
pub const UNDO_LIMIT_MS: i64 = 30 * 24 * 60 * 60 * 1000;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum RecordOp {
    Create,
    Update,
    Delete,
}

/// Dart `JournalStatus` adları.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum OperationStatus {
    Intent,
    Compensating,
    Applied,
    RolledBack,
    Failed,
}

/// Yazma isteği. Tekrarında hiçbir alanı değişmez.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct WriteAsk {
    pub operation_id: String,
    /// Yazılacak içeriğin özeti; aynı kimlikle başka içerik gelirse yazılmaz. `undo:` ile başlayamaz.
    pub content_key: String,
    pub op: RecordOp,
    pub record_id: String,
    pub owner: String,
    pub session: i64,
    /// Kullanıcının gördüğü sürüm: güncelleme ve silmede zorunlu, oluşturmada yok.
    pub expected_revision: Option<i64>,
}

/// Geri alma isteği; kendi işlem kimliği vardır. Günlükteki `content_key`i [`undo_content_key`]dir.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct UndoAsk {
    pub operation_id: String,
    pub target_operation_id: String,
    pub owner: String,
    pub session: i64,
}

/// Şu an açık olan hesap ve oturum sürümü.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ActiveSession {
    pub owner: String,
    pub session: i64,
}

/// Günlükteki işlem.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct OperationFact {
    pub owner: String,
    pub record_id: String,
    pub op: RecordOp,
    pub content_key: String,
    pub status: OperationStatus,
    /// İşlemin verdiği sürüm (silme de bir sürüm harcar).
    pub revision: i64,
    pub finished_at_ms: i64,
    /// Önceki değer hâlâ duruyor (süresi dolmadı, kalıcı silinmedi).
    pub has_previous: bool,
    pub undone: bool,
}

/// `readable` yanlışsa günlük okunamadı; `found` o zaman anlamsızdır.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct OperationLookup {
    pub readable: bool,
    pub found: Option<OperationFact>,
}

/// Depodaki satır; `deleted` = silindi işareti taşıyor.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RowFact {
    pub owner: String,
    pub revision: i64,
    pub deleted: bool,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct RowLookup {
    pub readable: bool,
    pub found: Option<RowFact>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum WriteVerdict {
    /// `action`ı uygula. Yalnız bu karar yazar.
    Apply,
    /// Zaten olmuş: ilk sonucu göster, yazma.
    Done,
    /// Bilinmiyor: "kaydedildi" deme, aynı istekle yeniden sor.
    Retry,
    /// Yarım kalmış işlem var: önce onu kapat, sonra yeniden sor.
    Recover,
    /// Kayıt değişmiş: kullanıcıya sor, yazma.
    Conflict,
    /// Bu istek hiç yazmaz.
    Refused,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum WriteAction {
    Nothing,
    Put,
    Remove,
    /// Önceki değeri, yeni sürümle geri yaz.
    Restore,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum WriteReason {
    Ok,
    AlreadyApplied,
    AlreadyGone,
    AlreadyUndone,
    OperationUnreadable,
    RecordUnreadable,
    UnfinishedOperation,
    RecordExists,
    RecordMissing,
    RevisionChanged,
    InvalidRequest,
    OtherOwner,
    OtherSession,
    /// Aynı işlem kimliği başka bir istek için kullanılmış.
    OperationReused,
    /// İşlem yazılmadan kapanmış; yeni işlem kimliği gerekir.
    OperationEnded,
    NothingToUndo,
    UndoExpired,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct WriteDecision {
    pub verdict: WriteVerdict,
    pub action: WriteAction,
    /// `Apply`: yazılacak sürüm. `Done` + `AlreadyApplied`: ilk sonucun sürümü.
    /// `Conflict`: depodaki sürüm (satır varsa).
    pub revision: Option<i64>,
    pub reason: WriteReason,
}

fn stop(verdict: WriteVerdict, reason: WriteReason) -> WriteDecision {
    WriteDecision {
        verdict,
        action: WriteAction::Nothing,
        revision: None,
        reason,
    }
}

fn refused(reason: WriteReason) -> WriteDecision {
    stop(WriteVerdict::Refused, reason)
}

fn conflict(reason: WriteReason, row: Option<&RowFact>) -> WriteDecision {
    WriteDecision {
        revision: row.map(|r| r.revision),
        ..stop(WriteVerdict::Conflict, reason)
    }
}

/// `after`dan bir sonraki sürümle uygula; sürüm taşarsa istek geçersizdir.
fn apply(action: WriteAction, after: i64) -> WriteDecision {
    match after.checked_add(1) {
        Some(next) => WriteDecision {
            verdict: WriteVerdict::Apply,
            action,
            revision: Some(next),
            reason: WriteReason::Ok,
        },
        None => refused(WriteReason::InvalidRequest),
    }
}

/// Bu işlem kimliği daha önce kullanıldıysa verilecek karar.
fn earlier(found: &OperationFact, same_request: bool) -> WriteDecision {
    if !same_request {
        return refused(WriteReason::OperationReused);
    }
    match found.status {
        OperationStatus::Applied => WriteDecision {
            revision: Some(found.revision),
            ..stop(WriteVerdict::Done, WriteReason::AlreadyApplied)
        },
        OperationStatus::Intent | OperationStatus::Compensating => {
            stop(WriteVerdict::Recover, WriteReason::UnfinishedOperation)
        }
        OperationStatus::RolledBack | OperationStatus::Failed => {
            refused(WriteReason::OperationEnded)
        }
    }
}

/// `operation`: `ask.operation_id` için günlük satırı. `row`: `ask.record_id` satırı.
pub fn decide_write(
    ask: &WriteAsk,
    active: &ActiveSession,
    operation: &OperationLookup,
    row: &RowLookup,
) -> WriteDecision {
    let revision_ok = match ask.op {
        RecordOp::Create => ask.expected_revision.is_none(),
        RecordOp::Update | RecordOp::Delete => ask.expected_revision.is_some_and(|r| r >= 1),
    };
    if !revision_ok
        || ask.content_key.starts_with(UNDO_PREFIX)
        || [
            &ask.operation_id,
            &ask.content_key,
            &ask.record_id,
            &ask.owner,
        ]
        .iter()
        .any(|s| is_blank(s))
    {
        return refused(WriteReason::InvalidRequest);
    }
    if ask.owner != active.owner {
        return refused(WriteReason::OtherOwner);
    }
    if !operation.readable {
        return stop(WriteVerdict::Retry, WriteReason::OperationUnreadable);
    }
    if let Some(found) = &operation.found {
        let same = found.owner == ask.owner
            && found.record_id == ask.record_id
            && found.op == ask.op
            && found.content_key == ask.content_key;
        return earlier(found, same);
    }
    // Yazılmış işlemin sonucu oturum yenilense de söylenir; yeni yazım eski oturumla yapılmaz.
    if ask.session != active.session {
        return refused(WriteReason::OtherSession);
    }
    if !row.readable {
        return stop(WriteVerdict::Retry, WriteReason::RecordUnreadable);
    }
    let found = row.found.as_ref();
    if found.is_some_and(|r| r.owner != ask.owner) {
        return refused(WriteReason::OtherOwner);
    }
    let live = found.filter(|r| !r.deleted);
    match (ask.op, live) {
        (RecordOp::Create, _) => match found {
            Some(r) => conflict(WriteReason::RecordExists, Some(r)),
            None => apply(WriteAction::Put, 0),
        },
        (RecordOp::Delete, None) => stop(WriteVerdict::Done, WriteReason::AlreadyGone),
        (RecordOp::Update, None) => conflict(WriteReason::RecordMissing, found),
        (_, Some(r)) if Some(r.revision) != ask.expected_revision => {
            conflict(WriteReason::RevisionChanged, Some(r))
        }
        (RecordOp::Update, Some(r)) => apply(WriteAction::Put, r.revision),
        (RecordOp::Delete, Some(r)) => apply(WriteAction::Remove, r.revision),
    }
}

const UNDO_PREFIX: &str = "undo:";

/// Geri alma işleminin günlükteki `content_key`i.
pub fn undo_content_key(target_operation_id: &str) -> String {
    format!("{UNDO_PREFIX}{target_operation_id}")
}

/// `operation`: `ask.operation_id`, `target`: `ask.target_operation_id` için günlük satırı.
/// `row`: hedef işlemin kaydı.
pub fn decide_undo(
    ask: &UndoAsk,
    active: &ActiveSession,
    operation: &OperationLookup,
    target: &OperationLookup,
    row: &RowLookup,
    now_ms: i64,
) -> WriteDecision {
    if [&ask.operation_id, &ask.target_operation_id, &ask.owner]
        .iter()
        .any(|s| is_blank(s))
        || ask.operation_id == ask.target_operation_id
    {
        return refused(WriteReason::InvalidRequest);
    }
    if ask.owner != active.owner {
        return refused(WriteReason::OtherOwner);
    }
    if !operation.readable {
        return stop(WriteVerdict::Retry, WriteReason::OperationUnreadable);
    }
    if let Some(found) = &operation.found {
        let same = found.owner == ask.owner
            && found.content_key == undo_content_key(&ask.target_operation_id);
        return earlier(found, same);
    }
    if ask.session != active.session {
        return refused(WriteReason::OtherSession);
    }
    if !target.readable {
        return stop(WriteVerdict::Retry, WriteReason::OperationUnreadable);
    }
    let Some(done) = &target.found else {
        return refused(WriteReason::NothingToUndo);
    };
    if done.owner != ask.owner {
        return refused(WriteReason::OtherOwner);
    }
    // Geri alma geri alınmaz; yoksa ilk işlem yeniden geçerliyken `undone` kalırdı.
    if done.content_key.starts_with(UNDO_PREFIX) {
        return refused(WriteReason::NothingToUndo);
    }
    match done.status {
        OperationStatus::Applied => {}
        OperationStatus::Intent | OperationStatus::Compensating => {
            return stop(WriteVerdict::Recover, WriteReason::UnfinishedOperation)
        }
        OperationStatus::RolledBack | OperationStatus::Failed => {
            return refused(WriteReason::NothingToUndo)
        }
    }
    if done.undone {
        return stop(WriteVerdict::Done, WriteReason::AlreadyUndone);
    }
    // Saat geri alınmış olabilir, ama süre sınırından fazla değil. Taşma Dart'taki gibi sarar.
    if done.finished_at_ms < now_ms.wrapping_sub(UNDO_LIMIT_MS)
        || done.finished_at_ms > now_ms.wrapping_add(UNDO_LIMIT_MS)
        || (done.op != RecordOp::Create && !done.has_previous)
    {
        return refused(WriteReason::UndoExpired);
    }
    if !row.readable {
        return stop(WriteVerdict::Retry, WriteReason::RecordUnreadable);
    }
    let found = row.found.as_ref();
    if found.is_some_and(|r| r.owner != ask.owner) {
        return refused(WriteReason::OtherOwner);
    }
    let live = found.filter(|r| !r.deleted);
    match (done.op, live) {
        (RecordOp::Create, None) => {
            return stop(WriteVerdict::Done, WriteReason::AlreadyGone);
        }
        (RecordOp::Update, None) => return conflict(WriteReason::RecordMissing, found),
        // İşareti bile kalmamış: kalıcı silinmiş, geri gelmez.
        (RecordOp::Delete, None) if found.is_none() => {
            return conflict(WriteReason::RecordMissing, None)
        }
        (RecordOp::Delete, Some(r)) => return conflict(WriteReason::RecordExists, Some(r)),
        _ => {}
    }
    if found.is_some_and(|r| r.revision != done.revision) {
        return conflict(WriteReason::RevisionChanged, found);
    }
    match done.op {
        RecordOp::Create => apply(WriteAction::Remove, done.revision),
        RecordOp::Update | RecordOp::Delete => apply(WriteAction::Restore, done.revision),
    }
}

#[cfg(test)]
mod tests;
