//! Aynı kaydın iki sürümü arasındaki karar (LIFE-208; saf): depodaki ve başka cihazdan gelen.
//! Depo, saat ve ağ yok.
//!
//! Sonraki sürüm bütünüyle geçerlidir, alanlar karıştırılmaz. Sıra yalnız iki sürüme bakar, soran
//! cihaza değil: her cihaz her geliş sırasında aynı sürüme varır, tekrar gelen sürüm bir şey
//! değiştirmez. Kalıcı silme her sürümü yener. Geri alınabilir silme sıradan bir sürümdür; ondan
//! sonraki sürüm olan geri alma kaydı geri getirir.
//!
//! Çağıranın sağladıkları ve Dart eşi: `lib/domain/write_gate/conflict_rules.dart`. Ortak örnekler
//! `test/fixtures/conflict_rules/vectors.json`.

use std::cmp::Ordering;

use crate::registry::is_blank;

#[derive(Debug, Clone, Copy, PartialEq, Eq, PartialOrd, Ord)]
pub enum VersionState {
    Live,
    /// Silindi işareti taşır, geri alınabilir.
    Deleted,
    /// Kalıcı silindi; yalnız kimliği bilinir.
    Erased,
}

/// Kaydın bir sürümü.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct VersionFact {
    pub owner: String,
    pub record_id: String,
    pub state: VersionState,
    pub updated_at_ms: i64,
    /// Bu sürümü yazan cihaz; eski kayıtlarda boş.
    pub device_id: String,
    /// Silindi işareti dahil içeriğin kurallı metni. Yalnız kalıcı silinende boş olabilir.
    pub content_key: String,
    /// Bu cihazın son eşitlemesinden sonra yazıldı. Hangi sürümün geçerli olduğunu değiştirmez.
    pub changed: bool,
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct VersionLookup {
    pub readable: bool,
    pub found: Option<VersionFact>,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ConflictAction {
    /// Depodaki kalır, yazma.
    Keep,
    /// Geleni geldiği gibi sakla.
    Take,
    /// Kaydı, önceki değerlerini ve saklanan sürümlerini kalıcı sil.
    Erase,
    /// Yazma, geleni değiştirmeden kenara koy.
    Hold,
    /// Hiç yazma.
    Refuse,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ConflictReason {
    NewRecord,
    SameVersion,
    LaterVersion,
    Erased,
    StoredUnreadable,
    /// Bozuk ya da daha yeni bir uygulamanın biçimi.
    IncomingUnreadable,
    OtherOwner,
    InvalidVersion,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ConflictDecision {
    pub action: ConflictAction,
    pub reason: ConflictReason,
    /// Kaybeden sürümün içeriği başka: bu cihazda okunur kalsın.
    pub keep_other: bool,
    /// İki taraf da değiştirmiş: kullanıcıya göster.
    pub review: bool,
}

fn just(action: ConflictAction, reason: ConflictReason) -> ConflictDecision {
    ConflictDecision {
        action,
        reason,
        keep_other: false,
        review: false,
    }
}

/// Dart `String.compareTo` sırası (UTF-16 birimi); bayt sırası emojide ayrılırdı.
pub(crate) fn compare_text(a: &str, b: &str) -> Ordering {
    a.encode_utf16().cmp(b.encode_utf16())
}

/// `Greater`: `a` sonraki sürüm. Zaman, sonra cihaz, sonra içerik.
pub fn compare_versions(a: &VersionFact, b: &VersionFact) -> Ordering {
    a.updated_at_ms
        .cmp(&b.updated_at_ms)
        .then_with(|| compare_text(&a.device_id, &b.device_id))
        .then_with(|| compare_text(&a.content_key, &b.content_key))
        .then_with(|| a.state.cmp(&b.state))
}

/// `owner`: şu an açık olan hesap.
pub fn decide_conflict(
    owner: &str,
    stored: &VersionLookup,
    incoming: &VersionLookup,
) -> ConflictDecision {
    use ConflictAction as A;
    use ConflictReason as R;

    let here = stored.found.as_ref().filter(|_| stored.readable);
    let there = incoming.found.as_ref().filter(|_| incoming.readable);
    // Kalıcı silme, sildiği içeriğe bakmaz.
    let erases = there.is_some_and(|t| t.state == VersionState::Erased);
    for v in [there, here].into_iter().flatten() {
        if is_blank(&v.owner)
            || is_blank(&v.record_id)
            || (!erases && v.state != VersionState::Erased && is_blank(&v.content_key))
        {
            return just(A::Refuse, R::InvalidVersion);
        }
        if v.owner != owner {
            return just(A::Refuse, R::OtherOwner);
        }
    }
    if let (Some(h), Some(t)) = (here, there) {
        if h.record_id != t.record_id {
            return just(A::Refuse, R::InvalidVersion);
        }
    }
    if here.is_some_and(|h| h.state == VersionState::Erased) {
        return just(A::Keep, R::Erased);
    }
    let Some(there) = there else {
        return just(A::Hold, R::IncomingUnreadable);
    };
    if there.state == VersionState::Erased {
        return just(A::Erase, R::Erased);
    }
    if !stored.readable {
        return just(A::Hold, R::StoredUnreadable);
    }
    let Some(here) = here else {
        return just(A::Take, R::NewRecord);
    };
    let action = match compare_versions(there, here) {
        Ordering::Equal => return just(A::Keep, R::SameVersion),
        Ordering::Greater => A::Take,
        Ordering::Less => A::Keep,
    };
    let differs = here.content_key != there.content_key || here.state != there.state;
    ConflictDecision {
        action,
        reason: R::LaterVersion,
        keep_other: differs,
        review: differs && here.changed && there.changed,
    }
}

#[cfg(test)]
mod tests;
