/// Saf kayıt defteri doğrulayıcısı (LIFE-101a). Rust doğrulayıcının (LIFE-203/204)
/// sözleşme eşidir; kaynak şema `assets/registry/kinds.schema.json`, ortak
/// vektörler `test/fixtures/registry/vectors.json`.
///
/// Saat enjekte edilir ([now]); I/O, Flutter, Drift, Hive yok.
library;

import 'package:lifeos/domain/narrative/narrative_item.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/money.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

enum RegistryViolation {
  invalidId,
  emptyOwnerRef,
  unknownKind,
  unknownKindVersion,
  invalidRevision,
  invalidTimestamp,
  recordedInFuture,
  invalidUtcOffset,
  invalidLocalDay,
  localDayMismatch,
  missingPayloadField,
  wrongPayloadType,
  invalidPayload,
  invalidMoney,
  revisionNotIncrement,
  identityChanged,
  kindVersionChanged,
  recordedAtRegressed,
  unknownEnvelopeField,
  malformedEnvelope,

  /// Kayıt `group` değeri kapalı kümede (`kVisibleGroups`) değil (LIFE-133b).
  invalidGroup,
}

/// Zaman damgası üst sınırı: 9999-12-31T23:59:59.999Z.
const int kMaxTimestampMs = 253402300799999;

final RegExp _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

class RegistryValidator {
  /// Şimdiki UTC anı (ms); `recordedAt` gelecekte olamaz denetimi için.
  final int Function() nowMs;

  const RegistryValidator({required this.nowMs});

  /// Boş liste = geçerli.
  List<RegistryViolation> validate(RegistryEnvelope e) {
    final v = <RegistryViolation>[];
    if (!_uuidPattern.hasMatch(e.id)) v.add(RegistryViolation.invalidId);
    // Boş ownerRef geçersiz; sahipsiz veri açıkça `guest` yazılır.
    if (e.ownerRef.trim().isEmpty) v.add(RegistryViolation.emptyOwnerRef);
    if (e.revision < 1) v.add(RegistryViolation.invalidRevision);
    // Kayıt grubu kapalı kümede olmalı (D10); yoksa (null) tür grubu geçerlidir.
    if (e.group != null && !kVisibleGroups.contains(e.group)) {
      v.add(RegistryViolation.invalidGroup);
    }

    if (!_validTimestamp(e.occurredAt) ||
        !_validTimestamp(e.recordedAt) ||
        (e.deletedAt != null && !_validTimestamp(e.deletedAt!))) {
      v.add(RegistryViolation.invalidTimestamp);
    }
    if (e.recordedAt > nowMs()) v.add(RegistryViolation.recordedInFuture);

    _checkLocalDay(e, v);

    if (!kKindRegistry.containsKey(e.kind)) {
      v.add(RegistryViolation.unknownKind);
    } else {
      final spec = lookupKind(e.kind, e.kindVersion);
      if (spec == null) {
        v.add(RegistryViolation.unknownKindVersion);
      } else {
        _checkPayload(e, spec, v);
      }
    }
    return v;
  }

  bool isValid(RegistryEnvelope e) => validate(e).isEmpty;

  /// Ham JSON zarfı: önce `RegistryEnvelope.fromJson` (bilinmeyen alan, eksik
  /// ya da yanlış türlü alan), sonra [validate]. Ortak vektörler bunu çağırır.
  List<RegistryViolation> validateJson(Map<String, Object?> json) {
    try {
      return validate(RegistryEnvelope.fromJson(json));
    } on EnvelopeFormatException catch (ex) {
      return [
        ex.code == 'unknownEnvelopeField'
            ? RegistryViolation.unknownEnvelopeField
            : RegistryViolation.malformedEnvelope,
      ];
    }
  }

  /// Aynı kaydın önceki → sonraki sürümü: kimlik/sahip/tür ve kindVersion
  /// sabit, `recordedAt` geri gitmez, revizyon yalnız +1.
  List<RegistryViolation> validateTransition(
    RegistryEnvelope previous,
    RegistryEnvelope next,
  ) {
    final v = <RegistryViolation>[];
    if (previous.id != next.id ||
        previous.ownerRef != next.ownerRef ||
        previous.kind != next.kind) {
      v.add(RegistryViolation.identityChanged);
    }
    if (previous.kindVersion != next.kindVersion) {
      v.add(RegistryViolation.kindVersionChanged);
    }
    if (next.recordedAt < previous.recordedAt) {
      v.add(RegistryViolation.recordedAtRegressed);
    }
    if (next.revision != previous.revision + 1) {
      v.add(RegistryViolation.revisionNotIncrement);
    }
    return v;
  }

