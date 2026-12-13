/// Etkin görünürlük ve grup birleşim kuralı (LIFE-133b, D10; saf).
///
/// Tür düzeyi (`KindSpec.userVisible`, `visibleGroup`) ile kayıt düzeyi zarf
/// (`RegistryEnvelope.visible`, `group`) birleşir:
///  - etkin görünürlük = tür.userVisible && kayıt.visible (görünmez türün kaydı
///    görünür işaretlenmiş olsa da etkin görünmezdir);
///  - etkin grup = kayıt.group kapalı kümedeyse (`kVisibleGroups`) o, yoksa
///    (null ya da küme dışı) tür.visibleGroup. Küme dışı grup doğrulayıcıda
///    `invalidGroup` ile reddedilir; bu fonksiyon yine de güvenli düşer.
///
/// Rust eşi: `rust/crate/src/registry/effective.rs`. Ortak vektörler:
/// `test/fixtures/registry/vectors.json` `effective[]`. Arayüze bağlı değildir
/// (bağlama göç/LIFE-099 sonrası).
library;

import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

/// Birleşim sonucu.
class EffectiveVisibility {
  final bool visible;
  final String group;

  const EffectiveVisibility({required this.visible, required this.group});

  @override
  bool operator ==(Object other) =>
      other is EffectiveVisibility &&
      other.visible == visible &&
      other.group == group;

  @override
  int get hashCode => Object.hash(visible, group);

  @override
  String toString() => 'EffectiveVisibility(visible: $visible, group: $group)';
}

/// Tür özelliği [spec] ile kayıt zarfı [e] için etkin görünürlük ve grup.
EffectiveVisibility effectiveVisibilityOf(KindSpec spec, RegistryEnvelope e) {
  final g = e.group;
  return EffectiveVisibility(
    visible: spec.userVisible && e.visible,
    group: g != null && kVisibleGroups.contains(g) ? g : spec.visibleGroup,
  );
}

/// Zarfın türü + sürümü sözlükte yoksa null (bilinmeyen tür için karar yok).
EffectiveVisibility? effectiveVisibility(RegistryEnvelope e) {
  final spec = lookupKind(e.kind, e.kindVersion);
  return spec == null ? null : effectiveVisibilityOf(spec, e);
}
