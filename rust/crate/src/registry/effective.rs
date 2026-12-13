//! Etkin görünürlük ve grup birleşim kuralı (LIFE-133b, D10; saf).
//! Dart eşi: `lib/domain/registry/effective_visibility.dart`.
//!
//! - etkin görünürlük = tür.user_visible && kayıt.visible;
//! - etkin grup = kayıt.group kapalı kümedeyse (`VISIBLE_GROUPS`) o, yoksa
//!   (None ya da küme dışı) tür.visible_group. Küme dışı grup doğrulayıcıda
//!   `InvalidGroup` ile reddedilir; burada yine de güvenli düşülür.

use super::envelope::Envelope;
use super::kinds::{lookup_kind, KindSpec, VISIBLE_GROUPS};

/// Birleşim sonucu.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct EffectiveVisibility {
    pub visible: bool,
    pub group: &'static str,
}

/// Tür özelliği `spec` ile kayıt zarfı `e` için etkin görünürlük ve grup.
pub fn effective_visibility_of(spec: &KindSpec, e: &Envelope) -> EffectiveVisibility {
    let group = e
        .group
        .as_deref()
        .and_then(|g| VISIBLE_GROUPS.iter().copied().find(|k| *k == g))
        .unwrap_or(spec.visible_group);
    EffectiveVisibility {
        visible: spec.user_visible && e.visible,
        group,
    }
}

/// Zarfın türü + sürümü sözlükte yoksa `None`.
pub fn effective_visibility(e: &Envelope) -> Option<EffectiveVisibility> {
    lookup_kind(&e.kind, e.kind_version).map(|s| effective_visibility_of(s, e))
}