  void _checkLocalDay(RegistryEnvelope e, List<RegistryViolation> v) {
    if (!isValidUtcOffsetMinutes(e.utcOffsetMinutes)) {
      v.add(RegistryViolation.invalidUtcOffset);
      return;
    }
    final day = LocalDay.tryParse(e.localDay);
    if (day == null) {
      v.add(RegistryViolation.invalidLocalDay);
      return;
    }
    if (!_validTimestamp(e.occurredAt)) return; // zaten invalidTimestamp
    try {
      if (LocalDay.fromUtc(e.occurredAt, e.utcOffsetMinutes) != day) {
        v.add(RegistryViolation.localDayMismatch);
      }
    } on FormatException {
      // Ofset eklenince yıl 9999'u aşan an: gün hesaplanamaz, tutarsız sayılır.
      v.add(RegistryViolation.localDayMismatch);
    } on ArgumentError {
      v.add(RegistryViolation.invalidTimestamp);
    }
  }

  /// 0 ≤ t ≤ 9999-12-31T23:59:59.999Z (ms).
  static bool _validTimestamp(int t) => t >= 0 && t <= kMaxTimestampMs;

  void _checkPayload(
    RegistryEnvelope e,
    KindSpec spec,
    List<RegistryViolation> v,
  ) {
    final p = e.payload;
    // Null kuralı (zarfla aynı): yükte açık `null` = alan yok.
    for (final f in spec.fields) {
      final value = p[f.name];
      if (value == null) {
        if (f.required) v.add(RegistryViolation.missingPayloadField);
        continue;
      }
      if (!_typeMatches(f.type, value)) {
        v.add(RegistryViolation.wrongPayloadType);
      } else if (!_contentOk(f.type, value)) {
        v.add(RegistryViolation.invalidPayload);
      }
    }
    // Şemada olmayan alan reddedilir (sıkı yük).
    for (final k in p.keys) {
      if (spec.field(k) == null) v.add(RegistryViolation.invalidPayload);
    }
    if (v.any(
      (x) =>
          x == RegistryViolation.missingPayloadField ||
          x == RegistryViolation.wrongPayloadType,
    )) {
      return; // tür bazlı kurallar tip güvenli değil
    }
    if (e.kindVersion >= 2) {
      _checkVersion2(e.kind, e.kindVersion, p, v);
      return;
    }
    switch (e.kind) {
      case kKindMovement:
        _checkMovement(p, v);
      case kKindMeasurement:
        _checkMeasurement(p, v);
      case kKindAsset:
        if ((p['amountMinor'] == null) != (p['currency'] == null)) {
          v.add(RegistryViolation.invalidMoney);
        } else if (p['amountMinor'] != null) {
          _checkMoney(p, v);
        }
      case kKindInference:
        final c = p['confidence']! as num;
        if (c < 0 || c > 1) v.add(RegistryViolation.invalidPayload);
    }
  }

  /// Sürüm 2 (L2-047): sürüm 1 alanları isteğe bağlıdır; biri VARSA sürüm 1
  /// kuralı onlara aynen uygulanır (para, yön, ölçüm metriği). Eski bir
  /// kaynaktan taşınan ek alanlar yalnız türüyle sınanır.
  ///
  /// Version 3 (L2-230): a movement of the money list carries `amount` with
  /// its `currency` and no minor amount; a measurement with a `metricKey`, a
  /// score or a body size names no `metric`, so only `metric` and `absent` ask
  /// for the version 1 rule.
  void _checkVersion2(
    String kind,
    int version,
    Map<String, Object?> p,
    List<RegistryViolation> v,
  ) {
    switch (kind) {
      case kKindMovement:
        if (p['direction'] != null &&
            !kMovementDirections.contains(p['direction'])) {
          v.add(RegistryViolation.invalidPayload);
        }
        if ((p['amountMinor'] == null) != (p['currency'] == null) &&
            (version < 3 || p['currency'] == null)) {
          v.add(RegistryViolation.invalidMoney);
        } else if (p['amountMinor'] != null) {
          _checkMoney(p, v);
          if ((p['amountMinor']! as int) <= 0) {
            v.add(RegistryViolation.invalidMoney);
          }
        }
      case kKindMeasurement:
        if (p['metric'] != null ||
            p['absent'] != null ||
            (version < 3 && (p['unit'] != null || p['value'] != null))) {
          _checkMeasurement(p, v);
        }
      case kKindAsset:
        if (!kAssetClasses.contains(p['assetClass'])) {
          v.add(RegistryViolation.invalidPayload);
        }
        // `currency` tek başına eski bir satırın metnidir (tutar yok);
        // tutar varsa para kuralı geçerlidir.
        if (p['amountMinor'] != null) _checkMoney(p, v);
    }
  }

  /// Ölçüm: `metric` `kNarrativeKinds` içindeki sayısal bir tür olmalı (geçici
  /// bağ; ölçüm türleri çoğalınca ayrı sözlüğe taşınır). Birim eşleşir, değer
  /// min/max/tamsayı/açık-alt-sınır kısıtlarına uyar. `value` ile `absent`
  /// (açık 'olmadı'; kayıt yoksa bahsedilmedi) birlikte olamaz; ikisi de yoksa geçersiz.
  void _checkMeasurement(Map<String, Object?> p, List<RegistryViolation> v) {
    final hasValue = p['value'] != null;
    final absent = p['absent'] == true;
    if (hasValue == absent) v.add(RegistryViolation.invalidPayload);
    final spec = kNarrativeKinds[p['metric']];
    if (spec == null || spec.textOnly || spec.unit == 'money') {
      v.add(RegistryViolation.invalidPayload);
      return;
    }
    if (p['unit'] != spec.unit) v.add(RegistryViolation.invalidPayload);
    if (!hasValue) return;
    final value = p['value']! as num;
    final min = spec.min;
    final max = spec.max;
    if (min != null && (spec.minExclusive ? value <= min : value < min)) {
      v.add(RegistryViolation.invalidPayload);
    }
    if (max != null && value > max) v.add(RegistryViolation.invalidPayload);
    if (spec.integer && value != value.truncate()) {
      v.add(RegistryViolation.invalidPayload);
    }
  }

  /// Movement: Money zorunlu; tutar > 0 (yön ayrı alan, eksi tutar yok).
  void _checkMovement(Map<String, Object?> p, List<RegistryViolation> v) {
    if (!kMovementDirections.contains(p['direction'])) {
      v.add(RegistryViolation.invalidPayload);
    }
    _checkMoney(p, v);
    if ((p['amountMinor']! as int) <= 0) v.add(RegistryViolation.invalidMoney);
  }

  void _checkMoney(Map<String, Object?> p, List<RegistryViolation> v) {
    try {
      Money.fromJson(p);
    } on MoneyException {
      v.add(RegistryViolation.invalidMoney);
    }
  }

  /// Tür doğru olan değerin içerik kuralı: boşluktan ibaret metin, boş liste
  /// elemanı ve UUID olmayan kimlik reddedilir.
  bool _contentOk(PayloadFieldType t, Object value) {
    switch (t) {
      case PayloadFieldType.string:
        return (value as String).trim().isNotEmpty;
      case PayloadFieldType.stringList:
        return (value as List).every((x) => (x as String).trim().isNotEmpty);
      case PayloadFieldType.uuidList:
        return (value as List).every((x) => _uuidPattern.hasMatch(x as String));
      default:
        return true;
    }
  }

  bool _typeMatches(PayloadFieldType t, Object value) {
    switch (t) {
      case PayloadFieldType.string:
      case PayloadFieldType.text:
        return value is String;
      case PayloadFieldType.uuidList:
        return value is List && value.every((x) => x is String);
      case PayloadFieldType.integer:
        return value is int;
      case PayloadFieldType.number:
        return value is num && value.isFinite;
      case PayloadFieldType.boolean:
        return value is bool;
      case PayloadFieldType.stringList:
        return value is List && value.every((x) => x is String);
      case PayloadFieldType.any:
        return true;
    }
  }
}
